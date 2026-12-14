# Level notes

Every level, shipped or planned, uses the same entry. Each chapter has one file. [The Fool](00-the-fool.md) · [The Magician](01-the-magician.md) · [The Popess](02-the-popess.md) · [The Empress](03-the-empress.md) · [The Emperor](04-the-emperor.md) · [The Pope](05-the-pope.md) · [Later chapter sheets](../campaign.md#chapter-sheets)

## Where things live

| Information | Home |
|---|---|
| Board, supply, goals, moves, par, guide | [Element campaign](../../assets/puzzles/elements.json), [marker archive](../../assets/puzzles/fool.json) and [ranked playtest](../../assets/puzzles/marks.json) |
| Titles, goals, hints | [Locale files](../../lib/l10n/) |
| Clears, recoveries and losses | [Fool replays](../../test/element_replays.dart), [Magician replays](../../test/magician_replays.dart), [archive replays](../../test/archivist_replays.dart), [orchard replays](../../test/orchard_replays.dart), [bridge replays](../../test/bridge_replays.dart), [foundry replays](../../test/foundry_replays.dart), [marker replays](../../test/campaign_replays.dart), [calibration](../../test/campaign_calibration.dart), and [ranked replays](../../test/marks_replays.dart) |
| What the level is for | The chapter file here |
| Rules | [Mechanics](../mechanics.md) and [trumps](../trumps.md) |

Don't copy catalog numbers into these notes. A note says what a level asks of the player and why it exists.

## Playable campaign calibration

Whenever you add a playable board, run `bin/test test/element_play_calibration_test.dart` to generate `build/element-difficulty.md` and `build/element-calibration-candidate.json`. The report shows both player profiles, authored and estimated move budgets and par, observed difficulty, and findings for each board. Use the holdout and play observations to review a design change, then review the candidate baseline before updating the affected rows. [Calibration rules](../product-requirements.md#level-validation) · [Checker](../../test/element_play_calibration_test.dart)

### Element hits on outlines

A shape can reach elements along an edge as well as in the interior. This changed the fall and the next available strokes. All 105 boards from 016 through 120 were replayed and recalibrated. On 88 boards, move limits, par or Salt goals changed. Where a shorter limit alone left a board too easy, the revised quota asks for more grains. The opening, seed, supply schedule, guides, other goals and assigned tiers are unchanged. The staged deals still cap the total stock across all cascades.

Each chapter records the paid moves for its reference, alternate, recovery and last-move wins, the missed scoring chance, the shortfall on loss and the costs of using and saving trumps. The replay files also keep both goal orders. On 105, for example, taking Iron before Sulfur costs 12 strokes. Taking Sulfur first costs 22. [Bridge routes](../../test/bridge_replays.dart)

The Scenic touch replay passed on levels 001–120 in the 393 × 852 Android widget test and on the iPhone 18 Pro simulator. It checks the preview, gestures, progress and return to the path. After interruptions during the combined iOS run, levels 001–050 and 076–100 passed in separate runs. Android coverage was limited to the widget test.

Each average-player figure combines two cohorts of 256 attempts per board. Every affected board falls within five percentage points of its assigned target. These are simulations. Human first attempts remain unmeasured.

| Tier | Boards | Mean clear rate | Range |
|---|---:|---:|---:|
| Normal | 93 | 80.9% | 75.6–85.0% |
| Hard | 5 | 51.5% | 49.8–54.7% |
| Extra Hard | 7 | 24.7% | 21.7–27.7% |

The learner profile still calls for playtests on 016, 018, 021, 022, 024, 043, 053, 071, 073 and 081. Watch whether players notice grains on outline edges and choose to soften them before the final hit. The learner clear rate drops by more than 25 points on 012, 024, 053, 067, 081, 083, 086, 088 and 097. On 027, 055 and 097 the suggested budgets missed their holdout targets, so retain the measured budgets in the catalog. [Reviewed cohorts](../../test/element_calibration_baseline.json)

The [foundry playtest](05-the-pope.md) extends the same spacing through 140. Hard deals at 124 and 138 flank an Extra Hard deal at 129. The foundry introduces no new tier or result condition.

### Earlier shared refill and difficulty spacing

Levels 024, 035, 049, 054, 067, 075, 083, 088, 097, 104, 109 and 117 retain the two higher difficulty tiers. At least four Normal levels separate them. The campaign uses a shared refill and short-move check. Levels 017 and 095 use its staged refill settings. The calibration report has the current budgets and replay counts. The December 2026 pass followed the per-touch Mercury rule, longer noticed traces and the pace rescue. It raised most quotas from 012, about 1.5 to 3 times on many boards, set limits of 26 on 052, 068, 091, 107 and 120, and set each par from the candidate. Every board now sits inside its tier band: Normal boards average 80.5% (76–84%), Hard boards 52%, and Extra Hard boards 25%. Learner rates are reviewed findings on 012, 016, 024, 067, 073, 083, 088 and 097. [Refill rules](../mechanics.md#playable-fool-prologue) · [Difficulty targets](../product-requirements.md#challenge-hints-and-fairness)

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

Across the 120 reference clears, each of the 1,466 free decisions had a different scoring or setup stroke that still led to a win. Every level also had two independent scoring strokes that could trade places and two goals that could be finished in either order. On 111, for example, tracing D3–E3 and tapping the Two at C2 led to a clear in 23 paid moves. Tapping the Two first led to a clear in 18.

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
