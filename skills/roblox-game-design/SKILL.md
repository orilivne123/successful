---
name: roblox-game-design
description: How to plan a Roblox simulator that is fun again and again and can earn Robux - core loop, economy, progression, rebirths, rarities and mutations, events, admin codes, fair difficulty, onboarding, shops and prices - learned while building a real game with its owner. Use it whenever the user wants a new Roblox game or a big new feature, a game idea, balancing, prices, rebirth, events or "something addictive", asks why a game feels boring, too hard or confusing, or says things like "משחק רובלוקס חדש", "רעיון למשחק", "סימולטור", "איזון", "מחירים ברובקס", "כמו steal a brainrot". Use it before writing any code.
---

# Planning a Roblox game

Made from one real project (a snowboard simulator, December 2026): a study of successful simulators, plus
about two hundred requests and complaints of its owner while playing it. What it is good for: not repeating
those mistakes. What it is not: proof of success. The game was days old and had few players when this was
written, so treat the rules on fun as strong experience and the rules on earning as well-founded guesses.
Say so if the user asks "will it work?", and measure.

Building it: skill `roblox-studio-build`. Models: `roblox-blender-art`. Publishing: `roblox-release`.
Videos: `viral-shorts`.

## 1. Start with one sentence
"You **[do something physical]** to get **[a thing you want to own]**, and the way home is dangerous."
If the sentence needs a second one, the idea is too big. Then write the loop on one line:

`train -> one moment of skill -> surprise -> risky way home -> it earns for you -> buy -> reach further`

Check every arrow: does the player *see* why the next step got better because of the last one?

Ask the user only what changes the plan: theme, how players hurt each other (and where they are safe), light
or serious physics, what may cost Robux. Choose the rest yourself and say what you chose.

## 2. Learn methods, never copy content
Look at games that are successful now, not at games that look nice. Write down *why* a player comes back
(rarity, stealing, a timer, a friend), then rebuild that reason in your own world. Names, characters, maps,
logos and screens of others stay out, also "just as a joke": it gets games taken down.

## 3. Rewards on every clock
| Every | The player gets |
|---|---|
| 10 seconds | feedback: number, sound, a push, a small win |
| 1 to 2 minutes | one full loop with a surprise inside |
| 10 minutes | an upgrade that is felt at once, a new shop item, an event |
| a day | gift, quests, earnings while away |
| weeks | rebirths, collection, places nobody else reached |

If one row is empty, that is why people leave at that point.

## 4. Economy that never ends
- One currency. Write **every** number in one config file.
- Price things in **minutes of income**, not in fixed amounts: `price = max(minimum, income per second * 60 * minutes)`.
  Fixed prices break as soon as somebody plays for a week ("64 million is not a lot of money").
- Each next area must be **much** rarer and pay much more, otherwise training feels pointless.
- No ceiling anywhere. When a meter is "full", keep it growing. Rebirth is a choice, never a wall.
- Rebirth: costs a lot, sets power back to zero, and gives something forever that is *seen* (better machine,
  star, more per rep). One rebirth for everything beats three separate ones.
- Simulate it before building: a small table of minute, income, power and area for a beginner, a normal and a
  heavy player. Look for a jump that is too long or a step that is skipped.

## 5. Surprise, rarity and mixes
- Show odds as "1 in 10,000". Everybody understands it and it makes a good screenshot.
- Never announce what comes next. A new area is discovered, not promised by a sign.
- Mutations (golden, ice, fire, water...) multiply the content you already have. They must be **visible from far**
  and stack: 55 creatures with up to 5 of 10 mutations feel endless.
- Let skill add rarity too, not only luck: for example rings to fly through on the way, one mutation each, more of
  them the higher you start.
- A collection book with a small forever bonus for each entry gives a use to common finds.

## 6. Difficulty: few dangers, clear reasons
- Choose two or three things that can hurt, make them readable from far, and let everything else be decoration that
  you pass through. "It is really hard when boxes are in the way" came long before "it is too easy".
- Every danger gets a counter-move the player can do (jump, dodge, throw something at it).
- Danger never stands where the player must be (ramps, doors, buttons).
- The better the prize, the harder the way. Losing it must be the player's own mistake.
- First runs are protected: the first catch cannot be lost, nobody attacks a new player.
- A crash has to mean something. In the flying game the owner asked for it: a hard hit on rock or ground ends the run and brings
  you back to the village, a tree makes you dizzy for some seconds. Normal landings and light touches stay harmless.
- Death needs a warning in time that says what to do (PULL UP!, TURN!), and an answer that really saves. No warning when nothing would happen.
- Upgrades must be felt, not only read: better gear = softer landings, more balance, more speed.

## 7. Playing with others
- One clear place where stealing is allowed, and one place that is always safe.
- Friends together give a small bonus. That is the cheapest advertising there is.
- Events run on server time, so everybody sees the same at the same moment. Announce them, let them change the look
  of the world, and end them without flashes.
- **Admin codes** for the owner (moon gravity, giant heads, luck x100...) make a server unforgettable. Rules that
  worked: the server checks who typed it; owner without limit, friends a few uses each, strangers nothing; a tap
  first *shows* what the code does with a small scene, a second tap uses it; one code stops everything.

## 8. Screens
- **`references/buttons.md` lists every button a game like this needs**, with place, key, size and the rule behind it. Go through it for
  every new game; the owner asked for all of them.
- As few buttons as possible on the side. Codes and quests live inside the shop, free gifts stay outside.
- Shops are real places in the world with a sign and one key to open them.
- Show the thing big, in 3D, moving. Say what it does in one line of plain words.
- Boosts go into a bag and the *player* decides when to start them.
- Always one way out: a button back to the village.
- Phone first: while something fast happens at most one short message, never over the way ahead. Details belong before or after the action.
- New players: a few short pages with pictures, then a hint at the right moment, which disappears once they did it.
- Nothing flickers. No white flashes. Text never sits on other text.

## 9. What may cost Robux
- Never random boxes for Robux, never fake countdowns, never something that can end up giving nothing.
- Most things can also be earned by playing. Robux saves time, looks better, or adds comfort.
- A good first ladder: starter pack 19, small boosts 15 to 40, forever comforts 49 to 199, houses 99 to 349, hero items
  249 to 799. The owner's own words about higher prices: "impossible to buy". Low prices that people pay beat high ones.
- Let people try the best comfort item a few times for free, then sell it.
- Hero items stand glowing where everybody passes.
- Roblox has rules for paid random items, trading and ads. Read the current rules before adding one.

## 10. Before you call the plan finished
1. The one sentence, and the loop on one line.
2. The table of clocks, no empty row.
3. The economy table for three kinds of players.
4. The two or three dangers and their counter-moves.
5. What is safe, what can be lost, what is protected for new players.
6. What costs Robux, and what else gives the same thing.
7. What can be cut from the first version. Build the loop first, play it, then add.

Then let the owner **play** it as early as possible and listen: `references/feedback.md` lists what an owner really said
and which rule came out of it. Their complaint is usually right, their explanation of the cause often is not: reproduce
it before fixing.
