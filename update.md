# Updates: Tag Team, Avalon and Mindbug modules, app 3.7.0

What changed between 2026-10-26 and 2026-12-06, newest last. App releases are at
https://github.com/ratatabananana-bit/babel-board/releases and modules at
https://github.com/ratatabananana-bit/babel-board-modules. The previous round (expansions,
Vale of Eternity: Curse, app 3.3.0 to 3.3.2) is in the git history of this file.

## Where things stand

| Thing | Version | Where |
|---|---|---|
| Babel Board app | 3.7.0: tag `v3.7.0` pushed, arm64 APK as `BabelBoard.apk` in the repository root; GitHub release pages for 3.5.0, 3.6.0 and 3.7.0 still to be made from the owner's account (3.4.0 is still Latest there) | `babel-board` master |
| Clank! Catacombs | 1.2.0, pictures from the local TTS mod (repository lists app 3.3.6) | modules repository |
| Vale of Eternity | 2.1.2 (repository lists app 3.3.6) | modules repository |
| Vale of Eternity: Curse | 1.0.5 (repository lists app 3.3.6) | modules repository |
| Magical Athlete | 1.0.1 (repository lists app 3.3.6) | modules repository |
| Tag Team | 1.0.0 (needs app 3.4.0) | modules repository |
| Tag Team: Arthur's Legacy | 1.0.0 (expansion, needs app 3.4.0) | modules repository |
| Avalon | 1.1.0 (needs app 3.6.0): TTS card art, a player-count pick that Setup and Quests follow | modules repository |
| Avalon 阿瓦隆 | 1.1.0 (needs app 3.6.0), the same with Chinese under every English line | modules repository |
| Mindbug | 1.0.0 (needs app 3.7.0): 283 cards, nine sets from the TTS mod, set picker, evolution stages, rules with rulebook diagrams. Pushed 2026-12-06 (`971776d`) | modules repository |
| Tests | 393 passing; analyzer: one old unused import in `symbol_text_test.dart` | `flutter test` |

## App 3.3.3

- **Italic sections.** `"italic": true` on a sheet section or a details section draws it in
  italics (flavour text). Figtree italic faces are bundled. Fixed late in the day: the drag-up
  Notes renderer had dropped the flag, so details sections were upright until `b8716b3`.
- **Inline italics.** `*…*` in any module text draws that run in italics; symbols inside it
  still work; a lone `*` stays as written.
- **Numbered symbols.** `:gold#3:` draws the gold symbol with "3" centred on it (bold white,
  dark rim). In a chip, `"symbol": "cost#{cost}"` does the same from a field, and a template
  that fills to a bare `name#` hides the chip. One blank coin, badge or triangle serves every
  printed amount. Templates can also pick the symbol: `"{costSymbol}#{cost}"`.
- **Flat filter dock.** A dock option with a `symbol` draws it as delivered, no disc or ring;
  unselected ones are dimmed to half, the selected label goes bold. Text options keep the disc.
- Web preview note: `tool/pack.dart … --unpacked` is required for `build/web/modules/<id>/`;
  the preview reads modules unzipped and never re-fetches a same-version module.

Spec, schema, `AI_INSTRUCTIONS.md` and `docs/CAPABILITIES.md` describe all of it.

## App 3.3.4

- **Symbols in chips.** A chip's `text` template now goes through the symbol renderer, so a
  field holding `:points#5: if you have a Crown` shows the gem inside the pill. Needed so the
  token sheets in Clank! show points the same way the card text does.

## App 3.3.5

- **Lane rows name the effect type.** In a board lane, an effect whose type has no symbol
  now starts with its label ("Defeat: ", "When played: "), so a tracked Clank! card reads
  right without opening it. Modules whose every type has a symbol (Vale) are unchanged.

## App 3.3.6

- **`.nomedia` everywhere.** The owner saw cards in the phone's gallery. The store now writes
  `.nomedia` in its folder and in each module folder, on install and on every listing, so a
  phone that updates the app is covered at the next launch with no module update. Every packed
  zip carries one at its root too, for copies unpacked by hand.
- Compatibility: apps up to 3.3.5 refuse a zip holding `.nomedia` ("File type not allowed"),
  so `tool/pack.dart` lists at least 3.3.6 in the index, whatever `module.json` says. Publish
  the app before the modules.
- Not confirmed as the cause. The store sits in the app's private `filesDir`, which Android's
  media scanner cannot reach, so the pictures the gallery shows may be a copy elsewhere on the
  phone. A gallery photo's details give its path; a loose copy has to be deleted by hand.

## Clank! Catacombs 1.0.0 to 1.1.0

