# Mindbug module and app 3.7.0: design

Date: 2026-12-05. Status: draft for the owner's review.

## Intent

A Babel Board module for *Mindbug* covering every set in the Tabletop Simulator mod
"Mindbug: Complete Edition [Scripted]" (Workshop 3467497917), which the owner has in the
local TTS cache. At the table the module answers one question fast: **what does that card
do?** The sharpest moment is the opponent playing a card: you have seconds to decide whether
to spend a Mindbug on it. The second is rereading creatures already in play.

The owner asked, after seeing three flows, for: a tab to pick the sets in this game, a
Cards tab that shows only those sets' cards, a Table tab to keep creatures in play, and a
small app release so set picking takes one tap.

## Goals

- Any card of the sets in play in **2 taps**: tap its printed power on the rail, tap its art.
  Or type a word.
- Creatures in play readable without searching again (Table tab).
- Keyword and trigger meaning on tap, never as a wall of text on the card.
- Setup that matches the sets picked (Tag Team 2 vs 2, King of Tokyo, evolutions, Octonite).

## Non-goals

- Life points, Mindbugs used, Octonite counts, Energy: the physical pieces track these
  (the app has no counters; see CAPABILITIES §3).
- A turn-by-turn checklist (the old Turn tab): Mindbug turns are seconds long. Turn reminders
  live in Rules.
- Draft or sealed modes; a Chinese-gloss twin like *Avalon 阿瓦隆* (can follow later).

## Anti-goals (a failure even if it works)

- Picking a set on the way to a card. Sets are picked once per game, never during a lookup.
- Text walls on a card's sheet (the keyword rules were one).
- Upkeep during a turn beyond one swipe.

## Approaches considered

Shown to the owner as phone mockups on 2026-12-05.

- **A · Lookup only** (Cards, Rules): fastest to build, nothing to maintain, but you search
  ~300 cards every time and reread creatures by finding them again.
- **B · Lookup and pin** (Cards, Table, Rules): A plus Theirs / Mine lanes. Busy grid stays.
- **C · Sets in this game** (Games, Cards, Rules): pick the bags once; the grid shrinks to that
  game's 40 to 80 cards, so a power plus a glance at the art finds a card. Cards is empty until
  sets are picked. **Chosen, with B's Table tab added**, and with app 3.7.0 so a set is
  picked in one tap (module-only would be tile, toggle, close).

## Screens (module `mindbug`, needs app 3.7.0)

Tabs: **Games · Cards · Table · Rules**.

1. **Games.** A gallery of the sets, one tile per TTS bag: First Contact, New Servants,
   Beyond Eternity, Beyond Evolution, Battlefruit Kingdom, Battlefruit Galaxy, Promo cards,
   Tag Team, King of Tokyo. Tapping a tile ticks or unticks it (zone `game`, band "In game").
   Long-press opens the set's sheet (what is in it, its special pieces). Sets stay ticked
   between games; untick by tapping again.
2. **Cards.** A gallery of every card whose set is ticked (`filter` `set` inZone `game`).
   Sections by printed power with the jump rail; search over name, keywords and text; one
   keyword dock (Frenzy, Hunter, Poisonous, Sneaky, Tough, Fast). Nothing ticked: "Pick this
   game's sets in Games." No set drill-down.
3. **Card sheet.** Picture, name, chips (power, copies, Octonite, stage, die icons, Power card
   cost). Effects in printed order: the keyword line first, then Play / Attack / Defeated /
   Action / Harvest / always-on text. **Pulling the sheet up** ("⌃ Rules and rulings")
   shows the rules of that card's keywords, what its triggers mean, and the official rulings
   that touch it (mindbug.me FAQ). A tap-for-help popup was built and dropped on 2026-12-05:
   the owner found it ugly and prefers the pull-up. Evolving creatures show a **stage switcher** (I · II · III with the stage names, current
   lit; app 3.7.0 `sheet.stages`): tapping a stage shows it, and on a card in play swaps it in
   its lane, so "back to stage I" is one tap. It replaced an Evolve / Devolve pair (two taps
   from stage III to I) and a "Tadpole → Prophet → Eater" text line. Evolution line for evolving creatures ("Evolves to … then …"); stage II and III
   flip to each other. Zone buttons **Theirs** and **Mine**; swipe left = Theirs, right = Mine.
4. **Table.** A board with two lanes, Theirs and Mine, rows showing each creature's power,
   keywords and effect text. Mine doubles as the start-of-turn reminder (Harvest text shows
   in its row). ⋮ Clear all empties both lanes and leaves the ticked sets alone (checked:
   the board only clears its own lanes).
