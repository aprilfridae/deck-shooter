# Cards and the card economy

**Status:** changed on 2026-11-17: Flashpoint, Bulwark, Split and Rewind were added, each with its own move in both hands (first and third person), tried in a Studio playtest in the test room. They have no card art or sounds of their own yet. Changed on 2026-11-11: Switchback, Kickplate and Siphon were added, Recon Pulse was removed, and tiers were made to matter far more. None of that has been seen in Play. Before that: the 4 ability cards and the card rules (tiers, fusion, income, Deck Power Rating, saves) are built. The Outpost menu shows Credits, DPR and the collection and edits the deck, and packs give new cards (`packs.md`). Nothing shows fusion or Catalysts yet. Checked against the code on 2026-11-07.

**Values live in:** `src/shared/CardCore/Cards.luau` (cards and their stats) and `src/shared/CardCore/Config.luau` (everything else). The rules are pure modules in `src/shared/CardCore/`, tested in Lune. The server side is `src/server/CardCore.server.luau`, `PlayerCards.luau` and `AbilityServer.server.luau`.

## Rules that hold everywhere

- The server owns every card, Credit and roll result. The client only displays them.
- A loadout is 2 guns plus 3 different cards. A deck can't hold the same card twice.
- Tiers run Field, Redline, Prototype. Redline's id stays `BlackSite`, so saves don't change. A Prototype card is about twice a Field one: every stat is between 1.4 and 2 times better (`tests/cards_spec.luau` checks this). River, 2026-11-11: "higher rarity = better". It was 20 to 25% before. Perks are utility and never add damage.
- Fusion turns copies into one card of the next tier. The resulting tier is never random, and duplicates can never be turned into currency.
- Income pays only while the player is in the game.
- Variants add income, never combat power.
- Deck Power Rating never uses skill or win rate.
- A failed request changes nothing in the save.
- The modules in `src/shared/CardCore/` use no Roblox APIs. Randomness comes in as a function returning a number from 0 up to 1, so tests can fix it.

## Tiers

| Tier | Id | Colour | DPR points | Perk strength | Income per copy per second |
| --- | --- | --- | --- | --- | --- |
| Field | `Field` | Deep Navy | 100 | 50% | 0.1 Credits |
| Redline | `BlackSite` | Hazard Red | 112 | 75% | 0.6 |
| Prototype | `Prototype` | Signal Acid | 125 | 100% | 3.5 |

## The cards

All 10 are in set `set_01`. Stats are listed Field / Redline / Prototype.

| Card | Id | Stats | Cooldown | Perk |
| --- | --- | --- | --- | --- |
| Phase Dash | `phase_dash` | Distance 8 / 12 / 16 studs | 16 / 13 / 10s | Nearly invisible for 0.75 / 1.1 / 1.5s |
| Overclock | `overclock` | Fire rate +15 / 22 / 30% for 5 / 7 / 9s | 25s | None |
| Aegis Shell | `aegis_shell` | Shield 52 / 78 / 104 HP for 3 / 4 / 5s | 25s | Pushes nearby enemies away when it ends, at 50 / 75 / 100% strength |
| Switchback | `switchback` | Range 40 / 60 / 80 studs | 20 / 16 / 12s | None |
| Kickplate | `kickplate` | Launch height 24 / 36 / 48 studs | 14 / 12 / 10s | None |
| Siphon | `siphon` | Speed stolen 15 / 22 / 30% for 3 / 4.5 / 6s | 18s | None |
| Flashpoint | `flashpoint` | Blind up to 1.4 / 2 / 2.6s | 20 / 17 / 14s | None |
| Bulwark | `bulwark` | Wall of 150 / 225 / 300 HP for 6 / 8 / 10s | 24s | None |
| Split | `split` | A double that runs for 3 / 4.5 / 6s | 22 / 19 / 15s | None |
| Rewind | `rewind` | Back 3s, and up to 20 / 30 / 40 HP of what you lost since | 24 / 20 / 16s | None |

