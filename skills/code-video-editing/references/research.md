# What the study looked at

27 December 2026. 131 posts from Instagram search and hashtags (claudecode, hyperframes, remotion,
"claude code video editing", "claude video editor", "codex video editing", "עריכה עם קלוד"); 49 were
about video and dated 27 November or later. Some were watched as sampled stills, **without sound**;
the rest were read as captions. Like and comment counts are what the page showed. Many posts ask for a
comment to get a link, which inflates comments. Their claims were not tested.

## Posts that shaped the rules

| Post (instagram.com/reel/…) | Date | Taught |
|---|---|---|
| chase.h.ai `DhNknrdgPp3` | 21 Dec | His five steps: tools and folders; a player that cuts dead air and bad takes and can restore them; storyboard while the rough cut is reviewed; render each scene separately; save it all as a skill. Five hooks, one edit. Split layout: graphics top, face bottom |
| jens.heitmann `Dg6Mwjhx8v-` | 13 Dec | HyperFrames + reanimate; log every edit decision, a note becomes a rule only when approved |
| adll.ui `DhQ5IjKyOQj` | 22 Dec | Drop in the raw clip, name a style; collage hook, step pills, grid ending |
| ashharrisprod `Dg8aFEwhVpF` | 14 Dec | Same shot in 17 styles: the style carousel; papercraft, clay, stick figure, silent film |
| tonistelk `DhKxel4ylwi` | 20 Dec | Carousel in 15 s with a filling list |
| therenderatelier `DgqbSwStOOW` | 7 Dec | Split: motion graphics above, talking head below; four prompts |
| joanna.stoffregen `DhBPLwkAc78` | 16 Dec | Hook by holding the reference reels on screen; full-screen cutaways; pick references before prompting |
| lindsay.ai `DgfD4TxCfNU` | 3 Dec | Study a creator's reel frame by frame, rebuild the style with your own brand |
| realpromptit `DhKGi1QIbsd`, aiwithjosue `DgbXb7TqogE` | Dec | rea-video: shot-by-shot breakdown of a reference |
| okintelligencee `Dhc_UQ5vca-` | 27 Dec | Make it export stills, look at them and say honestly what looks fake; two rounds change it completely |
| nick_saraev `Dg4RkK6hER5` | 12 Dec | OpenMontage, Lemo Opuscar, Remotion, sound effects, translation |

## Guides read

- heygen-com/hyperframes (Apache 2.0): `skills/hyperframes/references/` motion, captions, sound, review,
  look, types/vertical - most of the numbers for motion, safe area, reading time and effects.
- browser-use/video-use (MIT): transcript first, confirm the plan, never cut inside a word, pad cuts,
  30 ms audio fades, captions on top of everything, check every cut in the rendered file.
- lemomo-ai/lemo-opuscar: DIRECTOR.md - sound, rhythm, camera, directing; reference first; one subject,
  one goal, one turn; a sound for every visible action.

## Heavier tools (not installed; ask first)

| Tool | Adds | Needs |
|---|---|---|
| HyperFrames | HTML to exact MP4, studio timeline, caption styles, transcription | Node 22+, FFmpeg |
| video-use | cuts filler words from a transcript, color grade | FFmpeg, Python, ElevenLabs key (audio is uploaded) |
| Remotion skills | React motion graphics, captions | Node; paid licence for companies above 3 people |
| reanimate | copies an animation and measures the match | Bun; macOS/Linux, Windows untested |
| Lemo Opuscar | 99 drawn film styles, synthesized score, offline voice | Node 20+, FFmpeg 7+, Python |
| rea-video | breaks a reference video down shot by shot | Python 3.10+ |

Read a tool's own current instructions before installing it, and check its licence.
