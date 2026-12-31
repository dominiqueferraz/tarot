# Design notes

Observations, principles and research behind the [requirements](product-requirements.md) and [mechanics](mechanics.md). Nothing here is a rule.

## Finishing goals through chains

The December 30 design discussion asked whether players could finish more deals by arranging reactions. This remains a proposal. The [current goal selection rules](mechanics.md#campaign-goals) still apply.

Try working backwards from a finish. For example, an Echo could activate Tin, break Iron and open a lane for Lead. Compare triggering the Bell immediately with waiting for a better target. Track which goals each reaction advances and how many independent moves remain after the last useful chain. A large early cascade can still leave a long stretch of collecting one material.

The [version 118 replay sample](levels/campaign-checklist.md#documentation-and-engine-review) distinguishes a multi-wave move anywhere in a clear from one on the final turn. To test the idea, also trace effects within a single wave and compare alternative winning routes. The version 112 discussion included some single-wave reactions, so its counts cannot establish a trend against this sample.

## Larger board studies

The December 30 previews compared 8 × 8, 9 × 9 and 10 × 10 boards with the compact heading. The larger grids were sizing studies. The [icon size options](product-requirements.md#scoring-display) scale artwork within cells. They leave the campaign layouts and touch targets unchanged. Before proposing larger deals, compare legibility, trace accuracy and room for the illustration on the smallest supported screens as well as the preview device.

## Stochastic balancing

Treat each proposed layout, budget and difficulty as one candidate. For a controlled comparison, match the supply and decision seeds across variants and vary them across attempts. The [calibration report](product-requirements.md#experimental-calibration-review) measures how often different approaches actually succeed. A replay proves one path works. It does not estimate how likely someone is to find it.

**Compare variants.** Draw from eligible cells, footprints and budgets within a board’s teaching purpose. Preserve unlocks, guided strokes and the chapter’s characteristic decisions. For a proposed tier change, check spacing across chapter boundaries and test the actual deal with that tier. Keep the [size mix and legibility limits](product-requirements.md#board-obstacles) in view. A size change alone cannot justify a harder tag. Use matched random decisions and compare the same player profiles across variants. Repeat with independent decisions after selecting a candidate. Address a sharp accessibility regression or a difficulty miss before considering gains in variety. The replay suite checks the chosen board separately. A new successful approach can replace a stale fixture.

**Check the benefit of a combo.** Count how many units actually leave the tray on a free turn. Compare cascades with other turns, including those that score zero. Count each turn once, even when it crosses several counters. A late combo can have little left to collect. Compare the share of productive combos, the absolute number per attempt and the remaining counters together. Separate a visible opportunity to build a card from a player actually tracing it into a blank.

**Review existing exceptions.** Check overlapping Tin crosses, facing Silver and a diamond matching a resistant element against the [element design requirements](product-requirements.md#challenge-hints-and-fairness). A winning route with the gestures reversed checks the level. It cannot establish symmetry of an individual effect.

**Look for competing plans.** Compare the spread of winning opening types as well as the cells involved. A hundred different mixed traces can still amount to a single strategy. Look at how often the leading opening wins and what its alternatives cost. A popular tutorial hint or an attractive rest-level move can be useful. Check the next unaided deals before diagnosing dominance.

**Keep challenge and recovery together.** Inspect clear rates, three-star rates, counter droughts and recoveries from missed chances. Compare casual and experienced players separately. A smaller gap caused by making the game frustrating for experienced players is no improvement. Check real sessions for perceived fairness, memorable combinations and desire to retry. The simulation measures proxies for those experiences.

**Stress-test random outcomes.** Separately sample alternative deal seeds to locate boards whose difficulty depends heavily on a lucky fall. Preserve only [required tutorial pieces](mechanics.md#refill-variety). Compare the distribution and the worst draws with the original. Selecting only favourable seeds for live play would hide the very risk this check measures.

## Justice difficulty trial

Run `dart test/justice_trial.dart 128` to compare the [experimental rules](mechanics.md#playable-justice) on 122, 128, 134 and 139. Each condition uses the same 128 player and refill seeds per board. The negative pool count in the output denotes the capped comparison. Without the bird, the catalog omits companion placement. Compare spread within each group because removing the companion changes the opening.

| Opening | Wins without bird / 512 | Wins with bird / 512 | Bird still out | Bird only goal left | Mean peak stains with bird |
|---|---:|---:|---:|---:|---:|
| Clean | 123 | 158 | 113 | 29 | 0 |
| One stain | 121 | 172 | 106 | 27 | 3.7 |
| Three, one spread total | 137 | 152 | 107 | 31 | 6.4 |
| Three, one per pool | 132 | 152 | 112 | 26 | 7.9 |

With three independent pools the bird had no flight on 2,572 of 8,830 turns away from home. It missed home in 2, 10, 51 and 49 deals respectively. The same counts without Ink were 1, 13, 49 and 50. Check the entire route on 134 and 139 before changing spread. Running again with `--opening` swaps in a closer first Coin where possible. That yielded 145 wins in 512 deals. No eligible swap was available on 134.

The average simulated player takes a visible flight when it gets closer to home. Otherwise it treats stains as water and cannot anticipate spread. Stains stay at cell positions through falls and lapse on non-pips. Cleanup uses stroke cells and disappearing wave cells as an approximation. A stalled player counts as a loss (once each with the bird and one or three uncapped stains). These are exploratory comparisons on borrowed layouts. They do not establish Justice move budgets or measure human tension.

## Why the backbone changed

This section records the move from the marker catalog to the ranked design. The [playable element campaign](mechanics.md#playable-fool-prologue) has its own rules for traces, ranks and trumps.

Measured on the 25 shipped boards under the previous rules and on random boards, November 2026.

- **Any-suit squares ignored the board.** From 006, opening boards averaged about 38 legal squares. About two of those had four matching suits.
- **Boards had fewer than four suits in effect.** Opening neighbours matched 34% of the time. Four even suits give 25%, and three give 33%.
- **Guided refill helped.** It kept the best of four candidate fills, scored for pairs, shapes and aims.
- **Every arrival was an Ace.** Ranks existed as a goal but not as a property of the supply.

A fifth suit would lower random matches from 25% to 20% and leave any-suit squares unchanged. Matching by suit or rank gives every card two identities and a difficulty dial. [Rank mix](mechanics.md#choosing-a-rank-mix)

**Decisions taken**

| Question | Decision |
|---|---|
| A fifth suit | Not for now |
| What a trace does | Makes a card. Drawing straight into a target delivers it, with at least two cards and no turn at the last one. |
| What rank does | Fills that many pips, and sets how far the card made so far can jump |
| Pivots | A trace can change suit on a shared rank |
| Targets | A goal in pips, or printed cards requested in order and delivered as the last card of a trace |
| Target powers | Each delivery acts on the cards around the target, by suit |
| Shapes | Clear only. Squares and rectangles clear inside. Diamonds clear the tips’ suit across the board. |
| Wild corners | Trumps only. Targets are never corners. |
| Corners | Squares and rectangles use one suit or one of each suit. Diamond tips use one suit. Any ranks work. |
| A total above the limit | Leave the remainder, each cell keeping its suit |
| Rank limit | Four through the Fool’s prologue. Five begins with the Magician at 025. |
| Trumps | On the board, wild, and fired whenever a stroke clears them |
| The Fool | The Fool leaves four canes when cleared. |
| Dropped | Summed scoring, area scoring and its bonus, feeding, the hand, loans, spreads and certificates |

## What was tried on the way

Four versions of scoring were built and measured on the playtest boards.

| Version | Result |
|---|---|
| Covered targets add up their suit | Shapes made nearly every scoring stroke. Goals rose to 97–250. |
| Only shapes with an accepted mark score | More setups, uneven levels |
| Covered targets count what they ask for, plus four for matching corners | A scoring shape on 70–100% of turns on most layouts |
| Rank is reach: a made card flies to a target, exact distance counts double | Balanced in automated play. Playtested as too confusing: direction, distance and sums in one gesture. |
| **Draw into targets, rank is jump, clear-only shapes** | Current |

## Open questions

1. **Are deliveries balanced?** 004 allows one on every random turn, and 005 on 44%. Adjust their terrain and supply.
2. **Is a jump readable?** Can players see how far a Three goes before they draw?
3. **Do refused traces frustrate?** A path into a target that wants another card does nothing.
4. **Dead pairs.** 19% to 36% of adjacent pairs only swap or change nothing, depending on the rank mix.
5. **Two marks to read.** Can players spot rank pivots as quickly as they spot matching suits?
6. **Powers and trumps.** Are Kindle, Flow, Cut and Weigh clearly different from the trumps that work on a row, an edge or a mark?
7. **Diamonds.** Are they rare enough, and do players spot all the cards of the suit before they clear it?
8. **Beyond Five.** Can Seven or Ten emblems be read, and is a jump of nine cells meaningful?

## Earlier playtest findings that still apply

- Lower rows feel stranded when arrivals ignore the settled position. Refill should keep useful matches low on the board.
- Presses near a tile's edge can be read as a corner or a side. Keep both readings until the outline closes, and test both directions.
- Keep the current pieces visible during a held stroke. The [element preview](product-requirements.md#one-scene-one-puzzle-state) shows the first impact. Players see the later firings and automatic Sulfur burnouts as the move resolves.
- Charging a target and a lasting effect are different payoffs. Show each in its own way.

## Principles for deeper levels

1. **Reveal an implication.** Write down the misbelief a level overturns. If it overturns nothing, it is a lesson or a rest.
2. **Declare the cast.** Know which cards serve which plans.
3. **Declare the pressure.** Scarcity, a moving or fading target, or the move limit.
4. **Delay the failure.** On Hard levels the wrong choice looks fine for at least two strokes.
5. **Ask where or when.** A trump is interesting when firing it in two places gives two results.

| Pattern | The decision |
|---|---|
| Two jobs, one stroke | Deliver a card and use its power to set up the next |
| Sculpt the fall | Choose a trace's shape to bring two cards level |
| Leave the right ones | Choose which cards stay as partners or corners |
| Arrive from behind | Route the trace so its last segment faces the target |
| Jump the gap | Build the rank that crosses the gap, or clear the gap |
| Make the exact card | Choose which cards add to the request |
| Suit or rank | The same corners could serve a suit plan or a rank plan |
| Spend or save | Use a trump as a wild card now, or for its power later |
| Swap across | Trade two cards' places by tracing them |

## Future mechanics from the diamond discussion

These are unscheduled proposals for the element campaign. [Purification](mechanics.md#playable-fool-prologue) is the chosen diamond effect. Any new mechanic needs approval before it enters the [campaign schedule](campaign.md#schedule).

### Ways to earn a suit sweep

The reward would clear every pip of one suit. Look for patterns a player can spot and draw in one continuous stroke before the refill. The counts below are starting points for playtests.

| Idea | Gesture | Question to test |
|---|---|---|
| Long trace | Connect six or more matching pips along any winding path. | Is it worth saving a pair to connect two groups later? |
| Procession | Trace five matching pips in a straight line. | Do irregular boards offer enough long lanes? |
| Crown | Trace an L with three matching pips on each arm, sharing the elbow. | Can players spot all four orientations near the edges? |
| Staircase | Connect six matching pips, alternating horizontal and vertical steps in a rising or falling zigzag. | Is the pattern readable in either direction? |
| Seal | Close a square or rectangle whose centre pip matches its four corners. | How often does a useful enclosure have a single centre cell? |
| Double Square | Close a non-square rectangle. Try limiting it to a 2∶1 ratio measured in gaps between corners. | Would unrestricted rectangles make a sweep more common than a local clear? |
| Matching perimeter | Close an outline with matching pips along every side. Ordinary enclosures need only matching corners. | How should a 2×2 square work when its corners are the entire perimeter? |
| Gate | Trace three sides of a rectangle in a U. Try requiring a fifth match at the base midpoint. | Can players distinguish an intentional Gate from an unfinished rectangle? |

Three ideas have unresolved gesture problems. **Cross (Benediction)** would send four rays from a matching centre. Drawing both axes as separate moves lets a refill interrupt the pattern. **Conjunction** would reward two matching squares sharing one corner, but tracing both revisits that corner. **Hourglass** would connect four corners through a matching centre in a bow tie. Its crossing makes it ambiguous whether the trace selects the centre twice.

### Other rewards considered for diamonds

These effects could be explored independently of the original trigger. A rare shape should offer an advantage while leaving a viable route for players who overlook it.

| Idea | Possible effect |
|---|---|
| Creation | Place a numbered card of the tips’ suit at the centre. Larger shapes could earn higher ranks up to the highest unlocked rank. The centre position matters for a later blast. |
| Charge Arcana | Fill the Arcana reserve immediately. |
| Free move | Resolve the stroke without spending a move. |
| Transmutation | Convert enclosed pieces to the tips’ suit. Decide which pieces can change and how this differs from the Magician’s power. |
| Consecration | Raise every enclosed numbered card by one rank. Decide whether the upgrade precedes firing. |
| Summoning | Bring an already earned trump onto the board. |
| Amplification | Double the next stroke’s effect. Define how repeated hits interact with falls and cascades. |

## Wheel of Fortune

At sunrise the traveller finds the harbour clock stopped. Its keeper is a slender Tamil woman of about ninety, with silver hair in a bun and steady hands. The route climbs from her workshop through the gears to the astronomical dial.

[Playable schedule](campaign.md#playable-wheel-schedule) · [Clock tower rules](mechanics.md#wheel-of-fortune-design)

Two puzzle ideas use the [directional obstacles](mechanics.md#wheel-of-fortune-design).

- **Time the shot.** A cogwheel above Antimony is one turn away from opening downwards. Clear a pair in another column, then fire.
- **Turn the shield.** Put Antimony immediately to the right of a shield whose back faces right. A clockwise turn places Antimony underneath the exposed back. Keep the crystal supported there for the next move.

The [obstacle cadence](product-requirements.md#mechanic-introduction-cadence) gives both [directional obstacles](mechanics.md#directional-obstacles) earlier lessons, so the clock tower can combine them with the new powers.

## Research

### Lessons from comparable games

| Game | Observed | Take for the game |
|---|---|---|
| Balatro | 22 tarot cards as one-use consumables that transform cards ([guide](https://insider-gaming.com/how-to-use-tarot-cards-in-balatro-all-tarot-cards-explained/)) | Players already read tarot as "one-shot transformation", which fits a trump that fires once and leaves. It also shows 22 distinct effects can be kept apart. |
| Fortune's Foundation (Zachtronics) | Tarot solitaire with the 22 Major the game as their own foundation, known for being hard ([PC Gamer](https://www.pcgamer.com/zachtronics-combined-tarot-with-solitaire-and-its-my-new-daily-jam/)) | The nearest thematic neighbour, and "tableau" is solitaire vocabulary. Make the difference obvious in store art. A short "reading" on clear suits the audience. |
| KAMI 2 | Moves-to-par "Perfect", a daily challenge, a puzzle builder; reviewers criticise paid hints ([App Store](https://apps.apple.com/us/app/id1133161444)) | Supports par as the designer's line plus an "under par" reward, free hints, and eventually a builder. |
| Good Sudoku | Generated puzzles with dialled difficulty; hints teach named techniques ([MacStories](https://www.macstories.net/reviews/game-day-good-sudoku/), [VICE](https://www.vice.com/en/article/good-sudoku-is-making-me-good-at-sudoku)) | Grade by *required technique*, not stroke count. Keep a technique list per chapter, and have hints name it. |
| Stephen's Sausage Roll | Few mechanics pushed very deep; critics split on whether that is too thin ([Game Informer](https://gameinformer.com/games/stephens_sausage_roll/b/pc/archive/2016/05/02/stephens-sausage-roll-game-informer-review)) | Fewer, deeper rules are more memorable and cheaper to make. The mark is the rule to push deepest. |
| The Witness | Rules taught by clusters of panels with no text; regions each have a rule set; late areas combine them ([Wikipedia](https://en.wikipedia.org/wiki/The_Witness_(2016_video_game))) | This matches chapter = region. Borrow the combination finale for the World's chapter. |
| Into the Breach | Enemies telegraph their attacks on the current board. [Game Developer](https://gamedeveloper.com/game-platforms/road-to-the-igf-subset-games-i-into-the-breach-i-) | Mark the current direction, targets and constraints so players can anticipate consequences. Reveal the settled board after commitment. |
| Hitman GO / Lara Croft GO | Enemies move one step per player move; each type has a distinct colour and pattern ([Wikipedia](https://en.wikipedia.org/wiki/Hitman_Go)) | Each moving type keeps one fixed behaviour, silhouette and colour. Never vary behaviour per level. |
| A Monster's Expedition | Mechanics taught subtly by layout; every system either removes friction or provides rest ([Game Developer](https://www.gamedeveloper.com/game-platforms/the-relaxing-open-world-puzzle-design-of-i-a-monster-s-expedition-i-)) | Name the rest boards. Let the album, map and vignettes be the rest. |
| Opus Magnum | Per-puzzle histograms of several scores drive long-tail replay ([community summary](https://biggieblog.com/tracking-the-global-opus-magnum-records/)) | Several small mastery axes beat one par medal: strokes, longest chain, a clear without firing a trump. |
| Toon Blast | A tap-to-collapse game that reached 3,000+ levels by recombining a fixed set of obstacles (2020 figures) ([GameRevolution](https://www.gamerevolution.com/guides/645245-how-many-levels-are-in-toon-blast-2020)) | Scale comes from recombining a stable vocabulary, not from adding rules. This supports releases that add no new rules. |

### Campaign precedents

| Reference | Observed design | Decision |
|---|---|---|
| Baba Is You | Rules are visible, movable objects. Rearranging them changes what objects can do and what counts as winning. Its developer describes more than 200 puzzles. [Developer listing](https://store.steampowered.com/app/736260/Baba_Is_You/) | Spend complexity on relationships players can see. Example: a shelf that holds a row for the Emperor later stops a Page. Keep the goal printed even when a fixture changes state. |
| Railbound | Main-route levels introduce rail decisions at a relaxed pace. Forks offer harder problems using switches, tunnels and timed barriers. [Developer listing](https://store.steampowered.com/app/1967510/Railbound/) | Give each chapter two mastery boards with approachable clears and par routes that reward several moves of foresight. |
| Deadly Rooms of Death (DROD) | Caravel describes five major campaigns, smaller themed releases, a level editor, user-made campaigns and compatibility with earlier holds. Its archives contain authored rooms from 2004 and releases from 2025. [Caravel guide](https://forum.caravelgames.com/site/guide) · [2004 archive](https://forum.caravelgames.com/holds.php?arch=Doom) · [2025 archive](https://forum.caravelgames.com/holds.php?arch=Xindaris) | This is a concrete precedent for decades of authored puzzle material. Build an internal editor first, preserve older room versions and invite a guest designer to make a complete short campaign before considering public submissions. |
| Candy Crush Soda Saga | King’s community team publishes a recurring level-release bulletin, groups additions into episodes and describes weekly updates across platforms. [King’s release bulletin](https://community.king.com/en/candy-crush-soda-saga/discussion/285846/what-is-the-latest-level-in-candy-crush-soda-saga) | An episode can be the unit of writing, QA, translation and release. Estimate capacity from completed batches. One studio’s cadence gives us no basis for promising weekly releases from this team. |
| Monument Valley 3 | The publisher describes a character journey, a growing village, hidden puzzles, and a further chapter-based adventure. Its mobile offer includes free opening chapters and a permanent unlock. [Developer’s mobile listing](https://play.google.com/store/apps/details?id=com.ustwogames.mv3) | Let the campaign remember what the player repaired. A later chapter can revisit the same bridge during a flood. A paid volume can tell a complete new story with the tools players already understand. |

### Pacing new mechanics

Widen the gap between introductions as more mechanics can interact. Count the combinations that change what happens on the board.

These precedents show structures that work. They don't establish this game's retention, difficulty or willingness to pay.