Base game. Six tabs: Cards, Tokens, Tiles, Mine, Rules (hub of categorised text), Turn (flow
with a start-of-turn step and categorised reminders). Mine (1.1.0) tracks three zones: My deck
(acquired cards, one entry per card), Watched (Row cards to keep an eye on), Trashed. The card
sheet offers all three and swipes left to My deck, right to Watched. Lanes show each card's
effect text. No hand or resource tracking: the hand changes every turn and the app has no
counters.

- **Cards (77 unique, 101 printed).** TTS Workshop scans at 504 x 700. Found without families:
  a filter dock of five banner buttons (Blue, Device, Monster, Reserve, Starter) with the
  designer's cracked-ribbon icons, a cost rail 0 to 8, and search over name, text and "what
  you see" tags. Sheet chips: banner + kind, cost on the blue triangle (monsters: swords on
  the red triangle, via `costSymbol`), points on the green gem, Gives (resource icons),
  card icon × copies. Printed line breaks kept; `+N Clank!` / `-N Clank!` in italics; flavour
  text under Notes in italics. Gold, skill and boot amounts use `:gold#2:` style.
- **Tokens (37).** Prisoners (TTS faces, pentagon-masked, same height, centred), major and
  minor secrets and market items (TTS faces), artifacts (rulebook crop, `verified: false`),
  mastery, ghost cube, lockpick, gold.
- **Tiles (24).** Tunnel icons, room features and rewards, four start-tile halves.
- **Pictures by source** (see `clank-catacombs-pictures.html` in the old session folder for
  the per-file list): 32 TTS token faces, 7 TTS tile scans, 23 drawn by the owner (cost, fight,
  gold, points, skill, sword, boot, heart, dragon, mastery, arrive, danger, ghost cubes,
  footprints, lock, portal, artifact room, crystal cave, healing, logo), 5 designer banners,
  17 rulebook crops, 1 placeholder (copies card icon).
- 1.0.1 to 1.0.5: every point, gold, cost, sword, boot and skill amount in token text, tile
  text, the Rules hub, the Turn flow and the token points chip is drawn on its symbol; plain
  blue cards are labelled Blue; tiles search by kind; the cost rail reads "COST / SWORDS N"
  because a monster row's number is swords.
- Sources and scripts live outside the repo in `E:\AI\BabelBoard\Workshop Item\clank-catacombs-src`
  (gitignored): `scripts/cards_src.js`, `tokens_src.js`, `tiles_src.js` generate the data;
  `check.js` asserts it; `crops.json` + `make_images.js` cut the rulebook pictures;
  `prisoners.js` masks the prisoner tokens. Owner drawings in
  `E:\AI\Vale of Eternity Helper\wide\replace *.png`.

### Open for Clank!

- Skill diamond carries a printed 1; four cards overlay 2, 3 or 6 on it (owner: leave for now).
- Monster and one-way tunnel icons are still rulebook crops (the owner compared the TTS tile
  cuts on 2026-12-05 and kept every tile picture as it was).
- Banner icons sit small in the dock buttons (the designer's file has margins).
- The module ships publisher scans: personal use only, like the Vale module.

## Vale card pictures from the TTS Workshop item (2026-10-27)

All 98 Vale cards now use the pictures from the Vale of Eternity Tabletop Simulator Workshop
item (English sheets). Base game (2.1.1): 600 x 838, twice the old 300 x 419, same artwork,
crisper when zoomed. Curse (1.0.4): the old pictures were soft photo scans; the TTS ones are
clean renders with sharp text and symbols, 430 x 600. Every card was checked against the old
picture before the swap. The workshop item also has a third 28-card sheet (Duduri King,
Rockscale, Taweret…) that no module covers yet. Script: `Workshop Item/vale-src/cards.js`
(gitignored), which stages the crops and writes old-vs-new contact sheets before `--apply`.

## App 3.4.0 and the Tag Team modules (2026-11-09)

App 3.4.0:
- A gallery takes a fixed `filter` (same rules as a cardList filter, `inZone` included, applied
  before search, docks and groups) and an `emptyText`.
- A gallery with `opens: "picture"` sends a tap straight to the full-screen picture viewer.
- The picture viewer (`lib/blocks/picture_viewer.dart`) replaces the zoom dialog: a PageView of
  the grid's items (swipe left/right), pinch or double-tap zoom (the page lock releases when
  zoomed out), flip button for a back picture, name and "n of m" at the bottom, ✕ or a tap to
  close. The sheet's picture and its corner button open it on that one item.
- `**bold**` runs in any text (SymbolText `Strong`), for the keyword before a colon in rules prose.
- List rows draw `:symbol:` and `*italics*` in plain sections; wider gaps between paragraphs in
  `text` blocks and sheet sections (owner: "too close together").
