#!/usr/bin/env node
// ElevenLabs: transcription and voice-over.
//   node voice.js check
//   node voice.js transcribe video.mp4 [language]        -> video.words.json + video.txt   (the audio is uploaded)
//   node voice.js say script.txt voice.mp3 [voiceId]     -> voice.mp3 + voice.words.json   (the text is uploaded)
//   node voice.js voices
'use strict';
const fs = require('fs'), path = require('path');
const { execFileSync } = require('child_process');

const API = 'https://api.elevenlabs.io/v1';
const TTS = process.env.ELEVENLABS_TTS_MODEL || 'eleven_v4';
const STT = process.env.ELEVENLABS_STT_MODEL || 'scribe_v3';
const fail = m => { console.error(m); process.exit(1); };

// a secret key starts with sk_; a key ID does not and is skipped
function key() {
  const good = v => (v && v.trim().startsWith('sk_') ? v.trim() : null);
  let found = good(process.env.ELEVENLABS_API_KEY);
  if (!found && process.platform === 'win32') {   // set after this program's parent started
    try {
      const out = execFileSync('reg', ['query', 'HKCU\\Environment', '/v', 'ELEVENLABS_API_KEY'], { encoding: 'utf8', stdio: ['ignore', 'pipe', 'ignore'] });
      found = good(/REG_\w+\s+(\S+)/.exec(out)?.[1]);
    } catch {}
  }
  if (!found) {   // written by: npx @elevenlabs/cli onboard connect --env-path <home>/.elevenlabs/.env
    try { found = good(/^\s*(?:export\s+)?ELEVENLABS_API_KEY\s*=\s*["']?([^"'\s]+)/m.exec(fs.readFileSync(path.join(require('os').homedir(), '.elevenlabs', '.env'), 'utf8'))?.[1]); } catch {}
  }
  return found || fail('No ElevenLabs secret key (it starts with sk_). The user signs in themselves:\n' +
    'npx -y @elevenlabs/cli@latest onboard connect --env-path "' + path.join(require('os').homedir(), '.elevenlabs', '.env') + '"');
}
async function call(url, options = {}) {
  const res = await fetch(API + url, { ...options, headers: { 'xi-api-key': key(), ...options.headers } });
  if (!res.ok) fail(`ElevenLabs ${res.status}: ${(await res.text()).slice(0, 400)}`);
  return res.json();
}
const base = f => f.replace(/\.[^.]+$/, '');
const round = x => Math.round(x * 1000) / 1000;

function save(stem, words) {
  fs.writeFileSync(stem + '.words.json', JSON.stringify(words, null, 1));
  const lines = [];
  words.forEach((w, i) => {
    const prev = words[i - 1];
    if (!prev || w.t - prev.t - prev.d > 0.5 || /[.!?]$/.test(prev.s)) lines.push({ from: w.t, to: 0, s: [] });
    const line = lines.at(-1); line.s.push(w.s); line.to = w.t + w.d;
  });
  fs.writeFileSync(stem + '.txt', lines.map(l => `[${l.from.toFixed(2)}-${l.to.toFixed(2)}] ${l.s.join(' ')}`).join('\n') + '\n');
  console.log(`${words.length} words -> ${stem}.words.json, ${stem}.txt`);
}

async function transcribe(file, language) {
  key();
  // only the sound is sent, not the picture
  const wav = base(file) + '.wav', own = /\.wav$/i.test(file);
  if (!own) execFileSync(process.execPath, [path.join(__dirname, 'render.js'), '--wav', file], { stdio: 'inherit' });
  const form = new FormData();
  form.append('model_id', STT);
  form.append('timestamps_granularity', 'word');
  if (language) form.append('language_code', language);
  form.append('file', new Blob([fs.readFileSync(own ? file : wav)], { type: 'audio/wav' }), 'audio.wav');
  const data = await call('/speech-to-text', { method: 'POST', body: form });
  if (!own) fs.rmSync(wav, { force: true });
  save(base(file), (data.words || []).filter(w => w.type === 'word').map(w => ({ s: w.text, t: round(w.start), d: round(w.end - w.start) })));
}

function fromCharacters(a) {
  const words = []; let cur = null, tag = false;
  a.characters.forEach((c, i) => {
    if (c === '[') tag = true;                       // [whispers] and other delivery tags are not spoken
    if (tag) { if (c === ']') tag = false; return; }
    if (/\s/.test(c)) { cur = null; return; }
    if (!cur) words.push(cur = { s: '', t: round(a.character_start_times_seconds[i]), d: 0 });
    cur.s += c; cur.d = round(a.character_end_times_seconds[i] - cur.t);
  });
  return words;
}

async function say(textFile, out, voice = 'JBFqnCBsd6RMkjVDRZzb') {
  const text = fs.readFileSync(textFile, 'utf8').replace(/^\uFEFF/, '').trim();
  if (!text) fail('the script is empty');
  const data = await call(`/text-to-speech/${encodeURIComponent(voice)}/with-timestamps?output_format=mp3_44100_128`,
    { method: 'POST', headers: { 'content-type': 'application/json' }, body: JSON.stringify({ text, model_id: TTS }) });
  fs.writeFileSync(out, Buffer.from(data.audio_base64, 'base64'));
  console.log('written ' + out);
  if (data.alignment) save(base(out), fromCharacters(data.alignment));
  else await transcribe(out);                        // a model without timings: read them back from the sound
}

(async () => {
  const [cmd, a, b, c] = process.argv.slice(2);
  if (cmd === 'check') { key(); console.log('key found'); }
  else if (cmd === 'voices') for (const v of (await call('/voices')).voices) console.log(`${v.voice_id}  ${v.name}  (${v.category})`);
  else if (cmd === 'transcribe' && a) await transcribe(path.resolve(a), b);
  else if (cmd === 'say' && a && b) await say(a, path.resolve(b), c);
  else fail('usage: node voice.js check | voices | transcribe video.mp4 [language] | say script.txt voice.mp3 [voiceId]');
})().catch(e => fail(e.message || String(e)));
