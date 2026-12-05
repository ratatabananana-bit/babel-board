# Avalon module: research and decisions (2026-11-28)

Module `modules/avalon/` 1.0.0 (app 3.4.0). Generators, kept out of git with the other source
material: `Workshop Item/avalon-src/build.js` (data and `module.json`) and `images.js`
(pictures, drawn as SVG and encoded with ffmpeg; needs `@resvg/resvg-js`, path in `RESVG`).

## What the game needs from the app

Avalon has almost no card text: a character card is a name and a picture. What a table needs
is the **night script** (who opens their eyes, who shows a thumb), which changes with every
optional character, plus team sizes per player count and the round procedure.

- **Script that follows the characters.** One zone, *In this game*. The Night tab's script step
  is a `cardChecklist` over a `script` collection with
  `{"where": [{"path": "needs", "inZone": "game"}]}`: each line lists the ids that make it
  appear, so Oberon's, Mordred's, Percival's and the Lancelot lines come and go with the
  picks. The filter language has no NOT, so every line is written to be true whenever any of
  its ids is in the game (Oberon gets his own "keep your eyes closed" line before the Minions
  look, instead of "Minions, not Oberon, ...").
- **Lancelot rules as items.** The three Lancelot rules (they know each other, Variant 1,
  Variant 2) change the script, so they are items in the same collection, side "Optional
  rules", together with Lady of the Lake and Targeting. The Lancelot character cards do not
  drive the script; the chosen rule does.
- **Quests flow.** Quest 1 to 5 plus Assassination, cyclic, so Next game keeps the characters
  (New game clears every zone, the characters too). Team sizes are written per player count
  in each step's summary; the flow cannot know the count.
- **Setup, Quest and Merlin rows react too.** They come from a `rows` collection through the
  same filter plus `{"path": "step", "equals": "<step id>"}`, so the Lady of the Lake,
  Lancelot variant and Targeting rows show only when that rule is In this game, and the
  Merlin step is empty (Good wins at once) without Merlin. Branches are one row each with a
  fork icon and the outcomes in bold ("Approved or rejected?", "Did the Quest succeed?",
  "Is the game over?"), not one row per branch: a checklist reads as a sequence, and the
  owner found "5th team rejected: Evil wins" as its own row confusing.
- **Thumbs are explained, not just named.** "Raises a thumb for Merlin" read as pointing at
  Merlin; every text now says the evil player holds a thumb up, eyes closed, so Merlin can see
  who they are.
- **No publisher art.** Pictures are emblems drawn for the module (blue good, red evil, slate
  for rules), so this module has no art restriction beyond the rules text being a summary.

## 1.1.0 (2026-12-05): player count and TTS pictures

- **Player count.** Playtest feedback: "Team of 2 (5 to 7 players) or 3 (8 to 10)" is unclear;
  the owner wants to enter the count once and see only its numbers. Six count cards (p5 to p10)
  sit at the top of Characters, in the same zone as the characters. App 3.6.0 adds a zone
  `exclusive` path; the zone uses `"exclusive": "group"`, counts carry `group: players` and the
  three Lancelot rules `group: lancelot-rule`, so one of each. Rows carry `counts` (all six, or
  the counts a number applies to) and every Setup / Quest / Merlin step filters on
  `needs` inZone and `counts` inZone. Rows sharing a number are one row (`byValue` in build.js):
  "The Leader picks a team of 3" serves 5, 6 and 7 players on Quest 2. The night script
  ignores the count: it does not depend on it.
- **TTS pictures** from Workshop mod 2161064765 ("The Resistance: Avalon", cached locally;
  the six tableaus stay in their bag, not cached). The sheet holds card IDs 100 to 113: five
  Loyal Servants (0 to 4), Merlin 5, Percival 6, Mordred 7, Assassin 8, Morgana 9, three
  Minions 10 to 12, Oberon 13. The module uses servant 0 and minion 10. No Lancelot in the mod:
  his cards are the blue and red loyalty cards with a title; the Lancelot rules are the two
  split corner to corner; Targeting is the round marker on a loyalty back; the count cards
  are a darkened Quest back with the blue and red score medallions. The owner chose the mod's
  art for every character ("ours are ugly") and then the TTS picture for every symbol, row
  icon and the icon (`tts-local/picks.json`, all "tts"). Script and fork icons stay drawn: the
  mod has nothing like them.

