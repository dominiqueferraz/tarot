# Playable campaign checklist

Keep the [rules](../mechanics.md) and [planned mechanics](mechanic-plan.csv) authoritative. Check off a line only after verifying the indicated build. When a rule changes, reopen its checks for the affected deals. Record the revision, catalog version, tests, device coverage and remaining gaps. Keep prior evidence under its original version.

## Goal icon sizing · version 100

On December 29 the owner requested matching [goal heights](../product-requirements.md#board-top) with the original proportions, then a larger animal and centered goals. The portrait uses the space of both the drawing and count. After reviewing 174, the owner accepted smaller drawings and requested better spacing. The owner then asked for the gauge and move counter to shrink automatically as the goal row becomes more compact. After comparing one through six goals, the owner requested a left-aligned group with less vertical padding. The launch dialog follows the same grouping.

- [x] On `codex/goal-icon-sizing`, check all 41 silhouettes in the preview and during play at normal and constrained widths with signs on and off. Both silhouette tests, all 48 companion tests and Flutter analysis passed. Reruns of the Fool layouts and 174 passed after allowing 0.01 logical pixels for rounding.
- [x] All 43 board UI checks passed, including column and count centering across 260 deals in six layouts in English, Spanish and Portuguese.
- [x] Measure all 37 six-goal rows at 196 and 258 logical pixels with signs on and off. Check the preview at 196 too. Verify six centered columns on 174 on the background iOS simulator with signs enabled and the Android phone emulator with signs disabled. Before adaptive controls, the iOS goals area grew from 246 to 258 logical pixels.
- [x] With adaptive controls and signs enabled, measure 174 again. Both indicators were 34 logical pixels high on Tarot Duo Tests and 36 on the Android phone emulator. The iOS goals area grew to 268 logical pixels. Both gauge buttons retained a 48-pixel square target. At 320 × 640 tap inside the target but outside the visible card and check that the wheel opens at its center.
- [x] After tightening the row, check 001, 041, 026, 025, 077 and 174 on Tarot Duo Tests and the Android phone emulator with signs on. Each group started at the grid edge with two logical pixels above and below the status row. Three columns used 158 logical pixels on both devices. Six filled the available 268 and 295.4 logical pixels respectively.
- [x] Reran all 43 board UI checks, including the 260 deals in six layouts and three languages, both silhouette tests, all 48 companion tests and the wheel suite after grouping. The additional launch dialog alignment check and Flutter analysis also passed.
- [x] The owner flagged uneven visible padding and a mismatch with the grid border. The earlier check measured the container. Align the first visible goal to the grid using the original quota so progress cannot move the row. Lower the drawings and counts by 1.5 logical pixels in play to balance the font baseline. Rechecked one through six goals on both mobile platforms and measured the leading pixels with signs on and off. On 026 the first drawing shifted left 15.15 logical pixels and the iOS capture shows about ten logical pixels above and below the goals.
- [x] After the owner flagged Gilding on 026, fit the board columns to each drawing and its sign. On the iOS capture, Gilding uses 36 logical pixels and Sulfur uses 52. The gaps between the main drawings and their adjacent rules are about 11 to 12 logical pixels. Flutter analysis, the one-to-six iOS and Android runs, both silhouette checks, wheel tests, seven focused board checks and the companion check on 121 passed.
- [x] Before local promotion on top of `93a0f09`, the Gilding layout reduced the three-digit Cups count on 156 below the 14-pixel minimum in all three languages. Retained the full column for three-digit targets and rechecked 026 and 156 on iOS and Android. The 280 count measured 18 logical pixels high on both. Flutter analysis and all 101 host checks passed after the correction, including 260 deals in six layouts in each language, all 48 companion checks, the silhouette tests and the wheel suite. Board version 100 is unchanged. The separate version 103 campaign and tooltip work is outside this promotion.
- [ ] Recheck the companion slot when combining with the tap hints in `codex/full-campaign-balance`. The interrupted Android campaign replay predates the centering change.

## Card density on connected Gilding · version 100

On December 29 the owner requested local promotion of only the [26 revised openings](spreading-boards.md#shape-refills-and-opening-cards--version-97) and [independent rolls](../mechanics.md#independent-shape-rolls) on top of `9477182`. Keep the separate version 99 rotation and tuning out of this release.

- [x] Reconstruct all 260 version 98 boards from the patches. Check historical replay on 96 and 98, reject incompatible 97 and 99, and verify resume, restart and reset. Refresh the 023 and 056 clears for connected Gilding. All 1,831 stored routes had their expected outcomes.
- [x] Flutter analysis, 30 blind-player checks and 538 regression checks passed. Exercise 016, 023 and 056 from preview through return to the Path in the Flutter phone harness.
- [ ] The [version 100 difficulty audit](refills-100.csv) failed on 021, 022, 023, 025, 026, 028, 031, 082, 115, 126, 231, 246. These are the same 12 Gilding levels flagged in the earlier version 98 study, which used a different catalog and draw groups. The 260-level audit used two groups of 256 average players starting at 0 and 10000. Another 30 pooled estimates fell outside their bands without confirmation. Review Gilding separately. Physical feedback, installed upgrades and the complete on-device journey remain open.

## Connected Gilding · version 98

The December 29 playtest changed [Gilding](../mechanics.md#water-and-obstacles) on all 14 deals that use it. The owner reserved level tuning for combined campaign balance. No catalog changes here. The concentration on 021–023, 025–026 and 028 is still under review.

- [x] On `codex/animal-gilding` after integrating `9b06575`, replay 99 routes across all 14 deals, including losses and last-move clears. Check connected and disconnected gestures, falls and multiple waves. Check the 021 suggestion against all 48 possible starting squares. Ten lack an immediate spreading gesture in the hint search. Point to the seed on those openings.
- [x] Check the 022 escape on the background iOS 27.0 Tarot Arcana Review simulator with refill seed 53. After `E3 E2 D2;D2 D1;D1 C1;C1 B1 A1;B1 F1 F2 B2 B1;E2 D2 D3 C3 B3;B3 G3 G5 B5 B3` the house at A1 and the puppy at E3 both show gold. Fifteen squares remain. The first visual check caught white backgrounds obscuring credited cells. The repeat check showed gold under both sprites.
- [x] Play the 14 deals from preview through win and Path return at phone dimensions in Flutter with reduced motion. The 026 check passed on rerun after accounting for the gilded Sulfur label. Check 022 during a cascade in both motion settings. The preview and opening counter must agree, including the house.
- [x] After the tutorial integration, check historical version 96 replay, current save and restore, and campaign reset. Flutter analysis passed. The earlier simulator and full gesture checks preceded the final refinement for a falling card hit by multiple blasts. The final engine replay includes that refinement and an updated 115 route without a diamond. The 12-file regression run passed 367 tests and failed one audio replay on the previous 115 route. All 22 campaign audio tests passed after updating the route.
- [x] Verify the initial test base at main `9b06575` (version 96). Version 98 keeps that catalog. All 99 Gilding routes and 420 tests in 14 files passed before integrating the red Sulfur visuals.
- [x] Rebase onto main at `7c5e537` and verify the red Sulfur and Gilding hints in English, Portuguese and Spanish. Analysis, 18 focused widget tests and all 99 Gilding routes passed on the combined revision.
- [ ] Reconcile saves, shared deal rules and teaching when integrating card density (97) and campaign balance (99). Repeat calibration and tune the 14 deals on the combined catalog as requested. Physical audio and haptics, Android and a real installed upgrade remain open.

**Balance handoff.** The [per-deal report](gilding-98.csv) comes from `dart test/blind_difficulty.dart --offset=300000` on the version 95 catalog with the version 98 gilding rules, before integrating the version 96 tutorial changes and refining chains with multiple hits. Two groups of 256 average players started at 300000 and 310000 with fresh supplies and campaign history. Each row includes first wins, Wilson limits, move distributions, stars, recovery, unfinished goals and retries. Twelve deals missed low in both groups. The pooled clear rate on 056 was 67.77% without confirmation in both groups. Only 037 was in range. The largest shortfalls were 115 (92/512) and 026 (151/512). These results describe the earlier catalog only.

## Opening cards and shape rolls · version 97

The December 29 calibration started at `b773bbe` and incorporates the shorter lessons in `9b06575`. See [opening counts, trials and evidence](spreading-boards.md#shape-refills-and-opening-cards--version-97) and the [two rolls](../mechanics.md#independent-shape-rolls). The catalog changes and refill sequence require the existing reset for incompatible progress. The version 96 patches preserve the earlier openings and the historical player skips the extra rolls. Current retries start with a fresh draw.

- [x] Verify the 016 practice diamond after 512 first refills and exercise it in English and Spanish. Take a different legal move in Portuguese with reduced motion. Verify a successful square roll at 011 and both rolls at 016 on an open board. Check the 010 boundary and draws without a successful roll.
- [x] Check the opening ranks against version 96. Keep 001–010 unchanged. Verify that 019 has no ready opening outline and that the optional setup on 020 still charges the gauge.
- [x] Exercise the required or suggested strokes on all 48 teaching boards at ten paces with an unseeded deal and 512 random draws per pace. All 246,240 sequences remained playable and left each counter unfinished.
- [x] Run Flutter analysis, 30 blind player and mechanic checks and 549 combined checks including replay, recovery, save compatibility, shape supply and live gestures. Exercise the 26 revised openings from preview through win and return in the Flutter app harness across the calibration passes. Repeat 016, 020, 052 and 142 after merging the shorter lessons.
- [x] After revising 052 and 141, repeat their Flutter playthroughs and the campaign checks. Both [final simulations](spreading-boards.md#final-simulation-on-version-97) passed the two-group check. Review the smaller misses, especially 141 and 220, with the other balance changes.
- [ ] Repeat the full 260-level app journey on the final combined build. The Android-size Flutter journey passed on the earlier calibration before the shorter lessons and final adjustments.
- [ ] Reconcile connected Gilding (98) and red Sulfur on main (`9477182`) with `codex/full-campaign-balance` (99) before integration. The Gilding branch reserved 97 as incompatible. Preserve older save behavior when selecting the combined version. Review the boards, save patches, teaching, help, replay fixtures and the order of operations in the shared deal engine. Repeat the stochastic and compatibility checks on the combined build.
- [ ] Check native upgrades, physical audio and haptics, and both motion settings on each mobile platform. Flutter widget tests use the running app with simulated platform settings.

## Tutorials · version 96

On December 29 the owner asked to drop the second shape on 005, shorten 011, leave every goal unfinished throughout teaching and show why a Scroll unrolls. The live debut is 013. Level 012 has Salt and Cups. See [teaching](../product-requirements.md#teaching) and the [005 check](#005--version-96).

- [x] Review the 48 deals with prescribed or suggested strokes. The longest remaining compulsory sequences are seven moves on 005 for card creation, firing, chains and the square, and four on 026 to show Sulfur ageing. Other deals require at most three. Opening notices alone prescribe no scoring stroke.
- [x] Compare 011 with nine guided moves, which left only 5–8 of 17 Salt owed on sampled standard draws. Three required moves now leave 15 Salt, 17 Wands, both Twos and 27 moves. Taking both suggestions still leaves at least ten Salt owed. The shorter lesson at the old limit produced 305 wins in 512 trials. Increase the limit from 26 to 30 to allow time for Wands.
- [x] Replace examples that could finish Wands on 020, Mercury on 052, Salt, Silver or Cups on 142, Cups on 162, Cogwheels on 229 and Coins on 249. The abridged examples leave more work. Increase standard limits on 052, 142, 162 and 249 by 3, 2, 9 and 4 moves respectively and shorten the regular Salt interval on 162 from eight to six. At 34 moves, 162 cleared in only 336 of 512 attempts at offset 800000, with Salt unfinished in 152 losses. Reject the 39-move trial above the Normal cap. Move the C6 grain to B2 to keep the opening below quota. Use 36 moves, a fourth grain in the blast and a B2–B3 trace for free play. Keep every goal and the adaptive draw rules.
- [x] Play required strokes and available suggestions in sequence, including practice diamonds and the Fool. For each of ten paces use the reference supply and 512 live refill draws from Random(1) through Random(512) per board. All 246,240 runs left every counter unfinished after each settled stroke. This is sampled coverage. The [regression test](../../test/element_campaign_test.dart) uses a smaller draw set.
- [x] Play through preview, gestures, win and Path return at phone dimensions in Flutter on 011, 013, 020, 052, 142, 162, 229 and 249. Check following and declining the prompts, including the first missed follow-up on 013 in English, Portuguese and Spanish. The notice points to the returned scroll and clears on touch. Exercise normal and reduced motion.
- [ ] Check native iOS and Android, physical audio and haptics, an installed upgrade, all themes and every later wave in both motion settings. No installation on the playtest device.

The December 29 promotion check used main at `b773bbe` and board version 96. Only the local app build number and version differed on main. The separate card-density work (97) also edits 020, 052, 142, shared supply, saves and teaching. Animal gilding (98) overlaps the shared deal, presentation and saves. Reconcile those changes with 96 and repeat the affected checks on each combined catalog when integrating those branches. The separate artwork and Sulfur effects are outside this review.

Analysis and the campaign, blind-player, historical replay and compatibility checks passed. Both full runs found zero confirmed misses across 260 levels. No win on the nine reviewed levels took four or fewer independent moves. Review 020 in particular, below the normal band in both runs (73.44% and 72.46%). The smaller deviations on 249 (73.83% at offset zero) and 011 (85.16% at offset 2000000) occurred in only one run each.

Each row combines two groups of 256 average players on the [campaign protocol](../product-requirements.md#level-validation). Add the indicated offset to 0–255 and 10000–10255. Rates include 95% Wilson intervals. Move counts cover wins. Free moves exclude compulsory strokes and independent moves also exclude exact hint matches. Recovery counts the first passed scoring opportunity, subsequent progress, median delay and eventual wins. Retry and control share a fresh draw after each loss.

| Deal | Offset | Group wins | Clear % (95%) | Total min / median | Free min / median | Independent min / p05 / median | Free / independent ≤4 | Stars 1 / 2 / 3 |
|---|---|---|---|---|---|---|---|---|
| 005 | 0 | 221 / 216 | 85.35 (82.03–88.15) | 17 / 30.0 | 10 / 23.0 | 10 / 15 / 23.0 | 0 / 0 | 252 / 134 / 51 |
| 011 | 0 | 201 / 213 | 80.86 (77.23–84.03) | 13 / 26.0 | 10 / 23.0 | 8 / 15 / 22.0 | 0 / 0 | 259 / 107 / 48 |
| 013 | 0 | 205 / 210 | 81.05 (77.43–84.21) | 14 / 24.0 | 14 / 24.0 | 13 / 17 / 23.0 | 0 / 0 | 69 / 135 / 211 |
| 020 | 0 | 193 / 183 | 73.44 (69.45–77.08) | 11 / 21.0 | 11 / 21.0 | 11 / 14 / 21.0 | 0 / 0 | 69 / 53 / 254 |
| 052 | 0 | 191 / 194 | 75.20 (71.28–78.74) | 12 / 24.0 | 10 / 22.0 | 10 / 14 / 22.0 | 0 / 0 | 105 / 118 / 162 |
| 142 | 0 | 213 / 208 | 82.23 (78.68–85.29) | 14 / 22.0 | 13 / 21.0 | 13 / 16 / 21.0 | 0 / 0 | 268 / 120 / 33 |
| 162 | 0 | 204 / 189 | 76.76 (72.91–80.21) | 12 / 27.0 | 11 / 26.0 | 11 / 17 / 26.0 | 0 / 0 | 166 / 106 / 121 |
| 229 | 0 | 194 / 200 | 76.95 (73.11–80.39) | 19 / 30.0 | 19 / 30.0 | 17 / 22 / 29.0 | 0 / 0 | 286 / 92 / 16 |
| 249 | 0 | 180 / 198 | 73.83 (69.85–77.45) | 15 / 25.0 | 15 / 25.0 | 14 / 18 / 24.0 | 0 / 0 | 259 / 87 / 32 |
| 005 | 2000000 | 228 / 221 | 87.70 (84.57–90.26) | 17 / 30.0 | 10 / 23.0 | 10 / 15 / 23.0 | 0 / 0 | 290 / 113 / 46 |
| 011 | 2000000 | 214 / 222 | 85.16 (81.82–87.97) | 13 / 26.0 | 10 / 23.0 | 8 / 14 / 21.0 | 0 / 0 | 260 / 115 / 61 |
| 013 | 2000000 | 199 / 204 | 78.71 (74.96–82.04) | 14 / 24.0 | 14 / 24.0 | 13 / 17 / 22.0 | 0 / 0 | 72 / 110 / 221 |
| 020 | 2000000 | 188 / 183 | 72.46 (68.44–76.15) | 10 / 21.0 | 10 / 21.0 | 10 / 14 / 21.0 | 0 / 0 | 61 / 51 / 259 |
| 052 | 2000000 | 197 / 194 | 76.37 (72.50–79.84) | 13 / 24.0 | 11 / 22.0 | 11 / 15 / 22.0 | 0 / 0 | 99 / 119 / 173 |
| 142 | 2000000 | 201 / 204 | 79.10 (75.37–82.40) | 13 / 22.0 | 12 / 21.0 | 12 / 16 / 21.0 | 0 / 0 | 259 / 99 / 47 |
| 162 | 2000000 | 196 / 203 | 77.93 (74.14–81.31) | 9 / 27.0 | 8 / 26.0 | 8 / 16 / 26.0 | 0 / 0 | 163 / 115 / 121 |
| 229 | 2000000 | 195 / 198 | 76.76 (72.91–80.21) | 18 / 30.0 | 18 / 30.0 | 16 / 22 / 29.0 | 0 / 0 | 286 / 95 / 12 |
| 249 | 2000000 | 196 / 198 | 76.95 (73.11–80.39) | 13 / 26.0 | 13 / 26.0 | 12 / 18 / 25.0 | 0 / 0 | 287 / 73 / 34 |

| Deal | Offset | Winning openings / most common wins | Progress / opportunities · delay · wins | Retry / control wins of losses | Counters unfinished on losses |
|---|---|---|---|---|---|
| 005 | 0 | 183 / 62 | 356 / 356 · 1.0 · 291 | 68 / 64 of 75 | cup=75 |
| 011 | 0 | 41 / 309 | 412 / 412 · 1.0 · 321 | 84 / 83 of 98 | wand=97 salt=3 |
| 013 | 0 | 25 / 298 | 493 / 493 · 1.0 · 398 | 88 / 71 of 97 | scroll=95 salt=9 |
| 020 | 0 | 28 / 134 | 496 / 496 · 1.0 · 363 | 111 / 102 of 136 | scroll=133 salt=4 |
| 052 | 0 | 33 / 184 | 511 / 511 · 1.0 · 384 | 98 / 97 of 127 | salt=103 scroll=50 sulfur=1 |
| 142 | 0 | 25 / 161 | 473 / 473 · 1.0 · 384 | 78 / 70 of 91 | sulfur=61 salt=40 shutter=6 silver=4 |
| 162 | 0 | 31 / 277 | 502 / 502 · 1.0 · 383 | 101 / 94 of 119 | salt=101 lead=49 ink=46 sulfur=25 |
| 229 | 0 | 30 / 272 | 492 / 492 · 1.0 · 376 | 91 / 101 of 118 | coin=80 lead=55 sword=2 cogwheel=1 |
| 249 | 0 | 54 / 251 | 408 / 411 · 1.0 · 289 | 116 / 99 of 134 | salt=107 antimony=51 coin=1 |
| 005 | 2000000 | 177 / 60 | 380 / 380 · 1.0 · 325 | 56 / 57 of 63 | cup=63 |
| 011 | 2000000 | 40 / 326 | 410 / 410 · 1.0 · 338 | 63 / 62 of 76 | wand=74 salt=7 |
| 013 | 2000000 | 21 / 290 | 494 / 494 · 1.0 · 386 | 104 / 87 of 109 | scroll=109 salt=9 |
| 020 | 2000000 | 32 / 126 | 498 / 498 · 1.0 · 358 | 107 / 101 of 141 | scroll=139 salt=4 |
| 052 | 2000000 | 29 / 181 | 511 / 511 · 1.0 · 391 | 103 / 93 of 121 | salt=96 scroll=38 sulfur=1 |
| 142 | 2000000 | 27 / 167 | 482 / 482 · 1.0 · 376 | 81 / 79 of 107 | sulfur=71 salt=42 silver=11 shutter=6 |
| 162 | 2000000 | 40 / 272 | 502 / 502 · 1.0 · 390 | 91 / 85 of 113 | salt=101 lead=46 ink=40 sulfur=21 |
| 229 | 2000000 | 34 / 260 | 501 / 501 · 1.0 · 382 | 92 / 91 of 119 | coin=86 lead=46 |
| 249 | 2000000 | 53 / 262 | 426 / 426 · 1.0 · 318 | 98 / 82 of 118 | salt=89 antimony=47 |

## 005 · version 96

The [shorter card lesson](../mechanics.md#refill-variety) changes draws and replay from move four. Version 96 applies the [campaign reset](../mechanics.md#moves-lives-and-progress) to incompatible progress. The following checks cover 005 only.

- [x] In the English Flutter app at 393 × 852, close the Cups square and verify the hint disappears with 28 moves and 32 Cups left on the reference board. Win with the Swords rectangle or F4–F3–F2 as the first free move, then return to the Path. The live supply varies. The former rectangle was available in 30 of 512 draws with seeds 1–512.
- [x] Run the 30 blind-player checks, then simulate 001–005 in order with campaign history and independent refills. Each row covers two groups of 256. Both clear rates exceed the onboarding floor. Every loss left Cups outstanding. No win needed four or fewer independent moves.
- [ ] Check the reset and both motion settings on native devices, including physical sound and haptics. Recheck later campaign learning on the combined build.

| Seed offset | Wins by group | Clear rate (95% Wilson) | Total moves min / median | Independent min / p05 / median | Stars 1 / 2 / 3 | Winning openings / most frequent wins | Progress resumed / opportunities · median delay · wins | Retry / control wins |
|---|---|---|---|---|---|---|---|---|
| 0 | 221 / 216 | 85.35% (82.03–88.15) | 17 / 30 | 10 / 15 / 23 | 252 / 134 / 51 | 183 / 62 | 356 / 356 · 1 · 291 | 68 / 64 of 75 |
| 300000 | 222 / 213 | 84.96% (81.60–87.80) | 18 / 30 | 11 / 15 / 23 | 264 / 136 / 35 | 173 / 59 | 368 / 371 · 1 · 303 | 70 / 65 of 77 |

## Documentation review · version 95

The December 29, 2026 request covered documentation only. The review used local `7bd97e1` and the active catalog. Historical replays and saved deals retain their original rules.

- [x] Compare all 260 chapter entries with the catalog and check parsed dimensions. Verify the Stone debut against the schedule and the four Salt hits on 016 against the opening diamond. Distinguish available ranks from objectives and versioned tables from the source catalog.
- [x] Check the ten pace settings with the live target calculation. Replay the 19 compulsory lessons with seeds 123, 3456789 and 3999999999 at each setting. All 570 runs completed the required moves and left the deal open.
- [ ] Resolve the [pace differences](../mechanics.md#pace-review-95) before changing gameplay. This review did not rerun difficulty calibration or device checks.

## Sulfur artwork · December 29, 2026

- [x] On version 95 from `b773bbe`, verify the [Sulfur correction](../mechanics.md#magician-chapter-elements) with symbols on and off, check the asset bundle and play City Gate through burnout in Flutter and on an iPhone simulator. Fresh and kindled powder appeared together on move three. The flame appeared on release of move four.
- [ ] Reconcile the Orchard vine fixture with the catalog. On iOS the opening assertion in `orchard_vines_test.dart` expected four held cards on 082. The current gilding board has none, so the test stopped before checking Sulfur.
- [x] On version 96 with the tutorial changes from `9b06575`, regenerate localizations and rerun Flutter analysis, the asset manifest check, the material stage and symbol test and the City Gate lesson. All passed. The catalog entries for 026 and 082 were unchanged. The artwork change leaves save compatibility intact.
- [ ] Native verification on the combined version and reduced motion remain open. The iPhone check above used version 95.

## Stochastic validation · version 95

On December 28, 2026 the owner requested random adaptive play starting at the first refill, revised [campaign validation](../product-requirements.md#level-validation) and a second look at fast clears after teaching. This branch, `codex/random-refills`, includes `codex/goal-minimum` and local main through `d6763bf`. The badge integration followed calibration on `d57b2eb` and left the catalog and play rules unchanged. Reconcile subsequent catalog edits and the version number again before promotion.

- [x] Restore 019 to 8 × 6. Compare the parsed footprint of every deal to version 94. All 260 retain both dimensions. Verify 5 × 5 acceptance and rejection of both 4 × 8 and 8 × 4 in the live catalog, preserving historical parsing.
- [x] Check minimum quotas, live campaign pace, first-refill variation before support, required gestures on all 19 lessons, recovery, optional alternatives and compatibility. The separate goal supply report found opening stock below quota in all 7,308 observations across Standard, Blazing and Retry Again.
- [x] Run the 30 blind-player checks before calibration. Verify that observation leaves choices unchanged and forked retries preserve first-attempt history. See the [two campaign runs and independent move counts](spreading-boards.md#stochastic-campaign--version-95). Fixed gestures remain for interaction and historical tests.
- [x] Check the corrected shape sampling with independent refills and campaign pace. Exclude compulsory gestures from the free-play count. Keep the 2–8% follow-up range. Check the end-of-deal reward with a controlled reserve roll independent of earlier cascades.
- [x] Check board interactions in the Flutter harness, including 011 guidance, the two Scroll hits on 013 and alternative choices, the first diamond on 016, optional Fool on 019, reserve on 020 and 034, the Strength chapter, and English, Portuguese and Spanish cases with reduced motion. The Android layout cases use the Flutter target platform.
- [x] Flutter analysis and both campaign audits passed, including choice reporting and the fresh run at offset 200000. All 16 Python rotation tests, 1,013 Flutter regression tests and 122 additional checks passed. All 1,782 mechanic extension checks were on pace. The 24 focused early board cases and 20 additional interaction and reward checks passed before the later tier changes. After retagging, touch replays passed on 221–260. After integration of the level badges, Flutter analysis and 14 checks passed, including the badges and accessible labels on 237, 248, 251 and 254 from Path through launch and play.
- [ ] Review the small misses, early shortcuts and rare three-star results in the report with human first attempts. Keep build, catalog and prior exposure separate.
- [ ] Check the combined catalog on native iOS and Android, including install reset, all debut alternatives, later waves, physical audio and haptics and both motion settings. The current widget coverage is partial.

## December 28 review

The eight active project discussions were checked against the December 28, 2026 implementation cycle. The baseline below is local `21c500a`, board version 90. The [approved rules](../mechanics.md) describe the intended game. Unchecked items need evidence on a combined revision. A branch result alone cannot close them.

The player explicitly confirmed falling Knots, the scope of the numeric minimum, free choice of elastic partners, random refills starting with the first and full adaptive recalibration. The preset seed restrictions, expanded gold coverage and exemption of small obstacle targets conflict with those playtest instructions. The earlier implementation and its passing checks supply no approval for keeping those exceptions. The blocked second Fool, missing hints and placement animation at victory were reported as defects.

| Area | What the review found | Decision and evidence to collect |
|---|---|---|
| 011 · The Crossing | Following all the hints left only four Salt for independent play. | Version 90 raises the target from 13 to 17 and improves supply. The [recorded replays](00-the-fool.md#011--the-crossing) leave eight. Recheck that practice after the refill changes. |
| 016 and 019 | A player reported almost immediate clears. The review found a repeated first fall on 016 and a four-move route across multiple draws on 019. The [catalog](../../assets/puzzles/elements.json) restricted 227 of 260 live deals to seed lists. | Restore [random adaptive refills](../mechanics.md#refill-variety). Check first falls, short clears and remaining work beyond the guide. These observations alone do not establish a difficulty tier. |
| Numeric goals | 329 starting targets on 221 deals fell below three, including 47 Mercury targets. The earlier check covered only some collections. | Apply the [minimum](../mechanics.md#campaign-goals) to every numeric goal. The approved [elastic change](../mechanics.md#elastic-bands) counts pairs. Check 249, 250, 257 and 260 with different partners and release orders. |
| 013 · Knots | The guide unlocked without a live lesson. The old fixed cord obscured the piece. | Teach both hits. Falling with the wrapped piece is an explicitly approved change for tight and loose Knots. Check all 55 Knot deals, including a miss, a fall between hits and two waves in one move. |
| 021 · Gilding and spreading covers | Gold resembled selection and extended to entire lines, shape interiors and remote clears. End states alone hid how covers spread. | Check [coverage](../product-requirements.md#one-scene-one-puzzle-state) on all 14 Gilding deals. Verify exact highlighted squares against the scored set, then watch other covers spread in play. |
| Missing introductions | The initial audit found gaps at Knots (013), Gilding (021), Stone (029), Shutters (057), Seven (086), Shields (169), Mirrors (192) and Flowers (212). Some earlier prompts referred to pieces no longer present. | Audit every [scheduled debut](../campaign.md#schedule), including these eight. Confirm the player sees a valid live tip and can act on it in each language. |
| 019 · Lamp and Line | The player could not continue without tapping the second Fool despite the optional wording. | Keep the [second tap optional](../trumps.md#the-fool-in-the-redesign). Demonstrate another move with the cap still available, then use it. Also check immediate use. |
| 020 · The Mooring | The reserve could charge before its explanation on 022. A final award could launch a placement lesson over the win. Later wins lacked an earned-card state. | Verify the [lesson sequence](00-the-fool.md#teaching-and-practice), both first-roll outcomes and the [reward box](../product-requirements.md#the-play-surface). Force a closing award and confirm stock persists without a placement animation. |
| Chapter artwork | Iterated studies drifted in identity, colour, contrast and detail. Small previews hid the changes. | Use the [selected studies](../artwork.md#character-references) and review all six Fool scenes at gameplay resolution. Choosing references does not approve replacing the other chapters. |

Counts above use only the active `puzzles` array, excluding saved overrides. Count each value below three in `goals` once and each affected deal once. Count seed lists by nonempty `refillSeeds`. Use the [mechanic plan](mechanic-plan.csv) to cross-check board coverage.

### Gauge lesson on 020 · December 28

Branch `codex/gauge-020` on `bafc726`, board version 90. The [lesson](00-the-fool.md#020--the-mooring) charged nine percentage points before the draw on 64 sampled seeds at each of ten paces. Each pace produced 12 distinct boards after the first trace. Standard pace left 34 moves, all 11 Salt, the Knot and one or two Wands. Cancelling spent nothing. Opening with G1–G2 instead spent one move and dismissed the lesson.

The Tarot iPad Tests simulator on iOS 27.0 passed the first missed draw hint and the Fool award, placement and shuffle. The Flutter checks covered both first draws, spending the Fool, losing and retrying, reduced motion, English, Portuguese and Spanish, playing ahead without the Fool, reopening a version 89 save twice and restarting. Engraved replays returned to the Path after 020 and 022. The blind tests passed before sampling 001–022. Average clears were 197 and 196 of 256 on 020 and 206 and 218 on 022. These runs omit the reserve. Beginner clears fell from 128 of 128 on 019 to 86 on 020. Of the 42 losses, 41 left Salt and one left Wands. Review this drop in playtests.

The one-Knot target and restricted refill pool still belong to this baseline. Testing the separate three-Knot layout with this engine confirmed both suggested moves across 64 draws. Recheck after combining the goal minimum, falling Knots and unrestricted adaptive refills. The separate victory reward work and physical sound and haptics remain unverified here.

### 019 and 020 playtest follow-up

The December 28 player reports concerned the second Fool, the placement animation at victory and a duplicate message beneath the earned card. These checks cover the interface on board version 90 at `bafc726` with the changes in `codex/optional-fool`.

- On 019, the opening tap remained required. The suggested diamond left two Salt and one Knot with 34 moves. A trace worked with the second Fool still available, followed by a successful tap on him. Immediate use also worked. The original hint could reappear after a lift or cancellation. It now stays dismissed. The reported rejection of a legal trace could not be reproduced.
- On 020, a closing Fool award left one copy after reloading the reserve. The win showed the [earned card](../product-requirements.md#the-play-surface) once, without the placement demonstration or another line for the Fool. On replay with the Magician unlocked, his separate reserve notice remained visible and his copy persisted.
- The iPhone simulator and Android emulator both passed the alternate trace and 020 win. Widget tests covered English, Portuguese and Spanish, including reduced motion on the Portuguese win, and checked the post-reveal reward in all twelve chapters.
- After combining the gauge lesson at `8d79de0` with these fixes, Flutter analysis and 16 focused tests passed, including the alternate opening, first missed roll, version 89 replay and chapter transitions. The iPhone simulator replay confirmed the gauge hint at the start of 020, one reserve copy and a single earned card at victory. The Android run above preceded the gauge change.
- Repeat these checks when the hint, Knot, goal and refill changes are combined. This catalog still uses preset draws and has one Knot on each board. These checks do not validate the revised supply, targets or lesson timing.

### Random refills · December 28

Branch `codex/random-refills` includes the Salt, gauge, optional Fool, reward and compatibility changes through `a849af6`. Version 91 implements the [first-refill correction](../mechanics.md#refill-variety). Comparing the active catalog with that base found 227 seed lists removed and 63 regular element intervals changed. All other active fields and the saved overrides matched. The first group compared periods for already supplied elements. The second group was reserved for checking those choices. No production seed was selected for a route or win rate.

- With the first 24 draws from `Random(224)` per level, all 260 reference openings varied at the first refill before next-move support. On 255 they also varied after support. On 014, 038, 093, 106 and 200 the reference opening made two gaps. Support filled both with a needed pair. With 512 draws each there were 16–21 distinct boards before support, one after it and respectively 217, 512, 34, 4 and 163 after move two. No fixed reference route won on any of those five.
- On 016 and 019 we repeated the reference clear on 512 new Standard attempts per board using `Random(224)` and one 32-bit draw per attempt. Each level produced 512 distinct boards after move one. Neither fixed route won. On 016 the first three strokes remained playable on every draw. On 019 there were 19 different suggested Salt diamonds. In 480 attempts the old second stroke was already unavailable. These checks measure route reuse, separate from the [campaign results](spreading-boards.md).
- All 19 compulsory lessons remained playable with the first draw from each generator seeded 0–511 at Standard pace. None finished the deal. The guide on 011 left 13 Salt and 14–15 Wands, then both live hints left 6–10 Salt and 12–15 Wands. On 016 the compulsory diamond left five Salt and a Knot. The required shuffle on 019 left seven Salt and a Knot, then the optional diamond left two Salt and the Knot. On 020 both gauge moves worked for seeds 0–63 at all ten paces. The first trace produced 12 distinct boards at each pace.
- The 27 blind-player tests passed before the [two-group run](spreading-boards.md#random-adaptive-refills--version-91). The five confirmed misses still block the difficulty check. All five, plus 016 and 019, also have new layouts and goals in `codex/goal-minimum`. The Knot and minimum-goal versions of 013 differ.
- The 17-file regression run started on `8d79de0` with version 91 and passed 1,637 tests, including the phone-sized reduced-motion widget replay of all 260 reference clears. These deterministic clears exercise the controls. The fresh-draw checks above and the separate campaign simulation measure variety and difficulty.
- On the combined branch through `a849af6`, Flutter analysis, 63 save and startup tests and 20 focused tests passed. The latter include live hints on 011, 016 and 019, an alternative to the trace and diamond, tap, lift and cancellation on the second Fool, the gauge on 020 and the earned card. Flutter widget checks used English, Portuguese and Spanish and included reduced motion. Historical version 90 replay and a current checkpoint after retry passed. The app resets incompatible saves on launch. No device upgrade, physical sound or haptic check was performed on this branch.
- The campaign, board-mark and mechanic-rotation run passed 338 tests. The rotation test now checks the planned Fool practice on 020 even with the optional reserve hint. The log, Wheel, return and campaign run passed 327 tests, including a seeded 019 export at Skilled pace. These runs overlap. The export test reads the current version and the live pace targets.
- The numeric audit still finds 329 targets below three on 221 levels at each pace. No refillable quota was already satisfied by opening stock. The separate minimum-goal, falling-Knot, teaching and Gilding revisions are outside this run. Coordinate the next save version and repeat the following checks after integration.

### Combined goals and refills · version 92

On December 28 the player requested the changes from `codex/goal-minimum` on `codex/random-refills`. The goal changes were in the working tree at `bafc726`. The refill branch includes save compatibility through `a849af6`. Their separate development builds used 91 for incompatible boards. See the [save rule](../mechanics.md#moves-lives-and-progress).

- [x] Compared the merged catalog with both sources. Retained all 329 increased counters on 221 deals and the 164 changed move limits. All 1,033 targets meet the minimum at all ten paces. No refillable quota was met by the opening stock and credit. The 7,308 supply observations at Standard, Blazing and Retry Again included 45 where the quota was still unavailable when play ended, 26 of them Salt.
- [x] Retained the newer reserve example on 020 and its removal on 022. The [020 adjustment](00-the-fool.md#020--the-mooring) keeps the third Knot clear of the example. Both strokes worked on 64 draws at each pace. The first trace led to 12 different boards at every pace. The reference clear took 22 moves and the reserve route took 23.
- [x] All 19 compulsory lessons remained playable on 512 Standard draws each without completing the deal. On 011 the two optional hints left 6–10 Salt and 12–15 Wands. On 016 the compulsory diamond left five Salt and three Knots. On 019, independently finding the diamond left four Salt and three Knots. All 512 attempts on each of 016 and 019 produced distinct boards after move one. Neither fixed solution won. The available diamond took 15 different paths on 019.
- [x] With 24 draws from `Random(224)` per reference opening, all 260 first refills varied before support. On 027, 038, 093, 106 and 143 support made the first resulting board identical. Repeating these five across 512 draws gave 5, 21, 16, 16 and 16 different initial falls and 503, 9, 66, 4 and 9 boards after move two. No fixed route won on these draws.
- [x] The version 90 overrides reproduced every earlier board. Checked current seeded checkpoints and rejection of ambiguous version 91 checkpoints for all 260 levels. The save tests used simulated preferences. They covered retained settings, a fresh start and a second launch.
- [x] The 919 chapter tests included all 260 alternate move orders, the Strength replay, optional elastic partners, cancellation, repeated releases, reduced motion and audio events. On 249, 250, 257 and 260 any two remaining ends can pair and each release scores one. The full phone-sized reference replay passed all 260 boards before the final changes to 019 and the 088 Master budget. The two affected boards also passed separate phone-sized reference replays on the final revision. The 22 focused tests included alternative gestures, the second Fool, gauge, reward and alternate move orders for 019 and 020. The gestures ran in English, Portuguese and Spanish. These host checks do not verify physical sound or haptics.
- [x] Applied the December 28 [free Fool correction](../trumps.md#the-fool-in-the-redesign) from `d57b2eb`. No Salt diamond prompt follows the opening shuffle on 019. The second Fool appeared on arrival seven both after independent pairs and after the diamond. The hint followed the card. A tap, another trace, lifting and cancelling all worked.
- [x] Flutter analysis, 908 regression tests and 54 blind-player and pace tests passed. The [955 pace checks](../../test/campaign_pace_test.dart) used 937 expert attempts and 18 explicit test replays. None of these examples supplies a production draw or a move to the blind campaign simulation. The [088 Master limit](03-the-empress.md#playable-deals--version-92) preserves three-star routes at all retry stages. The one-Knot historical board retained its earlier limit.
- [ ] All 27 blind-player checks passed before the [two-group calibration](spreading-boards.md#combined-goals-and-refills--version-92). Before removing the 019 prompt, the first group reproduced the interval comparison on every level. Both groups then replayed the entire campaign with the final guidance. Of 106 misses, 42 were confirmed by both groups. The mechanic-use check flagged Stamp at 252 and Spark at 253. Preserve these findings when reviewing the remaining gaps. Do not adjust the target bands or choose production seeds to make the audit pass.
- [ ] Local main advanced independently to `d57b2eb` during these checks. It includes Gilding, introductory hints, Silver artwork and falling scrolls through board 94. Only the free Fool correction was carried forward from those later changes. These results cover the version 92 branch only. Reconcile the overlapping layouts, hints, engine, historical overrides and save version before integration. Repeat campaign and device checks on that combination.
### 019 · Free Fool hint

On board version 94, `codex/free-fool` removed the diamond suggestion after the opening shuffle. Six focused tests passed, including ordinary pairs through the seventh arrival, immediate and deferred use, lift and cancellation across English, Portuguese and Spanish. The iOS 27.1 simulator showed the English hint beside the arriving Fool. After rebasing onto the Scroll rename at `ff5940e`, regenerated localizations, Flutter analysis and all nine focused tests for 013 and 019 passed. The simulator check preceded the rename. Android and reduced motion were not rerun for this wording and hint change.

### Gilding review · version 93

The December 28 playtest correction limits Gilding to the [trace and actual hits](../mechanics.md#playable-fool-prologue). It replaces full rows, columns, enclosed areas and remote suit matches. The same review requested visible spread and live introductions. A later review rejected the small corner diamond and requested cell fills or borders. Dominique selected study B with a suggestion of gold leaf along the outer border. See [coverage in motion](../product-requirements.md#one-scene-one-puzzle-state).

Version 93 reserves a distinct save version for the Gilding correction. Separate goal, Knot and refill experiments used versions 91 and 92 for incompatible boards. This revision includes the [compatibility reset](../mechanics.md#moves-lives-and-progress) at `a849af6`. The previous coverage and supply remain available only for historical replay. The calibration uses the existing refill settings and seed pools. The three overlapping Gilding layouts at 056, 231 and 246 use the goal-minimum work’s additional obstacles. Check those layouts again with falling Knots, unrestricted adaptive draws and the revised Knot lesson.

The [introduction tests](../../test/board_introductions_test.dart) locate the live bubbles at 013, 021, 029, 057, 086, 109, 149, 169, 189, 192 and 212 in English, Portuguese and Spanish. On 021 they exercise the suggested trace, a different legal trace and a cancelled touch. The Eight, Nine and Ten each accepted their suggested tap and another legal stroke. On 022 they check a later blast and on 212 they check two new Flowers, both with normal and reduced motion. On 026 the four guided moves leave 32 ungilded cells, two Salt and two Sulfur.

The [campaign replays](../../test/element_campaign_test.dart) and [move-order checks](../../test/element_move_orders_test.dart) cover all 14 changed deals. Each winning entry gives paid moves and stars. A dash indicates no separate last-move fixture. The [companion routes](../../test/companion_replays.dart) used by the phone replay first clear 022 in 22 moves and 025 in 22 moves, both with three stars.

| Deal | Clear | Alternate | Recovery | Loss | Last move | First / 256 | Holdout / 256 | Clear rate |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| 021 | 13★★★ | 10★★★ | 27★★ | 36 | 36★ | 216 | 202 | 81.64% |
| 022 | 16★★★ | 16★★★ | 17★★★ | 36 | 36★ | 209 | 197 | 79.30% |
| 023 | 12★★★ | 15★★★ | 14★★★ | 31 | 31★ | 213 | 209 | 82.42% |
| 025 | 22★★★ | 26★★ | 30★ | 34 | 34★ | 218 | 212 | 83.98% |
| 026 | 14★★★ | 16★★★ | 14★★★ | 36 | 36★ | 256 | 256 | 100.00% |
| 028 | 20★★★ | 17★★★ | 26★ | 32 | 32★ | 211 | 214 | 83.01% |
| 031 | 12★★★ | 25★ | 17★★★ | 28 | 28★ | 201 | 213 | 80.86% |
| 037 | 16★★★ | 15★★★ | 18★★★ | 33 | 33★ | 203 | 194 | 77.54% |
| 056 | 19★★★ | 31★ | 31★ | 36 | 36★ | 196 | 189 | 75.20% |
| 082 | 20★★★ | 19★★★ | 25★★ | 33 | 33★ | 209 | 219 | 83.59% |
| 115 | 16★★★ | 16★★★ | 17★★★ | 26 | 26★ | 207 | 222 | 83.79% |
| 126 | 10★★★ | 14★ | 13★ | 16 | — | 143 | 135 | 54.30% |
| 231 | 19★★★ | 24★ | 24★ | 29 | — | 205 | 208 | 80.66% |
| 246 | 9★★★ | 14★★★ | 21★ | 24 | — | 218 | 216 | 84.77% |

The [campaign audit](../../test/element_play_calibration_test.dart) used two groups of 256 blind average players on the version 91 candidate before integrating the 019, 020 and save updates. All 14 Gilding deals met their bands. At 126, 18 moves gave 61.91% and 17 gave 56.25%. Keeping 16 with the revised opening gave 54.30%. The full check failed on four other deals, 042 (41.99%), 092 (98.83%), 163 (44.14%) and 254 (44.14%). None met the two-group threshold for a confirmed miss.

All numeric goals on these 14 deals stayed at three or above across the tested pace settings. Five refill seeds produced identical first settled boards for the sampled moves on 021, 022, 025 and 026. Repeat this check after integrating random adaptive supply.

The [phone replay](../../test/element_touch_replay.dart) matched painted cells to scored cells after each nonterminal move on all 14 deals. The revised 126 cleared in ten moves. Before combining branches, the iOS simulator showed the 021 hint and 212 pollen flight, and the Android emulator passed both interactions with the final border. With `a849af6`, Flutter analysis and 178 focused checks passed, including 019 and 020, the 021, 022 and 126 touch replays, historical saves and the compatibility reset. Physical sound, haptics and an on-device reset remain unchecked.

The version 93 promotion run on `a849af6` repeated both groups with `dart test/blind_difficulty.dart --check`. It reproduced the table and all four unconfirmed misses across 260 levels. Flutter analysis, 28 blind-player tests, all 14 move-order checks and the phone replays passed. The broader run passed 730 checks and exposed a stale practice test that skipped 020 because it had a suggestion. The [rotation test](../../test/mechanic_rotation_test.dart) now checks that the reserve lesson itself offers Fool practice, as the [schedule](../campaign.md#playable-fool-schedule) specifies. The corrected rotation and reserve suites passed 310 checks.

### Silver artwork · December 28

Checked the [selected Silver artwork](../artwork.md#board-pieces) on the 176 phone board at E3, B6 and F6. Flutter analysis and the [material and symbol checks](../../test/element_board_ui_test.dart) passed, including sign clearance and switching symbols on the board and in the goals through relaunch on 142. This artwork change leaves calibration unchanged.

### Integration checks

- [x] On `codex/campaign-compatibility` based on `288916a` (board 90), Flutter analysis and all 62 tests in `campaign_compatibility_test.dart` and `resume_deal_test.dart` passed. Checked current checkpoints across all 260 puzzles, older formats and versions, a missing version between deals, retained settings and repeat launch using simulated preferences. The earlier run on `8d79de0` included the Arcana reserve suite and passed all 339 tests. Device upgrades and the combined board revision remain unchecked.

- [ ] Version 90 is the Salt revision. Goal minimum and random refills use 91 and 92 respectively. Gilding and introductory hints use 93. The [scroll lesson](#scrolls--version-94) uses 94. Assign a fresh version to any incompatible combination. Verify the [compatibility reset](../mechanics.md#moves-lives-and-progress) on device from both an unfinished deal and the Path. Play 001, reopen and check compatible resume and retry.
- [ ] Recheck the [Fool lessons](00-the-fool.md#teaching-and-practice) after combining layouts, goals and refill changes. Revalidate required gestures across fresh draws on 001, 005 and 026. On 019, moving a Scroll can change the shuffle and remove the practice diamond. Verify that the diamond remains available without guidance and the free Fool hint follows the arriving card. Check optional follow-ups on the board actually dealt.
- [ ] Recount all live and pace-adjusted targets, including obstacles. Verify enough reachable units, matching preview and tray, progress and completion. Check every affected debut, practice deal and later wave through the app.
- [ ] Run the [blind-player and campaign checks](../product-requirements.md#level-validation) on the combined version. Rerun both cohorts across all 260 deals with adaptive play. Record shortcuts, residual misses, device checks and gaps separately from the [version 90 results](spreading-boards.md#calibration).
- [ ] Record which chapter studies and gameplay crops were reviewed, and which were accepted for replacement.

### Numeric goals · board version 91

The December 28 playtest clarified that the minimum applies to every numeric goal, including obstacles. The player also confirmed that any two of the six elastic ends may connect and that each released pair counts once. The [campaign goals](../mechanics.md#campaign-goals) and [elastic rules](../mechanics.md#elastic-bands) govern these changes.

This check covers the goal branch based on `bafc726`. Level 011 retains the version 90 Salt correction. Version 91 changes 329 undersized goals across 221 deals, adds the corresponding pieces and adjusts 164 move limits within their existing tiers. No lesson, tier, production seed list or arrival interval changed. The chapter tables give the new objectives, routes and clear costs.

- [x] All 1,033 starting counters on 260 deals meet the minimum. The [quota test](../../test/element_campaign_test.dart) checks all ten pace settings, including retries, and compares refillable objectives with opening stock and credit.
- [x] The saved overrides reconstruct every version 90 board from `bafc726`. Historical replay, saving again and restarting were checked with [the resume tests](../../test/resume_deal_test.dart). On 249, 250, 257 and 260 every end reaches all five partners. Each pair awards one point and the other ends stay anchored through save and restore.
- [x] Each of the 260 reference routes earned three stars on the standard deal. The replay audit checked 1,841 stored lines through win or loss, including the companion routes. Four additional [last-pair routes](../../test/strength_replays.dart) completed 249, 250, 257 and 260 in 12, 9, 15 and 17 moves. Each reference clear finishes the bands before another objective.
- [x] The [Strength widget tests](../../test/strength_widget_test.dart) replayed the chapter in the Flutter test host. The live gesture checks covered English, Portuguese and Spanish, including cancellation, repeated releases, the elastic cue and reduced motion. On 019 the suggested diamond collects six of ten Salt. The seventh arrival is the practice Fool. The engine accepts a trace with him still available. Follow-up shapes and builds vary with the draw.
- [x] All 260 deals supported [different winning move orders](../../test/element_move_orders_test.dart). The focused rerun passed on 017, 024, 041 and 155, including both goal orders on 024 and 041.
- [ ] All 27 blind-player and mechanic tests passed. The [blind difficulty check](../../test/blind_difficulty.dart) ran 133,120 attempts across two groups of 256 players on this branch. The combined clear rate fell in range on 140 deals. Both groups confirmed 58 misses. The other 62 misses need review. These figures use the refill and Knot rules of this branch. Repeat after integration.

  | Clear rate | Confirmed by both groups | Outside the range without confirmation |
  |---|---|---|
  | Below target | 015, 016, 017, 020, 024, 027, 034, 052, 067, 070, 077, 108, 111, 132, 142, 152, 155, 158, 175, 181, 182, 193, 200, 209, 214, 220, 223, 228, 234, 235, 252 | 014, 035, 040, 045, 050, 051, 061, 068, 073, 074, 088, 089, 109, 113, 118, 126, 127, 128, 130, 145, 146, 151, 154, 163, 168, 178, 184, 188, 206, 211, 221, 225, 236, 238 |
  | Above target | 039, 042, 047, 049, 062, 063, 064, 069, 076, 104, 114, 119, 121, 153, 157, 166, 171, 173, 180, 187, 194, 199, 201, 207, 226, 237, 250 | 030, 053, 059, 091, 100, 103, 106, 116, 123, 124, 133, 141, 156, 172, 192, 202, 204, 208, 213, 229, 232, 246, 248, 253, 254, 256, 257, 258 |

- [ ] Four [pace tests](../../test/campaign_pace_test.dart) first fail at 017. The stored expert attempts miss three stars for Skilled, Blazing, Master and the first close retry. Independent fixture searches also left gaps at 033, 088, 108 and 221. These are separate from the standard reference clears.
- [ ] Recheck the combined revision with falling Knots, the new first-refill supply, opening hints, Gilding, the optional second Fool and the reserve lesson. Local main at `a849af6` now includes the optional Fool, reserve lesson, earned-card feedback and a reset for incompatible saves. Its suggestions on 020 and 022 differ from this branch. Reconcile those suggestions, the checkpoint version and the historical overrides before integration. Test current saves and the incompatible-save reset separately from historical replay. Recheck the remaining chapters through the app, native devices, audible feedback, haptics and both motion settings. No combined or device pass is claimed here.
## Scrolls · version 94

The December 28 playtest replaced the rope with [scrolls](../mechanics.md#campaign-goals) and confirmed that both states fall with the piece. The [013 lesson](00-the-fool.md#teaching-and-practice) uses three Scrolls. This revision includes the reserve lessons, compatibility checks, Gilding, introductions and Silver through `9632192`. Historical versions through 93 retain fixed obstacles. Versions 91 and 92 belong to incompatible development catalogs.

- [x] On the internal [Scroll rename](../mechanics.md#campaign-goals) based on `231d934`, compare all 260 boards and saved overrides after mapping the field names. Only the identifiers changed. The 55 Scroll deals, all move limits, refill settings and localized text match. Check guide unlocks and progress from earlier builds, new playthrough exports and the two hits on 013. Keep the catalog fingerprint check for offline analysis.
- [x] Check the full sheet, exactly half the paper between the rolls, a miss, a fall and full release. The first hit reveals the piece at 40% opacity. Accessibility and the blind player see its identity only when exposed. The piece remains unavailable until release.
- [x] Use board controls in English, Portuguese and Spanish. Check the suggested traces, cancellation, a longer trace, an independent opening, disabled haptics and reduced motion. After the alternate rectangle, follow the scroll down to C4 and release it there. The suggested route leaves two Scrolls and 18 moves of independent work in the reference clear.
- [x] Before integrating version 93, the Tarot Duo iPhone simulator and a read-only Android phone emulator passed the two-hit lesson, a longer opening with reduced motion and the alternate opening. The combined build passed those three tests again on the iPhone simulator, plus the iOS haptics capability check. Physical feedback still needs hardware.
- [x] Check the first two draws across ten paces and 64 seeds per pace. The C3 opening gave 4–5 distinct first draws and 8–10 second draws per pace. Check two hits in separate waves of one move on 049, with the same scroll changing position.
- [x] Replay all 400 recorded routes on the 55 affected boards, including a three-star clear on each. Verify 019’s first diamond and second Fool, 020’s gauge, campaign audio, the blind player and historical replay. After the optional second shuffle on 019, another scoring diamond is possible on some draws.
- [x] On the combined catalog, check the 013 and 056 reference clears through phone-sized board controls. The six updated 056 replays include a 21-move three-star clear, a 26-move clear without a diamond, a 34-move alternative, a 33-move recovery and both outcomes on move 36. The full phone replay started before the merge was stopped when superseded.
- [x] Flutter analysis passed on the combined version. All 30 blind-player checks and 24 focused UI and move-order tests passed. The broader run passed 514 checks and exposed five stale pace tests after the Gilding update. Replaced the affected test routes without changing production draws. All 34 pace, slide and motion checks then passed.
- [ ] Reconcile the other catalog edits before the next combined audit. Of the 55 boards, 52 have a starting target under three, 51 have fewer than three Scrolls as a target and 52 restrict the seed pool. The other goal and refill layouts for 013 differ from the tested lesson. Retain the lesson and verify both strokes on fresh draws.
- [ ] Rebalance the affected deals with the pending goal and refill layouts. The combined `dart test/blind_difficulty.dart --check --choices` audit of 260 levels used two cohorts of 256. Level 013 cleared 399 times (77.93%). The audit failed with 27 deals outside their bands. The 23 Scroll deals were 016, 019, 020, 027, 032, 034, 038, 039, 040, 042, 049, 052, 055, 056, 068, 077, 092, 112, 135, 141, 168, 175 and 234. The other deals were 104, 163, 213 and 236. Both confidence intervals missed on 032, 034, 040, 052, 056, 068, 092 and 234.
- [ ] Check 056 and 234 first. The revised Gilding layout on 056 fell from 75.20% with fixed covers to 43.16% in this campaign. Of 291 losses, 258 still needed Scrolls and 147 needed Sulfur. On 234, 155 attempts cleared (30.27%). Of 357 losses, 350 still needed Lead and 301 needed Scrolls. Both deals already allow 36 moves. Recheck access to the pieces after a fall. Unfinished counters can overlap.
- [ ] Repeat the Android checks on the combined catalog. Check physical feedback, the installed-save reset and later waves with both motion settings.

## Earlier implementation checks

The checked items below describe earlier builds. They do not certify the changes above. In particular, the former fixed Knot, gold rim and seed pools have been superseded in the design.

- [x] Use one playable definition per level, including the 48 animal objectives.
- [x] Verify all earlier saves through restart.
- [x] Replace 113 rank objectives. Vary Salt with suits on 011 and 012 and allow occasional suit goals later.
- [x] Check that the rendered countdown has one counter per goal and includes the animal when present.
- [x] Verify every removable obstacle has a matching counter. Hatching and sliders remain fixed.
- [x] Keep the original 001–010 onboarding and ramp towards five mechanics, varying between two and six.
- [x] Verify sustained rotation against observed play after the redistribution.
- [x] Verify that all 120 spreading boards are 8 × 8 with a single spreader.
- [x] Replay one move on each of the 125 distinct spreading or Canal boards in the [iPhone simulator](../../integration_test/spreading_boards_test.dart). Check for previews before release. Growth begins only after the move resolves.
- [x] Verify two-hit Knots, retightening after a miss, connected artwork and independent release.
- [x] Verify that two waves hitting the same Knot or Shutter on one move leave it blocked with one hit remaining.
- [x] Verify Gilding starts empty, outlines the entire rim, leaves the center transparent, persists through refills and requires full playable coverage.
- [x] Verify that a miss adds two distant Flowers when space permits and a hit prevents pollination. Replay 225 to check that later waves show the piece after the Flower clears.
- [x] Verify direct pip hits on Stone and marked-side hits on Shields and Cogwheels.
- [x] Check all four pieces at phone size. Run the tray, accessibility, localized help, sound and haptic tests.
- [x] Verify adaptive recovery, retry pressure and partial progress for each mechanic.
- [x] Verify blind play uses the visible rules for all mechanics and flag missing coverage on future additions.
- [x] Verify winning routes, recovery, losses, alternate move orders and saved games.
- [x] Run both deterministic calibration groups, review difficulty tags and report remaining misses and rotation gaps.

## Canals

Version 88 has 27 routes on 20 boards. Each route covers six to eleven squares. The 205 squares include 54 permanent seeds and 151 dry squares. Fourteen boards have one route, five have two and 253 has three. The [board tests](../../test/board_marks_test.dart) check shared seeds, crossings, active gates and independent completion. The [calibration report](spreading-boards.md) records both cohorts.

- [x] Check that all routes are disjoint, including seeds and future gates. Keep the inlet attached to its own gate and center the element artwork over each square.
- [x] Resolve the late rotation gaps, the quota minimum at 210 and crowded goal limits starting at 034. Keep the first ten levels unchanged when reviewing the 005 miss.

- [x] Move Mirrors before assigning the [Canal lesson and practice](../campaign.md#playable-popess-schedule). Update the registry, rotation tests and opening and refill plans together.
- [x] Trace suits and activate elements normally on filled, gated and future squares. Verify that refill changes the piece without moving the route or resetting progress.
- [x] Author an ordered route for each Canal. Validate the size limit of one to three independent canals and check that every successive gate can be hit.
- [x] Verify two permanent seeds per canal, gate order, independent progress and completed routes. Resume 253 after filling one gate and compare all three gates with the original deal.
- [x] Check gate hits in later waves and through rotation.
- [x] Test one shared goal with routes of six and eight squares. Expect a target of ten and zero progress. Exclude the four permanent seed squares. Each newly filled square reduces the counter once, including the last square of each route. Repeated hits on filled squares give no credit.
- [x] Check the Canal art, water movement, counter, gestures and accessibility at phone size. Verify the help demonstrations in English, Spanish and Portuguese and test audio and haptic dispatch. Physical playback is tracked below.
- [x] Verify partial progress in adaptive play and legal decisions by the blind player. Run deterministic rotation, opening and refill checks, route verification and calibration on affected levels.

## Opening mix and covers

- [x] Mix an element and obstacle from 013. Use Salt with Wands and Cups on 011 and 012.
- [x] Prefer eligible goal elements for covers, then other elements, then pips. Verify openings, later spreads, tutorial strokes and refill supply separately. The [opening audit](../../test/board_marks_test.dart) checks for uncovered elements with higher priority. On 081 the guided rectangle keeps the element free and covers the Cup on B4.

## Previous interaction review

- [x] Verify that a Shutter stays partly open after a miss while a Knot retightens. Both block the piece until the second hit removes the obstacle.
- [x] Test each blocker over a burning element and Ink layered over a Knot.
- [x] Check that every blocker holds elements, cards and pips through partial hits and later waves. Gilding leaves playability unchanged.
- [x] Reveal every trump five levels before the chapter ends. Award ten distinct single fragments, preserving the opening ten.
- [x] Count objectives including animals. From 076 through 260 the counts for two through six goals are 9, 19, 46, 74 and 37.

## Illustration fixes and in-game review

- [x] Check symbol spacing on the board and in the goal tray on 072. Verify the simpler Mirror and the space around pieces in three separate canals on 253.

- [x] Inspect the centered Flower, joined sailor’s Knots and shoji Shutter in the previous artwork review. Check the Gilding rim and transparent center on 021. Verify the card hint clears the formed cards on 005.

- [x] **Flower** — Match the existing suit icons’ line weight, shading and palette at Coin size. Show petals opening and pollen leaving the flower when it spreads to two distant cells. Review the resting, spreading and cleared states.
- [x] **Knot** — Draw a simple sailor’s knot at Coin size with readable over-and-under strands. Center it over the hidden piece. Check joined cords, partial loosening, retightening and independent removal on the board.
- [x] Hide the piece behind closed shoji panels and show it at Vine opacity through the opening. Verify the closed and partially open states on 057 and removal on the second hit in the board tests.
- [x] **Gilding** — Surround the cell with a gold rim. Keep the center transparent, including where another mechanic occupies the square. Check isolated cells, neighboring rims and the full board.
- [x] **All mechanics** — Audit every board for side or corner badges. Center each cell mechanic and keep its silhouette readable. Use transparent assets without backgrounds except in previews.
- [x] **Consistency** — Run the phone-size path preview, gestures, feedback and return to the path for all 260 deals. Check cue dispatch and timing through later waves in automated tests.
- [ ] Confirm the Canal animation, tactile strength and audio balance together on a physical phone. The iPhone was unavailable during the version 86 review.

## Blocking and interaction checks

- [x] Test all five covers over pips, numbered cards and Salt. Check partial hits, element-led traces and release in the [board mark tests](../../test/board_marks_test.dart).

- [x] Check for unintended activations and movement during multi-wave cascades. A hidden piece cannot start, extend or complete a move, activate, burn, spread, age, fall, or score.
- [x] Check that matching pips can hit the blocker directly. Reject adjacency, element-led clearing, and tracing through the hidden piece.
- [x] Verify that clearing Ink over another blocker only removes Ink. Keep the underlying piece unavailable until the last blocking layer is gone.
- [x] Verify that Gilding alone never blocks a piece and that it cannot unlock a piece under another blocker.
- [x] Check that blind play, adaptive help, move suggestions and accessibility expose only available actions and visible information.

## Goal supply and adaptive calibration

- [x] For each goal supplied by refills, count the opening stock and record the first refill cycle by which enough pieces have appeared to meet the quota. In general, aim for at least three substantial refills before the full quota has been available. Distinguish supply from the move on which the player finishes the goal.
- [x] Test a separate pause for each unfinished goal. Ideally, when a move makes no progress on that goal, skip its supply for the next refill cycle only. A move can advance one goal and pause another.
- [x] Let adaptive play adjust both the supply target and the pause. Compare deterministic runs at standard pace, under added pressure and with recovery help. Check that a pause cannot starve a goal or leave too few moves to finish it.

The [refill audit](README.md#refill-timing) sampled 2,436 refillable quotas per setting. On version 89 no quota was fully available at the opening. Full supply took at least three substantial cycles in 2,079 standard, 2,079 Blazing and 1,725 Retry Again samples. The deal ended before full supply in 4, 39 and 6 samples respectively. The four standard cases occurred on 025, 030, 126 and 243.

## Validation follow-up

- [x] Run both [calibration groups](spreading-boards.md) for the current blocking rules. Review combined rates separately.
- [x] Review combined misses in the [calibration table](spreading-boards.md). Preserve the opening lessons.
- [x] Verify all 260 combined rates against the level targets. On version 89, 260 combined rates meet their bands. The two groups confirmed no misses.
- [x] Repair the stored three-star clear for 014 and the animal escape route for 113. Confirm distinct alternate routes for 200.
- [x] Verify all retry tiers, alternate orders, legacy saves and companion escapes after the schedule change.
- [x] Rerun the full campaign checks after resolving the Knot and Shutter distinction.

## December 28 level badges

On `codex/hard-badges` based on `d57b2eb` (board version 94), the Path, launch and play checks passed for Normal in English, Hard in Portuguese and Extra Hard in Spanish. The oval and short-screen widget checks passed. After removing the diamond separator, the three tier checks passed again and level 049 opened through play on the Tarot Arcana Review iPhone simulator. The launch screenshot confirmed the spacing. Android device rendering and the concurrent refill branch remain unchecked. No gameplay or calibration changes.