**The second wave (2026-11-17).** Four cards that do no damage, each built round one move of the right hand, made from the pieces the crush and the throw already use (`CardFlourish.flick`, `slam`, `split`, `rewind`; `CardFlourish.use` picks the move by card, and any card not listed is crushed). Every move starts the same way: the hands settle onto the flourish's end in 0.08s, the right hand taking its card. The moves are keyed as beats (where a hand is and how it's turned at a moment, with an ease into it), and each thing that lands knocks its hand as the flourish's do. Other players see the same move on your body, because the card used is sent with the cards' state (`CardUsedId`, checked by `MovementGuard`).

- **Flashpoint** (0.62s): a backhand flick, like skimming a card across a room. The card is drawn back flat across the front of the deck, then whipped out to the right and let go at 0.22s at the whip's fastest. It flies flat and spinning on a shallow arc at 110 studs a second, up to 48 studs or the first thing it meets, glowing acid, and bursts in a white flash (`FlashFx.luau`). Every enemy within 34 studs with a clear line to the burst is blinded: fully within half that, falling to 35% at the edge, and their own client takes off more the more they faced away (a third with their back to it). The screen goes white, holds for a third of the time and fades back with the world greyed under it. A second flash only makes it longer. The thrower is never blinded.
- **Bulwark** (0.66s): the card is lifted high, face out, then slapped face down on the ground ahead with an open palm at 0.29s, and sinks away under it. A giant card stands up where it went: on the ground you aim at within 16 studs, or 6 studs in front of you, facing the way you look; no ground means nothing happens and the card isn't spent. It is 11 by 6.9 studs (a card on its long edge) and stops bullets, cards and bodies (`CardWalls.luau`: an invisible server part). Each client draws it (`CardWallFx.client.luau`): it swings up like a drawbridge in 0.24s, springing past upright, with dust and an acid ring; its face (the card's art) to the enemy and its back to you; a tier-coloured rim; a jolt and white flash on each hit; a flicker under 35% health; and it shatters when shot down or sinks when its time is up. Bullets hurt it by their normal body damage.
- **Split** (0.76s): a copy slides out from under the card and fans open beside it, the wrist tips and flicks the copy down at 0.37s, and the hand crushes the card left. The copy tumbles to the floor 3 studs ahead and your double builds up out of it in cyan pixels (`SplitFx.luau`), then sprints the way you looked, holding your gun (`Decoys.luau`). It has 40 health and can be shot like anyone; shot down or out of time, it glitches away the way a body does (`KillDerez`), pays nothing, and is in no kill feed, so the shooter learns it was never anyone. It counts as yours: you and your team can't hit it with cards.
- **Rewind** (0.82s): the hand turns palm up with the card lying on its fingers, and the card spins backwards on them, faster and faster, while the world drains of colour and tints cyan. At 0.5s it bursts where it lies, the fingers snap shut on nothing, and you are where you were 3 seconds ago (within the zone you are in, facing the way you face now), with up to the card's heal of the health you lost since. A line of cyan copies of your body runs between the two places (your own stop 9 studs short of your eyes). Not spent if there is less than half a second of path, or if you'd go less than 2 studs and have lost no health.

- **Phase Dash** was already strong at Prototype, so River had its lower tiers made worse instead of its top tier better.
- **Switchback** is thrown, as one motion from hand to target (`CardFlourish.throw`, `CardThrowFx.luau`). Not seen in Play since the last rework.
  - **The hand:** an overhand throw copied from a video River filmed. The card twirls once in the fingers on the way up, the hand tips back, then chops forward in a curve with a flick, and hangs out there a beat. The wrist doesn't roll. The left hand takes the deck down and left out of the way, lazily: it sets off late, swings out in an arc, tips the deck over as it goes and is the last thing back.
  - **Leaving the hand:** 0.22 seconds after you use it. By then the card is on its edge, pointing exactly the way you look, just right of and under the crosshair.
  - **The handover:** the world's card starts as the very card in the hand, same place, turn and size, then grows as it flies. A separate card used to pop up in front of the camera.
  - **In the air:** 500 studs a second, never less than 0.14 seconds. It tumbles slowly, stays plainly the card for the first third, then turns blue, glowing and see-through with a blue trail.
  - **Landing:** on a hit the two of you swap places, each keeping the way they faced. On a miss it stops at a wall or its range and fades.
  - **Cards under it:** after turning to another card, the ones under the thrown card in the right hand are put straight back on the deck, not slid across.
  - A chain was tried first and replaced the same day.