5. **Rules.** A menu in the rulebooks' order: **Setup** (rows for the ticked sets only,
   through `inZone` like *Avalon*'s player count), How to play, Keywords and triggers (a
   one-page reference like the rulebook's last page), Game terms, Battlefruit, Beyond, Tag Team
   2 vs 2, King of Tokyo. Every topic is a bold heading line, one plain sentence, then any note
   in small grey (`~~…~~`), following the publisher's rulebooks' hierarchy. The rulebook pages
   themselves were tried as pictures and dropped (25 MB; the owner wanted the layout, not the
   PDFs).

## App 3.7.0

General features (any module may use them), each with spec, schema, validator,
`AI_INSTRUCTIONS.md`, `docs/CAPABILITIES.md` (including its change log and "Last synced with")
and tests:

1. **Gallery tile toggles a zone.** `"opens": "toggle"` with `"toggleZone": "<zone id>"`:
   tapping a tile puts the item in that zone or takes it out; the tile's band shows it;
   long-press opens the item sheet. Validator: `toggleZone` must name a zone.
2. **`sections.otherLabel`:** items with no value at the section path form a last, named
   section with its own rail pill (King of Tokyo Power cards among creatures by power).
3. **Clutter fixes found in the preview:** a board tab's `zoneCount` badge counts only its
   lanes; a one-step flow has no step bar; checklist rows of items without a picture have
   no thumbnail.

## Data

- `cards`: one item per distinct card (about 300). Fields: `name`, `set`, `power`, `keywords`,
  `effects` (`{type, text, help?}`), `copies` (from the TTS decks), `octonite`, `dice`, `cost`
  (Power cards), `stage` and evolution links, `notes`, `verified`. Text read off the TTS card
  pictures (same method as *Tag Team*); unsure readings get `verified: false`.
- `sets`: one item per tile, picture = a cover card.
- `setup`: Setup rows, each listing the sets that make it appear.
- Pictures: card crops from the cached TTS sheets (600 px webp). Symbols: TTS cuts where
  the mod has them (die, dice, Energy, Octonite, Mindbug token); drawn ones (power diamond,
  keyword eye, copies) go on an "ours vs TTS" comparison sheet for the owner's pick, per
  the owner's standing preference.
- Generator: `Workshop Item/mindbug-src/` (`index.js`, `crops.js`, `build.js`, `module.js`,
  `rules.js`, `images.js`, `transcribe/*.json`), outside git like the other sources.

## The TTS mod's scripts (asked by the owner)

Read in full. They run the TTS table only: hand refill to 5, 1v1 / 2v2 deal buttons (10 and
5, 6 and 3), random first player, linked life counters, pile counters, set buttons that pull
decks out of bags, a board picture that changes with the active side, a random.org dice
roller, and an "editable sheet" script on 28 cards that only shows an Octonite counter. No
card text or rules engine. Useful to the module: the setup numbers, the draw-to-5 rule, the
set lists and copy counts, the Octonite start values, and the evolution pairs.

## Calls I made (check these)

- **Evolution cards have no tile of their own.** Each stage II / III card belongs to its base
  card's set (Beyond Evolution or Promo), so ticking the set brings its evolutions.
- **King of Tokyo Power cards** sit in the King of Tokyo set, after the creatures, in a
  section of their own.
- **Tag Team's two promo-sheet cards** (Duel of the Fruits, A Hug of Ice and Fire) count as
  Tag Team, as the mod's bag has them.
- **No Discard lane**, unless reading Beyond Eternity shows many discard-pile effects.
- **No Turn tab**; its reminders move to Rules → How to play.
- **New game** = Table's Clear all; sets stay ticked.
- **Printed names win** over the mod's nicknames ("Typhoon Princess", not "Typoon").

## Left to the builder

- How Power cards sort and label in the power sections (the rail wants integers).
- Exact wording of rules pages (summaries in our own words, never copied rulebook text).
- Tile cover cards per set.

## Blocked on the owner

The 8 main card sheets are not in the TTS cache yet (cards in bags load lazily). In TTS,
click each set's button once (or take each deck out of its bag): First Contact, New Servants,
Beyond Eternity, Beyond Evolution, Battlefruit Kingdom, Battlefruit Galaxy, Promo cards,
Tag Team. King of Tokyo and the evolution cards are cached and transcribed already.
