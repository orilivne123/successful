---
name: roblox-studio-build
description: How to build, change, debug and test a Roblox game in Roblox Studio with Luau code kept in files - project layout, server decides everything, saving, purchases, pushing code into the open Studio, automatic play tests with bots, pictures, performance and the traps that cost hours. Use it whenever the user wants to build or fix anything in a Roblox game or in Roblox Studio, reports a bug, lag, flicker, "I float", "the button does nothing", wants a new system (shop, throw, ride, pets, codes, events), or asks to test the game, also in Hebrew ("תבנה לי ברובלוקס סטודיו", "יש באג", "זה מהבהב", "תוסיף למשחק", "תבדוק את המשחק"). Contains ready scripts that connect to Studio.
---

# Building a Roblox game in Studio

Learned in one real project on Windows with Git Bash. What to build: `roblox-game-design`. Models: `roblox-blender-art`.
Publishing: `roblox-release`. Bugs that already cost hours: `references/traps.md`; read it before looking for a strange one.

## Layout: code in files, Studio is the target
```
src/shared   -> ReplicatedStorage.Shared                     Config, formulas, model builders
src/server   -> ServerScriptService.Server                   State, saving, services
src/client   -> StarterPlayer.StarterPlayerScripts.Client    controls, camera, screens, effects
tools        -> scripts that build the map again from code
tests        -> what is checked before every publish
docs/PROJECT-GUIDE.md   the game in one minute, rules, where things are: update it with every feature
```
- `Config`: **every** number, price, chance and text. Balance changes happen there and nowhere else.
- One module per system, with `start()`. One small main script on each side starts them in order.
- `State`: one session per player, and the only place that adds or removes currency.
- Build map and models from code. Then "make it bigger" is one number, and the map can always be built again.

## The server decides
- The client only asks ("buy board 5"). The server checks price, ownership, distance and time, then changes the state.
- Anything the client reports (landed, hit, height) gets a limit: possible at this speed, not more often than X.
- Movement that must feel instant runs on the client (the rider owns its body), and the server checks the result.
- Rate limit every remote. Check types and NaN. Never trust a price or an amount from the client.
- Things that move by a clock (events, shop, moving dangers): a formula of `workspace:GetServerTimeNow()` used on both sides.
  Nothing has to be sent, and everybody sees the same.

## Saving and buying
- `UpdateAsync` with a session lock, save every few minutes, on leaving and in `BindToClose`. If loading failed, **do not save**.
- New fields go into `default()`; old saves are filled up from it. A separate store name in Studio.
- Before resetting anybody, copy the save to a backup key.
- `ProcessReceipt`: grant once, store the receipt id with the save, then confirm.

## Connection to Studio
`scripts/daemon.ps1` keeps one connection to the MCP server that comes with Studio (it has to be switched on in the Assistant settings), and
`scripts/studio.sh` gives short commands. Calls take a fraction of a second.

```bash
export RBX="<temp folder>/rbx"; . scripts/studio.sh
powershell -NoProfile -ExecutionPolicy Bypass -File scripts/daemon.ps1 -Q "$(cygpath -w "$RBX")" -Place <place id>   # in the background
push                                     # all of src into the open place, compiles everything
play p1 true; sleep 6
inside a Server 'return need("State").sessions ~= nil'    # inside the living game: need() finds a module by name
inside b Client 'return #need("Config").Boards'
snap view                                # picture of the game window
rbxlua f Client scripts/perf.luau        # frames per second, worst frame, triangles
play p2 false; leftovers                 # must be 0
```
- `inside` matters: code run from outside gets **fresh copies** of the modules, with empty state. A test that uses them "passes" and means nothing.
- What a test script creates (connections, loops, buttons) dies with it. Test real clicks through the normal screens.
- Push only while the game is not playing, and never while the user is playing.
- If several people work on the place, ask who edits which script.

## Work order for a feature
1. Numbers and texts in `Config`. 2. Server function, tested with `inside`. 3. Client. 4. Look at pictures: morning, night, event, small phone screen.
   Buttons: all of them come from `roblox-game-design/references/buttons.md`; each one gets a line in the logic test (allowed, refused).
5. Play it as a player with a bot or real keys. 6. Guide and tests. 7. All old tests again.

## Testing
- **Logic**: a list of `ok("name", condition)` lines inside the server. Each feature adds lines, nothing is taken out.
- **Fresh player**: empty save, first five minutes, no developer help. Most real bugs are here.
- **Bot**: plays with real speed through the client modules: rides, jumps, steers, buys. Count hits and misses over many runs.
- **Do it the way a player does it**: hold the key, do not set the angle or the speed. A crash test that forced the angle passed for a day while nobody
  who really held the dive ever died. For danger use two bots: one that ignores the warning (must die) and one that reacts a third of a second later (must live).
- **Contact sheets**: many small pictures in one image, to check 50 models or 20 places at a glance.
- **Phone**: most players hold one. `dev iphone_16`, then a whole round with a bot. Measure how much of the screen messages and signs cover: one short message at a time during action, signs under 3% of the screen, nothing over the way ahead. Also a small phone (`samsung_galaxy_a16`) and a tablet. `dev off` at the end.
- **Performance**: at least 5 seconds in the worst place with the event on. Look at the worst frame, not only at the average.
- **Server and client output**: no errors, also after leaving and joining again.
- A test that failed once is a bug, until the reason is known. Do not run it again until it passes and move on.
- Say what was *not* tested: a real phone, a second real player, a real purchase, the live server.

## With an owner who does not write code
Repeat the request as a short list, do all of it, show a picture, and explain in the words of the game. Reproduce a complaint in the running game before
changing code. Ask only about taste, money, publishing and deleting. Their hint is often better than your theory.