- **Kickplate** blasts the surface you aim at, if it is within 14 studs, and throws you straight away from that point. Aimed at your feet it sends you up by its height. With nothing in reach it does nothing and isn't spent.
- **Siphon** shoots a bolt the way you look. The enemy it hits is slowed and you are sped up by the same share. It does no damage.
- **Aimed cards are forgiving:** Switchback and Siphon hit the nearest enemy within 3 studs of your line of sight, with nothing solid in between. A miss brings the card back in 4 seconds, not its full cooldown.
- **The starter deck** is Phase Dash, Overclock and Siphon.
- **Recon Pulse was removed** on 2026-11-11, the same way as Arc Mine below: saves keep the copies, it leaves the deck, and it does nothing.
- **Back to the gun:** when a card has been crushed or thrown, the gun is pulled out again with its own draw (`GunDraw.luau`, see `guns.md`). A lower-and-raise was tried first and River turned it down.
- **Siphon and Kickplate effects** (2026-11-18, `AimedCardFx.luau`; they replaced a red line and a pale disc). Siphon: a jagged red bolt with a white-hot core, drawn from your hand (from the thrower's body for everyone else), redrawn twice in 0.1s and gone by 0.3s, with a pop where it stops. A miss stops at the first wall. On a hit a thin red tether joins the body hit to the drainer for as long as the slow lasts (6s at most), with motes running along it into the drainer. Kickplate: the card itself (its tier's art, turned to read the right way up for whoever sees it) punches out of the surface and fades, a ring of acid and Bone segments and nine speed lines run out along the surface, sparks and dark navy dust kick up, and a pale acid light flashes for 0.25s, kept small so it doesn't wash the room green. All of it is flat neon and can't be shot. Still no sounds or arm animations.
- Arc Mine was removed. Old saves keep their Arc Mine copies in case it returns, but it leaves the deck, the deck refills, and the copies earn nothing.
- Cards with one cooldown for every tier use a top-level `cooldown` field, because the ceiling test needs every `stats` entry to rise by tier.

## Using a card

- Key 3 (the default, `slot1`) pulls the cards out, starting on the first ready card, and puts them away again. With a card out, right click (the aim key) turns to the next ready card, round and round (`CardHand.cycle`). Keys 4 and 5 still go straight to the cards in slots 2 and 3 if they're ready.
- Each turn skips what's left of the flourish and plays a flip (`CardFlourish.turn`): the left thumb flips the deck's next card across and it lands face up, showing the new card, on top of the ones the right hand already holds. Using a card crushes the top one and the rest go back to the deck.
- Left click uses the held card. The gun can't fire while a card is out, or until that click is released. After using any card, firing stays blocked until the gun finishes coming back up. A press during that time is discarded and must be released. A click a card took is forgotten by the gun (it used to fire one shot as soon as the gun came back, found 2026-11-17).
- Cards are put away when you swap guns and in the Outpost.
- A cooldown starts when the card is used, even while its effect runs.
- Every card comes back ready on each spawn. Matches will reset them each round instead (see `matches.md`). Effects end at death.
- The server checks the slot number, that the player is alive, the zone and the cooldown (`Ability.luau`, `AbilityServer.server.luau`).
- In Studio only, T cycles between four test decks ({Switchback, Kickplate, Siphon}, {Aegis Shell, Phase Dash, Overclock}, {Flashpoint, Bulwark, Split} and {Rewind, Flashpoint, Bulwark}) and Y cycles the tier. These choices are never saved. Matches remove them.

## What each card does

