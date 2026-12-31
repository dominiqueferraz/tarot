# Version 119 · Review of the 19 remaining difficulty misses

All 19 still fail the [campaign check](campaign-checklist.md#full-campaign-results). The clearest board candidates are 047 and 187. The strongest evidence for a simulator issue comes from 185. Prioritise the shared selection problem on 217, 240 and 250 before considering individual balance changes.

**Start with the simulator on seven deals.** The same boards and supply streams responded to a specific change in which gestures the player considers or how it scores them. A successful experiment shows a weakness worth investigating. It does not establish that real players should find those moves or that the experimental policy belongs in the game.

In the tables, each arrow compares wins out of 128 before and after one change. The fresh sample repeats the comparison with new seeds. The full audit targets 75–85% on Normal and 45–55% on Hard for these deals.

| Deal | Original sample | Fresh sample | What changed and what to investigate |
|---|---:|---:|---|
| 093 | 79 → 92 | 83 → 102 | Tested immediate Scroll follow-ups found by the engine. Increasing the bonus alone gave 98 and 86. Investigate missed follow-ups and access to the last Scroll together. |
| 139 | 87 → 113 | 86 → 94 | Tested taking a direct route home whenever available. The elephant can reach home on the opening through 11 matching pips. The average player searches seven. Every original loss included a reversal to the animal's previous position. Check long routes and repeated backtracking. |
| 185 | 48 → 104 | 46 → 105 | Doubled credit for preventing spread. Both samples entered the Normal band. On 243 the same change cut wins from 89 to 66 and 86 to 53. Test the cost of postponing containment alongside other goals before adopting any weight. |
| 198 | 79 → 99 | 86 → 105 | When only the magpie remained, gave ordinary moves credit for affecting neighbours of the animal or home. The player needs to create a path of Coins. Sending it straight home whenever possible lost five wins net in the original sample. |
| 217 | 74 → 101 | 89 → 96 | Gave hits on or below Lead a chance to stay in the sample. Raising their score alone lost four wins net in the original sample. |
| 240 | 78 → 107 | 84 → 96 | Same Lead retention test. Crediting more Gilding alone reduced the original 78 wins to 58. |
| 250 | 87 → 119 | 87 → 111 | Same Lead retention test. This overshot the Normal band. Extending eligibility to all outstanding tile goals instead gave 103 and 107 wins. |

The legal route on 139 was D3–D2–C2–B2–B3–B4–B5–B6–C6–D6–D7–D8–C8. The animal can still escape later. On 198, 29 of 49 original losses never showed a direct route home in the search. Across 846 turns with only the magpie left in those 49 losses, 640 had no legal first step. This distinguishes an opening the simulator overlooks from one it needs to create.

**Review the board budget or tier first on five deals.** The normal goal is 75–85%. Many attempts already finished five or more moves early, and the same opening and supply often won under all four decision sequences. The spare-move counts describe actual wins. They do not predict the exact result of changing a cap because the player and supply respond to moves remaining.

| Deal | Wins with ≥5 moves left, original / fresh (each of 128) | Won all four decisions (of 128) | Assessment |
|---|---:|---:|---|
| 025 | 110 / 115 | 92 | Likely generous. With initial skill settings wins fell to 99 and 106, so player experience also matters. |
| 047 | 122 / 120 | 109 | Strongest companion case. Even initial skills won 116 and 118 times. |
| 076 | 116 / 119 | 94 | Initial skills still won 110 and 112 times. |
| 161 | 106 / 105 | 85 | Both samples won at least 118 times. Making retention depend on attention still yielded 120 and 114 wins. Removing travel from retention entirely reduced the original result to 67. Check foal play with people before shortening it. |
| 187 | 109 / 104 | 103 | Every original starting state won at least three of four times. Initial skills won 123 and 121 times. |

**Keep the other seven open.** Both simulator assumptions and board conditions have plausible effects here. The evidence is insufficient for a layout change.

| Deal | Evidence and next check |
|---|---|
| 017 | On 90 supported attempts, standard pace reduced wins from 69 to 54. Supported pace removes one Salt here. Across both samples standard pace still gave 78 and 86 wins, above the Hard band. Compare assistance and prior experience. |
| 108 | Applying an attention check to retention reduced wins from 95 to 71 and 91 to 71. Median spare moves on original wins was seven. Check how often players notice the ram and Scrolls together. |
| 121 | The same check reduced wins from 88 to 69 and 97 to 81. Original wins had 11 moves to spare at the median. Investigate the elephant route and budget together. |
| 148 | Median spare moves on original wins was three. Among 111 master-pace attempts, returning to standard pace increased wins from 68 to 94. Broadening retention to all tile goals also raised wins in both samples. Check how players split attention between serpents and materials. |
| 221 | Median spare moves on original wins was three. Applying the attention check reduced wins from 97 to 74 and 88 to 66. Check squirrel use and Flower timing. |
| 243 | Original wins had 14 moves to spare at the median. Increasing prevention credit moved one sample into the Hard band and the other below it. Check how often people pursue Ink while Salt and Shutters remain. |
| 220 | Only one of 170 full-audit losses left Vines. Removing prevention credit raised wins from 85 to 100 and 89 to 92. Taking visible Gilding opportunities near the end gave 85 and 92. Check how the player sets up the last squares and where those squares are on the board. |

## The last Scroll and the last gilded squares

On 093, increasing the half-open Scroll bonus helped much more in the original sample than the fresh one. Checking the engine directly showed a repeatable problem. Across both samples, 86 losses left Scrolls. In 61 of them the player passed up at least one visible follow-up. Of 484 unhinted turns with a half-open Scroll in those losses, it took 137 follow-ups, skipped 104 and had no match in the bounded search on 243. Getting the right move into consideration matters even if its score is already high.

On 220, 78 losses left Gilding. In 14 the player never reached an unhinted turn with one to three squares outstanding. Of 609 such turns in the other losses, 495 had no immediate gain in the bounded search. An earlier setup error can produce that pattern too. Check the last squares and possible approaches before deciding whether to change the starting layout.

## How to read the diagnostic trials

The [per-deal evidence](diagnosis-119.csv) supplements the [full audit](simulation-review-119.csv). Only the full 512 first attempts per deal determine confirmation. The owner asked for attribution before changing boards. The comparisons below are diagnostic assumptions, made in disposable copies of the [blind player](../../test/blind_player.dart). No board, production seed, assistance, simulation setting or difficulty threshold changed in the repository.

* The first sample used 0–63 and 10000–10063, matching the average-player choice report on all 19 deals. The fresh sample added 20000 to each seed. Each player progressed through all 260 deals. Each experiment forked the same history before the reviewed deal. Only the baseline carried forward. Keep the same practice, campaign pace and refill draw except for the named comparison. A changed choice can alter later draws. Comparisons share baselines and cannot be added.
* Each sample has 128 attempts per deal. The status and percentage come from the full audit. Other counts are wins unless labelled otherwise. The standard arm used authored targets and standard supply. Casual, experienced and expert arms switched only the current player's profile. The alternate refill arm added 50000 to the seed used to choose the refill stream. Flips count changes in either direction. Spare moves use the actual adapted limit on wins. The bins from wins0 to wins4 count starting states by wins across the original decision seed and offsets 100000, 200000 and 300000 with the same supply. Takeover counts baseline events.
* Each saved column counts losses turned into wins. Cost counts wins turned into losses. Blank cells mean the trial was not run. Fresh columns use the second sample. Early uses initial skill settings with lesson memory retained. Sample removes travel alone as a reason to retain a move. Chance applies the player's attention probability to retaining a special candidate outside the ordinary sample. Focus and all extend retention eligibility to hits on focused or any outstanding tile goals respectively. Retention still depends on noticing the move and its score.
* Below extends retention to hits on or below Lead. Lead raises the estimate for hitting below it from 0.5 to 3. Combined does both. Scroll raises the half-open bonus from 4 to 12. Strong doubles the prevention credit and weak removes it. Gild values each estimated new square at 3.4. Direct takes a shortest available legal route home on unhinted turns, searching beyond the normal trace depth. Access gives ordinary moves four points per endpoint whose neighbours they affect when only the animal remains. These tests deliberately isolate different decisions. They do not prescribe permanent weights or automatic moves.
* Finish uses the engine as a diagnostic on 093 and 220. On unhinted turns, keep a move if its first impact hits a half-open Scroll on 093 or its first wave adds Gilding with at most three squares left on 220. Otherwise substitute the first legal such option without optional powers, searching traces through depth three. Unfinished counts baseline attempts with the relevant quota left. Windows counts eligible turns on those attempts, divided into taken, passed and none found. No window counts unfinished attempts with no eligible turn. A deeper route or a later wave can be missed. This engine search must stay outside the blind player.

These trials help decide what to investigate first. They cannot measure human difficulty. The checklist contains no matching version 119 human cohort for these 19 deals. Keep earlier playtests separate by version and exposure, and reserve new seeds for validation after any change. The [difficulty check](../../test/element_play_calibration_test.dart) remains open.
