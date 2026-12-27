---
name: roblox-blender-art
description: How to make a Roblox game look expensive - modelling characters, pets, boards, houses, shops, signs, floors and icons in Blender with Python scripts, bringing them into Roblox Studio as meshes, colour variants and mutations, and checking them in the game by day and night. Use it whenever the user wants better graphics or design in a Roblox game, new pets, animals, skins, props, maps, logos or icons, says a model looks bad, cheap, unrealistic or made of plain blocks, or mentions Blender together with a game, also in Hebrew ("עיצוב ברמה גבוהה", "בלנדר", "תעצב חיות", "המידול לא טוב", "גרפיקה למשחק"). Contains a tested modelling kit and the way from Blender to Studio.
---

# Game art for Roblox with Blender

Made in one real project with Blender 5.3 and Studio on Windows. Players and the owner judge a game by its characters first, so the most work goes there.
Building and testing the game: `roblox-studio-build` (its `studio.sh` is needed here).

## Look first, then model
1. Write down the style in five lines and keep to it everywhere: shapes (round, thick, slightly too big), 6 to 8 colours, one accent colour,
   how eyes look, how materials look. Mixed styles look cheaper than simple ones.
2. For anything that exists (snowboarder, fox, truck): collect facts about proportions before modelling. "It does not look like the real thing" comes
   from proportions and posture, hardly ever from missing detail.
3. Silhouette test: fill the model with one colour. If nobody knows what it is, no detail will save it.

## What makes a model look good
- Rounded edges everywhere (bevel). A perfectly sharp edge looks like a plain block.
- Three sizes of shapes: big body, middle parts, a few small accents. Not everything small.
- Soft shadows baked into the vertex colours (`bake`). This is the biggest step up for the least work.
- Characters: big head, eyes with a highlight, a bit of asymmetry (scarf, tuft, tilted hat), one thing that tells who it is.
- Expensive items need *another shape*, not another colour: wings, horns, flames, something that moves and glows.
- Signs: thick letters with a darker copy behind them, readable from 60 studs, a frame, small lamps.
- Floors: stones or tiles with small differences in colour, borders, a few emblems. An empty plane kills the scene.
- Glow (Neon) only for small parts. Pure white disappears on snow and sky.

## From script to game
Everything is a script, so each model can be made again, scaled and changed.

```bash
blender --background --factory-startup --python scripts/example_gift.py -- gift.json gift.jpg   # model + picture
. <roblox-studio-build>/scripts/studio.sh; . scripts/to_studio.sh                              # RBX is set, daemon runs
mesh_send gift.json            # the answers must equal the calls
mesh_try ""                    # shows it in workspace.ZZPreview, nothing is uploaded; take a picture with shot
mesh_upload "" "My Game"       # uploads to the signed-in Roblox account; templates in ReplicatedStorage.Meshes
mesh_clean
```
- `scripts/meshkit.py`: boxes, balls, tubes, lathes, outlines, text, baked shadows, export, render. Space is the space of the game: y up, front is -z,
  one unit = one stud. Read `example_gift.py` first, it is short.
- Groups by name: `Thing_Main` keeps its colours, `Thing_Tint` is white and is coloured in the game, `Thing_Glow` is Neon. One group = one MeshPart.
- Uploads go to the user's account and stay there. Look at `mesh_try` first, and upload only finished models.
- The template has the attribute `Mid`: its middle inside the model. A small `put(name, cframe, scale, colour)` in the game clones all groups of a model with it.
- Limits per mesh: under 20,000 triangles and 65,000 corners. Aim much lower: pets 3,000 to 8,000, props 500 to 3,000.
- `inside_out()` must be empty, otherwise Roblox shows holes.
- Players never touch the pretty meshes. Simple hidden parts of the same outline carry them.

## Many versions from one model
- A palette picture (small squares of colour; every surface points to one square) turns one mesh into gold, ice, fire... Another picture = another version.
- For mixes paint a picture for each pair of two, and add more as effects: glowing outline, particles, coloured arms, a trail. Each mutation keeps **one** sign that
  can be seen from far, also when five are mixed.
- After adding a mutation, make a sheet with *all* mixes and look for the ones that turn into grey or lose the eyes.

## Check in the game, not only in Blender
Same model, other light: colours get brighter in Studio, shadows weaker. For every model:
- picture by day, at night, in an event, from the real camera distance of the player;
- next to the player's avatar (size!), and next to the other models (style!);
- a contact sheet of the whole family in one image: the weakest one is seen at once. Improve that one;
- frames per second with all of them on the screen.
Show the user pictures from the game. When they say "it stinks", ask nothing: compare with real references, fix proportions first, and show before and after.

## Icons and page pictures
- Render icons for passes and buttons from the same models. One object, three-quarter view, strong light, plain background, readable at 100 pixels.
- Page pictures: the real world of the game, posed. Never show something players cannot get.

## Files of others
Only with a licence that allows it (CC0 is the simplest). Ask before downloading, and write down source and licence. Open foreign `.blend` files with `--disable-autoexec`.