- **Phase Dash:** the client asks, the server approves, then the client dashes. That costs one ping of delay, the first thing to revisit if dashes feel late. The dash is a launch (2026-11-11, not tried in Play; it used to place the body along a set path every frame, which River found steppy): the velocity is set once to the distance stat over 0.14s (93 to 114 studs a second; 65 to 80 at first, which River measured as "not enough") and physics carries it. It goes where the camera looks, up and down too, when only forward is held, and otherwise flat in the move direction (the flat camera direction when standing still); from the ground it always pops up a little. The running speed then eases back to the speed from before the dash (at least 24) over 3s, held near full at first and eased out at both ends (`MoveConfig.DashFadeTime`, `MoveState.speed`). The launch rides over whatever else the player does, through landings and jumps, and with no keys held it carries the player on along the ground while it is over 1.3 times sprint speed (the first version was cut to a 0.6s fade by the first landing and stopped dead with no keys, which River said felt like nothing). The movement check looks away for 3s. The camouflage (parts at 90% transparency) starts with the dash.
- **Overclock:** raises fire rate on both guns for its duration.
- **Recon Pulse:** marks the living enemies within the radius at the moment it's used, with a red highlight that shows through walls. Teams don't exist yet, so everyone else counts as an enemy and the teammate perk can't be tested.
- **Aegis Shell:** an 8-stud Data Cyan bubble that can't be shot or touched. While it's up, the shield takes every hit, head or body, and nothing reaches health. Damage beyond the shield's HP is lost, and an instant-kill headshot only breaks it. When it ends, by running out or breaking, enemies within 15 studs are pushed away at 48 / 54 / 60 studs per second and 35 upward. Dying ends it without a push. The push speed stays under the movement check's limit of 63.

## Collection

- **Copies** are stored per card, tier and variant, as keys like `phase_dash:Field:Base`.
- **Variants:** Base, Chromatic, Redacted and Zero-Day. They pay 1x, 1.5x, 2.5x and 5x income. The odds of a roll are 1/50 Chromatic, 1/500 Redacted and 1/5,000 Zero-Day; the rest are Base. Fusion and pack cards roll a variant at these odds. A Prototype pack and a Zero-Day pack's first card use their own, in `packs.md`.
- **Fusion:** 5 copies at one tier make 1 copy at the next tier. A Fusion Catalyst lowers that to 4. The fee is 100 Credits from Field and 600 from Redline, and a Catalyst doesn't lower it. Prototype can't be fused.
  - Checks run in this order, and a failed check changes nothing: unknown card, bad tier, top tier, no Catalyst, not enough copies, variants not confirmed, not enough Credits.
  - Base copies are spent first. Spending any variant needs the request to confirm it, because variants are the most valuable copies.
  - The new copy's variant is rolled.
  - If fusion spends the last copy of an equipped card at that tier, the deck slot moves up to the new tier.
  - **Getting Catalysts (2026-11-18):** each player still in a match on the winning side gets 1 Catalyst (`MatchRules.CATALYSTS_PER_WIN`), but only when the match was won on rounds: a forfeit pays nothing (a friend leaving at once could farm it), and neither does a Studio test against stand-ins. The match's end screen says `+1 CATALYST`.
  - **Using them:** the fuse button on your own Profile uses a Catalyst whenever you have one, since it only ever saves a copy: it reads `FUSE 4 + CATALYST INTO ...`.
- **Income:** each copy pays its tier's rate times its variant's multiplier. Per card and tier, the first 10 copies pay in full, best-paying first, and copies past 10 pay half. Owning every card in a set adds 10% to all income. The server pays every second for loaded players, and one payment covers at most 5s, so a server stall can't pay a lump sum. Fractions of a Credit carry over. A new player earns 0.3 Credits per second.
- **Deck Power Rating (DPR):** the sum of the deck's tier points, plus 3 per gun upgrade level. Gun levels are always 0, so DPR runs from 300 (all Field) to 375 (all Prototype). Tier points of 100 / 112 / 125 follow the cards' real stat gains, so 1% DPR is about 1% power, and they can express the parent spec's lobby band of 10 to 15% higher DPR.
- **Deck:** exactly 3 different owned cards. New players get 1 Field copy each of Phase Dash, Overclock and Recon Pulse, equipped.

## Save data

`src/shared/CardCore/SaveData.luau`, saved with ProfileStore (`src/server/vendor/ProfileStore.luau`, from MadStudioRoblox at commit `45c9847`, Apache-2.0, licence in `licenses/`).

