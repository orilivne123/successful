---
name: code-video-editing
description: Edit any video the user uploads, or create one from nothing, with code - cuts, captions that follow the words, split screen, punch-in zooms, motion graphics, sound effects, then a rendered MP4. Needs only Node and Edge/Chrome. Use it whenever the user wants a video edited, cut, captioned, animated, made like a reference reel, or generated, also in Hebrew ("תערוך לי את הסרטון", "תייצר סרטון", "תוסיף כתוביות", "עריכה עם קוד", "עריכה כמו של קלוד", "תעשה אנימציה", "בסגנון הזה"). For what the video should say and why anyone would stay, read viral-shorts first; this skill is how it is cut and drawn.
---

# Video editing with code

Built from a study of Instagram posts about editing with Claude Code and Codex (27 November to 27
December 2026) and of the open-source tools they use. Where each rule comes from:
`references/research.md`.

`<skill>` below is the folder of this file. Everything runs from Claude Code and from Codex.

```
node <skill>/scripts/render.js plan.json               -> writes plan.out (MP4, WebM if MP4 is not available)
node <skill>/scripts/render.js --look video.mp4 16     -> video.look.jpg (16 stills with times) + length + where there is sound
node <skill>/scripts/render.js --look video.mp4 0,0.5,4.2   -> stills at exactly those seconds
```

Cutting and drawing need no install and no key. Do not install FFmpeg, HyperFrames or anything else without asking.

## The job, in order

1. **Look before cutting.** Run `--look` on every file and open the pictures. Write one line per file:
   what is in it, where the usable action is, where the dead air is.
2. **Get the words** with `voice.js transcribe` (see "Transcription and voice-over"). Read the `.txt`
   and fix obvious mistakes in the `.words.json`, especially names and Hebrew. Without a key, use the
   user's script or `.srt`, or cut by sound and picture. **Never invent what somebody said.**
3. **Ask once, only what changes the edit**: which style (below), length, the one call to action.
   If the request already says, do not ask; pick and say what you picked.
4. **Storyboard in text** before drawing: one row per sentence or beat - time, what is on screen, the
   words, the sound. Hook first, payoff last (see viral-shorts).
5. **Rough cut first** when there is raw footage: only cuts, no graphics. Remove silences, false starts,
   repeated takes. Keep about 0.05 s before a word and 0.08 s after; never cut inside a word.
6. **Draw scene by scene**, one `.js` file each, so one graphic can change without touching the rest.
7. **Render, then watch your own work.** `--look` on the result: 16 stills, plus stills just before and
   after each cut. Read every picture as a stranger and write down honestly what looks fake, cut off,
   empty, unreadable or boring. Fix and render again. Two rounds before showing, three at most.
8. **Hand over**: the file, its length, what was cut, what you could not check (you did not hear it).
9. **Learn.** When the user corrects something and approves it as a rule, add one line to
   `references/my-rules.md`. Read that file before every edit.

For a video that will be published, offer 3-5 versions that differ only in the first 2 seconds.

## Transcription and voice-over (ElevenLabs)

```
node <skill>/scripts/voice.js check
node <skill>/scripts/voice.js transcribe take.mp4 he          -> take.words.json + take.txt
node <skill>/scripts/voice.js say script.txt voice.mp3 [id]   -> voice.mp3 + voice.words.json
node <skill>/scripts/voice.js voices
```

- The key is `ELEVENLABS_API_KEY`, or the one in `~/.elevenlabs/.env`. If `check` fails, run the sign-in
  command it prints; the user approves in their own browser. Never ask for
  the key in the chat, print it, or write it into a file of the project.
- Transcription uploads the sound (not the picture); a voice-over uploads the text. Both use the
  account's credits. Say so the first time, and do not regenerate a voice-over that did not change.
- Models: `eleven_v4` for speech, `scribe_v3` for words. If the account refuses one, set
  `ELEVENLABS_TTS_MODEL` or `ELEVENLABS_STT_MODEL` and check the current names in ElevenLabs' docs.
- Captions for footage: put `"words": "take.words.json"` on each clip made from that take. The engine
  moves the words with the cuts and the speed.
- Voice-over: `"voice": {"src": "voice.mp3"}` and `"captions": "voice.words.json"` in the plan, then make
  the clip lengths follow the word times in `voice.txt`. Lower `music.volume` to about 0.12 under it.
  Write the script first, get the user's yes on it, then generate. Write numbers as words.
- A cloned voice only of the user, or of someone who agreed.

## Styles that are working now

Pick one; do not mix. The user's own reference beats all of them.

| Style | For | Look |
|---|---|---|
| **Split talking head** | someone explaining to camera | graphics in the top half, the face in the bottom half (`layout:"split"`), 1-3 captions at the seam; the top changes with every sentence |
| **Face + cutaways** | a story, a list of tips | face full screen; on each named thing, cut to a full-screen card or screen for 1-3 s and back; punch-in on stressed words |
| **Styles / list carousel** | showing many options, 15-25 s | title stays on top, a numbered list fills up on one side, one card on the other changes every 1.2-2 s with the same subject; end on a grid and the request |
| **Hook collage → steps** | a how-to, 20-30 s | one calm background picture; big headline with one word in an accent colour and collected thumbnails; "step 1 / 2 / 3" pill and a simple window drawing for each; end on a grid and "which one is yours?" |
| **All drawn** | no footage at all | one object or character, one goal, one change; camera moves; a sound on every visible action |

