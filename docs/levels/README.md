# Level notes

Every level, shipped or planned, uses the same entry. Each chapter has one file. [The Fool](00-the-fool.md) · [The Magician](01-the-magician.md) · [The Popess](02-the-popess.md) · [The Empress](03-the-empress.md) · [The Emperor](04-the-emperor.md) · [Later chapter sheets](../campaign.md#chapter-sheets)

## Where things live

| Information | Home |
|---|---|
| Board, supply, goals, moves, par, guide | [Element campaign](../../assets/puzzles/elements.json), [marker archive](../../assets/puzzles/fool.json) and [ranked playtest](../../assets/puzzles/marks.json) |
| Titles, goals, hints | [Locale files](../../lib/l10n/) |
| Clears, recoveries and losses | [Fool replays](../../test/element_replays.dart), [Magician replays](../../test/magician_replays.dart), [archive replays](../../test/archivist_replays.dart), [orchard replays](../../test/orchard_replays.dart), [marker replays](../../test/campaign_replays.dart), [calibration](../../test/campaign_calibration.dart), and [ranked replays](../../test/marks_replays.dart) |
| What the level is for | The chapter file here |
| Rules | [Mechanics](../mechanics.md) and [trumps](../trumps.md) |

Don't copy catalog numbers into these notes. A note says what a level asks of the player and why it exists.

## Playable campaign calibration

Whenever you add a playable board, run `bin/test test/element_play_calibration_test.dart` to generate `build/element-difficulty.md` and `build/element-calibration-candidate.json`. The report shows both player profiles, authored and estimated move budgets and par, observed difficulty, and findings for each board. Use the holdout and play observations to review a design change, then review the candidate baseline before updating the affected rows. [Calibration rules](../product-requirements.md#level-validation) · [Checker](../../test/element_play_calibration_test.dart)

### Shared refill and difficulty spacing

Levels 024, 035, 049, 054, 067, 075, 083, 088, 097, 104, 109 and 117 retain the two higher difficulty tiers. At least four Normal levels separate them. The campaign uses a shared refill and short-move check. Levels 017 and 095 use its staged refill settings. The calibration report has the current budgets and replay counts. The previous pass raised move allowances and reduced suit quotas on 012–015. It lowered Salt quotas on 052, 068, 074 and 091 and reduced wall durability on 068 and 091. The latest broad pass reduced move limits on 060, 061, 083 and 094 and raised quotas on 20 boards. No board is flagged below its clear-rate band in both simulated cohorts. The only remaining above-band exception is 016, which clears in 87.1% of average-player attempts and 57.8% of learner attempts. [Refill rules](../mechanics.md#playable-fool-prologue) · [Difficulty targets](../product-requirements.md#challenge-hints-and-fairness)

On the development Mac, 6,196 AOT Dart turns per variant produced 95th-percentile times of 0.08 ms for denser refills alone, 0.22 ms with a one-move check, and 1.14 ms when projecting three candidate branches a second move ahead. The timing covers move resolution in the engine. The playable engine uses the one-move check.

### Earlier score-aware calibration

All 120 boards met their individual clear-rate bands in the previous score-aware cohorts. Those players evaluated resolved cascades when choosing among sampled moves. The onboarding sample used the narrower scan. The remaining levels used the wider scan.

| Difficulty | Attempts per cohort | Calibration clears | Verification clears |
|---|---:|---:|---:|
| Onboarding 001–011 | 2,816 | 2,816 (100.0%) | 2,816 (100.0%) |
| Normal from 012 | 38,912 | 29,475 (75.7%) | 29,385 (75.5%) |
| Hard | 13,312 | 6,668 (50.1%) | 6,772 (50.9%) |
| Extra Hard | 3,584 | 895 (25.0%) | 885 (24.7%) |

Across 17,280 simulated attempts at 001–015, the longest run of turns with zero Aces of an unfinished suit fell from ten turns to one. The earlier refills left a suit absent for consecutive turns on 008 and 011–015. The Bank Path cleared in 387 of 512 calibration attempts and 398 of 512 verification attempts after the supply and quota revision.

### Earlier held-out playtest simulation

Before shape absorption, the same simulated players tried two revisions of the deals with decision seeds starting at 30000, held apart from the calibration and verification cohorts. The onboarding sample uses beginners. Later rows use limited-scan players who look for diamonds on one in four free turns and sometimes choose a weaker move. Each attempt starts with an empty reserve. [Player profiles and acceptance bands](../product-requirements.md#level-validation)

| Difficulty | Levels | Attempts per revision | Previous clears | Revised clears |
|---|---:|---:|---:|---:|
| Onboarding 001–011 | 11 | 2,816 | 2,816 (100.0%) | 2,816 (100.0%) |
| Normal from 012 | 76 | 38,912 | 22,087 (56.8%) | 28,993 (74.5%) |
| Hard | 26 | 13,312 | 4,777 (35.9%) | 6,684 (50.2%) |
| Extra Hard | 7 | 3,584 | 519 (14.5%) | 874 (24.4%) |

All 120 boards met their individual targets in both standard cohorts. In the additional sample above, 115 stayed inside their bands. Four Normal boards fell below the 70% lower bound. They were 029 (69.3%), 060 (68.9%), 094 (68.6%) and 111 (69.3%). Level 101 reached 80.1%. These five are the first candidates for unaided playtests.

On 012–015, the share of free turns offering a diamond of an unfinished suit rose from 7.0% to 16.7%. Across later Normal levels, players who passed up visible goal progress at least once cleared 55.3% of the previous deals and 73.5% of the revised deals. Every Normal board also cleared without a free-play diamond. The per-board calibration report records misses, diamond availability, moves and stars. Unaided human first attempts remain unmeasured. [Campaign checks](../../test/element_campaign_test.dart)

The Scenic touch replays cleared 001–120 on the background iPhone 18 Pro simulator running iOS 27.0. They exercised level previews, board gestures, progress and the return to the path. The host suite also exercised the campaign at Android phone dimensions.

## Winning move orders

All 120 playable levels cleared after a different scoring or setup stroke at each of the 1,200 free decisions on their reference clears. On 99 levels, two independent scoring strokes could trade places on the first free turn. The other 21 offered a winning opening choice and a scoring pair that could trade places later. On 111, for example, tracing D3–E3 and tapping the Two at C2 led to a clear in 19 paid moves. Tapping the Two first led to a clear in 20. All 120 levels also had a pair of goals the player could finish in either order. On 005 the lesson leaves Cups one short, but the player can still finish Coins first.

Run `bin/test test/element_move_orders_test.dart` to generate `build/element-move-orders.md`. It records complete replays for both stroke orders and both goal orders, with paid move counts for the stroke swaps. [Level validation](../product-requirements.md#level-validation)

## Entry

| Field | Question |
|---|---|
| **Level and title** | Its number, name and story goal |
| **State** | *Brief*, *authored*, *shipped*, or *recheck* when a rule change affects it |
| **Role** | Debut, practice, combination, reprise, twist, rest, hard or encounter |
| **Debut** | The one new thing, or none. It must match the [schedule](../campaign.md#schedule). |
| **Goals** | Each target, its suit, goal or requests, power and movement |
| **Supply** | Suits, ranks and trumps dealt, and whether it is guided or measured |
| **Decision** | What the player chooses between, and what each choice costs |
| **Payoff** | The stroke that does two jobs or completes a visible chain |
| **Losing line** | A reasonable mistake that can lose the level |
| **Recovery** | What a weak move costs and how to come back |

Chapter files show level, title, role, goals and decision in a table. Add the remaining fields under the table when a level is authored.

## Making a level

1. **Start from the decision.** Choose one thing to manage: a changing suit request, a jump to line up, a corner to finish, a trump to lower, a moving target to meet.
2. **Place the goals and a few cards around it.** Building backward from a satisfying fall works well.
3. **Set the lanes.** Check how many cards can enter each target, and from how far. Use goals that are multiples of five.
4. **Set the suit and rank mix.** [Choosing a rank mix](../mechanics.md#choosing-a-rank-mix)
5. **Make at least two approaches work.** Aim for three on ordinary levels. Approaches differ in the target, resource, fall or power they use.
6. **Play a weak move and carry on.** Keep a recovery within the limit.
7. **Validate it.** [Level validation](../product-requirements.md#level-validation)