Spec, schema, AI_INSTRUCTIONS and CAPABILITIES updated; tests `gallery_filter_test.dart`,
`picture_viewer_test.dart`, bold cases in `symbol_text_test.dart`, parse cases in `block_specs_test.dart`.

Two modules in `modules/`, built by `Workshop Item/tag-team-src/scripts/build.js` (gitignored;
`node build.js`, `--images` re-encodes every picture). Sources: the owner's asset pull from the
Board Game Arena adaptation (`E:\AI\Vale of Eternity Helper\tagteam`), the Fight Rules and the
Fighters' Guide PDFs (EN, 22 Apr 2026; pages rendered at scale 4 in `tag-team-src/pages`). Card
text was read from the English card pictures (`tag-team-src/transcribe/*.json`). The Golem's board
file in the pull was cut off; the complete file was fetched from the same CDN address on 2026-11-09.

- `tag-team` (base, 12 Fighters, 120 card copies). Tabs: Fighters (boards; flip = the board's
  other side, else that Fighter's Fighters' Guide column), My cards and Their cards (picture grids
  of the cards of the Fighters tracked in My team / Their team, grouped by Fighter, action dock),
  Rules (hub: Round guide flow, the Fighters' Guide as its 11 pages and the Fight Rules as its 16
  pages, both opening full screen with swipe and pinch, 7 rule texts with the keyword before each
  colon in bold, All cards grouped by Fighter, Tokens and markers). Fighter sheet: Special, Setup and Board visible;
  Gameplay and FAQ under the drag-up. One item per printed copy; a starting card printed xN with a
  star-less twin counts 1 star + N-1 twins (every deck sums to 10). Card text is an `effects`
  entry led by the Fighter's avatar. No `verified` flags: the card text is read from English
  pictures, and the owner's physical cards are Chinese, so the warning meant nothing here.
- `tag-team-arthurs-legacy` (expansion, 6 Fighters, 60 copies, Scale token, Magick Tree board):
  no guide for these Fighters; flip side = Draft card (Excalibur: the Broken Blade side).
- The 7 placeholder Fighters found in the BGA assets (Samurai, Hunter, Brawler, the Brothers,
  Combo Master, Ninja, The Cursed) were dropped on the owner's request; their transcriptions stay
  in `tag-team-src/transcribe/D.json` and `E.json`.
- Open: inline symbols cropped from cards (rage, ship, divine voice, partner icons) are small.

## App 3.5.0 and the Avalon modules

- **Small runs.** `~~…~~` in any marked-up text draws the run at 0.86 of its line, regular
  weight, muted colour; symbols, bold and italics still work inside. Made for a translation on
  the line under its original. A flow step's `emptyText` takes markers now too.
- **Avalon 1.0.0** (`avalon`, app 3.4.0): characters and optional rules (Lady of the Lake,
  three Lancelot rules, Targeting) picked into one zone, In this game. The night script, the
  Setup list and every Quest list show only the lines those picks need (a `cardChecklist` with
  an `inZone` rule). Branches (approved or rejected, Quest result, game over, the Assassin's
  guess) are single rows with a fork icon. Pictures are emblems drawn for the module.
- **Avalon 阿瓦隆 1.0.0** (`avalon-zh`, app 3.5.0): the same module with simplified Chinese
  under each English line as a small run; titles and labels read "English · 中文". Both are
  generated from `Workshop Item/avalon-src/build.js`; the Chinese is in `zh.js` there, keyed by
  the English line, and a missing translation stops the build.
- Research and open questions: `docs/notes/2026-11-28-avalon-module.md`.

## Clank! Catacombs 1.2.0: pictures from the local TTS mod (2026-12-05)

