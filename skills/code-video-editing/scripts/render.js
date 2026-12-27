#!/usr/bin/env node
// Video editing with code, no installs: Node serves the files, a headless Edge/Chrome draws and records them.
//   node render.js plan.json              -> writes the video named in plan.out
//   node render.js --look video.mp4 [n]   -> writes video.look.jpg (n stills with times) and prints the loud parts
'use strict';
const fs = require('fs'), path = require('path'), http = require('http'), os = require('os');
const { spawn } = require('child_process');

const args = process.argv.slice(2);
let plan, root, out;
if (args[0] === '--wav') {
  if (!args[1]) fail('usage: node render.js --wav video.mp4');
  const video = path.resolve(args[1]);
  root = path.dirname(video);
  out = video.replace(/\.[^.]+$/, '') + '.wav';
  plan = { wav: path.basename(video) };
} else if (args[0] === '--look') {
  if (!args[1]) fail('usage: node render.js --look video.mp4 [frames]');
  const video = path.resolve(args[1]);
  root = path.dirname(video);
  out = video.replace(/\.[^.]+$/, '') + '.look.jpg';
  // third argument: how many stills, or a list of seconds such as 0,1.5,3
  const list = String(args[2] || '').includes(',') ? args[2].split(',').map(Number) : null;
  plan = { look: path.basename(video), count: list ? list.length : Number(args[2]) || 12, at: list };
} else {
  if (!args[0]) fail('usage: node render.js plan.json');
  const file = path.resolve(args[0]);
  root = path.dirname(file);
  plan = JSON.parse(fs.readFileSync(file, 'utf8').replace(/^\uFEFF/, ''));
  if (!Array.isArray(plan.clips) || !plan.clips.length) fail('the plan has no clips');
  out = path.resolve(root, plan.out || 'out.mp4');
  // word lists may be given as file names
  const read = name => JSON.parse(fs.readFileSync(path.resolve(root, name), 'utf8').replace(/^\uFEFF/, ''));
  if (typeof plan.captions === 'string') plan.captions = read(plan.captions);
  for (const c of plan.clips) if (typeof c.words === 'string') c.words = read(c.words);
}

function fail(message) { console.error(message); process.exit(1); }

const browsers = [
  process.env.BROWSER_PATH,
  'C:/Program Files (x86)/Microsoft/Edge/Application/msedge.exe',
  'C:/Program Files/Microsoft/Edge/Application/msedge.exe',
  'C:/Program Files/Google/Chrome/Application/chrome.exe',
  '/Applications/Google Chrome.app/Contents/MacOS/Google Chrome',
  '/usr/bin/google-chrome', '/usr/bin/chromium',
];
const browser = browsers.find(p => p && fs.existsSync(p));
if (!browser) fail('no Edge or Chrome found, set BROWSER_PATH');

const types = { '.mp4': 'video/mp4', '.webm': 'video/webm', '.mov': 'video/mp4', '.mp3': 'audio/mpeg', '.wav': 'audio/wav',
  '.m4a': 'audio/mp4', '.png': 'image/png', '.jpg': 'image/jpeg', '.jpeg': 'image/jpeg', '.js': 'text/javascript' };

let child, profile, done = false;
const server = http.createServer((req, res) => {
  const url = new URL(req.url, 'http://x');
  if (url.pathname === '/') { res.setHeader('content-type', 'text/html; charset=utf-8'); return res.end(fs.readFileSync(path.join(__dirname, 'editor.html'))); }
  if (url.pathname === '/kit.js') { res.setHeader('content-type', 'text/javascript; charset=utf-8'); return res.end(fs.readFileSync(path.join(__dirname, 'kit.js'))); }
  if (url.pathname === '/plan') { res.setHeader('content-type', 'application/json; charset=utf-8'); return res.end(JSON.stringify(plan)); }
  if (url.pathname === '/log') { console.log(url.searchParams.get('m')); return res.end(); }
  if (url.pathname === '/error') { console.error('render failed: ' + url.searchParams.get('m')); res.end(); return finish(1); }
  if (url.pathname === '/out') {
    const parts = [];
    req.on('data', d => parts.push(d));
    req.on('end', () => {
      const data = Buffer.concat(parts);
      let target = out;
      if ((url.searchParams.get('type') || '').includes('webm')) target = out.replace(/\.[^.]+$/, '.webm');
      fs.writeFileSync(target, data);
      console.log('written ' + target + ' (' + (data.length / 1048576).toFixed(1) + ' MB)');
      res.end(); finish(0);
    });
    return;
  }
  // project files, only from the folder of the plan
  const file = path.resolve(root, '.' + decodeURIComponent(url.pathname.replace(/^\/f/, '')));
  if (!url.pathname.startsWith('/f/') || !file.startsWith(root + path.sep) || !fs.existsSync(file)) { res.statusCode = 404; return res.end(); }
  const size = fs.statSync(file).size;
  res.setHeader('content-type', types[path.extname(file).toLowerCase()] || 'application/octet-stream');
  res.setHeader('accept-ranges', 'bytes');
  const range = /bytes=(\d+)-(\d*)/.exec(req.headers.range || '');
  const start = range ? Number(range[1]) : 0, end = range && range[2] ? Number(range[2]) : size - 1;
  if (range) { res.statusCode = 206; res.setHeader('content-range', `bytes ${start}-${end}/${size}`); }
  res.setHeader('content-length', end - start + 1);
  fs.createReadStream(file, { start, end }).pipe(res);
});

function finish(code) {
  if (done) return;
  done = true;
  if (child) child.kill();
  server.close();
  setTimeout(() => { try { fs.rmSync(profile, { recursive: true, force: true }); } catch {} process.exit(code); }, 800);
}

server.listen(0, '127.0.0.1', () => {
  profile = fs.mkdtempSync(path.join(os.tmpdir(), 'render-'));
  child = spawn(browser, ['--headless=new', '--autoplay-policy=no-user-gesture-required', '--no-first-run',
    '--user-data-dir=' + profile, `http://127.0.0.1:${server.address().port}/`], { stdio: 'ignore' });
  setTimeout(() => { console.error('timed out'); finish(1); }, 15 * 60 * 1000).unref();
});
