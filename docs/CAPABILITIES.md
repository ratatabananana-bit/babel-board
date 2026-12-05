# What a Babel Board module can do (capability map)

A one-page inventory of what the console can draw, track and remember, written so that a
new game can be judged against it quickly ("will *Heat* fit?"). It states limits as well as
features. The authoritative format is `modules/MODULE_SPEC.md`; the code map is
`docs/ARCHITECTURE.md`. **Keep this file current: any change to blocks, sheet settings,
saved state, zones, filters, limits or tools must be reflected here in the same commit.**

Last synced with: app 3.7.0, module format 1, 2026-12-06.

## 1. Data model

| Thing | Can | Cannot |
|---|---|---|
| Collections | Any number, each a flat list of JSON objects with free fields and a unique text `id`. Per collection: title, subtitle, image field, `imageShape` card/square, one `cardAspect`, one `sheet`; a second picture per item (`backImageField`: a card back, a tile's other side). | Nested collections, relations between items (an item that *refers* to another), per-item aspect, more than two pictures per item. |
| Item ids | Unique within a collection. | Zone state is keyed by item id **without** the collection name, so two collections sharing an id share a zone slot. Keep ids unique across the whole module. |
| Symbols | Named small pictures. `:name:` in any player-facing text draws them inline, one line tall; `*…*` draws a run in italics, `**…**` in bold (3.4.0), `~~…~~` smaller, regular weight and muted (3.5.0); `:name#3:` draws the symbol with a number centred on it, also from a chip template `cost#{cost}` (3.3.3). Used by chips, filters, effects, checklists, text blocks. | Larger diagrams inline (hex patterns, grids): rendered one line tall only. |
| Images | `https` links (downloaded once at install) or files in the zip (`.webp .png .jpg .jpeg`). Missing picture → text-only card. Installed pictures carry `.nomedia`, so they stay out of the phone's gallery. | SVG, animated, remote-at-runtime. |
| Size limits | Zip 250 MB, unpacked 600 MB, one file 15 MB. Zips install from disk entry by entry, so a big module never sits in memory. | Anything bigger must be split into several modules. |
| Text | English, `:symbol:` inline, lists of strings for multi-paragraph. Any length. Two languages (3.5.0): each line followed by its translation as a `~~small~~` run on the next line (*Avalon 阿瓦隆*); titles, chips, buttons and tab names are plain, so they take `"Setup · 准备"`. | Links, tables, images inside text, a font size of the module's choosing, a language switch (two languages are two modules). |

## 2. Item sheet (tap a card)

Picture (tap it or its corner button for the full-screen viewer: pinch or double-tap to zoom; with a back picture, a flip button turns it over, on the sheet and full screen), name, subtitle, then in order:

- `chips`: pill facts. `symbol` + `text` templates, `symbols` path (row of icons), `label`. A chip with a label but no value for this item is hidden; chip text longer than the sheet ends in "…" (one line).
- `effects`: list of `{type, text}` with per-type label, symbol and one-line help. Also what list rows show.
- `sections`: labelled text blocks from a path (string or list); `italic: true` draws one in italics (flavour text), in the sheet or in `details`.
- `secondary`: small grey template line (e.g. the native-language name).
- `verifiedPath`: `"verified": false` on an item shows a warning on its sheet; validator counts them.
- `details`: drag-up hidden area with its own `sections` and a `hint` label (rulings, flavour, spoilers).
- `zones`: which zone toggles the sheet offers (one → wide toggle; several → one per zone + stop tracking).
- `swipe`: flick left/right puts the item in a zone and closes.
- `stages` (3.7.0): items that are stages of one thing (evolution stages) get a segmented I · II · III switcher with the stage names, the current one lit. A tap shows that stage; when the item is tracked, that stage also takes its place in the same lane and position.

Cannot: counters on an item (HP, uses, charges), per-item notes, remembering which side is up, buttons that do anything but zone moves (and the 3.7.0 `stages` swap), item-to-item links beyond `stages`.

## 3. Zones and tracking (`ZoneState`)

- Any number of zones, each with id, label, phrase, icon (fixed set of 10), accent (`amber`, `mint`, `violet`; may repeat), hint, band, and (3.6.0) an `exclusive` path: an item put in the zone takes out the zone's other items with the same value there (one player count, one rule of a kind).
- An item is in **at most one zone**. State is `{itemId: zoneId}`, insertion-ordered, saved per module in SharedPreferences; survives module updates, deleted on uninstall.
- Operations: put (optionally before another item), remove, clear a zone (with Undo), clear all, move everything in several zones to one zone (`moveAll`, the `moveZone` checklist action), clear several zones (`clearZones`).
- A filter rule `inZone` links collections through tracking: "items whose `monster` field names an item currently in the In play zone", so a lane of monster types drives a list of their cards.
- Cannot: quantities (two copies of a card), per-player state (one tracker per phone), ordering within a zone beyond insertion/drag, an item in two zones ("owned" and "in hand this scenario" at once), numeric trackers of any kind, history/undo beyond the clear-zone snackbar.

## 4. Blocks (one tree per tab)

| Block | Draws | Settings | Limits |
|---|---|---|---|
| `gallery` | Searchable picture grid, 4/3/2 per row (2/2/1 for landscape pictures, 3.7.0), grouped or flowing layout; optional drill-down (group tiles first). | One `collection`; a fixed `filter` (3.4.0; same rules as `cardList`, so `inZone` makes the grid follow tracking: "the cards of my fighters") with an `emptyText` for when nothing passes; `opens` `sheet`/`picture` (3.4.0: a tile opens the full-screen viewer, the grid's other items a swipe away: rulebook pages) or `toggle` + `toggleZone` (3.7.0: a tap puts the item in that zone or takes it out, long-press opens the sheet: a picker such as "the sets in this game"); `search` paths; `tileName`; `tileSubtitle` template (a second line, e.g. the printed number); `searchKeyboard` `text`/`number`; `filters` (single-select docks, each `path` + `options` with symbol; more than 8 options become a picker button opening a searchable sheet); `sections` by one field with sticky headers and optional number `rail` (`railRange` needs integer values; `otherLabel`, 3.7.0, puts the items with no value in a last, named section); `groups` (`path`, `by` collection, `noun`): one tile per `by` item, tap to see its items, a bar with the way back; a typed search spans every group. | One collection per gallery. No multi-select, no range filter, no sort control. Group tiles come from a second collection, so each group needs an item there (the validator warns about items whose group value names none). Pictures decode at tile size. Lazy above 120 shown items (`kReflowLimit`): only tiles near the viewport are built and nothing glides; at or below, the gliding `ReflowGrid`. The flowing layout is only used at or below the limit. |
| `board` | One coloured lane per zone; drag between lanes, before a card, or to Remove; ⋮ clears. | `title`, `countLabel`, children = `zone` blocks each with a `cardList` style. | One zone → plain list, no dragging. Lanes show only items of that lane's `cardList.collection`. |
| `zone` | A single lane (a one-zone board as a tab). | `zone`, `list`. | — |
| `cardList` | Items matching a `filter` (zone and/or `where` rules). Styles `mini` (columns), `rows`, `thumbs`; `removable` ✕. | | Filter rules are `has`, `equals` and `inZone`, all must match; no OR, no numeric comparison. Rows of an item with no `effects` show its first section (with `:symbol:` and `*italics*` since 3.4.0). A standalone `cardList` ignores `columns` and `emptyText`. |
| `flow` | Round/turn tracker: step bar (none for a one-step flow, 3.7.0), parchment checklist, "How this phase works", Next (nags on unticked), Rules sheet (`reminders`), ⋮ Setup and New game. | `cyclic`, `setup` step, `children` = `step`. | Several flows per module (each with an `id`; the first in tab order keeps the legacy saved keys). Linear steps only. New game resets every flow. |
| `step` | One phase. | `title/short/tag/summary/how`, fixed `checklist` rows (`id/text/sub/action/actionLabel`) **or** `cardChecklist` (tracked items matching a filter, with a `sub` template). | Actions: `clearZone`, `newGame`, `moveZone` (from zones → to zone), `clearZones`. No branching, no counters, no dice, no random draw, no timers, no per-player rows, no conditional rows. |
| `text` | Title, paragraphs, bullets; a paragraph written `![caption](images/x.webp)` is a picture with a small caption, tap to zoom (3.7.0). A titleless page opened from a hub has no header row. | | No headings inside (a bold line serves), no collapsible sections, no search; pictures are module files (an https link is not stored at install). |
| `hub` | A menu page: one row per `entry` (icon or picture, label, summary); tapping pushes the entry's block on its own screen with a back arrow. | `title`, children = `entry` blocks (`label`, `icon`, `image`, `summary`, `block`). Any block inside, hubs included. | Entries are not tabs: no badge, no swipe between them. A flow inside a hub is found for saved state (first flow in tab order, hubs walked). |

Tabs: a Material bottom bar, swipe between tabs, state kept per tab. Two to four fit; five is cramped; more is not guarded against but unusable. One gallery per tab, but a `hub` tab holds any number of galleries and texts as entries, so a browsable collection no longer costs a tab. A `zoneCount` badge on a board or zone tab counts that tab's lanes only (3.7.0).

## 5. Saved state (per module, SharedPreferences)

`mod.<id>.zones` (tracking), `mod.<id>.phase.index` + `.phase.step` + `.phase.checked` (the
first flow), `mod.<id>.flow.<flowId>.phase.*` (every later flow). That is all a module can remember. No free-form notes, numbers, unlocks, campaign log or per-character
profiles. `newGame` wipes zones and flow together.

A flow reopens on its saved step **id** (the index is the fallback for older saves), so a
step an expansion inserts does not shift a game in progress. Tracking shows only items and
zones the open game has: an expansion's tracked cards stay saved while it is switched off,
and every count (badge, lanes, "n tracked") leaves them out. A game merged with expansions
saves under the base's id.

## 6. Expansions

A module with `expands` is an **expansion**: its own package (id, version, zip, repository
row) that merges into its installed base game. One game in the switcher, saved state under
the base's id, an on/off switch in the Library.

| Can | Cannot |
|---|---|
| Add items to the base's collections, or replace one by id (errata, with a validator warning). | Remove anything from the base (a `null` in the overlay is an error). |
| Add collections, zones, symbols, tabs (placed `after`/`before` a tab id), lanes (by `zone`), steps (placed by step id), checklist rows, `how` lines, reminders, chips, sheet zones. | Expand another expansion, or require one (a note in the text is all). |
| Change any setting of the base by naming it (a step's title, a tab's label…). | Change the base's header (`name`, `version`, `icon`…); a tab or block the base gave no id can only be appended to, not merged into. |
| Several expansions on one base, applied in id order, each on top of the last. | Pin an exact base version; only a `minVersion`. |

Merge rules: objects merge key by key; a plain value replaces; lists of objects with ids (or
lanes by `zone`) merge by key; lists of numbers replace; other lists append without
duplicates. The merged game passes the same validator as any module; an expansion that does
not merge is left out and shown as broken, and its base still opens.

## 7. Install, update, share

Install from zip, single JSON (images as links), a pasted link, a shared file, or a GitHub
repository of packed modules (`tool/pack.dart`; Install / Update / Uninstall per game).
Validator (`tool/validate.dart`, also run on install) reports path + message. Game switcher
in the top bar swaps modules in two taps. Web preview serves unpacked modules. An update's
new pictures (icon, cards, symbols) show at once, with no restart; a repository row fetches
each new version's icon again.

Expansions install the same ways, after their game: without it the install is refused
("… is an expansion for X. Install X first."), and it must merge with the installed game to
install. The Library lists expansions in their own section with an on/off switch (saved as
`mod.<expansion id>.enabled`). Uninstalling an expansion forgets the tracked cards and zones
only it provided (those of the game and its other expansions, even switched off, stay);
uninstalling a game leaves its expansions installed, waiting for it. One id is one kind: an
expansion never replaces a game of the same id, nor the other way round, and `expands.id`
must be a module id. The web preview merges every listed expansion, always on.

## 8. Quick fit test for a new game

Good fit when the game is: a fixed set of cards/tiles whose **text** is the problem, a
handful of places a card can be (hand, table, in play), and a round with a repeatable
checklist. Examples: Vale of Eternity, Magical Athlete, Heat, Wingspan (birds), Ark Nova.
Since 3.2.0 a big game fits in one module too: a `hub` tab for many sets of cards, gallery
`groups` for 17 classes or 37 monster types, the number keypad for numbered cards, lanes
linked by `inZone` (monster types in play → their cards), `moveZone` for a scenario's cleanup
and several flows (Scenario and Round). Gloomhaven-sized sets (1300 items) are the target.
Since 3.3.0 a game's expansions fit as modules of their own (§6): new cards join the base
gallery, a new phase slots into the base round, and each expansion can be switched off;
two-sided tiles or cards get a flip picture. *Vale of Eternity: Curse* is the worked example.
**Several sets or boxes mixed per game** fit since 3.7.0: a Games tab whose tiles toggle into an "In this game" zone, a card gallery filtered by `inZone` on that zone, and setup lines filtered the same way. *Mindbug* is the worked example.
A **player count** the flows follow fits since 3.6.0: count items in an `exclusive` zone, rows with a `counts` list and a second `inZone` rule. A social-deduction **night script** that changes with the roles in play fits too: one zone for
"in this game", and a step whose `cardChecklist` lists script lines with
`{"path": "needs", "inZone": "game"}`, each line naming the roles that make it appear. There
is no NOT, so each line must read true whenever any of its roles is in. *Avalon* is the
worked example.

Poor fit when the game needs: numbers that change every turn (HP, gold, XP, elements,
initiative), per-instance state (several monsters of one type), random draws or dice,
branching scripts. Those still need new block types or a bigger state model.

## 9. Change log of capabilities

- 3.7.0: gallery `opens: "toggle"` with `toggleZone`: a tile tap ticks the item into a zone or out, long-press opens the sheet (*Mindbug*'s Games tab picks the sets in play; its Cards gallery filters by `inZone`). `sections.otherLabel` gathers items with no section value in a last, named section (King of Tokyo Power cards among creatures sorted by power). A sheet's `stages` switcher jumps to any stage of an evolving item, swapping it in the same lane and place when tracked (*Mindbug* evolutions). A board tab's `zoneCount` badge counts only its own lanes. Text paragraphs written `![caption](path)` are pictures (rulebook diagrams between *Mindbug*'s rules). A one-step flow shows no step bar; card-checklist rows of items with no picture show no thumbnail. Galleries of landscape pictures (`cardAspect` above 1, box covers) show half as many per row.

- 3.6.0: zone `exclusive` path: putting an item in such a zone takes out its other items with the same value at that path. With player-count items in the zone and rows carrying a `counts` list filtered by `inZone`, a flow shows only the chosen count's numbers (*Avalon* 1.1.0: team sizes, the Quest 4 two-Fail rule, the deck to deal).
- 3.5.0: `~~…~~` small runs in any marked-up text (sheet sections, effects, checklist rows, how lines, reminders, text blocks): 0.86 of the line's size, regular weight, muted colour; symbols, bold and italics work inside. A flow step's `emptyText` now takes the same markers. Made for a translation under each line: the *Avalon 阿瓦隆* module shows Chinese under every English line.
- 3.4.0: gallery `filter` (a fixed filter, `inZone` included, applied before search, docks and groups) and `emptyText`, so a tab can be "the cards of the Fighters I tracked" as a picture grid (Tag Team's My cards / Their cards). List rows draw `:symbol:` and `*italics*` in plain sections too. A standalone `cardList` still ignores `columns`/`emptyText`. Also 3.4.0: `**bold**` runs in any text; a full-screen picture viewer (swipe between items, pinch/double-tap zoom, flip) replaces the zoom dialog, opened from the sheet's picture or straight from a gallery with `opens: picture`; wider gaps between paragraphs in `text` blocks and sheet sections.
- 3.3.6: the store writes `.nomedia` in its folder and every module folder (existing installs too, on next launch); `tool/pack.dart` adds one to each zip and lists at least `minAppVersion` 3.3.6 in the index, because older apps refuse a zip holding that file.
- 3.3.5: board lane rows (`mini` and `rows`) lead each effect with its type label ("Defeat: ") when the type has no `typeSymbols` entry, so a tracked card's lines stay readable without the sheet.
- 3.3.4: chip `text` goes through the symbol renderer, so `"text": "{points}"` shows `:points#5:` as the gem and a chip can mix words and symbols.
- 3.3.3: filter dock options with a `symbol` draw the picture flat (no disc, no ring; unselected ones dimmed), so banner- or badge-shaped symbols keep their shape. Sheet sections (and details sections) take `italic: true`; `*…*` in any text draws an italic run (symbols inside it still work); `:name#3:` and chip `symbol` templates like `cost#{cost}` draw a number centred on a symbol (one blank picture per kind instead of one per value); the Clank! Catacombs module is the first with a Rules `hub` of categorised `text` entries.
- 3.3.2: an update redraws pictures already on screen (they stayed the old version until a restart); repository icon links carry the version.
- 3.3.1: release builds may use the internet: repositories, install-from-link and image links work outside debug builds.
- 3.3.0: expansions (`expands`): an overlay module merged into its base game; tab `id`.
- 3.3.0: flow position saved by step id (`phase.step`); tracking sees only the open game's items and zones.
- 3.3.0: `backImageField`: a second picture per item, flipped to on the sheet; labelled chips with no value hidden.
- 3.3.0: phase-bar step names shrink a word that does not fit instead of breaking it (five steps on a 360 dp phone).
- 3.3.0: expansions install after their game; Library switch per expansion; repository index entries carry `expands`.
- 3.2.0: gallery decodes pictures at tile size and goes lazy above 120 items.
- 3.2.0: install limits 250 MB zip / 600 MB unpacked; zips stream from disk; downloads spool to a temp file.
- 3.2.0: `hub` block with `entry` children (pushed sub-screens).
- 3.2.0: gallery `groups` (drill-down), `tileSubtitle`, `searchKeyboard`; filter docks over 8 options become a searchable picker.
- 3.2.0: `moveZone` and `clearZones` checklist actions; `inZone` filter rule.
- 3.2.0: several flows per module, each with its own saved progress.
- 3.1.x: repositories need no token; Install/Update/Uninstall rows; app renamed Babel Board.
- 3.0.0: console + modules (format 1); all blocks above; single-JSON install; `details`, `swipe`, `cardChecklist`.
