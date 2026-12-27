---
name: roblox-release
description: How to publish and update a Roblox game safely - private test, public release, content questionnaire, age groups, passes and products, page texts and pictures, version check, old servers, first players. Use it whenever the user wants to publish, update, open to friends or the public, set Robux prices, create passes, write the game page, reach players under 16, or asks why an update or code does not work for somebody, also in Hebrew ("תעלה לפאבליק", "תפרסם", "עדכון", "מתחת לגיל 16", "הקוד לא עובד").
---

# Publishing a Roblox game

Facts about Roblox below were seen on the Creator Dashboard in December 2026. They change: look at the dashboard or the
official documentation before you rely on a number.

## Whose decision is what
- The first public release, everything that costs Robux, deleting anything, and restarting servers with people in them: ask first,
  each time.
- Signing in, age check, 2-step verification, accepting terms, paying: the user does it. Never type a password or a code for them. In a
  browser that you control, the quick sign-in works well: you show the code, they approve it in the app on their phone.
- Updates after a release may go out without asking only if the user said so. They reach real players, so test first.

## Order that worked
1. Publish as **private**, play it with the user. 2. Open to friends. 3. Fix what they feel. 4. Public.
Use a separate data store name for Studio tests, so test money never reaches real saves.

## Before every publish
- Play mode stopped, code pushed, everything compiles, all tests passed in a fresh session (`roblox-studio-build`).
- Codes, gifts and shops tried as a **stranger**: a player who is not the owner, not a friend, with empty data. The owner's account
  has extra rights, so "it works for me" proves nothing.
- No temporary helpers left in the place. A copy of the source in a dated backup folder.
- The Studio window really shows *this* game (check the title) and the place id is right.

## Publish and check
- File > Publish (not "Publish As", which can create or overwrite another game).
- Look at Version History on the dashboard: the published row has the mark. Team Create also saves versions on its own, so
  numbers jump.
- **An open server keeps the old version until everybody has left it.** "The code does not work" right after an update is
  nearly always this. Everybody leaves, waits a minute, and joins again.

## Content questionnaire and age
- Answer it for the game as it is, and again before adding: paid random items, trading, free drawing, AI characters, scary scenes,
  stronger fighting.
- In this project the public release was open to ages 16+ only. For younger players the dashboard asked for: age check, 2-step verification, a refundable fee in Robux, and
  100 highly engaged players in 60 days. Show the user the real list on "Manage audience", with what is done and what only they can do.
- "Highly engaged" was narrower than it sounds (age-checked players who also spend on Roblox). Do not promise a date.
- Owners will ask for a way around the 100. Seen in Roblox's posts in December 2026, read them again before answering:
  - The only shortcut is the expedited review, a large refundable fee in Robux, and the owner pays it.
  - The smaller fee (or months of Plus or Premium) is needed as well, and does not skip the 100.
  - Popular games from before the rules got in automatically, so new games look worse off than old ones.
  - Free, but only for people the owner knows: the owner's **Trusted Friends** may play a 16+ game at any age. Both must be
    age-checked (13+ add each other by a QR scan in person or from phone contacts; under 13 needs the parent's approval).
  - Parents can approve a single game for their child in parental controls. Whether this opens a game that is 16+ only because
    it has not yet passed the review was not written anywhere: try it before promising.

## Passes and products
- Create them on the dashboard, put the ids in the config. An item without an id is hidden in the live game.
- The **real price is the one on the dashboard**. Show the live price in the game (`MarketplaceService:GetProductInfoAsync`), and
  compare every item with the config after a change.
- Receipts: grant once, remember the receipt, and only then confirm. If an item cannot be used, give its worth in currency.
- Every paid item says exactly what it gives. No random boxes.
- Never test with real purchases on the user's account unless they do it themselves.

## The page
- Name: the fantasy in two to four words plus the genre. Search it on Roblox first. No names of other games.
- Icon: one character, one action, readable at 100 pixels. Banner: the game's moment of excitement, from the real game world.
- Description: one line what you do, how to play in five to eight short lines, what is new, codes. End dates must be real.
- Pictures and videos show what players really get. Music only from a source you may use.
- Videos for social media: skill `viral-shorts`. A page that recommends the game must say that the game is yours.

### The fixed video of the page
It stays for months, so: no code and no date in it, and it must not feel like an advert. What worked with the owner: a light, silly
edit of 30-35 seconds, a simple character, real play, and a run through **every upgrade** (all boards, many pets, bigger and
bigger numbers), because seeing what you can get is what makes people press Play.
Rules seen on the dashboard in December 2026 (read them again): one video per game, a few uploads a month, at most 60 seconds and
100 MB, 16:9, up to 1920x1080, then a review of days. Only the real game: no "PLAY NOW" or other advertising text on top, no
singing or voice-over, nothing that looks better than the game. A rejected video uses up an upload, so check the rules *before*
the edit is finished, not after.

### Cheap things that help a new game
- **Badges** for the first steps (first throw, first pet home, first rebirth...). A few a day are free to create; more cost Robux.
- **Automatic translation**: turn it on for the game and the page. It fills while people play, over some days.
- **A code per video**: a different small gift code in each short video. The number of uses says which video brought players.
- **Friends of the owner** through the Roblox chat, only when the owner asks. The chat says who must finish an age check before they
  can read it. A game for 16+ stays closed for younger friends unless they are the owner's Trusted Friends: tell the owner both.

## After the release
- Look at: visits, average time, how many come back the next day, where they stop. Fix the first leak, not everything.
- Send a funnel of the first minutes to Analytics (joined, trained, first throw, first ride, first pet home) and an event for every
  code used. Without it you only know *that* people leave, not where.
- Tell the user what was never tested: a real phone, a real purchase, a slow connection, a full server.
- Small updates often, and one line in the description about what is new.
