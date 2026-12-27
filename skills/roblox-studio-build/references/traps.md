# Traps that cost hours

## Looks
| Seen | Reason | Way out |
|---|---|---|
| Player seems to float | The pretty floor is a mesh that loads late, while a hidden block carries the player; or the body height is guessed | A simple visible slab right under every pretty floor. Measure the feet: R15 uses `HipHeight + HumanoidRootPart.Size.Y / 2`, R6 also has legs |
| Surfaces flicker | Two faces in the same plane | Lift one by 0.05 to 0.1. Write a small tool that finds and lifts such pairs, and run it after every map build |
| The whole screen flickers in an event | Several scripts write `Lighting` | One script owns the light. The others only tell it a wish, it blends |
| A model is black or empty for new players | Not loaded yet | `ContentProvider:PreloadAsync`, a small turning sign meanwhile, a longest waiting time |
| Text on a bright sky cannot be read | No background | Dark plate behind it. Look at every text by day and by night |
| Emoji looks wrong on a sign | Fonts differ per device | Picture or model instead |
| Far things pop in | StreamingEnabled | `ModelStreamingMode` for what must exist, `WaitForChild` in the client, never expect far parts to be there |

| A sign covers the whole phone screen | `BillboardGui` size in studs (Scale) grows when you come near, plus fixed pixels weigh double on a phone | Size in pixels as a share of the screen width, fade it out when near |
| A sign does not fade | `CanvasGroup.GroupTransparency` does nothing in a `BillboardGui` | Fade background, texts and strokes one by one |
| Text lies under Roblox's own buttons on phones | Menu, chat and microphone take the top left | Keep right of `GuiService.TopbarInset.Min.X` |

## Movement
| Seen | Reason | Way out |
|---|---|---|
| Crash when leaving a rail or ramp | Speed or height jumps from one frame to the next | Hand the speed over, blend the height for 0.2 to 0.4 seconds |
| Player gets stuck in decoration | Pretty meshes collide | `CanCollide`, `CanTouch`, `CanQuery` off for everything pretty; simple hidden parts carry |
| Player sinks into the snow | Terrain surface is higher than the formula | One function gives the real ground height, used by everything |
| Different speed on slow devices | Steps per frame | Multiply by `dt`, cut large `dt` into pieces |
| Slow motion breaks the dangers | They use real time | One game clock for ride *and* dangers |

## Code
| Seen | Reason | Way out |
|---|---|---|
| Module returns old values after a push | Studio keeps required modules | Replace the folder by a fresh clone after pushing, or start the play mode again |
| `nil` in Config although it is there | Used above the line that defines it | Order in the file matters |
| Too many local variables (200) | One giant script | Split into modules, or tables |
| Buttons do nothing on phones | `MouseButton1Click` under another transparent frame | `Activated`, and check `ZIndex` and `Active` |
| Prompt opens behind a window | Two windows at once | One window manager: opening one closes the other |
| Feet sink into a round mat, the shadow floats | The pretty mesh has no collision and lies above the hidden floor | Give the hidden floor exactly the height you see, and look at the edge too |
| A gift is given twice | Two calls before the first ended | Change the state first, then wait for anything |
| Works in Studio, not live | Studio store name, developer rights, or an old server still running | Compare these three first |

## Tools
- Signs with `AlwaysOnTop` are missing in Studio's own screen capture. Look at the window itself before you say that nothing covers the screen.
- Two places open in Studio: calls may go to the wrong one. Start `daemon.ps1` with `-Place <place id>`, and look at the name of the place before pushing code.
- No picture from Studio after 15 seconds: the monitor sleeps, Studio stops drawing. `scripts/awake.ps1` keeps it on.
- A Studio window in the background is slower. Do not judge performance from it.
- Text files for Studio in UTF-8 without BOM.
- Temporary objects get a name starting with `ZZ`, so that one search finds them all before publishing.