**Copying a reference** ("like this one"): `--look` it densely, write down shot lengths, where text sits,
how it arrives, the colours, how cuts happen. Rebuild that *grammar* with the user's own content, render,
and compare stills side by side until it matches. Never copy their footage, script, face, music or logo.

## Rules for the picture

**First second**
- Frame 0 already carries the hook: a face, the result, or one big line. Never black, never a logo.
- It must work with the sound off.
- An entrance that starts at 0 leaves frame 0 empty: give the first scene a head start (`t + 0.6`).

**Safe area** (1080×1920): words and anything important between y 288 and 1248, x 120-888 (to 780 below
y 840). Outside it the app's own buttons cover the screen: decoration only.

**Time**
- Something new every 2-4 s; in fast social cuts shots are 1-2 s. Nothing changing for more than 3 s is a fault.
- A line to be read stays about 0.5 s + 0.3 s per word; the last line at least 2 s.

**Words**
- Captions in groups of 2-3 words (fast) or 3-5 (calm), one group at a time, the spoken word highlighted.
- Big titles 4-9% of the height, one or two lines, one highlighted word. Cut words, never shrink.
- Hebrew and Arabic: animate by word or line, never by letter.

**Motion**
- A move takes 0.3-0.6 s. Arrive on a long soft ease, leave faster (about half as long).
- Overlap: the next thing starts when the previous is 30-50% in. Words 60-120 ms apart.
- Vary the entrances. The same fade-and-slide on everything is what makes it look generated.
- A title that has landed stays still; move the background or the camera instead.

**Look**
- Decide colours (background, text, one accent) and one font before the first scene, from the user's
  brand, their reference, or the subject. Do not fall back to purple gradients by habit.
- One thing in focus per frame. Draw characters and objects so a stranger can name them.

**Sound**
- Effects only where something visible causes them: `whoosh` on a cut or a big card moving, `pop` on a
  number or badge landing, `click` on a cursor click, `tick` on lines appearing, `riser` then `hit` once,
  on the payoff. Speech stays louder than music and effects (`music.volume` about 0.15-0.3).
- Music only from a file the user may use.

## The plan file

Put `plan.json`, the media and the scene files in one folder.

```json
{
  "out": "final.mp4",
  "music": { "src": "music.mp3", "volume": 0.2 },
  "captionStyle": { "y": 0.5, "words": 3, "accent": "#ffe14d" },
  "captions": [ { "s": "זה", "t": 0.1, "d": 0.3 }, { "s": "עובד", "t": 0.4, "d": 0.5 } ],
  "sfx": [ { "t": 0, "type": "whoosh" }, { "t": 3.2, "type": "pop", "volume": 0.6 } ],
  "overlays": [ { "t": 2, "d": 2.5, "js": "badge.js" } ],
  "clips": [
    { "src": "take.mp4", "from": 1.2, "to": 6.0, "layout": "split", "split": 0.5, "top": "scene1.js",
      "punch": [ { "t": 2.1, "zoom": 1.15 } ] },
    { "src": "take.mp4", "from": 8.4, "to": 12.0, "zoom": 1.0, "zoomTo": 1.1 },
    { "js": "end.js", "dur": 2.5, "text": [ { "s": "מה הסגנון שלכם?", "y": 0.35, "size": 96 } ] }
  ]
}
```

- Times of `captions`, `sfx`, `overlays` and top-level `text` are on the **finished** video. `from`/`to`
  are in the source file; `punch.t` and a clip's own `text.t` count from the start of that clip.
  Source time to finished time: `start of the clip + (source time - from) / speed`.
- A clip is `src` (video), `image` + `dur`, `js` + `dur`, or `color` + `dur`. Also: `speed`, `volume`, `fit:"contain"`.

## Scene and overlay files

```js
import * as kit from '/kit.js';
export default function (ctx, t, W, H, info) {   // t = seconds into this scene; info.total = time in the video
  kit.glow(ctx, t, W, H);
  const k = kit.out(kit.at(t, 0.1, 0.5));
  kit.card(ctx, 140, 500 + (1 - k) * 120, 800, 420);
  kit.reveal(ctx, 'שלושה דברים ששינו הכל', W / 2, 400, t, { size: 84 });
}
```

`kit`: `at` (progress of a move), `out` `inn` `inOut` `back` (easing), `lerp`, `clamp`, `rand`,
`text`, `reveal` (word by word), `card`, `cover` (picture in a rounded box), `glow`. Draw from `t` only:
no `Math.random`, no state between frames. In a split `top` scene, `H` is the height of the top half.
To use a picture inside a scene, load it at the top of the file: `const img = await createImageBitmap(await (await fetch('/f/photo.jpg')).blob());`

## Limits

- A transcription can be wrong; read it before it goes on screen.

- Renders in real time; each cut can add about 0.1 s, so check the length and caption timing at the end of long edits.
- Phone HEVC files may not open: ask for H.264 ("Most Compatible" on iPhone).
- No background removal or AI-generated footage. For those, or for very long
  or many-take edits, tell the user what it needs (see `references/research.md`, "Heavier tools") and ask.
