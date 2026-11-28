# Design notes

Observations, principles and research behind the [requirements](product-requirements.md) and [mechanics](mechanics.md). Nothing here is a rule.

## Why the backbone changed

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
| Squares and rectangles | One rule for both, from 001 |
| Trace value | The sum of ranks, from 001 |
| An unaimed total above the limit | Leave the remainder |
| Rank limit | Three for the Fool, Five from the Magician, later raises to follow |
| Requests | The packed card is delivered |
| Covered targets | Score their own suit, always |
| Diamonds | Suit or rank |
| Cards in hand | Replaced by trumps on the board |
| Trumps | Wild in traces and corners. They fire whenever a stroke clears them, including when covered. |
| Link | Moves from the Fool to the Lovers. The Fool becomes the Excuse. |
| Feeding and the Empress's values | Dropped. Packing covers feeding. |
| Card loans, charges, spreads, certificates | Dropped with the hand |
| Later level briefs | Replaced by [chapter sheets](campaign.md#chapter-sheets) |

## Open questions

1. **Dead pairs.** Under the limit of Three, 19% to 36% of pairs only swap or change nothing, depending on the rank mix. Swapping moves a high card sideways, which may be a useful trick or a frustration. If it frustrates, deal more Aces before changing the rule.
2. **Too many Threes.** Packing never removes value, so Threes gather on a board with little aiming. Rank shapes and rank diamonds answer them. Watch the rank mix after twenty strokes.
3. **Two marks to read.** Can players see rank corners as quickly as suit corners?
4. **Wild trumps.** Wilds ease the board. Is one trump in forty arrivals rare enough?
5. **Covered trumps.** Firing when covered makes large shapes set trumps off. Do players feel that as a payoff or an accident?
6. **Rank limit by chapter.** Does the rise to Five at 026 surprise players who learned Three?
7. **Beyond Five.** Can Seven or Ten emblems be read at thumb size?
8. **Rite and Bargain**, and **Reap and the rank diamond**: are they different enough?

## Earlier playtest findings that still apply

- Lower rows feel stranded when arrivals ignore the settled position. Refill should keep useful matches low on the board.
- Presses near a tile's edge can be read as a corner or a side. Keep both readings until the outline closes, and test both directions.
- Showing the resulting board before release reveals the fall. Preview the stroke, its cards and its trump effects only.
- Charging a target and a lasting effect are different payoffs. Show each in its own way.

## Principles for deeper levels

1. **Reveal an implication.** Write down the misbelief a level overturns. If it overturns nothing, it is a lesson or a rest.
2. **Declare the cast.** Know which cards serve which plans.
3. **Declare the pressure.** Scarcity, a moving or fading target, or the move limit.
4. **Delay the failure.** On Hard levels the wrong choice looks fine for at least two strokes.
5. **Ask where or when.** A trump is interesting when firing it in two places gives two results.

| Pattern | The decision |
|---|---|
| Two jobs, one stroke | Clear an area, feed a target and drop a trump |
| Sculpt the fall | Choose a trace's shape to bring two cards level |
| Leave the right ones | Choose which cards stay as partners or corners |
| Arrive from behind | Route the trace so its last segment faces the target |
| Make the exact card | Choose which cards add to the request |
| Suit or rank | The same corners could serve a suit plan or a rank plan |
| Spend or save | Use a trump as a wild card now, or for its power later |
| Swap across | Trade two cards' places by tracing them |

## Research

### Lessons from comparable games

| Game | Observed | Take for the game |
|---|---|---|
| Two Dots | A closed loop clears every dot of that colour ([help centre](https://dots.helpshift.com/hc/en/3-two-dots/faq/368-how-do-i-play-two-dots), [Wikipedia](https://en.wikipedia.org/wiki/Two_Dots_(video_game))) | Players of tracing games *expect* shape to matter. Suit-or-rank shapes answer that from 001. |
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
| Two Dots | Its map identifies designer-selected Hard and Ultra-Hard levels before entry. [Official difficulty guide](https://dots.helpshift.com/hc/en/3-two-dots/faq/380-what-does-the-fire-on-the-level-nodes-mean/) | Display the tier on the map. Separate *designer intent* in the level notes from the published rating, which comes from human tests. The help page establishes the labels; it supplies no thresholds for our players. |
| Deadly Rooms of Death (DROD) | Caravel describes five major campaigns, smaller themed releases, a level editor, user-made campaigns and compatibility with earlier holds. Its archives contain authored rooms from 2004 and releases from 2025. [Caravel guide](https://forum.caravelgames.com/site/guide) · [2004 archive](https://forum.caravelgames.com/holds.php?arch=Doom) · [2025 archive](https://forum.caravelgames.com/holds.php?arch=Xindaris) | This is a concrete precedent for decades of authored puzzle material. Build an internal editor first, preserve older room versions and invite a guest designer to make a complete short campaign before considering public submissions. |
| Candy Crush Soda Saga | King’s community team publishes a recurring level-release bulletin, groups additions into episodes and describes weekly updates across platforms. [King’s release bulletin](https://community.king.com/en/candy-crush-soda-saga/discussion/285846/what-is-the-latest-level-in-candy-crush-soda-saga) | An episode can be the unit of writing, QA, translation and release. Estimate capacity from completed batches. One studio’s cadence gives us no basis for promising weekly releases from this team. |
| Monument Valley 3 | The publisher describes a character journey, a growing village, hidden puzzles, and a further chapter-based adventure. Its mobile offer includes free opening chapters and a permanent unlock. [Developer’s mobile listing](https://play.google.com/store/apps/details?id=com.ustwogames.mv3) | Let the campaign remember what the player repaired. A later chapter can revisit the same bridge during a flood. A paid volume can tell a complete new story with the tools players already understand. |

### Pacing new mechanics

Two Dots introduced a new obstacle about every twenty levels at launch, matched to the current world ([Gamezebo](https://www.gamezebo.com/reviews/twodots-review-brother-can-you-spare-a-dot/), [Game Developer](https://gamedeveloper.com/business/two-dots-too-charming)). Later spacing wasn't found level by level. Gaps can widen because each new thing can combine with everything before it. Most pairs change nothing about each other, so count the ones that do.

These precedents show structures that work. They don't establish this game's retention, difficulty or willingness to pay.
