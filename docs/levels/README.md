# Level notes

Every level, shipped or planned, uses the same entry. Each chapter has one file. [The Fool](00-the-fool.md) · [The Magician](01-the-magician.md) · [The Popess](02-the-popess.md) · [The Empress](03-the-empress.md) · [The Emperor](04-the-emperor.md) · [The Pope](05-the-pope.md) · [The Lovers](06-the-lovers.md) · [Later chapter sheets](../campaign.md#chapter-sheets)

## Where things live

| Information | Home |
|---|---|
| Board, supply, goals, moves, guide | [Element campaign](../../assets/puzzles/elements.json), [marker archive](../../assets/puzzles/fool.json) and [ranked playtest](../../assets/puzzles/marks.json) |
| Titles, goals, hints | [Locale files](../../lib/l10n/) |
| Clears, recoveries and losses | [Fool replays](../../test/element_replays.dart), [Magician replays](../../test/magician_replays.dart), [archive replays](../../test/archivist_replays.dart), [orchard replays](../../test/orchard_replays.dart), [bridge replays](../../test/bridge_replays.dart), [foundry replays](../../test/foundry_replays.dart), [Lovers replays](../../test/lovers_replays.dart), [marker replays](../../test/campaign_replays.dart), [calibration](../../test/campaign_calibration.dart), and [ranked replays](../../test/marks_replays.dart) |
| What the level is for | The chapter file here |
| Rules | [Mechanics](../mechanics.md) and [trumps](../trumps.md) |

Don't copy catalog numbers into these notes. A note says what a level asks of the player and why it exists.

## Playable campaign calibration

Whenever you add a playable board, run `bin/test test/element_play_calibration_test.dart` to generate `build/element-difficulty.md` and `build/element-calibration-candidate.json`. The report shows both player profiles, authored and estimated move budgets, observed difficulty, star ratings, short wins and findings for each board. Use the holdout and play observations to review a design change, then review the candidate baseline before updating the affected rows. [Calibration rules](../product-requirements.md#level-validation) · [Checker](../../test/element_play_calibration_test.dart)

The [experimental calibration review](../product-requirements.md#experimental-calibration-review) covers blind players, adaptive refills and returns after an absence. These comparisons run separately from the baseline check.

### Reviewed baseline for 001–160

The [baseline](../../test/element_calibration_baseline.json) records both profiles for every [element deal](../../assets/puzzles/elements.json). Group the deals by their authored difficulty and use the profile that sets each budget. Each level contributes two cohorts of 256 attempts. Multiply its recorded clear rate by 512 and sum the wins in each group.

| Levels and tier | Profile | Deals | Simulated wins / attempts | Clear rate |
|---|---|---:|---:|---:|
| 001–011 · onboarding | Learner | 11 | 5,631 / 5,632 | 99.98% |
| 012–160 · Normal | Average | 130 | 52,607 / 66,560 | 79.0% |
| 012–160 · Hard | Average | 10 | 2,784 / 5,120 | 54.4% |
| 012–160 · Extra Hard | Average | 9 | 1,221 / 4,608 | 26.5% |

The learner profile cleared 511 of 512 attempts on the guided Salt lesson at 011 and 320 on the first independent board at 012. The move to independent Salt and rank goals reduced learner clears on 013 and 015 to 51.4% and 49.4%. At 016 the Cups diamond demonstrates [Purification](../mechanics.md#playable-fool-prologue) on three grains, followed by a blank fill and a cascade.

The figures use the same rules across all seven chapters. The seven [replay files](#where-things-live) contain 1,456 routes, including a clear, an alternate, a recovery and a loss for every deal. Chapter tables give the individual routes. See [The Two Banks](06-the-lovers.md#calibration) for the river deals.

## Earlier campaign studies

Each study describes the boards, rules and artwork at the time. References to Scenic, Minimal and Abstract identify historical runs. Current builds use the [engraved deck](../deck-reference.md#engraved-deck).

### Move budgets and ratings through 140

The Normal target from 012 fell from 80% to 75%. Of the 114 Normal boards in this range, 28 lost one move, 40 lost two, 15 lost three and two lost four. At the 24-move minimum, 012–015 ask for more suit progress, 017 and 030 ask for more Salt and 092 asks for one more Two. The other 22 Normal boards keep their goals and move limits. Onboarding, Hard and Extra Hard retain their goals, limits and clear targets. All boards use the [remaining-move rule](../mechanics.md#playable-fool-prologue).

Across both cohorts the average profile cleared 44,146 of 58,368 Normal attempts from 012 (75.6%). Of 114 boards, 113 landed in the 70–80% band. On 012 the average profile cleared 410 of 512 (80.08%). The two samples were 202 and 208 wins out of 256. The learner profile dropped from 512 of 512 on 011 to 331 of 512 on 012 (64.6%). Keep this transition under review in human playtests. Further increases to the Sword goal risk widening that gap. The board already uses the minimum move limit.

The learner profile also cleared 240 of 512 on 017 and 254 of 512 on 018. In the average profile’s holdout, 62 of the 63 losses on 017 left Salt unfinished. On 018, 41 of 63 losses left Threes unfinished. These simulations identify counters to watch when players first meet the new Salt deals.

The [calibration report](../../test/element_play_calibration_test.dart) counts these ratings among wins on the second set of decision seeds. The rates describe simulated play. The move budget alone sets each star cutoff.

| Boards and profile | Wins / attempts | Three stars | Two stars | One star |
|---|---:|---:|---:|---:|
| 001–011 · learner | 2,816 / 2,816 | 98.5% | 1.3% | 0.2% |
| Normal from 012 · average | 22,396 / 29,184 | 43.8% | 24.1% | 32.1% |
| Hard · average | 923 / 1,792 | 28.8% | 22.8% | 48.4% |
| Extra Hard · average | 542 / 2,048 | 28.6% | 21.2% | 50.2% |

The [replay checks](../../test/element_campaign_test.dart) cover 1,240 routes. The [move-order checks](../../test/element_move_orders_test.dart) found winning alternatives at all 1,101 free decisions on the 140 reference clears. Each board has a verified three-star route.

The [touch replay](../../test/element_touch_replay.dart) passed on all 140 boards in English with the Scenic deck at 393 × 852 Android widget dimensions. This run did not cover native devices or other decks. It checks one star for the 20-move Drawbridge clear and for last-move wins on 044 and 046. It checks two stars for the eleven-move route on 109 and three for the Fool route on 021.

### Salt in the same gaps

On 022, play `A2 E2 E4 A4 A2;G4 F4 F3;G1 F1 F2;F2 F1`. Both F1 and F2 receive Salt on moves two and three. G1 receives a Sword on move three. The [refill check](../../test/element_campaign_test.dart) verifies that both gaps change on move four. The Scenic Flutter widget test at 393 × 852 showed a Coin at F1 and a Sword at F2. On 019, play `A2 E2 E5 A5 A2;G4 G3 F3;C1 G1 G4 C4 C1`. The first cascade and the second move both send Salt to F1. The third move offers 15 fresh gaps. The Scenic touch replay showed the grain at D3, a Coin at F1 and the blank still at C2.

The [supply experiment](../mechanics.md#playable-fool-prologue) used the campaign at `2ea9d1d`, before the revisions to 021 and 025. It kept openings, quotas, budgets and seeds fixed. Across the nine standard Salt deals from 016 through 025, the average player cleared 3,370 of 4,608 attempts with the two-move limit alone. Randomly distributing ordinary Salt among all eligible incoming gaps reduced clears to 3,011. Moving grains only between cells with the same number of adjacent grains gave 3,042 clears. Redirecting only blocked grains gave 3,373. The comparison used both calibration cohorts and excluded the staged supply on 017.

Across 123 standard Salt deals, redirecting blocked grains produced four fewer average-player clears in 62,976 attempts than the two-move limit alone. The largest shifts were seven more clears on 096 and seven fewer on 107, each out of 512. The mean absolute change per board was 0.27 percentage points.

In a separate check across those deals, 81 of 1,968 attempts redirected at least one grain. Of 84 redirected grains, 69 had multiple possible destinations. This sample used the average profile with decision seeds 10000–10015 and stopped at the authored limit or a win.

### Earlier refill streaks

The [supply rules](../mechanics.md#playable-fool-prologue) keep the guided moves, board layouts and refill seeds fixed. In 64 simulated attempts per level, 7,549 of 8,960 attempts previously had a run of at least five identical Aces in one column. The longest run was 29. Another measure counted moves where every arrival matched. Three consecutive moves with the same uniform refill occurred in 126 attempts. With the limits in place neither pattern appeared in the sample. The longest column run was four, and the longest sequence of uniform refills was two moves. The comparison used learner decisions through 020 and average decisions thereafter, with seeds 0–31 and 10000–10031. Each run began with an empty reserve. These counts measure the dealt pieces, including arrivals before Mercury spreads.

The recalibration changed 18 move limits and adjusted the supply on nine boards. On 030 the Sulfur goal rose from six to seven. On 113 the Salt goal fell from eight to five. The other goals stayed fixed. On 107 the first trial cleared in 64.8% of average attempts. More frequent Salt brought it back to 76.6%.

Both cohorts combined gave 79.9% average-player clears on Normal from 012, 50.3% on Hard and 24.8% on Extra Hard. The corresponding rates before the refill limits were 80.4%, 51.2% and 26.4%. Each level finished within its tier’s band across the two cohorts combined.

### Earlier Fool shuffle results

The ten deals with a scheduled Fool kept their openings, supply seeds, goals and move limits. The [calibration](../../test/element_play_calibration_test.dart) found no regressions against the previous baseline across 140 levels. On 021 the average profile cleared 419 of 512 attempts, up from 391. The learner profile cleared 237, down from 262. From 021 the average profile sets the budget. Human first attempts remain unmeasured.

The [move-order checks](../../test/element_move_orders_test.dart) found winning alternatives at all five free decisions on 021’s reference route. The English Scenic iPad simulator replay checked the launch, the guided tap and the Salt diamond. The [touch replay](../../test/element_board_ui_test.dart) cleared all 140 levels in English Scenic at 393 × 852 Android widget dimensions. [Opening choices and replay counts](00-the-fool.md#power-choices)

### Building requested ranks

The [campaign](../../assets/puzzles/elements.json) revision raised starting quotas on 117 boards. All 140 playable deals pass the [minimum quota checks](../../test/element_campaign_test.dart). The [archive check](../../test/fool_deal_test.dart) includes the revised Drawbridge. The rank supply change affects 016–140. Move limits changed on 113 boards. All tiers, seeds and board dimensions stayed the same.

The [card checks](../../test/element_campaign_test.dart) inspect the arrivals before each blast and after the final fall on saved routes. The [move-order checks](../../test/element_move_orders_test.dart) exercise alternatives after the compulsory strokes. The [English Scenic touch replay](../../test/element_touch_replay.dart) covered all 140 levels at 393 × 852 Android widget dimensions. A separate iOS simulator run played the five-goal deal on 042 through to the win screen.

The two cohorts together give 512 simulated attempts per profile per level. From 012, the average player cleared 80.3% on the 114 Normal boards, 51.1% on the seven Hard boards and 26.4% on the eight Extra Hard boards. The combined estimates on 030, 088 and 098 were above their target bands. Those on 107 and 113 were below. None failed the two-cohort interval check. Before fitting level-specific cutoffs, the saved six-move clear on 049 earned three stars, though no average-player holdout win did.

The [simulated player](../../test/element_play_calibration.dart) can notice a matching fill when paying attention to a rank. To measure how much this matters, the comparison below repeats the same seeds on the same deals using the earlier random sample of card actions. Each figure counts average-player wins out of 512. Long builds are the main risk to check with human players.

| Level | Matching fill in view when focused | Random card actions |
|---|---:|---:|
| 042 | 428 | 407 |
| 086 | 421 | 224 |
| 127 | 393 | 197 |
| 140 | 429 | 151 |

The results below describe earlier versions of the deals.

### Earlier board size revision

The [move-order checks](../../test/element_move_orders_test.dart) found winning alternatives on all four free reference turns in 005 and 010 and all six in 050. Each supports a pair of independent scoring strokes in either order and opposite goal completion orders. Both simulated profiles cleared all 512 attempts on each of the two opening boards. On 050 the average profile cleared 226 of 256 calibration attempts and 213 of 256 holdout attempts. The combined 85.7% was just above the Normal band. The holdout was within it and the recommended limit matched the existing one. These are simulated results.

On the iPhone 17e test simulator (iOS 27.0), touch replays cleared 005, 010 and 050 and the three resized archive boards in English Scenic mode and returned to the path. The full playable campaign also passed the [Android widget replay](../../test/element_board_ui_test.dart) at 393 × 852.

### Element shapes and ordinary blanks

The [shape fill](../mechanics.md#playable-fool-prologue) revision keeps every quota, guide stroke and refill seed. The Salt lesson on 016 now includes an edge blank. Four Normal levels initially cleared slightly above 85% across the two average-player cohorts. Swapping two opening pips on 052 and 131 or trimming one move on 057 and 085 kept the reference clears and brought all four back into range.

| Level | Change | Average wins with the new rule before adjustment | Average wins after adjustment | Learner wins after adjustment |
|---|---|---:|---:|---:|
| 016 | Blank at E4 | 410 | 412 | 288 |
| 052 | Exchange E3 and F6 | 438 | 431 | 333 |
| 057 | One fewer move | 438 | 432 | 337 |
| 085 | One fewer move | 437 | 419 | 308 |
| 131 | Exchange G5 and G6 | 436 | 432 | 354 |

Each count is out of 512 simulated attempts. All 140 boards met their applicable target across both cohorts combined. The 114 Normal boards from 012 averaged 81.6% wins, the seven Hard boards 52.5% and the eight Extra Hard boards 26.8%. On 131 exchanging G5 and G6 preserved more learner wins than exchanging D7 and F4, which gave 321 learner wins and 434 average-player wins. Human first attempts remain unmeasured.

All 1,237 saved routes reached their recorded outcomes. The [move-order checks](../../test/element_move_orders_test.dart) verified alternate winning moves, independent scoring strokes in both orders and opposite goal orders where applicable. On 016 the Salt trace at F5–G5–H5–H4 followed by tapping the new Two at E4 led to a 17-move clear. Playing the Two first led to a 14-move clear.

The English Scenic [touch replay](../../test/element_touch_replay.dart) checked the preview, gestures, progress, result and return to the path on 001–140 at 393 × 852 Android widget dimensions. On a background iPhone simulator running iOS 27.0, the same checks passed for 016, 024, 052, 057, 085, 123 and 131 across several runs. After the final G5–G6 swap on 131, the iPhone replay repeated 123 and 131, and the widget replay repeated 085 and 131. Physical devices and the Android runtime were not tested.

### Divided attention and smaller goals

The calibration covers all 140 boards. Targets changed on 130. The 73 boards with Salt and four or five goals now ask for seven to ten grains apiece. Every counter on those boards is at most ten. On 010 the four suit goals also fell to nine or ten each. Two pips trade places on 010 and on 139. The refill seeds changed on 018, 024 and 067. Compulsory guides and difficulty tiers stayed fixed. The optional reserve example on 041 leaves the wall available for the placement lesson. [Refill rules](../mechanics.md#playable-fool-prologue)

To check visible Salt, replay the 73 crowded Salt boards on both revisions using the average-player profile and decision seeds 61500–61531. Count all grains, including hardened ones, before each free decision. Mean stock fell from 8.08 grains across 45,546 decisions to 4.43 across 38,496. On 140 it fell from 14.14 to 3.20.

The [profiles](../../test/element_play_calibration.dart) split their attention while several counters are open. Both start with an empty reserve. Each win rate below combines two cohorts of 256 simulated attempts per board. Every learner attempt on 001–011 cleared. All 129 subsequent boards finished within five percentage points of their assigned win rate. Human first attempts remain unmeasured.

| Tier from 012 | Boards | Average-player wins | Learner wins | Three stars among average-player holdout wins |
|---|---:|---:|---:|---:|
| Normal | 114 | 81.5% | 57.2% | 7,880 / 24,058 (32.8%) |
| Hard | 7 | 52.3% | 23.8% | 133 / 972 (13.7%) |
| Extra Hard | 8 | 26.8% | 9.7% | 60 / 563 (10.7%) |

Each reference clear earned three stars under the previous remaining-move rule. The tier targets measure wins of any rating. Across the 140 average-player holdouts, 69 of 28,409 wins took four paid moves or fewer. On 010, 024 and 139 those counts fell from 48, 16 and 33 in the first small-quota pass to 3, 7 and 0 with the revised deals. The [foundry results](05-the-pope.md#earlier-playtest-checks) cover 129 and 140.

Learner results influence balance through 020. From 021, the [reviewed baseline](../../test/element_calibration_baseline.json) retains the learner scores for comparison. From 012 we compare average-player wins with the tier targets. The five later boards previously flagged for learner drops (024, 067, 083, 088 and 097) kept their deals.

On 012, reducing both suit goals softened the transition from onboarding. On 018, a smaller Salt goal and a different refill sequence raised learner wins at the same average-player win rate. On 020, a smaller goal and less frequent Salt helped both profiles. All three kept their 24 moves. The paired counts below use the same 512 decision seeds per profile before and after the changes.

| Level | Learner wins before → after | Average-player wins before → after | Median paid moves on average-player wins | Three stars among average-player wins |
|---|---:|---:|---:|---:|
| 012 | 359 → 392 | 411 → 435 | 19 | 14 / 435 |
| 018 | 246 → 275 | 431 → 431 | 12 | 239 / 431 |
| 020 | 229 → 289 | 421 → 428 | 14 | 181 / 428 |

In these cohorts, one average-player win on 018 took four moves. No wins on 012 or 020 took four or fewer. [Saved routes](00-the-fool.md#replay-evidence)

A separate check used decision seeds 78000–78499. Learner wins rose from 334 to 394 on 012, 248 to 288 on 018 and 256 to 272 on 020. Average-player wins reached 433, 428 and 403 out of 500 respectively. The first two results sit slightly above the Normal range. Both confidence intervals overlap the range, and both boards met the target across the standard cohorts.

The Scenic touch replay on a background iPhone 18 Pro simulator running iOS 27.0 covered 001–140 in English across several runs. Before the learner adjustments, the rating pass repeated 008–024, 067–099 and 121–140, covering the earlier quota and supply changes. It checked the level preview, board gestures, progress, result and return to the path. The Android-sized widget replay at 393 × 852 passed all 140 levels before the learner adjustments. After those adjustments the same widget replay passed 011–020 in Scenic, including the three revised boards. Physical devices and the Android runtime remain untested.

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

In the earlier 001–140 study, all 868 free decisions had a different scoring or setup stroke that still led to a win. Every level also had two independent scoring strokes that could trade places. Where two or more goals remained after teaching, the checks found two that could finish in either order. On 140, tapping F6 and then C2 led to a clear in 12 paid moves. Reversing those taps led to a clear in 17.

The checker now iterates over the full element catalog. See the [Lovers order pairs](06-the-lovers.md) for 141–160. Run `bin/test test/element_move_orders_test.dart` to generate `build/element-move-orders.md`. It records complete replays for both stroke orders and both goal orders, with paid move counts for the stroke swaps. [Level validation](../product-requirements.md#level-validation)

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

1. **Start from the decision.** Choose a corner to finish, a rank to build, a chain to time or a trump to spend.
2. **Place the goals and a few cards around it.** Building backward from a satisfying fall works well.
3. **Set the lanes.** Check where pieces can fall and which goals a single stroke can advance. Set quotas with the [difficulty and move budget](../product-requirements.md#challenge-hints-and-fairness).
4. **Set the supply.** Check [rank goals and refills](../mechanics.md#playable-fool-prologue) for element deals or [choose a rank mix](../mechanics.md#choosing-a-rank-mix) for ranked deals.
5. **Make at least two approaches work.** Aim for three on ordinary levels. Approaches differ in the target, resource, fall or power they use.
6. **Play a weak move and carry on.** Keep a recovery within the limit.
7. **Validate it.** [Level validation](../product-requirements.md#level-validation)
