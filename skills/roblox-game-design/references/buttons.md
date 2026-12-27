# Every button, and what it needs

The owner asked for this list: all buttons of the snowboard game belong in every new game too. Go through it before calling
the screens finished, and write next to each line: done, renamed, or left out and why. Second game built with it: a wingsuit
game (its names in the last column). The snowboard game shipped with these buttons; the wingsuit versions were tested in Studio on
27 December 2026, with real clicks and keys and on two phone screens, but not on a real phone yet.

## In the village
| Button | Place | What it does | Wingsuit game |
|---|---|---|---|
| Shop (the widest) | side menu | hero items, houses, forever comforts, currency; tabs | SHOP |
| Gym / gear | side menu | upgrades and what you wear | GEAR |
| Index | side menu | collection, unknown ones as question marks | inside GIFTS |
| Rebirth | side menu | meters, price, what stays, what is lost | REBIRTH |
| Free Gifts | side menu | day gift, gifts for time played, quests, codes | GIFTS |
| Bag | side menu | boosts, the player starts them | Roblox backpack |
| Home, Gear, Secret shop | second column | bring you there at once | HOME, TRAIN, ROCCO |
| Invite | right | friends join, shows the bonus | INVITE / FRIENDS +% |
| Music | right | on, off, remembered in the save | same |
| ? | right | opens the guide again | same |
| Big throw button | bottom right, with the 3D object | starts the main action from anywhere | THROW! |
| Ride / fly again | smaller, above it | the fun part without the throw; only after the first real rounds | FLY! |
| Best place | bar | record so far, press = go and train | same |

Every menu button gets a red dot or number when something waits behind it.

## While something fast happens
| Button | Keys: board / gamepad | Rule |
|---|---|---|
| Back to the village | - / - | red, always there; only hidden for the seconds when it means nothing |
| Moves (jump, grab; roll left, right) | Space, E / A, X ; Q, E / L1, R1 | biggest, where the thumb is |
| Throw something at a danger | F / R2 or X | bubble with how many are left |
| Slow motion | Q or C / Y | battery that fills again; free tries, then price; press again = stop |
| Let the prize go | R / B | two presses, the first turns it into SURE? |
| Drink or boost | bag | only what helps right now |

During the throw: cancel, village, throw again, go home. The whole screen catches the press that stops the meter.

## In the windows
- X, and a press on the dark area outside, close every window. Tabs with badges.
- Lists: BEST (put on or move in the best ones), SELL or FREE ALL (asks again **with the amount**), heart = protected,
  store and use, sell one.
- Upgrades: buy with currency, and beside it the Robux price. Full: say so, do not sell.
- Rebirth: GO for currency, NOW for Robux.
- Day gift: claim. Time gifts: one button each. Quests: claim on the line itself. Codes: field, redeem.
- Welcome back: AWESOME! and DOUBLE IT for Robux.
- Shop items: say what they do in one line. A boost: USE NOW or keep it in the bag.
- Guide: BACK, NEXT, dots or pages, and a button to start playing on **every** page.
- Prompts in the world (pads, machines, stands) do the same as the buttons, never something else.

## Rules that came out of it
1. A new player sees the main button only. The others appear after the first round.
2. A button for Robux stays hidden until the item exists on Roblox (`id ~= 0`), except in the owner's test.
3. The server decides: a "bring me there" button sends a word ("home"), never a position. Refuse it during a flight, a throw,
   with a stolen animal, and more often than once a second.
4. Whatever cannot be undone takes two presses within three seconds. No extra window for it.
5. While the purchase window of Roblox is open, the ride has to wait (time almost stands still, 15 seconds at most).
6. Paying for something a second time still gives something. Never sell nothing.
7. Fast buttons: round, picture of the real 3D model, small cap with the key. The cap follows the input used last and is empty for fingers.
8. Size: full size for fingers, about 0.72 of it with mouse or gamepad. Fingers need the corner, mouse players need the view.
9. One key, one meaning in the same moment. Write all keys on one page of the guide, for the device in the player's hands.
10. Check every button on a small phone and on one with a notch: nothing over Roblox's own buttons, the stick or the jump button.

## How to build it once
One function makes round buttons (`name, title, colour, x, y, size, input action, {finger, gamepad, keyboard}`) inside one
frame in the corner, so that size and visibility change in one place. Input actions are bound to keys and to the button
together, then a press is a press wherever it comes from. Add for every new button a line to the logic test: allowed, refused.