- Store `PlayerData_v1`, key `Player_<UserId>`. Session locking stops copies being duplicated across servers.
- **Version 6 fields:** `version`, `credits`, `creditRemainder`, `stacks`, `serials` (see `serials.md`), `market` (cards up for auction and Credits set aside in bids; see `auction-house.md`), `deck`, `gunLevels` (2 numbers), `catalysts`, `class`, `rifle`, `settings`, `commentsOff`, `packs`, `rebirths`, `openAllCredits`, `receipts`.
- **The fresh start:** a save from before version 5 is reset the first time it loads (River, 2026-11-11), keeping only settings, comments off, class, rifle, receipts and waiting Open All purchases. `serials.md` says why.
- **Loading** starts from a new save and copies in each valid field. A save from a newer version is never overwritten: the server ends the session and kicks the player with "This server is out of date. Please rejoin."
- **Corrupt values** reset to their default one field at a time: stack, pack, rebirth and Catalyst counts above 1,000,000, Credits above 2^53, gun levels above 100, unknown classes or rifles, and badly formed stack keys. Copies of unknown cards are kept, so a removed card can come back.
- **Deck repair:** each slot keeps its card, position and tier where it can. If the saved tier is no longer owned, the slot moves to the best tier owned. An empty slot takes the first unused owned card, then a starter card, which grants 1 Field copy with no serial. New players get their starter cards this way.

## Remotes

All in `ReplicatedStorage.CardCoreRemotes`. Each player gets 5 calls per second across all the functions there, including the pack, purchase, profile, comment and settings ones (`packs.md`, `outpost-ui.md`). Replies are `{ ok = true }`, with a `result` from `Fuse`, `SetDeck` and `GetSnapshot`, or `{ ok = false, code }`, with codes such as `RateLimited`, `NotLoaded` and `BadRequest`.

| Remote | Kind | Does |
| --- | --- | --- |
| `Fuse` | Function | Takes `{ cardId, tier, useCatalyst, includeVariants }` and returns the new copy |
| `SetDeck` | Function | Takes exactly 3 slots of `{ cardId, tier }` and returns the new snapshot |
| `GetSnapshot` | Function | Returns the current snapshot |
| `Snapshot` | Event, server to client | `{ credits, stacks, deck, catalysts, dpr, ratePerSecond, class, rifle, packs, rebirths, openAllCredits }`, sent on load, after each change and every 5s |

Requests go through `Requests.luau`, which drops bad types, NaN, extra fields and badly shaped tables without an error.

## What players see