The owner bought Tabletop Simulator and loaded the Workshop mod "Clank! Catacombs [fixed] + all
expansions" (3817637159). TTS keeps it in `Documents\My Games\Tabletop Simulator\Mods`
(`Workshop\3817637159.json` and `Images\`, each file named after its URL). Objects inside bags
(secrets, prisoners, Mastery) are not cached until taken out in TTS, so those came from the
earlier download of the same links. Every picture was cut again from the mod and shown side by
side with the module's own; the owner picked per picture.

- **Cards (77):** re-cut from the TTS sheets at full size, 720 x 1000 (was 504 x 700); the
  reserve and starter cards from their smaller sheets at 504 x 700. Same art, sharper text.
- **Tokens (19 of 37 from TTS):** artifacts (the seven hexagon tokens, 2-3-2), chalice and
  every round secret (circle-cut), gold (the 1 Gold coin), lockpick, blood amulet, backpack.
  Ghost cube is a drawn white cube with shaded sides (the mod's ghost cubes are plain 3D
  blocks). Prisoners, burglar's kit, crown, Monkey Idol and Mastery stay as they were.
- **Symbols (3 of 23 from TTS):** copies (two dungeon card backs), rage (the Clank! board's
  dragon cubes), clank (the card back's CLANK! star as a round badge). The owner's drawn icons
  and the designer banners stay.
- **Tiles and icon:** unchanged (owner's pick).
- Pipeline (gitignored) in `Workshop Item/clank-catacombs-src/tts-local/`: `index.js` maps the
  mod's URLs to cache files; `build_tokens.js`, `build_symbols.js`, `build_tiles.js` and
  `build_icon.js` cut candidates into `theirs/`; `compare.js` draws the ours-vs-TTS sheets;
  `picks.json` and `apply.js` copy the picks into the module; `build_cards.js` writes the cards.

## App 3.6.0 and Avalon 1.1.0

- **Exclusive zones.** A zone may name an `exclusive` path: putting an item in it takes out the
  zone's other items with the same value there. Avalon's six player-count cards and three
  Lancelot rules carry a `group`, so picking 8 players drops 7 and one Lancelot rule replaces
  another.
- **Player count.** Avalon's Characters tab starts with six cards, 5 to 10 players, each
  showing its good and evil split. Setup and every Quest list show only that count's numbers
  (tableau, deck, team size, and the two-Fail rule on Quest 4 from 7 players): rows carry a
  `counts` list and the steps filter on it with a second `inZone` rule. Nothing shows until a
  count and characters are picked.
- **TTS pictures.** Character cards and their back come from the TTS mod (Workshop
  2161064765), cropped by `Workshop Item/avalon-src/tts.js`. The mod has no Lancelot, so his
  cards, the three Lancelot rules, Targeting and the player counts are composed from its
  loyalty cards, card backs and medallions. The owner took the TTS picture for every symbol,
  row icon and the module icon (`tts-local/picks.json`). Build order: `images.js`, `tts.js`,
  `build.js`; running `images.js` alone puts our drawn symbols back until `tts.js` runs.

## Known limits (unchanged)

- Gloomhaven module unwritten; Vale Artifacts expansion not done; no counters by design.
- GitHub caches the repository index about 5 minutes after a push.

## App 3.7.0 and the Mindbug module (2026-12-05 to 12-06)

Mindbug 1.0.0 (`modules/mindbug`, generator in `Workshop Item/mindbug-src`, outside git;
design in `docs/superpowers/specs/2026-12-05-mindbug-module-design.md`). Everything comes from the
TTS mod "Mindbug: Complete Edition [Scripted]" (Workshop 3467497917) in the local cache: card
pictures, set lists and copy counts, box pictures (tokens attached to the bags), the four rule
PDFs. Card text (283 cards, nine sets) was read off the pictures. The mod's Lua scripts only run
the TTS table (hand refill to 5, 1v1 / 2v2 deal buttons, life and pile counters, Octonite counters
on Harvest cards); none knows a card's text.

- **Tabs:** Games (tap the box of each set in play), Cards (only those sets, by power with a rail;
  King of Tokyo Power cards in a last section), Table (Theirs / Mine lanes), Rules (Setup that
  adapts to the ticked sets, then pages in the rulebooks' order with their diagrams).
- **Card sheet:** keywords and card-specific FAQ in the drag-up; evolving creatures get an
  I · II · III step bar that jumps to any stage and swaps it in its lane.
- **Owner's design rule** (memory `glanceable-design`): glanceable, concise, hierarchy and
  placement first; clutter considered twice; mock flows before building screens. Several
  drafts were dropped for it: a set drill-down, a keyword wall, a tap-for-help popup, full
  rulebook pages (25 MB).
- **Gaps:** Battlefruit Galaxy's arrow-Octonite rule is not in the mod (its Battlefruit book is
  Kingdom's); the mod's Galaxy deck has 31 creatures; Kingdom pictures are the BETA printing.

App 3.7.0 (all general, documented in the spec, schema, AI instructions and CAPABILITIES):

- Gallery `opens: "toggle"` + `toggleZone`: a tile tap ticks the item into a zone; long-press
  opens the sheet.
- Sheet `stages`: a chevron step bar over an item's stages; a tap shows that stage and, when
  tracked, swaps it in the same lane and place.
- `sections.otherLabel`: items with no section value in a last, named section and rail pill.
- Text paragraphs written `![caption](images/x.webp)` are pictures with a caption; tap to zoom.
  A titleless text page opened from a hub has no header row.
- Landscape galleries (`cardAspect` above 1) show half as many per row.
- A board tab's `zoneCount` badge counts only its lanes; a one-step flow has no step bar;
  card-checklist rows of items with no picture show no thumbnail.