## Two versions

- `avalon` (English, app 3.4.0) and `avalon-zh` (*Avalon 阿瓦隆*, app 3.5.0) come out of the
  same `build.js`. The Chinese one adds the translation of every line on the line below as a
  `~~small~~` run (app 3.5.0), so English stays the main text and Chinese reads as its gloss;
  plain labels (titles, chips, buttons, the step bar's tag) get "English · 中文" or the Chinese
  alone. Tab names stay English: four short tabs, no room.
- `zh.js` maps each English line to simplified Chinese (398 lines). Terms: 正义方 / 邪恶方,
  任务, 队长, 组队标记, 赞成 / 反对, 成功 / 失败, 湖中仙女, 阵营卡, 忠诚卡 (不变 / 转换阵营),
  兰斯洛特变体, 自选任务, 刺杀; character names as the Chinese editions print them (梅林,
  派西维尔, 莫甘娜, 莫德雷德, 奥伯伦, 亚瑟的忠臣, 莫德雷德的爪牙). App labels the Chinese refers
  to (In this game, Characters, Quests) are quoted in English with 「」 because the app shows them
  in English. Not checked by a native speaker.

## Sources (read 2026-11-27)

- Base rules, setup, script, Lady of the Lake, Targeting, strategy:
  https://rulespal.com/resistance-avalon/rulebook ; extended script:
  https://rules.dized.com/the-resistance-avalon/rule/characters/extended-setup
- Big Box rules (characters, modules, full script with Cleric and Lancelot):
  https://rulespal.com/avalon-big-box/rulebook
- Lancelot variants, Excalibur, Plot cards: https://rulespal.com/the-resistance-avalon-x/rulebook
- Community FAQ (marked unconfirmed there): https://rulespal.com/resistance-avalon/faq ,
  https://rules.dized.com/the-resistance-avalon/faq

## Facts the module relies on

- Good / evil: 3/2, 4/2, 4/3, 5/3, 6/3, 6/4 for 5 to 10 players.
- Teams (Quest 1 to 5): 5p 2-3-2-3-3; 6p 2-3-4-3-4; 7p 2-3-3-4-4; 8-10p 3-4-4-5-5.
- Only Quest 4 with 7+ players needs 2 Fails (one third-party page says Quests 4 and 5; the
  rulebook says the 4th only).
- 5 rejected teams on one Quest: Evil wins. Ties reject. The lead passes left after every
  rejected team and after every Quest.
- Lady of the Lake: to the Leader's right at setup; after Quests 2, 3, 4; examined player
  takes her; nobody who has held her can be examined.
- Lancelot Variant 1: 4 No Change + 2 Switch, one turned at the start of every Quest.
  Variant 2: 5 + 2, five dealt face up above the Quests; Good Lancelot must Succeed, Evil
  Lancelot must Fail. In both variants the Lancelots don't know each other and Evil Lancelot
  shows the Minions a thumb with his eyes closed.

## Unconfirmed (marked `verified: false` or worded as such)

- Whether Merlin sees Evil Lancelot. The Big Box full script counts him among the Minions, so
  the module has him raise a thumb for Merlin; no source says it outright (`lancelot-evil`).
- Variant 1's turned cards: face up (Avalon X) or face-down discard (Big Box) (`lancelot-v1`).
- Which boxes carry Lancelot: the Big Box does; the base box component list we read does not.
- "A common setup" in Choosing characters is players' habit, labelled as such.
- No source settles whether good players may speak during the assassination; the module
  says only that the evil players may talk it over.

## Not done (candidates for an expansion module `avalon-big-box`)

Big Box characters and modules: Cleric (night step with the Leader's thumb), Trickster,
Troublemaker, Lunatic, Brute, Revealer, Untrustworthy Servant (recruitment), Messengers,
Rogues, Sorcerers, Excalibur, Trapper, Plot cards. Gaps found: Deceiver is named by the
publisher but not described in the rulebook text read; 6 of the 15 Plot cards are not named;
the Untrustworthy Servant script lines are elided in the source.