- The HUD's ability rows: key, card name, tier in its colour and a 10-segment cooldown bar (see `hud.md`).
- Left hold: the first finger reaches out past the card's edge before curling round it (bends 5, 40, 70 degrees; the middle finger 5, 62, 45; the last two 5, 80, 25), because the hand lies at a slant and its joint falls short of the edge.
- Life: so it never plays the same twice, each hand drifts up to 0.012 studs and rolls up to 3 degrees on its own slow wander, with its cards (`CardFlourish.sway`; a card crossing between hands blends from one to the other), and the flourish runs up to 0.035s ahead of or behind itself (`CardFlourish.tempo`). Each time out starts at a random point in the wander.
- Print: the cards that are face up or turning over (from the top card to the first one flipped) get a `SurfaceGui` with the whole `CardFace` on it, so they carry their name, rarity and serial like the cards in the menus. The rest, and the blur copies, show only the baked image.
- Skip burst: turning to the next card before the flourish is done cuts it short, and a burst pops off the deck in the left hand for 0.32s (`SkipBurst.luau`, drawn by `CardView.snap`). It is flat and hard-edged like the HUD, with no soft particles: a Bone square outline that jumps outward in 8 beats and drops out for two of them, 8 dashes shot along the axes (Data Cyan) and diagonals (Signal Acid) that shorten to nothing, and 10 blocks of static flickering on a grid. Every piece is a flat unlit rectangle facing the eye.
- The cut: before the top half slides off, the left hand's fingers drop off the deck's right edge (`LEFT_RELEASE`) so the half passes over them, and they wrap back onto the bottom half once the right hand has lifted its half clear. The right hand comes for it from the right of the deck, leaning in (`SWOOP_GRIP`), so its arm stays clear of the left arm.
- Bend: the right hand bows the deck 40 degrees end to end toward its palm in the first 0.05s. Each card snaps straight as it springs off, whipping a little past flat before it lands flat. A bent card is shown as 4 strips along its length, each with its slice of the face and back (`CardFlourish.strips`, `CardView`); the flat card is put away while they show. Strips have square corners.
- Motion blur: while a card moves faster than 0.5 studs a second, three faint copies of it trail back over the last 0.03s of its path (`blur` in `CardView.luau`; cards moving as one stack share one trail), and two faint copies of the arms do the same (`ViewArms.blur`).
- The deck in hand (`CardView.luau`): 32 thin cards showing the player's own deck over and over, each cut at run time with the art's rounded corners (`GeometryService` in `CardView.luau`; square until that's done, and solid so the hands' outline can't show through), with the same back: a circuit grid on navy with one acid node, baked by `tools/make-card-back.py` and kept as `CardArt.HAND_BACK`, with the card in hand on top. Pulling a card out plays a 3.6s flourish (its keys run to 5.7s and play 1.6 times as fast) keyed in code (`CardFlourish.luau`): the deck springs from the right hand into the left, the left hand tips it and slides the top half off, the right hand pinches that half, spins it and fans it open about its thumb, then closes it and drops it back on. Every card is face down the whole way, so only backs show, and to finish the left thumb flips the top card (the one in hand) face up across to the right hand, which holds it up well clear of the left. Moves ease only half way into each key and the tracks are blended over 0.2s, so one move runs into the next. For weight, each thing that lands knocks its hand down and the hand rings back with its cards (`knock`): the left hand sinks as the deck piles in and is knocked when the half drops back on, the right hand kicks as the deck springs out and takes the cut, the spin stopping, the fan (which overshoots as it snaps open) and the caught card. The hands are placed as palms behind the cards, so only thumbs and fingertips come round to the front, and the fingers are keyed too: named shapes for each hand blended through the moves, each finger a touch behind the last. A click uses the card at any point: the right hand snatches its card and crushes it in a fist over 0.4s, the fist jolting as it shuts (`CardFlourish.crush`), the card shrinks away and bits of card and sparks burst out of the fist (`CardView.luau`), and then the gun comes back. Nothing plays for the switch itself: the gun is gone the moment a card comes out and back the moment the card is done, with no lowering or raising (the switch animations are to be reworked). Putting a card away unused skips the crush.
- Credits and income in the Outpost's top left (`IncomeLine.luau`).
- The Loadout page: DPR and the deck, with a card picker (`LoadoutPanel.luau`, see `outpost-ui.md`).
- The Profile page: Credits, DPR and the card index with copy counts (`ProfilePanel.luau`).
- **Fusing** (2026-11-18): on your own Profile, clicking a card you own holds it up with a button under it (`CardInspect` action, `ProfilePanel.fuseAction`, `Fusion.offer`). It reads `FUSE 5 INTO REDLINE - 100 CR`. Too few copies or Credits show as plain Bone words instead (`FUSE 1/5 INTO REDLINE`, `FUSING NEEDS 600 CR`). When the Base copies aren't enough, the first press changes it to `SPENDS VARIANTS - PRESS AGAIN`, and only the second fuses. The new card is then held up and the page redraws. Prototype cards and other players' cards get no button.
- The Catalyst count shows in the Outpost's top-left corner beside the rebirths (`CATALYSTS 01`) once you have one (`IncomeLine.luau`).

## Not built

- The player market and serialized seasonal cards.
- Other ways to get Catalysts, gun upgrades.

## Known issues

- A deck change or a fusion that moves a slot up doesn't reach the abilities until the next respawn, because the server reads the deck only when cards reset.
- Flashpoint (FP), Bulwark (BW), Split (SL, since SP is Siphon's) and Rewind (RW) got their baked art on 2026-11-18, in the same format as the others (`tools/make-card-art.py`, ids in `CardArt.luau`). They have no sounds of their own yet: Bulwark's slap borrows the hard landing's thud (`docs/sound-list.md`).
- The first `Snapshot` fires when the save loads. The listener (`CardData.luau`) connects later, which is the likely cause of the "no listener" console warning. Not verified.
