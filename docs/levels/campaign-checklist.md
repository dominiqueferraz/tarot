# Playable campaign checklist

Keep the [rules](../mechanics.md) and [planned mechanics](mechanic-plan.csv) authoritative. Check off a line only after verifying the indicated build. When a rule changes, reopen its checks for the affected deals. Record the revision, catalog version, tests, device coverage and remaining gaps. Keep prior evidence under its original version.

## Local recovery · version 143

January 1 promotion over `de2e4f7`. The owner requested local integration without difficulty calibration. Combined version 142 with the [adaptive rolls](../mechanics.md#independent-shape-rolls) and [local recovery](../mechanics.md#stranded-targets) from the version 140 trial. Count border hits in placement decisions. Keep completed-goal supply limits and existing gameplay on 001–010. Advance the board version to reset incompatible runs.

- [x] Reviewed the three existing border captions (`shapeSweep`, `elementShapeBlank`, `shapeCardsRule`) in English, Portuguese and Spanish against main. The guide baseline includes those changes. No guide wording changed in this promotion. All six localized phone and tablet layout checks passed.
- [x] All 68 blind mechanics and player checks passed. The seven last-exit checks passed with current cases for deferred Tin and Silver on 173 and an Ink response on 239. On 239 verify a Phosphorus trace without an arrival both before and after that response.
- [x] Analysis and goal validation passed. The combined regression run passed 663 checks including all ten refill safety tests. Fresh runs on 156, 179, 188 and 203 reached emergency recovery, restored twice, exhausted the move budget and restarted. Together with the blind-player and guide checks, 737 passed.
- [ ] The one failure was the existing 026 G2 conflict between the teaching Scroll and the opening-cover priority. Neither the requirement nor the test changed.
- [ ] No combined difficulty conclusion. The owner excluded difficulty calibration for this promotion. Physical feedback and mobile playtesting remain open.

## Local recovery · version 140

January 1 trial on `codex/local-deadlocks` over `ab52d03`. See [shape rolls](../mechanics.md#independent-shape-rolls) and [local recovery](../mechanics.md#stranded-targets). No changes to element rules, openings, production seeds, move limits or quotas.

- [x] All 68 blind mechanics and player checks passed. Two fresh personal-profile campaigns (decision seeds 0 and 10000) won 348 of 520 first visits. Of 11,939 eligible turns from 011, 5,745 used 7.5%, 1,974 used 12.5%, 1,999 used 20% and 2,221 used 30%. There were 1,753 positive rectangle rolls and 1,627 positive diamond rolls. Local recovery supplied 343 pairs, 43 blanks and 726 numbered cards. These are opportunities. The sample does not establish a change in win rate or deadlock frequency.
- [x] A focused test kept a crystal out of reach through four scoring Cup moves. Another verified a received Three could strike an isolated crystal while a distant Two stayed on the board. On 015 the live preview showed a Three at F4 reaching the corner crystal at G5.
- [x] Following the owner correction, restored How to Play to the initial wording and verified all three languages at phone and tablet sizes. The review check rejected a new paragraph and separate edits to an existing caption in each language. An unrelated translation passed.
- [x] Flutter analysis, goal checks, the 24-player shape study, campaign compatibility and save restoration passed. The first focused run passed 58 tests and failed nine when the new draws changed their setup. Retested the denied Sulfur diamond on 118, numbered support on 016, growth response on 103, 219 and 239 and last-resort recovery on 156 and 203 with fresh current-catalog runs. All seven passed.
- [x] On January 1 the owner requested fixes for the two remaining recovery tests. A search over legal independent moves on the current catalog reached emergency repair after nine moves on 179 and eight on 188. Both setups use the live engine and current save writer. All four recovery cases passed, including the extra checks for the repair flag after each restore, stranded turns after the first restore and supplied cells after the second. Each continued to a loss at zero moves and restarted with its full budget. Flutter analysis and all 52 checks in the refill safety, target recovery, resume and campaign compatibility suites passed.
- [ ] The full two-cohort difficulty audit timed out at 15 minutes. No complete balance report was produced. Recheck the affected deals before promotion.

## Combined shapes, tracing and completed goals · version 142

January 1 local promotion over `985b525`. Main advanced to 139 during validation. The combined catalog uses 142 to distinguish it from the separate recovery branch at 140 and the shape worktree at 141. Keep the 020 gauge lesson, the completed-goal cutoff and the 017 Scroll adjustment together. Earlier device results and player samples below describe their respective builds.

- [x] Regenerated English, Portuguese and Spanish. Analysis and six focused checks for denied, retained and newly supplied shapes passed.
- [x] The combined run passed 1,000 checks and identified two failures. At the same seed on 239, always taking the first option now ends after 36 moves without a takeover or a growth response. Rotating the choice by move number reaches the numbered response on move 27. All ten refill safety tests passed on rerun, with every response assertion retained. Analysis passed again.
- [ ] The other failure is the existing 026 G2 conflict between the teaching Scroll and the opening cover check. Neither changed.
- [ ] The owner explicitly skipped the difficulty audit for promotion. No combined difficulty conclusion. Physical gesture feel and a fresh mobile run after the refill merge remain open.

## Short swipe previews · version 141

January 1 on `codex/shape-border` over `ab52d03`. The owner asked for more forgiving [pointer tracking](../mechanics.md#pointer-tracking), agreement between preview and release and continued diagonal tracing. Input only. No change to the catalog, move rules or save version.

- [x] On 017 a short angled E1–F1 swipe used to show only E1 at both 8% and 11% from the top of F1. Only the second release spent a move. Both now preview E1–F1. On 021 a tentative D4–E4 preview gives way to D4–E5–D6–C5–D4. Compared the settled board and gilding with the previewed move on each deal. Cancelling spends nothing.
- [x] Flutter analysis and 104 focused tests passed. All three integration checks passed on Tarot Duo Tests (iOS 27.1) and the Android API 37 phone emulator, including sparse movement, quick and held releases, and the 016 diamond displaced 0.46 cell with sparse and dense samples.
- [x] Rebased on `da74e75` and retained the 020 gauge lesson and reverse gesture. Regenerated all three localizations after stale generated text failed four checks. Analysis and all 347 tests in the seven affected UI suites then passed, including live teaching in English, Portuguese and Spanish.
- [ ] Physical thumb feel remains open. Device checks above preceded integration with 020. The owner requested no difficulty check during promotion.

## Shape borders and cancellation · version 141

January 1 on `codex/shape-border` over `ab52d03`. The owner extended [shape hits](../mechanics.md#interior-hits) to the perimeter and moved the cancellation × to the pointer. Recheck all 260 deals. The [017 adjustment](00-the-fool.md#017--the-broken-road) keeps its targets and move limit.

- [x] On 001 the running board shows the × at C3 after tracing A4–B4, follows a further diagonal movement, spends nothing on release and resumes on returning to B4. The closed Cups square previews B2, a Coin. Passed on the Tarot Duo Tests iOS 27.1 simulator in fast mode and the API 37 Android phone emulator in fast, slow and reduced motion. Captures and device checks preceded the save number and English caption refinements.
- [x] The catalog goal check and 24-player Normal shape availability check passed. Verified the opening and follow-up on 016, the narrow-corridor regression on 017 and directionless shape hits. The interior score still excludes the perimeter.
- [x] Analysis passed. On 141 all 386 focused score, save, resume, gesture, shape and card checks passed, including reset between deals. The blind and shape suites passed 90 checks after correcting visible suit selection for blank fills on element outlines. These counts overlap. The broader run before the final save number change passed 868 checks, including live teaching and help in English, Portuguese and Spanish, with one failure on 026.
- [x] On 141 the personal smoke sample (0–3 and 10000–10003) completed all 2,080 visits to 260 levels. Of 1,210 wins, 370 earned one star, 227 two and 613 three. Median winning length was 22 moves. Losses included outstanding Salt on 334 visits, Scrolls on 194 and Gilding on 135. On 017 two players won and all six losses lacked Salt. Eight players cannot establish difficulty.
- [ ] The full campaign audit started before the blind blank correction and timed out at 15 minutes without results. Run both 256-player cohorts on the combined rules before drawing balance conclusions, including recovery and retry comparisons.
- [ ] The existing 026 G2 opening-cover conflict remains. The specified teaching Scroll and general opening priority conflict, so neither requirement was changed. Physical audio and haptics, complete balancing and the missing current goal-review report remain open.
- [x] Before the completed-goal merge, the shape branch used 141 over main at 138. Compact signs and local deadlocks remain separate. Reconcile their overlapping rendering, recovery, save and test changes when integrating them.

## Completed goals · version 139

January 1 on `codex/finished-elements` over `ab52d03`. The owner requested the [completed-goal cutoff](../mechanics.md#shared-refill), then exempted pips. This keeps 010 playable with its four-blank cap and refill streak limits. The changed draw sequence advances the save version. No changes to production seeds, opening boards, quotas, budgets or the personal profile.

- [x] Flutter analysis and 68 blind-player and mechanic checks passed. The blind player observes current pieces and goals and uses the live engine for supply. The campaign run through 001–260 checked the move budget, blank cap and closing scores.
- [x] Twelve focused checks cover all eight ordinary element families, a completed suit, Gold and Flowers, and repeated falls. Across 512 seeds, the stroke collecting the last Salt supplied no new Salt with or without a surviving crystal. Checked the localized goal tip on 011 in the Flutter widget harness.
- [x] The denied-diamond control using 118 now gives the test a Sulfur quota of 14 so its parcel can hold four corners while unfinished. The live quota remains seven. The paired control and blocked diamond passed. Updated 137’s Bell recovery case to exercise repair with the new draws.
- [x] All ten refill safety checks passed. On 203 the current-deal test selects moves with few replies to trigger recovery. The saved game resumed, preserved the independent play, reached the same loss and restarted.
- [x] The 24-player shape sample, rotation, goal quantities, compatibility and English, Portuguese and Spanish tooltip checks passed. The combined run had one failure on the 118 control, which passed separately after the change above.
- [x] Eight personal first visits per deal (0–3 and 10000–10003) completed 2,080 attempts without engine errors. Wins fell to 1,055 from the 1,169 recorded for 138. Salt remained unfinished 393 times, Scrolls 187, Gilding 147, Sulfur 137 and Copper 124. A loss can have several unfinished goals. These samples include campaign pace changes and cannot establish individual difficulty.
- [x] Combined with the 020 gauge lesson on `da74e75`. Preserved both sets of translations and level notes. Analysis, 204 functional checks including shape availability and eight focused teaching checks passed on the combined branch.
- [ ] The original difficulty audit timed out after 15 minutes. The owner stopped the direct rerun during promotion. Difficulty, rebalancing, mobile motion and physical audio and haptics remain open. The separate `codex/local-deadlocks` work uses version 140 and overlaps supply, recovery and tests. Reconcile and verify that combination when integrating it.

## Reserve introduction on 020 · version 138

January 1 on `codex/gauge-intro` from `ab52d03`. The [live lesson](00-the-fool.md#020--the-mooring) explains charge before the optional opening. No change to supply, charge, awards or saves.

- [x] Reproduced the missing rectangle hint after reversing the opening trace. Verified the same setup in both directions through the board controls, with normal and reduced motion respectively. The gauge stayed empty on setup and reached 9% after the cascade on a missed draw. Checked the pointer above the gauge at 360 × 740 and 800 × 600.
- [x] Flutter analysis, 13 reserve UI tests and eight focused teaching checks passed. Both suggestions could be declined. The English, Portuguese and Spanish bubbles cleared the suggested paths at 360 × 740.
- [x] Repeated analysis and all 21 focused checks before promotion from `ab52d03`. Concurrent edits in the Fool notes, translations and checklist were separate from this lesson. Board version 138 remains current.
- [ ] Native device checks remain open.

## Shared refill demand · version 138

January 1 on `codex/connected-refills` over `9edb530`. The owner requested one [shared refill calculation](../mechanics.md#shared-refill) including Gilding. Both shape probabilities remain 3/40. No changes to moves, quotas, openings, production seeds or the personal profile since 137. The board version advances for the change to future supply.

- [x] Compared fresh personal first visits on 001–049 with the recorded version 137 aggregates. The same two cohorts used decision seeds 0–255 and 10000–10255. Campaign pace can diverge. The first candidate held back any surplus material when connected pips were scarce. Across the 11 Gilding levels, misses fell from 968 to 814, but Salt misses rose from 1,604 to 1,789. Retained hit-based allowances for materials behind average completion and measured again.
- [x] With that refinement the same 5,632 attempts yielded 3,337 wins (59.25%), up from 3,246 (57.63%). Gilding misses fell to 828 and Salt misses rose to 1,616. One attempt can miss both. Approximate paired 95% intervals from the 512 players’ mean changes across those 11 levels were +0.60 to +2.63 percentage points for wins, −3.25 to −1.72 for Gilding misses and −0.54 to +0.97 for Salt misses. These are descriptive intervals on a tuning sample. Played rectangles per 100 moves rose from 14.13 to 14.56 and diamonds from 2.58 to 2.62. Across all 25,088 visits the tester won 17,635 versus 17,562.
- [x] On 027 wins rose from 343 to 367, Gilding misses fell from 112 to 92 and Salt misses fell from 67 to 63. On 041 wins rose from 256 to 286. On 023 wins stayed at 202. On 048 Gilding misses halved to 17 but Salt misses rose from 375 to 390, with wins down from 113 to 106. On 049 wins went from 110 to 109. Checked 027 through a real Cup drag in the running Flutter widget harness, with five squares gilded after the first refill.
- [x] A separate sample of 128 personal players (2000–2063 and 12000–12063) on 021, 023, 027, 028, 031, 035 and 049 gave 557 wins versus 552 in 896 visits. Gilding misses fell from 170 to 158, Salt misses rose from 246 to 253. The eight-player full campaign check finished all 2,080 visits with 1,169 wins versus 1,182. This small sample cannot establish campaign-wide improvement.
- [x] Flutter analysis, goal validation, the 24-player shape check, pace, campaign compatibility, orchard, rotation, ranks and moving obstacle tests passed. Refreshed the current-catalog recovery cases on 173, 179, 203 and 239. All 162 final checks in the blind, campaign, last exit and refill safety suites passed.
- [ ] Full campaign calibration and rebalancing, mobile motion, physical audio and haptics remain open. On 026 the teaching Scroll at G2 still conflicts with the general opening-cover priority. The 12 previously selected reserve-Pope stress seeds on 191 finished without a repair exception on this version. That sample does not establish general recovery safety.

### Local promotion · version 138

On January 1 the owner requested local promotion and explicitly excluded the full difficulty check. Stopped that run without using partial results. Local main was still at `9edb530` with board version 135. Its separate app version edit stays outside the promotion. The change to 138 resets incompatible runs while retaining settings and playthrough history.

- [x] Flutter analysis, goal validation and 176 checks passed on the combined checkout, covering blind decisions, saves, campaign rules, moving obstacles, refill safety and last exits.
- [ ] The 026 opening-cover check still fails at G2. The route suite also requires `docs/levels/goal-review-138.csv`, which is missing. No older route report was substituted. Leave both checks open for follow-up.

## Goal parcels · version 137

January 1 on `codex/connected-refills` over `9edb530`. The owner extended [refill pacing](../mechanics.md#opening-only-stock) to every goal and asked to count hits to clear. Level 049 moved to 13 moves after the 12-move pilot won 17.2% of 64 attempts. No production seeds changed. The supply revision resets incompatible runs.

- [x] Checked the catalog for capacities below the shared target. On 135 the authored Sulfur capacity of three was below five. On 017 a Scroll reveal could copy a fifth grain after staged stock had reached four. Corrected both. A strict pause through the last move stranded two queued Scrolls on 089 at Standard. Retained deadline assistance, bounded to one parcel.
- [x] Repeated the 128-player [Salt study](#salt-availability-study--version-136) with the same decision cohorts and fresh deals. On 021, 023, 027 and 028, wins rose from 322 to 337 of 512. Salt misses fell from 150 to 116 and Gilding misses rose from 51 to 76. Among attempts missing Salt, with eight moves left the count short of grains fell from 106 to 29, the count with only isolated grains fell from 97 to nine and the count with only fully crystallised grains fell from 94 to 23. On the last move 15 were short, previously 11. On 028 alone, no Salt miss lacked enough grains eight moves out, while 32 attempts still missed Salt. On 023, wins fell from 60 to 51 of 128. The counts overlap. These results describe simulated play and include changes to campaign pace and decisions.
- [x] Compared aggregate results for the two 512-player first-visit samples through 049 with campaign pace, decision seeds 0–255 and 10000–10255. On 021, 023, 027 and 028, Salt misses fell from 694 to 469 and Gilding misses rose from 173 to 316. Wins rose from 1,230 to 1,338 in 2,048 attempts. The largest gain was on 028 (269 to 403). On 023 and 027, Gilding became harder and wins fell by 21 and 19 respectively. Across 001–049, wins moved from 17,626 to 17,562 in 25,088 attempts. The change redistributed difficulty.
- [x] On 049 at 13 moves the two cohorts won 54 and 56 times, 21.48% combined (Wilson 95% interval 18.15–25.25%). The fastest win took seven moves, the median 12. Among losses, 318 missed Salt, 241 Gilding, 115 Sulfur and 114 Scrolls. Checked the 13-move opening in the running Flutter widget harness. Eight personal players completed all 260 deals, winning 1,182 of 2,080 first visits.
- [x] Flutter analysis, goal validation and the 24-player shape check passed. Both blind suites and refill safety passed together (78 tests). The final campaign, moving obstacle, last exit and refill safety group passed 105 tests. Pace, compatibility, rotation, rank and orchard checks passed. The combined board marks and shape run had 94 passes and the 026 failure below.
- [ ] Full campaign calibration, further balancing, mobile motion, audio and haptics checks remain open. The general opening-cover priority still conflicts with the specified teaching Scrolls on 026 at G2. On 191 with a reserve Pope, seven of 12 deliberately selected stress seeds still exhausted incoming repairs (1400, 3827, 4997, 5330, 5338, 7733, 8996). This is not a prevalence estimate. A settled piece cannot be moved to create an exit and a Rite cannot be forced.

## Connected refills · version 136

January 1 on `codex/connected-refills` over `abd1026`, including the concurrent tracing and Stone changes. The owner approved the two [7.5% rolls](../mechanics.md#refill-variety), one additional connection under existing caps, a stronger free Fool, removal of the [follow-up ceiling](../product-requirements.md#level-validation), personal tester adjustments and a rework of [049](01-the-magician.md) within 15 moves. The new supply resets incompatible runs. No production seeds changed.

- [x] Compared the first completed visit to each of 001–035 in build 6333 (26 wins, nine losses) with 64 personal players on the corresponding version 134 catalog. Mean per-level total variation in free move shares fell from 26.74% to 21.91%. Mean absolute error in move count fell from 4.03 to 3.74. Three-piece traces rose from 26.1% to 40.8% versus the recorded 36.3%. This measures fit on the adjustment sample. The logs contain no evidence about unrecorded alternatives.
- [x] With the adjusted tester in both runs, compared 64 first visits per level at offsets 40–71 in both cohorts, before the first Stone change at 029. Across 011–028, isolated incoming pips fell from 50.82% of 129,815 to 33.23% of 143,304. Membership in groups of four or more rose from 12.10% to 25.40%. Wins fell from 709 to 647 of 1,152. These are combined refill effects. The player does not spend optional powers in this comparison.
- [x] On 021, 023, 027 and 028, Gilding was unfinished on 43 then 15 of 256 attempts. Salt was unfinished on 60 then 98. One loss can miss both. Wins changed from 47 to 47, 18 to 23, 54 to 46 and 45 to 30 respectively. The biggest remaining obstacle on 028 was Salt, missing on all 34 losses.
- [x] In 64 random legal Fool placements per early Gilding opening through 035, the best available shape improved gold coverage in 319 of 384 trials and lost coverage in 14. Mean potential rose from 11.83 to 24.23 fresh cells. On 049 alone, 27 improved and 26 declined. Placing a trump can itself remove a useful corner. The shuffle protects the replacement stock, not the board before placement.
- [x] Level 049 retains the silhouette, Cup stamp and seed. A 15-move pilot with five Salt and a three-piece Salt interval gave 59 wins in 256 isolated Standard trials but 33 in 64 with campaign experience. At intervals of four for both elements, five Salt gave 46 wins in 96 and six gave 39. With six Salt at 13 moves, each group won 77 of 256 (30.08% combined). The final 12-move budget gave 71 and 68 wins in groups of 256, or 27.15% (Wilson 95% interval 23.48–31.16%). The fastest clear took seven moves and the median took 11. The star counts were 107, 25 and seven. Among 373 losses, 278 missed Gilding, 249 Salt, 131 Scrolls and 53 Sulfur. Fresh current-catalog play covers several winning starts, losses, a multi-goal stroke and wave audio. Checked the opening with the running Flutter app in the widget harness.
- [x] Both blind suites passed 68 checks on the combined engine before final 049 tuning. The 24-player shape check passed on the 15-move pilot, including the overall rectangle and diamond limits. Recovery on 156 and 179 needed new decision seeds after the Stone merge. The updated recovery tests passed. The 13-move budget, compatibility, rotation, rank and campaign group passed 137 checks including the app capture. The final 12-move board also passed the app capture. At 12 moves, eight personal players finished all 260 attempts, with 1,267 wins in 2,080 first visits. Flutter analysis passed. All 220 final checks passed across the two blind suites, campaign rules, pace, rotation, ranks, compatibility and shape availability, including the 24-player check.
- [x] First visits through 049 used two cohorts, decision seeds 0–255 and 10000–10255, with the personal profile, campaign pace and fresh supply. Level 023 had 223 wins. Of 289 losses, 209 missed Salt and 123 missed Gilding. Level 028 had 269 wins. Of 243 losses, 238 missed Salt and only five missed Gilding. These Normal boards are below target. Clear rates on 017 (14.65%), 018 (25.98%) and 048 (26.37%) were numerically below 049. Retuning outside 049 remains open.
- [ ] Full campaign calibration and a version 136 goal review remain open. The full calibration attempt on an earlier candidate timed out after 15 minutes. Check physical audio and haptics, both mobile platforms and reduced motion. Keep the 026 opening-cover conflict and the 191 reserve-Pope stress case visible. On 026 the specified teaching Scrolls cover pips ahead of available elements. On 191 with decision and refill seed 1475, move 32 leaves a single incoming pip between two Tin pieces. Every emergency rank forces Rite. No settled piece was changed to bypass this case.

### Salt availability study · version 136

The January 1 follow-up examined 128 fresh personal players in campaign order through 049, with decision seeds 2000–2063 and 12000–12063. No historic playthroughs were replayed. A second measurement with counters in the supply pass produced identical outcomes and stock observations. The first two columns after the deal count candidates at the collectible limit while the goal is unfinished and the limit applies. They exclude earlier filters and do not predict how many pieces would survive all subsequent checks. Shortages compare the Salt still required with all grains present before a playable move, including covered and hardened grains.

| Deal | Salt candidates | Converted to pips | Attempts missing Salt | Short with 8 / 4 / 1 moves left | Missed an immediate win |
|---|---:|---:|---:|---:|---:|
| 021 | 1955 | 1857 | 32 | 19 / 11 / 8 | 12 |
| 023 | 4683 | 3499 | 43 | 31 / 9 / 3 | 9 |
| 027 | 6226 | 6175 | 23 | 23 / 0 / 0 | 18 |
| 028 | 4640 | 4461 | 52 | 33 / 0 / 0 | 27 |
| 031 | 6361 | 6186 | 40 | 40 / 1 / 0 | 15 |
| 035 | 3761 | 3566 | 34 | 30 / 0 / 0 | 19 |
| 049 | 757 | 506 | 70 | 67 / 5 / 0 | 8 |

On 021, 023, 027 and 028, 150 of 512 attempts missed Salt. Eight moves from the end, 97 had only isolated Salt and 94 had only fully crystallised Salt. By the last choice, only 11 lacked enough stock. In 66 of those 150 losses the tester passed over at least one move that could finish all goals during the last eight moves. This is a lower bound from engine previews using shapes, taps and traces to depth four, excluding optional powers. These choices describe the simulation, not the human player. Compared with the earlier 64-player aggregate on these levels, rectangle plays rose from 1,297 to 1,635 and diamonds fell from 284 to 241. The comparison does not isolate the cause of that change.

## Test coverage for future mechanics · version 135

January 1 on `codex/quiet-win`, reconciled with local main at `abd1026`. The owner asked for present and future trump coverage and a review of other mechanics. This review targeted tests that claim coverage of a whole group. It did not change gameplay, the catalog, saves or calibration.

- [x] Flutter analysis and all 42 focused app checks passed, including 36 deterministic award cases across three languages. The [win tests](../../test/app_test.dart) enumerate the [object registry](objects.csv) through `ObjectFamily.trump`. Each type needs exactly one reserve entry and chapter. The Popess has two orientations and one award. Registering a type without wiring it into the playable campaign fails the checks. The [touch helper](../../test/element_touch_replay.dart) uses the reveal schedule and checks for reserve notices on wins.
- [x] All 297 reserve, wheel and reserve UI tests passed. The [placement test](../../test/arcana_reserve_test.dart) now checks 12 trumps on all 260 deals, including 1,070 previously omitted early replay combinations for the Chariot through Strength. Unsupported placement must preserve stock. Wheel layout tests cover all 22 display cards. Locked designs without a playable type have no award to exercise.
- [x] Focused checks passed for free opening trumps, traceable element pairs including nuggets and Phosphorus, contaminant and spreader limits, board size, companion compatibility, chapter introductions, special blanks and teaching coverage. The [rank cases](../../test/numbered_ranks.dart) now follow numbered tiles for Gold, Gilding, supply subsets and sound. The guide schedule accounts for every help topic.
- [x] The launch preview failure on 212 came from counting one visible Flower and omitting two queued Flowers. The [countdown check](../../test/board_ui_harness.dart) now includes both sources. All 260 previews passed in English, Portuguese and Spanish.
- Explicit expected power labels, debut dates and help order still require authored expectations. The tests compare them to the complete roster or registry. Selected sound cues in [campaign audio](../../test/campaign_audio_test.dart) and material captions in [help](../../test/element_help_ui_test.dart) remain example lists. New effects still need their own behavioral checks.
- [x] Before local promotion from `abd1026`, Flutter analysis and 456 tests passed. The app, reserve, wheel, opening trump, mechanic family and object suites passed 433 tests. Another 23 focused checks covered rotation, traceable pairs, ranks and help. The separate connected-refill worktree was outside this run. The save version remains 135.
- [ ] This was a targeted audit. The complete campaign touch suite and device runs were not repeated on version 135.

## Stone mix and refill placement · version 135

January 1 on `codex/029-stones` from `0174988`. The owner requested more Stone on [029](01-the-magician.md) and clarified the [stud mix](../mechanics.md#water-and-obstacles) across the campaign and [same-move placement](../mechanics.md#opening-only-stock) after seeing an apparent moving wall on 030. The placement rule supersedes the trial delay. No change to the scoring unit or production seeds.

- [x] All 73 Stone deals have each strength. Counts within a deal differ by at most one across opening and queued stock. Of 325 walls, 122 start with one stud, 106 with two and 97 with three. After five walls on 029 failed the consecutive quantity check at 032, six passed. The other 72 totals are unchanged.
- [x] The first 128-attempt 030 diagnostic had 19 moves with an immediate replacement in the same cell. On the revised campaign, 148 winning routes and 65 losses covered all Stone levels. Of 889 moves breaking walls, 24 broke several and 61 had multiple waves. All 128 moves with simultaneous Stone delivery respected the exclusion zones. Verified all winning routes received the authored mix and all triangular outlets saw use, including 073 with spread displayed. Checked wave sound selection and both Stone sounds.
- [x] On the iPhone simulator at normal and reduced motion, 029 showed all three strengths. On 030 the second hit at D5 broke the wall and new walls landed at C1 and C2. Fixed a display error uncovered here. C2 used the strength of its original wall. Gameplay and help now retain the arriving wall’s starting studs through damage. Checked the three-stud face at C2 and the counters. English, Portuguese and Spanish board introductions and help passed.
- [x] A campaign run on 256 with decision seed 2 exposed recursion between Mercury placement and Zinc previews. During the pre-spread arrival check, inspect legal input before projecting Zinc. Live actions still resolve the arcs. Both blind suites passed. All 16 pilot players completed all 260 attempts. Save compatibility checks passed. The new version resets incompatible progress at 001 while retaining settings and logs.
- [x] The mixed-strength pilot gave 74.02% on 029 and 48.63% on 030. Adjusted live Salt caps to five and four respectively, with 36 moves on 029 and 26 on 030. Final average personal profile through 030 used campaign pace, random adaptive supply, offset zero and decision seeds 0–255 and 10000–10255. Winning, free and independent moves had the same minimum and median on each. No wins within four moves. Three-star wins were rare.

| Deal | Wins by group | Clear rate and Wilson 95% interval | Winning moves min / independent p05 / median | Stars 1 / 2 / 3 | Winning openings / most common wins | Unfinished on losses | Retry wins / control / losses |
|---|---|---|---|---|---|---|---|
| 029 | 208 + 203 | 80.27% (76.61–83.49%) | 21 / 29 / 33 | 393 / 16 / 2 | 28 / 96 | Salt 75, Stone 21, Sulfur 15 | 87 / 87 / 101 |
| 030 | 206 + 217 | 82.62% (79.09–85.65%) | 14 / 19 / 23 | 381 / 35 / 7 | 36 / 218 | Salt 72, Stone 15, Sulfur 6 | 78 / 66 / 89 |

After passing up available progress, 510 of 510 resumed progress on 029 and 500 of 502 on 030. Median delays were two moves and one move respectively. Of those passing up progress, 409 and 414 won. Within two attempts 498 cleared 029 and 501 cleared 030.

- [ ] In a separate full-campaign pilot with decision seeds 0–7 and 10000–10007, used outstanding Stone to review late arrivals. Moved stronger walls earlier on difficult deals and extended the budgets on 033, 064, 082, 095, 104, 151 and 160 within the Normal range. Across 1,168 Stone attempts, wins rose from 496 to 557 and unfinished Stone fell from 290 to 180. No final pilot wins on 061, 075, 125, 126, 185 or 236. All have engine wins. Full calibration beyond 030 remains open.
- [x] Reconciled the tracing changes on local main at `33090b7` before promotion. The combined version passed Flutter analysis, goal checks and all 213 Stone routes with the placement and stud counts above. The two test runs passed 332 of 334 checks, including both blind suites, compatibility, off-centre 016 haptics, tracing, localized help, rotation and first refills.
- [ ] The G4 Salt ripple assertion on 011 failed identically on unchanged main. The budget check stopped at unchanged 049 with 34 moves against the Extra Hard ceiling of 15. Physical audio and haptics, Android device play and the full campaign route report remain open.

## Off-centre tracing · version 134

January 1 on `codex/trace-diamonds` from `0174988`. The [pointer correction](../mechanics.md#playable-fool-prologue) affects the first direction only. No catalog, save or calibration change.

- [x] Flutter analysis passed. The initial and promotion runs each passed 88 of 96 tests across seven suites, including sampled diagonals in all four directions, short swipes along a seam before and after diamonds unlock, and the previously failing off-centre 016 closure on both platform variants.
- [x] Quick traces on 003 and shape checks on 001 and 016 passed on the iPhone simulator and Android emulator, including backtracking, closure, cancellation and release.
- [ ] Five Strength and three 153 resolution failures reproduced before and after the correction. Physical touch and vibration remain unchecked.

## Reserve notices on wins · version 134

January 1 on `codex/quiet-win` from `0174988`. The [win dialog correction](../product-requirements.md#the-play-surface) supersedes the earlier Magician notice check. The former 020 route no longer reached the reward box.

- [x] The Magician notice failed the new assertion before the fix. The Magician case passed on Tarot iPad Tests after the fix.
- [x] Following the owner’s request for all trumps, the [widget tests](../../test/app_test.dart) draw each entry in `ArcanaReserve.cards` on the winning rectangle using 020’s current suggestions and a test-only three-Wand objective. All 36 cases passed across 12 playable trumps and three languages. The earned Fool remained visible, no reserve notice appeared for any trump and the selected copy survived reload. Portuguese used reduced motion.
- [x] Flutter analysis and both reserve suites passed. No change to awards, saves, production levels or calibration.
- [ ] The combined run passed 366 checks and failed two. The English power introduction passed on rerun. The launch preview failure was resolved in the version 135 review above.

## Invalid turn cancellation · version 134

January 1 on `codex/void-trace` from `9af3b58`. The [stroke change](../mechanics.md#playable-fool-prologue) affects pointer input only. Legal moves, catalog, saves and calibration are unchanged.

- [x] On 001 the iPhone simulator and Android emulator showed the ×, cancelled on release without spending a move and accepted the trace after returning to its endpoint. Android also passed normal speed and reduced motion. Stroke input, board UI and localized help passed in the widget harness.
- [x] On both mobile platform variants the centred square on 001 and diamond on 016 closed, showed the × on moving away and cancelled without a release pulse or move. Haptics were checked through platform calls.
- [ ] The existing off-centre 016 closure assertions failed on both platform variants after the centred checks. Five Strength tests and three 153 resolution tests also failed. All ten failures reproduced on unchanged source at `9af3b58`. Physical feedback remains unchecked. The promotion run passed Flutter analysis and 100 of 110 tests across the six affected suites, with the same ten failures.

## Reserve-only trumps · version 134

The January 1 owner decision on [trump supply](../mechanics.md#arcana-reserve) removes 98 repeat placements on 82 boards. The catalog on `codex/reserve-only` starts from `aebdbbb` and has SHA-256 `476b67b5c7c36f986dd2a28e740a555caed86ae9e93f6fe5a22bb5084a718d1c`. Each vacated cell holds a suit pip. Only 019 has a second trump in its lesson. The new save version resets incompatible runs to 001, retaining settings and playthrough logs.

- [x] Flutter analysis passed. The combined 13 suites passed 465 tests, including both blind suites, save reset, reserve UI and localized help. All 46 planner tests passed. The Normal follow-up shape ceiling passed and the corrected 118 Sulfur regression passed separately. Inspected 031 in the Flutter widget harness.
- [x] Verified the opening and supply plan across all 260 deals, with one trump at each of the twelve introductions. Checked 249 current wins and 64 losses across the 82 revised boards without reserve stock. Every revised board has multiple wins and a winning move advancing at least two goals. These checks use the engine and do not establish clear rates.
- [x] On 049 a Cup stamp at E2 distinguishes the mix from 050. At 15 moves there were no clears in 64 isolated random-refill attempts by the average player. At 34 there were 16. This was the only move adjustment. Quotas, tiers, production seeds and reserve probabilities are unchanged.
- [x] The [32-player pilot](reserve-134-pilot.csv) covers the revised boards in campaign order. Two groups of 16 average players used personal play, decision seeds 0–15 and 10000–10015, random adaptive supply, persistent learning and campaign pace. Each player made one attempt per level. The intervals are 95% Wilson intervals over 32 attempts. Medians cover wins only. On 031, 26 cleared. On 049, 14 cleared.
- [ ] Full difficulty validation and rebalancing remain open. On 197 no pilot player cleared. In a separate 48-attempt diagnostic, 44 attempts left Shields and 45 left Bells. Even a trial budget of 54 moves yielded only five wins. Keep the catalog at 36 pending further board work. Review each level independently before promotion.
- [ ] The campaign-wide route report, mobile hardware, audio and haptics remain unverified. At promotion main still matched the starting commit. Its local app version edit was separate. Flutter analysis and 292 opening, reserve and compatibility checks passed. The owner requested promotion without rerunning calibration.

## Refill playtest · version 133

On January 1 the owner requested local promotion for playtesting and deferred rebalancing. This combines the [refill changes](../mechanics.md#independent-shape-rolls) and [immediate trump policy for difficulty runs](../mechanics.md#arcana-reserve) with main at `d0be386`, including Scroll charges, Gilding, spread, input and the revised introductions. The 260-level catalog SHA-256 remains `3ac6026a75a0b67efcc415d65316f75f61085b26955e9a42411e46b46323ea56`. No layout, quota, tier or move limit changed during integration. Incompatible runs reset to 001 with settings and playthrough logs preserved.

- [x] Flutter analysis and 844 tests across 23 suites passed, including both blind suites, save compatibility, recovery, motion, shape availability and the 65% Normal follow-up ceiling. Independent power tests still cover deferral.
- [ ] The owner deferred difficulty testing. The campaign run was stopped before results. No combined difficulty estimate is available.
- [ ] In a separate companion escape run, 11 tests passed and the squirrel check on 238 still failed with decision seed 1. The required three-cell path toward home was unavailable after escape.
- [ ] Independent play on 191 can still exhaust incoming repairs when the player avoids the Pope. Stress runs encountered this on moves 35 and 33. Immediate use in calibration does not solve it for players. Assistance remains unchanged.
- [ ] Full campaign routes, device play, sound, haptics and human difficulty remain open. Keep the pilot measurements below separate from this build.

## Random suit draws · January 1 · version 132

On `codex/refill-connectivity`, the owner replaced the suit preference and straight-line spacing with [random refill suits](../mechanics.md#independent-shape-rolls). The comparison uses the same campaign, player, immediate trump policy and 32 paired seeds as the version 131 pilot below. Opening layouts, quotas, budgets, arrival streak rules, connected group cap and independent shape rolls are unchanged. No local pair assistance was added.

| Levels | Version 131 first clears | Version 132 first clears |
|---|---:|---:|
| Normal | 4,167 / 6,880 | 4,376 / 6,880 |
| Hard | 314 / 896 | 333 / 896 |
| Extra Hard | 44 / 224 | 44 / 224 |
| All affected | 4,525 / 8,000 | 4,753 / 8,000 |

- [x] From 011 to 260, first-attempt wins rose 2.85 percentage points. The approximate 95% interval over 32 paired player means was +1.48 to +4.22 points. Mean moves fell from 28.69 to 28.43. All onboarding results matched. These are simulated first attempts.
- [x] Using the same neighbour measure as below, isolated incoming pips fell from 65.09% to 54.10% and pips in groups of at least four rose from 3.87% to 9.95%. The denominator changed from 1,044,971 to 1,092,383 supplied pips. Test straight and bent traces of four and five across full refills.
- [x] Flutter analysis and both blind suites passed (68 tests). Updated the current recovery and shape examples and reran all seven affected cases in an 11-test focused pass.
- [ ] The audit wrapper timed out at 15 minutes. The direct `dart test/blind_difficulty.dart --choices --check` run completed all 260 rows with 512 first attempts each and failed the band and Press usage checks. Every deal had wins. Both groups confirmed 123 levels below and 47 above their bands. Another 41 missed without confirmation. The remaining 49 were in range. Press use on 196 missed the target. The 250 affected levels went from 72,697 to 76,739 wins in 128,000 attempts (56.79% to 59.95%). Normal went from 60.89% to 64.06%, Hard from 34.67% to 37.77% and Extra Hard from 19.42% to 22.68%. Onboarding stayed at 99.24%. No budgets or goals retuned.
- [x] The measured 63.85% Normal follow-up rate exceeded the former 60% ceiling. After the [January 1 owner revision](../product-requirements.md#level-validation) to 65%, all 14 shape availability tests passed on version 132, including the 24 experienced-player runs. Both independent 5% roll checks passed. No newly supplied outline appeared on a denied roll. Gameplay was unchanged by the ceiling revision.
- [ ] The independent no-power stress diagnostic on 191 found a failed move repair on turn 34 with seed 138. The owner retained authored trumps and immediate use during difficulty runs. No changes to the independent move requirement.
- [ ] Reconcile concurrent main changes, including Scrolls, Gilding, input and the revised introductions, before promotion. Combined routes, mobile play, feedback checks and human difficulty remain open.

## Refill spacing experiment · January 1 · version 131

Branch `codex/refill-connectivity` uses the 260 deals at `9623802` for both arms. The changed [spacing](../mechanics.md#independent-shape-rolls) breaks saved move sequences. The branch version moved past concurrent playtest versions. No quotas, layouts, budgets, suit weights, trump placements or recovery rules changed. The owner clarified that [difficulty runs](../mechanics.md#arcana-reserve) should use every available trump immediately. Keep the individual power and deferral tests separate. The following comparison replaces the exploratory runs with other power policies.

- [x] Matched 32 personal-style average players, seeds 0–15 and 10000–10015, one visit to each deal in sequence with campaign pace, learning and the audit refill draws. All 320 onboarding results matched. From 011 to 260, 1,062 losses became wins and 1,051 wins became losses. The net gain was 11 wins in 8,000 visits. Mean paid moves changed from 28.71 to 28.69. The approximate 95% interval on the win-rate change across 32 paired player means is −0.94 to +1.22 percentage points. These are simulations and the pilot cannot validate individual tiers.

| First attempts | Group spacing from four | Group spacing from six |
|---|---:|---:|
| Normal | 4,169 / 6,880 | 4,167 / 6,880 |
| Hard | 304 / 896 | 314 / 896 |
| Extra Hard | 41 / 224 | 44 / 224 |
| All affected | 4,514 / 8,000 | 4,525 / 8,000 |

- [x] Count exposed incoming suit pips on unfinished boards after compulsory guidance, including the last teaching fall. Of 1,022,702 and 1,044,971 pips respectively, 66.20% and 65.09% had no matching side neighbour. The share in groups of at least four connected through unfenced sides rose from 0.58% to 3.87%. Groups may branch. This measures connections, not executed traces.
- [x] For the first four seeds of each group, 170,809 of 261,747 supplied pips were isolated. Of those, 160,938 had a different exposed suit pip across an unfenced side. For 134,194, another incoming pip could supply that suit without moving the neighbour. This is a candidate count before checking both swap locations, shape denials, cooldowns, stock or streaks. No swaps applied.
- [x] Retained the row and column check. Dropping it in an earlier independent-play trial left another outline available after 62.66% of Normal shape strokes, above the 60% limit. The shape rolls themselves remained independent.
- [x] Flutter analysis, 68 blind checks, 117 campaign, refill, shape and save checks and 126 power, move ordering and calibration checks passed. Exercise all trumps including both Popess orientations in the difficulty player and its retry copy. Keep direct Pope shots distinct from predicting hidden chains.
- [ ] The full campaign audit completed and failed the difficulty and usage gates. All 260 deals had wins. The two 256-player groups confirmed 167 misses (129 below and 38 above). Another 39 estimates were outside the band without confirmation and 54 were in range. Press use on 223 and rectangle use on 141 failed the usage checks. With immediate trumps the affected deals had 72,697 wins in 128,000 attempts (56.79%). Normal had 60.89%, Hard 34.67% and Extra Hard 19.42%. Onboarding had 99.24%. These are absolute rates for the experiment. Only the matched pilot above measures the effect of spacing. No per-level retuning in this comparison.
- [ ] Independent play stress runs on 191 exposed unresolved move recovery failures with the Pope present. With prior campaign decisions from seed 46, refill seeds 433 and 2715 failed on turns 34 and 29. With decision and refill seed 890 on that deal, a single arrival failed on turn 35. The new simulation priority does not repair human play that defers powers. No exception or extra assistance introduced.
- [ ] Reconcile concurrent Scroll, Gilding, input and introduction changes and the save version before promotion. Combined route validation, mobile checks, feedback in motion and human difficulty remain open.

## Introductions · version 130

On January 1 the owner excluded spreaders and Gilding from levels introducing anything else. See [practice and rotation](../product-requirements.md#practice-and-rotation). This branch includes the combined Scroll and Gilding work at e313448. Catalog SHA-256 is `3ac6026a75a0b67efcc415d65316f75f61085b26955e9a42411e46b46323ea56`. Use save version 130 to distinguish these boards from the separate refill-connectivity work using 129.

| Replacement | Introductions |
|---|---|
| Scrolls | 026, 212 |
| Sulfur | 070, 072 |
| Salt | 086 |
| Copper | 101 |
| Shutters | 109, 162, 235 |
| Tin | 129, 181, 189, 195 |
| Silver | 161, 215 |

Five ordinary deals preserve practice and return windows. Moving Gilding to 027 offsets the early Scroll appearance on 026. Ink on 156 preserves early practice, and Ink on 197 and 245 keeps it in rotation. Mercury returns on 188. The changes preserve footprints, tiers, move limits, seed sources and teaching gestures. The objective on 195 names Tin in English, Portuguese and Spanish.

- [x] Checked all 260 openings and supplies against the plan. Of 65 introductions, only 021, 052, 072, 092 and 152 include growth or Gilding, each on its own debut. The 51 Python tests, plan audit, goal combinations and ten pace and retry quantity checks passed. The planner also rejects a growth debut shared with a new rank or another mechanic.
- [x] Verified 61 current routes through the engine across all 20 changed levels. Each has two distinct wins, a loss and a move advancing multiple numeric counters. Verified all affected slide outlets. Checked the Eight and Shutters on the running 109 board.
- [x] Flutter analysis passed. The combined run passed both blind suites, the three-language live lessons, alternatives to optional guidance, motion checks and the revised companion lessons. After reserving save version 130 and updating the recovery case on 179 for the combined Scroll rules, all 79 rotation, refill safety, resume and compatibility checks passed.
- [x] For local promotion onto 0798eee, Flutter analysis and all 218 checks across nine suites passed, including border gestures and the corrected Tin symbol check on 129. Rechecked 51 planner tests, all 260 combinations, the quantity and rotation audits and 61 routes on the changed boards. The owner kept recalibration paused.
- [ ] The separate companion check still fails on unchanged 238 with decision seed 1. On move 11 the squirrel escapes to C1 with two short steps available but no three-cell straight trace toward E5. The assertion remains in place.
- [ ] Simulation-led difficulty tuning remains paused for human playtesting. Physical audio and haptics, full device coverage and the combined campaign route report remain open. Recheck save versions, new refill paths and recovery cases on 156, 179 and 188 when integrating concurrent refill work. The promotion includes border tracing from 0798eee. Compact artwork remains separate.

## Border tracing promotion · version 128

On January 1 the owner requested local promotion of the [border tracing correction](../mechanics.md) onto e313448. The Scroll and Gilding changes remain in place. The catalog and save format are unchanged. Flutter analysis and all 70 checks in stroke_input, element_board_ui, wildcard_input and move_resolution passed. The 003 quick trace passed on the iPhone 17e simulator and Android API 37 emulator. Physical-device feel remains unchecked.

## Combined playtest · version 128

On January 1 the owner requested local promotion of Scroll charges (4439776) with fixed Gilding and side hits (1c2bc10), keeping [retuning paused](rebalance-work.md#resume-here--human-playtesting--version-128). The combined build uses the version 127 catalog unchanged. Save version 128 separates it from both branches. Incompatible runs reset to 001 while settings and playthrough logs remain.

The blind player now counts a charged blank among the squares that can connect a Scroll spell to Gilding. The regression checks a ray whose only contact is across the side of the new Two. Shorter hints at 021 keep D4 visible during the suggested trace.

- [x] Flutter analysis passed. Across 19 suites 1,066 checks passed in the combined run, including both blind suites, current clears on all 260 deals, board introductions, special blanks, motion, saves and reset. The only failure was an asset load for panorama 246 during the English 249 lesson. The file was present and the isolated 249 rerun passed in English, Portuguese and Spanish.
- [x] Checked the updated English 021 hint on the background Tarot Duo Tests simulator (iOS 27.1). All three languages passed the live hint placement checks.
- [ ] Difficulty and cohort retuning remain paused. Physical haptics, Android and full device coverage remain open. Subsequent changes to introduction planning, refill connectivity, borders and compact artwork are outside this build.

## Scroll charges · branch version 126

January 1, based on 9623802. The owner requested [Scroll charges and special blank fixes](../mechanics.md#scroll-deadline) and explicitly kept simulation-led retuning paused. Keep the playable catalog, supplies and budgets unchanged. New resolutions can change a restored sequence, so version 126 resets incompatible progress.

- [x] Flutter analysis passed. The 884 checks across 13 files included all 260 deals in blind play, both blind suites, campaign compatibility, resume, motion, guide and teaching checks in English, Portuguese and Spanish. After adding interaction cases, the overlapping controls and orchard run passed 100 checks and the board marks run passed 79.
- [x] The 013 lesson and reduced-motion guide passed on the background Tarot Duo Tests iOS simulator. The guide and focused touch tests put a blank at C4. The playable deal keeps its original opening. Focused tests also checked diagonal and reflected distance, a later casting position, locked ranks, stamps, covered blanks, random suits, sound selection, chained cracks and a held card firing later. The 094 input test includes a Scroll opening during the chain.
- [ ] No difficulty recertification or retuning. Physical haptics, Android, full device coverage and combined branch checks remain open. Reconcile concurrent Gilding work (version 127), trace input tests and compact artwork before promotion.

## Fixed Gilding and side hits · January 1 · version 127

The owner corrected [Gilding contact and placement](../mechanics.md#water-and-obstacles) across all 60 affected levels. This branch starts at 9623802. Catalog SHA-256 is `e43d5b070bfed44b47888fa079d97c1fbf8f813c666483c6197ff551b44d4738`.

- 021 retains E4. Of 59 newly specified squares, 58 use the level’s default preview placement. On 049 the expert player found no clear in 512 draws with C3. A7 beside the lower Scrolls gave a current clear. This search establishes playability only. Move limits, goal quantities and supply settings are unchanged.
- [x] Compare settled preview and fresh play on all 260 levels, including the guide, pieces, covers, floor, companion positions and counters. No other variation appeared. No live opening starts with a Zinc discharge. Verify the full range of refill draws and different first arrivals independently.
- [x] Check the first Gilding lesson by tracing, declining and firing the Sword Two from D3. E3 and D4 touch E4. The counter falls from 47 to 42. Check each numbered rank, Scroll rays, mixed groups, direct powers, later waves, connected shape removals, masks, normal and reduced motion and English, Portuguese and Spanish teaching.
- [x] Flutter analysis found no issues. All 603 checks in 12 suites passed, including both blind suites, current clears across all 260 deals, opening Zinc, Zinc after rotation, Whirlwind beside Gilding and the surviving Mirror and Shield after gravity. Current saves resume and incompatible runs reset, including between deals.
- [ ] Keep difficulty bands, human comparison and physical device feedback open. The full two-cohort audit was stopped during the human playtest pause. No estimate from that run is used. Reconcile the separate Scroll work on version 126, including its spell effects, blind estimates and save version, before any combined promotion.

## Border tracing · version 125

January 1, `codex/trace-borders` on 9623802. Reproduced a missed short swipe and a dropped perimeter turn before correcting [pointer tracking](../mechanics.md). All 67 tests in stroke_input, element_board_ui, wildcard_input and move_resolution passed, including border reversals and corner skims. Flutter analysis was clean. The quick trace check on 003 passed on the iPhone 17e simulator and Android API 37 emulator. On iOS the held trace selected all six Wands 0.5% of a cell below the upper edge. Physical-device feel remains unchecked. Catalog and gameplay rules are unchanged.

## Human playtesting · version 125

The owner requested local promotion without recalibration and excluded the separate board-size experiment. This build combines the 260-deal rebalance with main through 3f8ef07. Use the [human playtest plan](rebalance-work.md#resume-here--human-playtesting--version-125). Catalog SHA-256 is `8a3fa048b23ef2a8ff9f98afb28ea6ae2aad699429efdcf03c48ac9d88e6fcab`.

- Preserve the fixed E4 introduction on 021, Mercury evaporation, suit hits and localized teaching from main. Use the rebalance's opening and queued Mercury quantities on 108, 148 and 256 with targets of 4, 10 and 9 respectively. Main's earlier target of three on each applied to different supplies. Version 125 resets incompatible runs to 001.
- [x] Flutter analysis and 233 non-calibration checks passed on the combined source. The 210 engine, UI and save checks cover archive rules, help, introductions, compound effects, last moves, target recovery, compatibility, resume, marks, moving obstacles and wildcards. Another 12 cover input during resolution on 053, 057, 068 and 072. Ten focused checks cover Gilding, demonstrations, quotas, refill variation and tier spacing. One validates the catalog before simulation.
- [ ] The full route refresh, winning examples, difficulty bands, device checks and release sign-off remain open. The owner deferred calibration. Prior simulation results describe their original builds only.

## Human playtest baseline · version 124

The owner paused automated tuning for human playtesting on January 1. Follow the [playtest plan](rebalance-work.md#resume-here--human-playtesting--version-125). This was a working snapshot on `codex/goal-quantities` (base `3ffd353` plus uncommitted changes). The version number alone cannot distinguish all experiments. Catalog file SHA-256 is `f142c5be337bb9702e6edd808571aa97ee44945c7e2e189743bc926d8b94a9df`. The final simulation input fingerprint is `4b986e498225d93e9be36a89bfdfd432b85b8f25`. Record the actual installed app build with each human sample.

- The current engine includes compounded Bell Echoes, protection for the last independent move, due stock priority at the last usable arrival, shared campaign pace and Gilding contact along the trace. Level 021 keeps its random opening. No layout experiments were incorporated.
- The blind model learns timing and combination priorities from visible decisions and outcomes, including direct cover hits. The corrected harness passed Flutter analysis and both blind suites (64 checks). The independent-play regression exercises the Bell and Rite boundary without requiring a specific learned route. Later boards use heuristic play because the fitted choice model excludes diamonds from 016. No equivalent human rate has been established.
- The [completed progression sample](#progression-with-direct-cover-feedback) advances only after a win. The [version 123 result](#combined-audit--january-1--version-123) of 178 confirmed misses predates the learning and Gilding changes. The aborted learning-only audit stopped on 137 without aggregate rows. The preliminary version 124 audit stopped before the cover correction and produced no rows.
- The final version 124 two-cohort audit with choice profiles was stopped at the human playtest handoff after about 44 minutes. It had emitted no aggregate rows or errors. No current first-attempt difficulty count, profile comparison or updated board-size breakdown is available. The win-gated progression sample answers a different question.
- Physical feedback, current device presentation, the full route refresh and final balance remain open. Keep the documented Supported adjustment on 088 separate from its authored 15-move cap pending review.

### Level 049 observations

A fresh instrumented progression matched the 64-player totals (77,820 attempts, 43 clears). All clears used a rectangle, advanced Scrolls and Gilding together at least twice and advanced multiple goals on at least four moves. No opening was universal. The 43 wins averaged 0.44 expired Scrolls versus 2.07 on the same players’ preceding losses. They noticed more rectangle opportunities, so the difference cannot be attributed to preference alone. Twenty-three wins used the last move. Of 189 losses one unit short, 92 lacked a Scroll, 90 a gilded cell and seven an element.

In a separate 32-attempt sample, at least 121 of 187 newly gilded cells on Scroll release turns came from spell rays beyond other identified effects. In 352 paired retry comparisons, learning reduced mean equally weighted unfinished work from 32.85% to 31.21%. Neither side won. Priority for Scroll timing rose while combination priority fell. The model can still value a first hit too late to finish and does not consistently reinforce effective combinations in a loss. These findings suggest questions for observation, not a prescribed route or a human difficulty estimate.

## Gilding contact · January 1 · version 124

The owner requested the trace correction from `df44a7b` on the uncommitted `codex/goal-quantities` worktree, retaining the existing levels and teaching. All 60 Gilding goals use the [corrected rule](../mechanics.md#water-and-obstacles). On 021 the opening remains random and the optional guide still finds a spreading stroke or points to the seed. The catalog, quotas, refill selection and move limits are unchanged by this correction.

- [x] All 68 board mark tests passed, including contact in the middle and at the end, reversed direction, diagonal separation and a blast that only passes beside gold.
- [x] All 12 focused widget and compatibility checks passed together. On 021 a stroke ending at G5 now reaches gold at G6. The isolated-seed test now clears the nearby pieces in its test setup to retain the check for an absent suggestion. Coverage includes the three localized hints, a suggested stroke, a disconnected alternative and later waves on 023 with both motion settings. Current saves round-tripped across the catalog. Incompatible and unversioned runs reset, including between deals. Flutter analysis passed.
- [x] The combined test run passed 93 checks, covering both blind suites, last-exit recovery, moving obstacles and target recovery. Four additional focused campaign attempts finished without stalls. The concurrent batch preview correction on 137 also affects this build (input fingerprint `c28cd29e734ccc2984faf22f2793d59ec6301e67`). A comparison against version 123 cannot isolate Gilding alone.
- [ ] Repeat the official difficulty measurement after the corrections. Recheck live device presentation before handoff. The owner deferred layout changes.

### Progression with direct cover feedback

After Flutter analysis and all 64 blind checks passed, the same 64 players ran with a fresh history each, personal style, offset zero and 2,048 retries each (input fingerprint `4b986e498225d93e9be36a89bfdfd432b85b8f25`). All 260 rows reconciled. **33 finished, up from 27** in the [preceding version 124 run](#progression-comparison-before-cover-feedback-was-corrected). Median retries among finishers fell from 1,323 to 1,284.

- Across 120,564 attempts, 11,112 were first visits and 109,452 were retries. Players cleared 6,616 visits on the first attempt (59.54%), 1,903 on the second and 2,562 later. Of 31 stops at the retry limit, one came before a second attempt on 235.
- Both runs had 43 clears and 21 stops on 049, with no clears within two attempts. Retries there fell from 81,168 to 77,756 (71.04% of all retries in the corrected run). Median attempts among winners fell from 834 to 696. Stops after 049 fell from 16 to ten. Level 108 still required the most retries after 049, rising from 4,949 across 38 arrivals to 5,681 across 40.
- Later levels depend on who reached them. These aggregate counts do not identify individual changes or establish human clear rates.

### Progression comparison before cover feedback was corrected

**27 of 64 players cleared the campaign, up from 18.** The [version 123 progression](#progression-through-wins) and this version 124 run used the same 64 decision seeds, personal style, offset zero and limit of 2,048 retries per player. Both runs omitted direct hits on covers from strategic memory. The comparison includes the Gilding and batch corrections together. Histories diverge as soon as outcomes differ.

- [x] All 260 rows reconciled against the preceding level's wins and the final totals. Of 122,321 attempts, 10,314 were first visits and 112,007 were retries. Players cleared 6,045 on the first try, 1,791 on the second and 2,441 later. The 27 finishers used a median of 1,323 retries (range 688–1,987).
- [x] **049 still consumed 72.47% of retries**, down from 83.08%. All 64 reached it in both runs and none cleared it in two tries. Clears rose from 25 to 43. The median attempts among winners rose from 695 to 834 as the group of winners changed. That median excludes 42,588 attempts by the 21 players who stopped there in version 124.
- The other 16 players exhausted their budgets on 108 (four), 236 (three), 090 (two) and 065, 075, 083, 173, 176, 185 and 188 (one each). Only the stop on 188 came before a second attempt on that level.
- Later levels received 7,178 visits, up from 4,361. Across the campaign, first wins per visit fell from 61.21% to 58.61%. With equal weight per level, the mean first-win rate fell from 57.47% to 56.85%. Both measures depend on who reached each level. Neither establishes human difficulty.

Retries per arrival include unfinished visits. Level 108 remained the largest burden after 049. Its total retries rose because more players arrived, while retries per arrival fell.

| Level | Reached v123 → v124 | Retries v123 → v124 | Retries per arrival v123 → v124 |
|---|---:|---:|---:|
| 049 | 64 → 64 | 98,517 → 81,168 | 1,539.33 → 1,268.25 |
| 108 | 22 → 38 | 3,566 → 4,949 | 162.09 → 130.24 |
| 185 | 20 → 32 | 1,292 → 2,069 | 64.60 → 64.66 |
| 090 | 22 → 40 | 1,745 → 2,376 | 79.32 → 59.40 |
| 075 | 23 → 42 | 1,806 → 1,959 | 78.52 → 46.64 |
| 236 | 18 → 30 | 537 → 1,129 | 29.83 → 37.63 |

## Learning audit · January 1 · version 123

The owner requested learning from successful and unsuccessful attempts and advancement through wins. Both blind suites passed together (64 checks). The [player tests](../../test/blind_player_test.dart) exercised transfer of timing and combination priorities to related objectives and independence of retry copies. The aggregate run did not measure the causal contribution of individual priorities.

The official `--check --choices` run stopped after move 21 on 137 with no eligible incoming repair. No cohorts or profiles merged. The [178 confirmed misses](#combined-audit--january-1--version-123) below belong to the earlier player. There is no completed version 123 benchmark with the new learning model for a direct comparison. The independent progression run finished before the Gilding and recovery corrections.

### Progression through wins

**18 of 64 simulated players cleared all 260 levels.** On the owner's request, the [progression run](../../test/blind_progression.dart) used `--progression=64 --retry-budget=2048 --style=personal --offset=0`. The first 32 seeds from each audit cohort carried one average player and live campaign pace history through every attempt. Each loss required another attempt on the same level with a fresh draw. After spending 2,048 retries across the entire campaign, a player could still advance on first wins. The next loss ended observation, leaving the time to clear unknown.

- [x] All 260 rows reconciled. At each level the number of first attempts equalled the preceding level's wins, starting with 64 at 001. Across 126,073 attempts, 7,497 were first attempts and 118,576 were retries. Players won 4,589 times on the first attempt (61.21% of visits), 1,299 on the second and 1,563 later. One of the 46 censored visits ended before a second attempt, on 143.
- [x] All 64 reached 049. No one cleared it in two attempts. It consumed **98,517 retries (83.08%)**. Its 25 successful players took a median of 695 attempts there (mean 782.2, maximum 1,987). Those time-to-clear statistics exclude 79,026 of the 98,581 attempts on 049 because 39 players exhausted their budgets there.
- One player exhausted the budget at each of 061, 074, 075, 125, 143, 201 and 227. A stopping point can reflect retries spent much earlier. The next highest retry totals after 049 were 108 (3,566 across 22 players), 075 (1,806 across 23), 090 (1,745 across 22) and 185 (1,292 across 20). The 18 finishers used a median of 1,385 retries across the campaign, ranging from 689 to 1,935.
- First attempts used Standard 6,612 times, Supported 619, Confident 165, Skilled 42 and Blazing 59. None used Master or a retry pace. The first-attempt rate across visits gives early levels more weight and includes only players who reached each later level. It cannot measure the effect of learning alone or replace the fixed-denominator difficulty check.

## Combined audit · January 1 · version 123

**Difficulty check failed. Choice profiles and mechanic usage verified.** These checks used the uncommitted `codex/goal-quantities` worktree. The [version 122 diagnostic](#goal-quantities--december-31--version-122) remains historical.

- [x] Before the Rite corrections, all 61 checks in `test/blind_mechanics_test.dart` and `test/blind_player_test.dart` passed together after the last-arrival priority change, including continuing players on 206 and 209.
- The subsequent `--choices` run stopped on 191 after 31 moves, before workers merged results. All four rejected taps in a fresh average-player check triggered Rite. Four other legal gestures used the Lovers. Every unlocked rank at either arrival still triggered Rite. On 137 a preview treated incoming Bells as empty cells, missing the Echoes that made the last tap trigger Rite. No totals or profiles can be inferred from the interrupted run.
- [x] After the [refill corrections](../mechanics.md#arcana-reserve), all three reported sequences finished in fresh campaign checks. On 137 a Bell stayed queued. On 191 Salt was deferred and a legal pair remained. The combined run passed Flutter analysis and both blind suites, including the new independent-play regression. Across the combined test files 352 checks passed and two failed.
- [x] Both failures passed in a separate focused rerun after test changes only. Bell practice now finds a current win for each Bell opening, checks marks, stock and credit, and requires an elephant hit in the winning game on 139. The elastic save check chooses the independent move affecting the most cells when no pair connects. On 250 all five pairs contracted by move 7 with the same random seed. The broader campaign run has not been repeated since these test changes.
- [x] All 43 checks passed together in `bin/test test/bell_test.dart test/resume_deal_test.dart --concurrency=1` after removing the Bell test’s dependency on historical fence rules. The synthetic board uses a Vine on the adjacent pip. Inspection and move enumeration reject the blocked stroke, cutting the Vine earns no Bell credit and the freed stroke rings once. Targeted Flutter analysis and formatting checks passed for both files.
- [x] Independently verified the repaired [difficulty audit](../../test/blind_difficulty.dart) with `--check --style=personal --offset=0`. The two average-player cohorts used decision seeds 0–255 and 10000–10255, with 66,560 first attempts each. Recomputing the [bands and 95% Wilson intervals](../product-requirements.md#level-validation) from both win counts matched every raw and confirmed classification. Confirmation requires both cohort intervals beyond the same boundary.
- [ ] Resolve **178 confirmed misses**. Another 34 levels fell outside their bands without confirmation (23 low and 11 high). Of the 145 confirmed low levels, 135 already use the authored move ceiling for their tier.
- [x] The repaired `--choices` run used the same personal style and offset zero. Its difficulty CSV matched the primary CSV byte for byte. Both runs used input fingerprint `37d0f68178c2bc0edf8e8faf8c87b4a541913777`. The repeated results cover the same cohorts.
- [x] Verified the retry comparison, all 1,070 profile rows and the [rolling usage checks](../../bin/mechanic_balance.py). The sandbox blocked the built-in verifier from writing to the Flutter SDK cache. A separate verifier run on the completed aggregates passed.
- [ ] Rebalance the affected deals when the owner resumes layout work. Follow the [current work list](rebalance-work.md#resume-here--human-playtesting--version-125). Layout experiments are deferred by owner decision.

### First-attempt results

Each level contributed 512 attempts. The clear rate combines both cohorts. The last five columns count levels.

| Tier | Levels | First wins | Holdout wins | Total wins | Clear rate | Raw low | In range | Raw high | Confirmed low | Confirmed high |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| Onboarding | 10 | 2,541 | 2,547 | 5,088 | 99.38% | 0 | 10 | 0 | 0 | 0 |
| Normal | 215 | 31,958 | 32,014 | 63,972 | 58.11% | 142 | 34 | 39 | 122 | 29 |
| Hard | 28 | 2,264 | 2,308 | 4,572 | 31.89% | 21 | 3 | 4 | 18 | 3 |
| Extra Hard | 7 | 238 | 238 | 476 | 13.28% | 5 | 1 | 1 | 5 | 1 |
| Total | 260 | 37,001 | 37,107 | 74,108 | 55.67% | 168 | 48 | 44 | 145 | 33 |

The version 122 and 123 primary audits each covered 133,120 attempts with the same authored tiers and budgets. From version 122 at offset 980000 to version 123 at offset 0, wins rose from 65,905 to 74,108 (49.51% to 55.67%). Confirmed misses fell from 188 to 178. Different seeds and intervening changes prevent a paired comparison or attribution to any one correction.

Of the 188 previous misses, 163 remained confirmed, including six that crossed from low to high (123, 147, 159, 187, 190, 237). Of the 25 that lost confirmation, 12 reached their band, ten remained low and three remained high. Fifteen became newly confirmed, three low and twelve high.

Of the original 80 misses, 68 remain confirmed (63 low and five high). The count also stood at 68 in version 122. Four left the confirmed set (069, 146, 156, 257) and four returned (070, 117, 122, 213). Of the twelve without confirmation, seven reached their band, four were low and one was high.

### Retry and star results

After 59,012 first losses, the [blind player](../../test/blind_calibration.dart) won 23,405 retries with attention to unfinished goals (39.66%) and 21,461 paired controls with ordinary retry attention (36.37%). Both used the same fresh decision and supply seeds within each pair. With the targeted retry, 97,513 of 133,120 attempts to clear a level succeeded within two tries (73.25%). The difficulty check still uses first attempts.

| Tier | First-attempt clear rate | Clears within two tries | Rate within two tries | Three stars among first-attempt wins |
|---|---:|---:|---:|---:|
| Onboarding | 99.38% | 5,120 / 5,120 | 100.00% | 75.39% |
| Normal | 58.11% | 84,461 / 110,080 | 76.73% | 24.99% |
| Hard | 31.89% | 7,075 / 14,336 | 49.35% | 15.94% |
| Extra Hard | 13.28% | 857 / 3,584 | 23.91% | 2.31% |
| Total | 55.67% | 97,513 / 133,120 | 73.25% | 27.74% |

First-attempt wins earned one star 41,731 times, two stars 11,816 times and three stars 20,561 times. On 42 levels no first-attempt win earned three stars. On 13 levels at most 10% cleared within two tries.

### Profile coverage and limits

Each profile contributed 128 first attempts per eligible level. The average profile here is a subset of the 512 attempts per level used for difficulty. Beginners stop at 030, so their rate covers a different mix of levels.

| Simulated profile | Levels | First-attempt wins | First attempts | Clear rate |
|---|---|---:|---:|---:|
| Beginner | 001–030 | 2,824 | 3,840 | 73.54% |
| Casual | 001–260 | 17,852 | 33,280 | 53.64% |
| Average | 001–260 | 18,481 | 33,280 | 55.53% |
| Experienced | 001–260 | 22,458 | 33,280 | 67.48% |
| Expert | 001–260 | 23,710 | 33,280 | 71.24% |

The [personal profile](../product-requirements.md#level-validation) fits one player. Its [fitted choice model](../../test/blind_player.dart) requires diamonds to be disabled, no active escort and other supported board features. The [catalog](../../assets/puzzles/elements.json) enables diamonds from 016 through 260. The [adapter](../../test/blind_adapter.dart) passes that permission even when no diamond is visible. All 245 of those levels therefore use the intention model, including 174 of the 178 confirmed misses. The fit applies only to eligible decisions within 001–015. No version 123 comparison establishes that these rates match human difficulty.

The primary audit carries first-attempt outcomes and learning forward, with retry and control outcomes isolated. Of 132,608 transitions to the next level, 58,865 followed a first loss (44.39%). Ordinary progression can include retries before advancing. The aggregates do not separate results by starting pace.

### Mechanic coverage

All 4,738 availability observations met the minimum. The 6,250 usage observations comprised 6,015 that met the minimum and 235 shared-action observations without a separate quota. For cracked blanks on 147–166, 450 of 2,560 average-profile attempts recorded use (17.58% against a 6.25% reference). For rectangles on 200–219, 1,649 of 2,560 recorded use (64.41% against 70%). The [verifier](../../bin/mechanic_balance.py) checks the accumulated shortfall. At 219 the rectangle shortfall was 1.56406 against a limit of 2, so the check passed despite the lower window rate.

### Remaining confirmed misses

**Confirmed low (145)**

011, 012, 014, 015, 017, 018, 021, 022, 023, 026, 028, 033, 035, 038, 041, 045, 046, 048, 049, 050, 053, 054, 055, 056, 057, 058, 059, 060, 061, 063, 064, 065, 066, 068, 070, 071, 072, 073, 074, 075, 078, 079, 082, 083, 085, 087, 088, 089, 090, 091, 092, 093, 094, 096, 097, 098, 099, 101, 103, 104, 105, 106, 107, 108, 109, 110, 111, 112, 113, 114, 116, 117, 118, 120, 124, 125, 126, 127, 131, 134, 136, 138, 144, 145, 148, 151, 157, 162, 163, 164, 169, 170, 171, 172, 176, 177, 178, 179, 180, 183, 184, 185, 186, 188, 189, 193, 194, 195, 197, 198, 199, 200, 202, 203, 204, 205, 206, 207, 208, 209, 211, 215, 216, 217, 219, 220, 223, 224, 226, 227, 228, 229, 231, 233, 234, 236, 239, 243, 245, 246, 247, 251, 253, 254, 258

**Confirmed high (33)**

030, 043, 047, 062, 076, 084, 100, 102, 115, 121, 122, 123, 128, 129, 130, 140, 147, 149, 159, 166, 187, 190, 191, 210, 212, 213, 214, 218, 221, 237, 241, 255, 256

## Shape availability · January 1 · version 123

- [x] Six focused [shape checks](../../test/shape_availability_test.dart) passed. A short trace creates a square from settled pieces after a free clear. When all four suits would complete a denied rectangle, both incoming positions receive playable numbered cards. The independent-roll check now compares two current onboarding controls. The three successful-roll assistance examples still pass. Targeted Dart analysis passed.
- [x] On January 1 the owner [retired the follow-up rate target for 001–010](../mechanics.md#onboarding-follow-ups). Removed only the rate test. Ten focused checks passed with one worker across the shape and campaign suites, covering compulsory gestures, retry, varied draws and first falls, settled setups, independent rolls, rescue and recovery. Targeted Dart analysis passed. Production and calibration inputs were unchanged. The full Normal simulation was not repeated during the two-cohort diagnostic.

**Historical observation before retirement.** Across 32 average journeys, 1,114 of 1,342 nonfinal free rectangle clears offered a fresh rectangle (83.01%). Tracing falls through all waves showed 664 clears with fresh outlines made only from pre-existing pieces, 117 with only fresh outlines involving arrivals, 333 with both kinds and 228 with neither. A changed incoming corner appeared on 327 clears. Counting any incoming corner from the last fall alone gave 286 and omitted earlier waves.

## Shared campaign pace · January 1 · version 123

On the uncommitted goal-quantities worktree, Flutter analysis passed and all 44 checks in `campaign_pace_test.dart` and `resume_deal_test.dart` passed after sharing [launch and outcome handling](../mechanics.md#campaign-pace). Coverage includes guide preservation, launch limits, practiced shapes, mastery, retries and seeded resume. See the [combined audit](#combined-audit--january-1--version-123) for the subsequent blind suites and completed difficulty and profile results. This pass covered no device interactions or difficulty results.

- [ ] Resolve the scope of the [tier caps](../product-requirements.md#challenge-hints-and-fairness) before sign-off. The live catalog lists 088 as Extra Hard with 15 moves and 129 as Normal with 24. The [existing Supported settings](../../lib/fool/campaign_pace.dart) and [pace check](../../test/campaign_pace_test.dart) give them 16 and 25 respectively. The 088 adjustment exceeds 15 on a Supported attempt. Confirm whether the owner intends the cap to include this adjustment. No limit, setting or assertion changed in this review.

## Incoming recovery and access · January 1 · version 123

- [x] Flutter analysis passed after the January 1 boundary decision. The 60 focused checks in target recovery, last exit, refill safety, code audit, rank supply and moving obstacles passed. The 26 checks in takeover and moving obstacles passed together, including the same ten moving checks. These cover the seven staged families, chains, Scroll deadlines, distant numbers, fallen pips, optional powers and each unlocked rank through Ten for emergency taps and growth responses. The rank ceiling matches the schedule on every deal.
- [x] Focused 206 and 209 checks preserve both ends of a Phosphorus pair across Ink growth. A controlled 147 tap reaches two Vines with one arrival. The Shutters wait while Copper provides the next trace and return later. On 239 seed 6 five Ink spreads leave a playable response on move 14 and the no-arrival trace survives growth on move 32. A controlled 173 check holds Silver and Tin together. In a fresh 173 run at seed 95 each deferred unit separately survived a current-writer save and returned, and move 22 left two distinct traces.
- [x] Competing batches on 089, 207 and 234 cleared their queues before timeout across all ten paces under the unchanged first-option policy. On 089 Master, the two Stones arrived on moves 13 and 14. Two direct hits were available on the latter Stone immediately, and it was removed on move 21. The shared check verifies conservation, remaining play and Mercury's one-conversion limit.
- [x] Controlled current-engine interactions on 112 and 200 verified accepting and declining the control card. Takeover, protected hosts, lost life, localized failure and retry passed in English, Portuguese and Spanish with both motion settings. These focused states replace fixed gesture sequences. Campaign refill safety also ran on the live catalog.
- [ ] Recheck full routes and affected boards after the [combined audit correction](#combined-audit--january-1--version-123). Device interaction and physical feedback remain open.

## Flower seeds and Bell Echoes · December 31 · version 123

The owner approved [combined Echoes](../mechanics.md#the-bell) for two seeds on one Bell. The checkpoint writer records actions, so the change to resolved targets can change restored boards. Version 123 resets incompatible runs. No level, move allowance or supply change was made for this interaction.

- [x] On the uncommitted goal-quantities worktree, Flutter analysis passed. The compound Echo, Bell UI, campaign compatibility, resume and haptics files passed 52 checks. Nine selected Bell, seed and chapter-table checks passed separately. Preview and retry used current deals and the current writer. The compatibility checks changed or removed version fields on fresh data.
- [x] Check single and double hits on all three current combinations. On 213 and 217 a double hit produced five distinct fallback pips. On 259 only the exposed Silver was selected and fired in a later wave. Check two and one remaining marks, damage, audio cues, overlapping footprints, tie order and a dense candidate pool. See [regressions](../../test/compound_echo_test.dart).
- [x] Verify preview and live goal hints and both help topics in English, Portuguese and Spanish. On the Tarot Duo Tests iOS 27.1 simulator the 213 gesture passed in normal and reduced motion. The animated frame showed five Echo targets and four remaining Bell hits across the deal. Simulator checks preceded the final search quota accounting for the second hit. Those openings use fallback or a single eligible target and bypass the search.
- [x] Time current double-hit inspections in a local Dart VM after ten warmups, 100 samples per case. Median and 95th percentile in microseconds were 143/150 on 213, 25/44 on 217 and 71/144 on 259. Replacing 48 available pips with Tin in a disposable 213 stress probe gave 3974/4418. The search keeps reading order and prunes branches using remaining attainable credit and an upper bound on distinct impacts. These are host measurements, not device frame times or worst-case guarantees.
- [x] January 1 after the recovery work, all three previously blocked [audio checks](../../test/campaign_audio_test.dart) passed on version 123. The test finds a fresh expert clear for each of the 260 current deals, keeps it in memory for this run and fails if no win is found within 512 attempts. Both spread modes use the same Chariot inputs. The wave check covered every move type and the expected sound set, including an additional winning run starting with a reflected sweep on 198. This is functional coverage only. The [shared assertions](../../test/campaign_audio_checks.dart) also run on named winning routes in the separate [route audit](../../test/campaign_routes_test.dart).
- [ ] Refresh current winning examples and the version 123 goal review in the coordinated route pass. The named route audit is still unverified pending that refresh. Recheck feedback on current routes, including later waves and physical sound and haptics. Check Android and complete the [combined audit](#combined-audit--january-1--version-123) and affected rebalance before promotion. Earlier cohort evidence does not verify this version.

## Element actions and suit alternatives · January 1 · version 123

- [x] On codex/element-core-hints based on 8e33a56, checked the [element reminders](../product-requirements.md#teaching) across all 12 debuts and the repeat on 235 in English, Portuguese and Spanish. The focused run passed 57 of 59 checks. Portuguese and Spanish Tin covered C3. After shortening those prompts and refining Spanish Antimony, all 18 checks in the affected subset passed, including the wording checks in each language. Flutter analysis and the live 052 iPhone simulator check passed. No change to guided inputs or gameplay. No calibration.

## Full sentences in element hints · January 1 · version 123

- [x] On codex/hint-sentences based on 241d833, checked the [two-sentence hints](../product-requirements.md#teaching) and scanned all 1,046 messages per language in English, Portuguese and Spanish for parentheses and em dashes. None remain in the message catalogs. The Settings build number retains its numeric formatting. Flutter analysis, 56 focused checks and the live 052 iPhone simulator check passed. No gameplay changes or calibration.

## Message punctuation · January 1 · version 123

- [x] On codex/message-punctuation based on 85b4f2b, verified the [hint wording](../product-requirements.md#teaching) in English, Portuguese and Spanish. Shortened Silver in Portuguese and Iron in Spanish to keep the gesture visible. Flutter analysis, 56 focused checks and the live 052 iPhone simulator check passed. Wording only, no calibration.

## Mercury evaporation and suit traces · January 1 · version 123

The owner approved [Mercury evaporation](../mechanics.md#playable-city-archive) and a written hint on 052, with no demonstration of evaporation. The owner also requested a reminder about [suit traces](../product-requirements.md#teaching) at every other element debut after Salt.

- [x] Check both guided moves across 64 attempt seeds. Compare the first independent turn with and without spread playback. Measure the source outcome on 512 fresh draws, including the other bead, the converted neighbour, gravity and collection credit. Check blocked spread and simultaneous Sulfur burnout separately.
- [x] Check a terminal pip hit on every element and stage including Iron, isolated Zinc and both forms of Gold. On 053, one Sword fails and two Swords ending at G5 collect one bead. On 055 check the wildcard after evaporation. Exercise the 068 cascade in both speeds and reduced motion. The spread keeps its rising ripple and no collection or burnout cue is added for the evaporating bead.
- [x] Run the live Flutter lessons in English, Portuguese and Spanish including 011 and the repeat on 235. Check alternative gestures on optional steps, text placement, accessibility hints and How to Play. Shorten the prompts that hid their own strokes on a 360 × 740 surface.
- [x] Replace Mercury routes from the current catalog and verify each [winning example](goal-review-123.csv). Check the move budget and quantities at every pace, campaign resets in and between deals, and the first refill. Refresh the stale shutter, vine and recovery interaction cases found during regression checks.
- [x] Before integrating Gilding, probe all 65 Mercury deals in isolation with the personal average profile, standard pace, no history and offset 55,000,000. Use 128 draws for each of 108, 148 and 256 and 24 for each other deal. The previous targets on those three exceeded the three starting beads. With no scheduled Mercury refill, 5, 66 and 54 attempts respectively ended short with no Mercury left. Set each target to three and increase 108 from 19 to 24 moves. Repeat the same 1,872 draws. None ended short with zero stock. There were 30, 77 and 118 wins out of 128 on those three deals. Across the sample there were 9,486 collections and 4,900 net additions before collections in 45,515 moves. This measures supply only. It includes blocked moves and is separate from the campaign difficulty test.
- [x] Before integrating Gilding, Flutter analysis passed. The 16-file regression run passed 331 tests, including both blind-player suites. The focused lesson run passed 65 tests with overlapping coverage. The iPhone simulator passed the 052 reaction and collection check through the live controls.
- [x] Integrated Gilding from d5a5770 and advanced the board version to 123. Replaced routes on the 16 shared deals. Flutter analysis and 55 focused lesson checks passed. After refreshing five winning recoveries, all 73 checks in the affected suites passed.
- [ ] The broader run reproduced the existing opening cover priority failure on 015 D4. Physical haptics and unaided player comprehension remain open. The owner requested local promotion without calibration on January 1. A separate chat will handle calibration. The calibration columns remain empty. Goal quantity, recovery and symbol work remain separate.

## Gilding contact and introduction · January 1 · version 122

The owner requested [side contact throughout a trace](../mechanics.md#water-and-obstacles) on every Gilding deal and a [fixed optional introduction](00-the-fool.md) on 021. The change can alter progress and later refills. Version 122 resets incompatible campaigns. The target recovery and goal quantity branches also edit deal data, balance evidence and versions. Reconcile those before promotion.

- [x] On January 1 the owner changed the dash to a period in the 021 hint. All six sentence and live lesson checks passed across English, Portuguese and Spanish. Flutter analysis passed.
- [x] Verify the fixed trace on a new deal and retry. Play the suggestion and a different legal opening. Check English, Portuguese and Spanish hints, first contact at either end and in the middle, direct crossings, diagonal misses, closed shapes, blasts and later waves with and without motion. Check the random opening on 023 separately.
- [x] Run Flutter analysis, blind player and mechanic coverage, quota and first refill checks, current save and reset checks and all campaign routes. The [review](goal-review-122.csv) uses current winning examples across 260 deals, including new routes for all 63 Gilding boards. After removing obsolete Gilding branches, 39 focused tests passed. After consolidating fixed opening checks, Flutter analysis passed and the eight affected test files returned 563 passes and the two failures below.
- [ ] Recheck opening cover priority on 015 D4. On 199 the sampled metals test requires Tin and Silver to be absent together. Both scored on all 16 sampled runs but refills always left at least one present. Keep the check open.
- [ ] The owner requested local promotion while another chat handles the full rebalance. The duplicate campaign audit was stopped. Leave the calibration columns blank until the reconciled boards are checked. Verify physical device playback, sound and haptics. The running Flutter app and automated gesture checks covered the interface.

### Review of repeated checks

The owner ruled out repeated tests of fixed openings. Apply the [validation rule](../product-requirements.md#level-validation) across the campaign. The opening stock was identical across 19 draws for each of 260 deals at ten paces. The quota test now constructs 260 opening boards instead of 49,400 and compares each with all ten target sets. Each of the 48 companion deals has one opening move check instead of 32. The companion runs that test escapes and restores still vary. On 021 check the fixed suggestion once in the blind view. On 023 stop as soon as every possible opening location has appeared.

On 59 Ink and Vine boards, the sound and counter assertions now share six simulations per board. This avoids generating 354 duplicate runs. Keep checks after random refills, shuffles, reveals and placements separate from their fixed prerequisites.

## Inert covered pieces and the Fool · December 31 · version 121

The owner corrected [covered pieces](../mechanics.md#playable-fool-prologue) and requested the [optional diamond on 019](00-the-fool.md#019--lamp-and-line). The owner then shortened the message to the diamond’s existence. The owner then prohibited saving historical deals in tests. Remove the archive and the historical restore path. Use recorded behaviour only for older playthroughs. Check the current deal and between-deal reset separately.

- [x] Check remote suit pips, Salt and numbered cards beneath Scrolls, Shutters, Vines and Ink for squares, rectangles and diamonds. Compare the blind view with the engine. Verify that enclosing a cover still hits it directly.
- [x] Check the suggested diamond at each pace. It collects six grains, softens the two opening crystals and leaves three closed Scrolls. A separate play can use the next Fool or leave him on the board. The simulation leaves optional trumps unused.
- [x] Exercise current saves through the live writer and restore path, including a second move, restart, move budgets, companion positions and elastic goals. Check rejection of a changed version on a freshly written save. The analysis tool now returns recorded observations alone when the version differs. No historical board patches are required.
- [x] Replay all 1,934 current routes through the engine, including escorts and losses. The review at 5c03f64 lists a winning example per deal, with two goals advancing on one move from 011. Route keys are historical fixture identifiers. The outcome check verifies the recorded win or loss, not every property implied by a key.
- [x] Follow and decline the live 019 hint in the Flutter app across English, Portuguese and Spanish, including reduced motion. Check the next Fool on arrival seven, cancellation and an alternative trace. Flutter analysis passed.
- [x] Compare 2,048 fresh 019 supplies using the personal run’s seed generator with offset 52,500,000 and no history. Compare each shuffle with its own settled preview without reordering, counting at least one legal shape of each kind. The first tap went from neither to both in every run. After following the diamond and tapping the next Fool immediately, available diamonds rose from 319 to 772 boards and squares from 1,664 to 1,868. Both were available on 271 boards before and 717 after. Small shape counts increased on 994 boards. These observations describe this route only.
- [x] Run the personal profile through 001–021 at offset 53,000,000. Both 256-player groups ran from the beginning with adaptive history. The review at 5c03f64 records the two groups. On 019, 178 and 194 won for 72.66% combined (95% Wilson interval 68.64–76.34%). Below the Normal band, this did not meet the two-group confirmation criterion. The median win took 18 moves, 16 independent. The fifth percentile was eight independent moves. Of 372 wins, 275 earned three stars and 48 earned two. Of 140 losses, 124 still needed Scrolls and 32 still needed Salt. Retry and control each won 99 times.
- [x] The December 31 owner decision calls for local promotion without rebalancing. Only 019 changes its authored board. Keep the other 259 layouts, quotas and budgets in place for reconciliation with goal quantities and target recovery. Those branches also used version 121 during development. Check compatibility and advance the combined version before integrating incompatible changes.
- [ ] Complete the campaign rebalance on reconciled boards. An exploratory run at offset 37,500,000 on an earlier draft flagged 48 confirmed misses, including no wins on 103. The current 001–021 results supersede that draft for these levels. The partial choice report on a provisional draft could not validate the full mechanic plan. Blank calibration cells are unverified.
- [ ] Check physical feedback and manual device playback. Rerun cover priority, refill safety and shape availability on the reconciled catalog. The provisional 015 and 018 balance draft measured 8.38% new rectangles after a rectangle without a successful shape roll, above the 8% ceiling. The earlier catalog already failed opening cover priority at 015 and refill safety on 103, 156, 179, 219 and 239.

## Goal quantities · December 31 · version 122

The owner approved combining main through 5c03f64 with this work as version 122. This includes inert covered pieces, the revised Salt artwork and help, and 019. The teaching diamond collects six exposed grains. Two Scrolls start on Salt and a third follows in play. Only the live catalog and current writer may supply test deals. The [working review](goal-review-122-rebalance.csv) needs refreshed route and rate columns before sign-off.

**Version 122 diagnostic at offset 980000, before further rearrangement work.** Both blind suites passed 53 checks before the two independent groups of 256. The 133,120 first attempts produced 65,905 wins. Independent Wilson calculations agreed on all 260 rows. Raw rates were 33 in range, 203 low and 24 high. Both groups confirmed 172 low and 16 high. Of the original 80 misses, 66 remained confirmed low and two high. All ten onboarding levels passed. Level 049 recorded zero wins. Of the confirmed low levels, 153 were already at the tier cap. Cracked blanks passed every window, including the one ending at 166. Rectangle use fell short in the window ending at 219. This sample predates the extra incoming-piece rearrangements and cannot validate later changes.

**Placement and motion.** The route audit covered the current 260 deals with a move advancing two objectives from 011. Free openings had 23 ready boards out of 241, including seven in onboarding. All 16 later ready boards offered a single shape. No opening after 010 differed by more than three pips across suits. First-choice routes at ten paces conserved batch units and Lead across 2,600 runs. Active-deal checkpoints reproduced later Lead, Gold and Mercury deliveries. The simulator showed the four Iron segments in the objective on 102. The owner permits connected groups formed by successful random shape rolls. Keep measuring ordinary incoming suits separately.

**Superseded diagnostic before reconciliation.** In draft 143 the two 256-player groups recorded 67,919 wins in 133,120 first attempts. The raw results were 41 in range, 197 low and 22 high. Both groups confirmed 162 low and 13 high, including 71 of the original 80 misses. Cracked use passed. Rectangle use missed at 243. Recheck all levels, usage and rolling windows with fresh groups on the combined rules. The next pre-reconciliation candidate passed 317 checks including both blind suites and current routes. The cover change invalidated 579 paths.

The owner requested wide variation across all 260 deals, including obstacle quantities, with enforcement during planning and recalibration. The earlier check allowed any multi-goal board with two different numbers. It ignored the prevalence of a single value, neighboring boards and the history of each family. The [quantity rules](../mechanics.md#campaign-goals) now run on the entire catalog at each pace.

**Reopened for the December 31 supply corrections.** The measurements and version 121 review below describe a superseded draft. They do not verify the new openings, falling obstacles, queued stock, independent shape checks or the owner-approved numbered card support. Recheck every row and both cohorts. The separate planning review found a 19-level limit on repeat detection and a single-substitution search. The revised draw uses all earlier levels and searches combinations. A live catalog repeat audit is still required. See the [working checklist](rebalance-work.md).

**December 31 continuation, before recalibration.** The first-choice route on 089 at confident pace received no more pieces for the last 15 moves. The previous delivery rule also left pending units on 207 and 234. Budgeting for visible and queued work and returning displaced staged material cleared the conservation and timeout diagnostic across 260 deals × ten paces on the intermediate build. The checks use the first legal choice at trace depth three. They do not establish a winning route or a usable hit on every final arrival.

**Rotation revision, still experimental.** The combined Flutter run passed 194 checks and the Python run passed 55. The original 59.68% shape result is withdrawn. The counter stopped at the first non-shape action. A separate first-option run across ten paces found no discrepancies in batch accounting and no units pending at timeout. A 36-player average diagnostic cleared 52.91% of attempts. Cracked use was 20.69% over 147–166. Neither result replaces the two full cohorts or the rolling usage check. The replay audit still found 29 invalid paths and three missing combinations.

**Corrected shape check, draft 143.** Counting every legal action exposed 61.11% consecutive offers. After limiting aligned pips and excluding mid-wave Gold conversions from incoming stock, 8,866 of 15,039 Normal turns after shapes offered an outline (58.95%). Across 24 experienced journeys the diagnostic checked 151,870 turns with arrivals and found no newly supplied outline after denial. Both blind suites passed 53 checks before the two-cohort run. Later teaching corrections reopen calibration. The earlier draft 134 missed 200 levels in both cohorts and used a superseded plan.

After the row and column distribution revision, an experienced-player diagnostic across 24 journeys measured 8,963 consecutive offers after 15,041 Normal shape moves (59.59%). It found no newly supplied shape on a failed roll. The Flutter check remains authoritative. The earlier seven recovery examples and 1,321 campaign paths failed on the revised game. Rebuild them before relying on the outcome tables. The family review found repeats with unused candidate sets at 060, 062, 066, 069, 074, 076, 090, 094, 115, 116, 131, 141 and 255 before checking all rolling constraints. Concurrent main changes through `630c9ee` include Salt artwork, help, goal rendering, requirements and this checklist. They are outside these results.

**Intermediate checks after recolouring.** A combined run passed 196 tests and failed the Normal consecutive-shape check. Shapes remained available after 60.92% of shape moves against a strict limit below 60%. The blind, historical replay, movement, quantity and rotation suites in that run preceded the latest queue and stalled-player changes. A separate diagnostic used the first available stroke on all 260 boards at ten paces. It found no counter discrepancies but 14 distinct level and goal combinations still had pending stock at timeout. The next timing revision still leaves stock undelivered on 089. The new two-move rescue and delivery changes require fresh tests. No current result establishes campaign difficulty, cracked blank usage or device coverage.

**Superseded draft.** The owner authorised reworking layouts until all 80 confirmed misses passed and the cracked blank usage shortfall was resolved, retaining the checks. The revised layouts offer cracked blanks on 150, 153, 156 and 157. Levels 197 and 233 now start with a Seven at D4. The owner's subsequent review of 087 identified excessive ready shapes, concentrated suits and front-loaded objectives. Do not promote this draft.

In the December 31 draft, 25 boards use only one ordinary pip suit. In four campaign passes with average players (0, 1, 10000, 10001), 868 of 964 openings without compulsory moves offered a square, rectangle or diamond. After the first free choice, 2,948 of 21,732 turns from 011 offered a new square and 1,676 of 21,318 turns from 016 offered a new diamond. These figures count changes in available paths or corner cards, including player setups. The rolls alone succeeded 1,095 and 1,015 times respectively. On 112 of the 178 boards with multiple refillable goals, all those types were present on the opening. The quota check alone missed this.

The superseded review compared starting targets with version 120 and shows an engine move from a winning route for each deal. Family selection and the mechanic schedule are unchanged. The 204 revised deals include 175 with new targets, 184 with changed board rows and 115 with changed move budgets. Obstacle quantities changed on 154 deals. These groups overlap. Production seeds are unchanged.

| Standard opening | 120 | 121 |
|---|---:|---:|
| Counters at three out of 1,147 | 729 | 215 |
| Levels containing a three | 239 | 134 |
| Longest run sharing any number | 103 | 3 |
| Adjacent matching sets of numbers, including duplicates | 6 | 0 |

Both Scrolls and Shutters range from three to seven. Stone and Iron each range from three to nine. Bell goals count hits in multiples of three. Save compatibility follows the [campaign reset](../mechanics.md#moves-lives-and-progress). The previous rows are retained in the historical replay fixtures.

- [x] The planner accepted the live campaign and rejected the version 120 catalog at 014. Both Python test suites passed, with 71 tests in total.
- [x] Flutter analysis and the focused quantity and return calibration tests passed.
- [x] Engine playback verified the recorded outcomes for all 260 levels. Each example after onboarding advances at least two numeric objectives in a single stroke.
- [x] Across ten paces and four draws per pace, all 20,600 refillable counters needed fresh supply. In 47 observations on nine levels the attempt ended in a loss before enough pieces appeared. These cases require review.
- [x] In the Normal shape sample, 684 of 8,832 eligible clears produced a new square or rectangle (7.74%). The same check on version 120 gave 631 of 8,102 (7.79%). Revisions changed the starting suits without changing refill probabilities for shapes or the acceptance range.
- [x] The final regression run passed 1,061 tests including live teaching, saved-run reset, mechanical rotation, cover preference, replay, audio and refill checks. The version 120 fixture retains the last-resort pair on 188. The live checks verify recovered pairs after resuming on 156, 179, 188 and 203.
- [x] Before the December 31 supply correction, the compiled difficulty runner with `--choices --check` reported 97,471 wins in 133,120 first attempts. Of 260 levels, 151 were in range and 109 fell outside without confirmation (91 low, 18 high). Both cohorts passed the existing confirmation check across all 260, including the 80 previous misses. See the level results at 5c03f64. Cracked blank usage rose from 4.73% to 15% in the window ending on 166, above the unchanged 6.25% minimum.
- [ ] Recheck all levels with the new opening and supply rules. The earlier metrics do not verify those rules.
- [ ] Check manual playback, sounds and haptics on devices. Recheck with the concurrent Salt artwork, help and checklist changes before integration.

## Campaign recalibration · December 31 · version 120

The owner requested the [personal simulation](../product-requirements.md#level-validation) across skill groups and experiments. Keep the standard simulation for comparison. The choice fit comes from one player. Differences across skill groups are model assumptions.

Reviewed all 260 deals. Changes affect 180, with overlapping adjustments to 103 move budgets, 81 piece layouts and 45 goal quantities. Some levels also move obstacles or change their facing. On 139 the elephant starts at A5 with home at B7. The Iron blocks the direct route. The tests exercise a continuous path over twelve cells and a winning Bell interaction. All tiers, board silhouettes, goal families, lessons, assistance, refill settings and seed policies are unchanged. The later December 31 policy retired the historical board archive. Incompatible runs restart at 001.

- [x] Flutter analysis and 576 regression tests passed. These cover the player, campaign rules, route outcomes, goal examples, save compatibility, audio and selected lesson interactions.
- [x] Ran the adaptive, return, learning, variation, refill pace, goal supply, card arrival and Justice experiments during tuning. These were execution checks. Only the campaign reports below describe the final catalog.
- [x] The ordinary audit passed with zero confirmed difficulty misses. The choice report covers 128 players per profile. The mechanic check uses the average profile.
- [x] The independent difficulty check passed with zero confirmed misses.
- [ ] Validate the forecasts against new human first attempts. Full manual playback on devices remains open.

The [per-level audit](goal-review-120.csv) uses two groups of 256 average players. The second report uses a separate seed offset. Both cohorts were reused to compare the final 035 opening, so treat these as calibration results. A further 512 players at offset 29,700,000 cleared the revised 035 opening 254 times and the previous candidate 228 times on matched draws.

| Seed offset | First wins | Holdout wins | In band | Outside without confirmation | Confirmed |
|---|---:|---:|---:|---:|---:|
| 0 | 49,348 | 49,673 | 195 | 65 | 0 |
| 21,500,000 | 49,675 | 49,479 | 197 | 63 | 0 |

Of 260 deals, 168 fell inside their bands in both runs. Another 36 fell outside on the same side in both runs. These are priorities for human playtesting. The campaign mechanic check passed. Press use over 192–211 rose from 6.56% to 8.44%, still below the 10% target for that window.

Ordinary first attempts yielded 99,021 wins in 133,120 starts (74.38%). Of these wins, 30,675 earned one star, 21,907 earned two and 46,439 earned three. There were 140 wins in four or fewer moves. On 34,099 first losses, retries prioritising unfinished goals won 24,702 times and the paired control won 23,992. With the targeted retry 92.94% cleared within two attempts.

The separate pace experiment used 24 players per profile from seed 3,600,000 with up to two attempts. Only first attempts appear below. Retries influence later pace in this experiment. Beginners stop at 030.

| Profile | Onboarding | Normal | Hard | Extra Hard |
|---|---:|---:|---:|---:|
| Beginner | 98.75% | 76.85% | 37.50% | — |
| Casual | 98.75% | 75.81% | 46.28% | 23.21% |
| Average | 98.75% | 78.04% | 43.60% | 26.19% |
| Experienced | 98.75% | 89.67% | 67.26% | 39.29% |
| Expert | 100.00% | 92.69% | 72.02% | 51.79% |

## Salt illustrations · December 31 · version 120

On `codex/salt-crystals` from 3ffd353, compared the three stages side by side on a temporary 018 iPhone simulator board after each ivory adjustment. All 42 board, goal sizing and help tests passed on both palettes. The palette check now covers all stages. Android emulator review covered the earlier white study. The final tint remains unchecked on Android and physical devices.

## Element stage lists · December 31 · version 120

Checked Salt help on the iPhone simulator and Android emulator. Before local promotion, Flutter analysis and all 64 focused tests passed with the warm ivory artwork, including the Salt, Sulfur, Copper and Phosphorus lists at phone and tablet sizes in English, Portuguese and Spanish. Physical devices remain unchecked. The separate goal quantities worktree targets version 121 and needs its own combined checks. This presentation change leaves the catalog and saves unchanged.

## Provisional average player · December 30 · version 119

The owner requested local promotion of the fitted player on `codex/player-intentions` based on `2d1f49a`. The [calibration rules](../product-requirements.md#level-validation) describe the default, fallback and comparison profiles. This tooling change leaves the app, catalog, live rules, save version, targets and all thresholds unchanged. The unrelated app version edit in the main checkout and separate preview branch were outside the promotion.

- [x] Flutter analysis, 51 blind mechanics and player tests and six comparison tests passed. The default sampler reproduced the win and loss outcomes of the explicit personal setting on 1,040 matched starts. Both audits recorded wins on all 260 deals.
- [ ] The ordinary campaign test failed the mechanic usage check before later assertions. For the 20-deal window ending at 211, Press use was 6.5625% against a 10% target. The complete difficulty output also showed 90 confirmed misses.
- [ ] The independent strict check failed with 91 confirmed misses. Eighty deals missed on the same side in both reports. Each report covers two groups of 256 players per deal. Keep all misses open. These are simulated first attempts, not human clear rates.

| Seed offset | First wins | Holdout wins | In band | Outside without confirmation | Confirmed low | Confirmed high |
|---|---:|---:|---:|---:|---:|---:|
| 0 | 46,106 | 46,546 | 92 | 78 | 73 | 17 |
| 9,200,000 | 46,470 | 46,428 | 88 | 81 | 72 | 19 |

Salt, Gilding and Scrolls were the most frequent unfinished goals on confirmed low deals in both runs. Counters can overlap. On 042, Scrolls remained on 490 of 497 ordinary losses and 489 of 491 independent losses. This evidence does not isolate player behaviour from board difficulty.

## Personal choice calibration · version 119

The owner requested a separate experimental profile calibrated against recorded moves. The [choice study](../playthrough-diagnostics.md#fit-a-personal-move-profile) used the December 31 UTC export and kept the standard player intact. Earlier rank-goal exports were excluded.

- [x] All 534 eligible actions on 001–012 were represented in the personal candidate sets. The other 983 unguided moves lacked comparable context under this study's filters. Build 5184 was excluded from the first fit, although its playing patterns had been examined previously. On its 196 scored moves the most likely action matched 38.1% and the most likely family matched 59.2%. The model expected 5.2 fills against 17 observed.
- [x] In separate leave-one-level-out tests across all three builds, the standard, intention and personal policies respectively matched 12.6%, 26.7% and 37.5% of top actions and 53.4%, 59.3% and 67.0% of top families. Action Brier scores were 0.970, 0.971 and 0.804. One random action matched 7.0%, 21.3% and 19.9% respectively. The stored coefficients were then fitted to all 534 decisions.
- [x] Four personal campaigns completed all 260 deals without a stall. This tests the fallback path too.
- [ ] Validate with independent new play. High ranks, active animal routes and complex objectives remain outside the fitted sample.

## Pattern and intention experiment · version 119

On `codex/player-intentions` from `2d1f49a`, the owner requested a test of goal-directed patterns and short plans on the current campaign. At the time of this experiment the game and official calibration player were unchanged. Use `dart test/campaign_sample.dart 32 standard`, then repeat with `patterns` and `intentions`. Specify the style explicitly to reproduce this comparison. Each run follows 64 average players through 260 deals, matching decision seeds and refill draws across styles. Each player's outcomes affect their subsequent pace. The same seed does not guarantee the same settled boards.

The pattern player favours small squares, short traces that can set them up, visible numbered chains and useful blank fills. The intention player also remembers a predicted square or constructed card and an unfinished objective advanced on the preceding turn. It rechecks the candidate on the settled board. The estimates use simple vertical falls and can miss redirected movement. Counts of taps after fills include any numbered tap on the next unguided turn. Chain counts describe visible first hits.

- [x] The two blind test suites passed 48 tests. Focused Dart analysis passed. All 49,920 starts completed without a stall.
- [x] Standard won 12,840 of 16,640, patterns 11,553 and intentions 11,591. Intentions lost 612 and 637 net wins in the two groups compared with standard. It gained 38 net wins over patterns. On 042, all 62 intention losses left Scrolls unfinished. On 084 the intention player won 59 times against 45 for standard.
- [ ] Human predictive accuracy on the current campaign remains unverified. These are exploratory outcomes, insufficient for level changes or replacement of the official benchmark.

## Simulator fixes and local promotion · December 30 · version 119

The owner requested the [simulator fixes](../product-requirements.md#blind-player-coverage), a campaign rerun and review before local promotion. The comparison starts at `567f57f` on the audit branch, based on local main `acb7cf8`. This final pass changes the blind player and its tests only. It leaves the version 119 gameplay changes below intact. No layouts, budgets, supply settings or thresholds changed during this pass. The separate local app version edit and preview branch are outside the promotion.

- [x] Flutter analysis, 45 blind-player checks and 772 related host checks passed. Mechanic usage passed with a companion gap of 1.66156 against a limit of 2 at 253. Both full campaigns finished without a stall and recorded wins on every deal.
- [ ] Both difficulty checks failed. Keep all misses open. The [260-deal results](simulator-update-119.csv) show the ordinary audit and the independent strict check with seed offset 8440000. Each uses two groups of 256 players per deal. The ordinary run won 51,414 and 51,537 first attempts. The independent run won 51,486 and 51,292. Neither result establishes human difficulty.

| Run | In band | Outside without confirmation | Confirmed low | Confirmed high |
|---|---:|---:|---:|---:|
| [Before the fixes](simulation-review-119.csv) | 198 | 43 | 8 | 11 |
| Revised, same seeds | 178 | 65 | 2 | 15 |
| Revised, fresh seeds | 181 | 62 | 2 | 15 |

Six of the original 19 moved into band on the original seeds (185, 198, 217, 240, 243 and 250). Deal 093 stayed low without confirmation there. Five new high misses appeared (069, 162, 173, 201 and 229). On fresh seeds 240 was just below band and 250 above, both unconfirmed. Deal 185 rose from 35.55% to 79.49% with the same seeds and reached 75.98% on fresh seeds. Improved containment and animal access did not improve overall agreement with the bands.

An intermediate trial kept moves on or below Lead eligible for extra consideration even when Lead was outside the player's focus. On 176 and 194 this reduced wins to 246 and 150 of 512. A paired check across all 18 Lead deals with 64 starts each showed the trade-off. On 176 restricting that extra consideration to focused turns gave 50 wins instead of 30. On 217, 240 and 250 it gave 46, 53 and 53 instead of 48, 53 and 60. The final rule applies to every Lead deal. On the original seeds 176 and 194 recovered to 74.41% and 43.75%, still slightly low. Both landed in band on fresh seeds.

### Review of remaining misses

A deal listed in only one run still fell outside its band in the other. Confirmation requires both groups within a run to miss on the same side. The earlier [paired diagnosis](diagnosis-119.md) describes the prior simulator. Comparisons below use visible outcomes and unfinished counters, which can overlap.

| Confirmed in | Deals | Review |
|---|---|---|
| Both, high | 025, 047, 076, 187, 229 | Strongest budget or tier candidates. Even casual profiles won at least 120 of 128 on each. On 229 only nine original and seven fresh attempts lost, all with Lead remaining. Check independent play and actual move use before shortening. |
| Both, high | 017, 108, 121 | Compare animal timing with Scroll completion. Salt led remaining goals on 017. Scrolls led on 108 and 121. Separate the support adjustment on 017 from basic difficulty. |
| Both, high | 148, 221 | Winning medians were 21 and 13 against authored limits of 24 and 16. Copper and Flowers were the most frequent unfinished objectives respectively. Check pace and the attention given to companion moves before cutting turns. |
| Both, high | 162, 201 | Wins rose from 421 to 482 and 302 to 384 on the original seeds. Recheck Lead selection alongside Ink on 162 and Scrolls on 201. Both are sensitive to the simulator change. |
| Original only, high | 069, 161, 173 | Scrolls and the foals respectively led unfinished goals on 069 and 161. On 173 compare Canal gates with Lead delivery and Ink control. Fresh rates remained high at 88.87%, 89.26% and 59.77%. |
| Fresh only, high | 065, 087, 234 | Check the effect of noticing expiring Scrolls on 065 and 087 with Gilding. On 234 Shields led the unfinished goals and the animal was rarely left behind. |
| Original only, low | 139, 220 | On 139 every loss still left the elephant away from home despite the longer search. Compare early arrivals, escapes and reversals. Gilding remained on 156 of 165 losses on 220. Inspect access to the final squares. |
| Fresh only, low | 083, 093 | On 083 Canals remained in 307 original and 299 fresh losses, often alongside Shutters or Salt. Review the interaction of quotas and turns. On 093 the rate rose from 59.77% to 68.75%, but Scrolls still remained in 144 original and 137 fresh losses. Check availability of follow-up strokes. |

## Rule audit and refill changes · December 30 · version 119

Based on `acb7cf8`. The owner corrected the refill guarantee, requested adaptive numbered responses to Ink and Vines and rejected bans on random numbered drops. See [refill safety](../mechanics.md#arcana-reserve), [numbered supply](../mechanics.md#refill-variety) and [growth assistance](../mechanics.md#growth-assistance). Earlier measurements below describe their own builds.

### Eligibility audit

Compared the 43 entries in the [mechanic schedule](mechanics.csv), 49 entries in the [object registry](objects.csv), [rank unlocks](ranks.csv) and 260 [plans](mechanic-plan.csv) with the catalog, engine, planner, help and simulation checks. An authored pairing or a historical test alone cannot establish an owner decision.

| Scope | Finding and evidence |
|---|---|
| Planned cards and actual drops | 227 deals plan blank construction. The other 29 after unlock used to suppress random numbers too. This affected 103, 125, 163, 164, 184, 185, 193, 223 and 235 with growth. The [usage report](../../bin/mechanic_balance.py) also rejected legitimate numbered actions on 018. Keep use and authored appearances separate. The four opening deals precede the first rank lesson. |
| Authoring dependencies | Eleven [registry](mechanics.csv) entries require planned support. Stamp, cracked and press are blank variants. Empress, Emperor, Pope, Lovers and Justice use or create ranks. Tin, Silver and Gold can take direct hits. The [loader](../../lib/fool/element_level.dart) also requires planned numbers for Gold. The metal dependencies constrain the planner and do not establish that a blast is required to hit metal. No separate owner confirmation found for those dependencies. |
| Reserve access | The [reserve](../../lib/fool/arcana_reserve.dart), [help](../../lib/fool/help_progress.dart) and Equalize use the authored limit. Justice therefore remains unavailable for placement on 201, 207, 211, 223, 235, 256 and 260 after unlock. The [reserve rule](../mechanics.md#arcana-reserve) explicitly requires a positive limit. Review whether the new drop limit should govern these powers too. |
| Terrain, covers and powers | The [classification](../mechanics.md#object-classification) separates Ink, Vines and Mercury from Gilding and Canals. 54 deals pair one of each role. Flowers are aids. The [planner](../../bin/mechanic_rotation.py) and [catalog tests](../../test/mechanic_rotation_test.dart) enforce 8 × 8 for all four full-board objects. The loader checks role conflicts and companion exclusions separately. [Cover tests](../../test/board_marks_test.dart) exercise every trump and card variant for both Ink and Vines. Magician and Wheel were examples of surviving options on blocked boards. Every Arcana is protected during growth and takeover. |
| Companions | All 48 boards avoid Ink, Vines and Gilding. The earlier request to avoid spreading mechanics predates the Canal reclassification. Current rules allow Canals on 134, 154, 168 and 238. Mercury and Flowers are explicitly eligible. Only 214, 221 and 241 combine Flowers and companions. |
| Blind choices | The earlier [simulation](README.md#earlier-companion-checks) postponed animal moves while any Flower remained, except when no alternative was found. In the initial version 119 sample these were the only companion boards with fewer than 128 escort users. The cumulative use gap reached 2.00531 against 2 at 253. That deal has no animal. On December 30 the owner requested normal consideration of animal moves throughout play and no fixation on a single mechanic. Compare them with other moves and remove the extreme Flower and Scroll weights. Keep the usage threshold intact. |

### Verification

- [x] Checked all 1,778 puzzle paths and 150 animal paths with the current engine. Updated 128 stored paths after the refill change and kept previous paths for reference. The [Lion regression](../../test/strength_replays_test.dart) now reaches each blocked position through explicit input instead of relying on the simulation to repeat an old decision.
- [x] Found an incomplete list of visible animal moves during a retry on 178. The [adapter](../../test/blind_adapter.dart) exposed only the first foal and nearest harness. Now pass both foals and every free harness to all three simulation entry points. The [player regressions](../../test/blind_player_test.dart) check a blocked first foal, Flower placement and alternative choices.
- [x] After the animal and move comparison changes, counted landed pieces with [card arrivals](../../test/card_arrivals.dart) on 16 attempts per deal. Of 560,263 arrivals, 3,991 were numbered (0.71%). Direct traces made 3,985 and other fills made 2,272. From Two through Ten the arrival counts were 1,751, 1,044, 550, 300, 164, 93, 63, 19 and 7. Every deal from 005 saw a drop. The 29 former exclusions received 469 numbers with no opening numbers or fills. Across the 59 Ink and Vine deals, 1,032 of 147,368 arrivals were numbered (0.70%). These are landed shares after all supply rules. The draw probability concerns eligible rolls only.
- [x] Ran 102 refill seeds on every deal, following the compulsory move, suggestion or first depth-three choice. All 26,520 runs finished in 777,661 turns. Each unfinished turn offered a move without an optional power. Four takeovers followed an unused legal numbered response since the last hit. This sample cannot guarantee all move orders.
- [x] Reproduced 239 losing after a successful hit when the only arrivals were blanks or elements. Checked incoming replacements against remaining stock and reran the sample. [Regression coverage](../../test/refill_safety_test.dart) includes 103, 219, 239 and the earlier refill failures.
- [x] On the background iOS 27.1 simulator, held and released the offered card after turn 18 on 112 and 200. Both gestures spent one move and left play active. Reproduced the same offers after extending the fallback to blanks and surplus materials. No Android or physical-device pass on this revision.

- [x] Flutter analysis, 2,263 host tests, including the 37 blind-player checks, and 52 Python tests passed. Verified all 260 chapter table entries, internal links, three-language help, normal and reduced-motion takeover results, compatibility resets and replay outcomes. The separate campaign audit completed with the difficulty failure below.
- [x] Repeated the host [timing procedure](#reference-clears-and-timing) on 5,052 moves per pass without concurrent tests. After warm-up the medians were 2 µs for inspection and 141–142 µs for play. The 95th percentiles were 35–36 µs and 719–724 µs. The 99th percentiles were 83–87 µs and 1,286–1,307 µs. Changed routes and background load prevent a direct speedup claim. Of 260 clears, 138 included a multi-wave move and 32 ended with one. The last 60 deals contributed 38 and 10 respectively.

### Blind player after the loss review

The owner requested a comparison across objectives without fixed priorities. Only the [simulation](../product-requirements.md#blind-player-coverage) changed in this pass. All deals, assistance, move limits, player profiles, cohorts, refill selection and difficulty thresholds stayed fixed. The version 119 measurements below this section describe the earlier simulation.

#### Full campaign results

- [x] Flutter analysis, the 40 blind-player checks and the 772 related host tests passed after the detour correction. The [campaign audit](../../test/element_play_calibration_test.dart) finished both cohorts. Mechanic usage passed, including the companion gap of 1.58344 at 253 against a limit of 2. No player-facing code changed in this pass.
- [ ] The final difficulty assertion still fails. The [comparison for all 260 deals](simulation-review-119.csv) uses the [earlier version 119 run](goal-review-119.csv) for previous wins and confirmation. With identical thresholds, 198 deals fell inside their bands, 43 outside without confirmation and 19 outside with confirmation. Of the original 33 misses, 13 moved into band, five went unconfirmed (127, 141, 163, 168 and 201) and 15 remained confirmed. Four new misses appeared. These are simulator results. No human difficulty inference or board change follows automatically.

| Confirmed result | Carried over | Newly confirmed |
|---|---|---|
| Low | 093, 139, 185, 198, 217, 240 | 220, 250 |
| High | 017, 025, 047, 108, 121, 148, 187, 221, 243 | 076, 161 |

The two cohorts won 50,311 and 50,514 of 66,560 first attempts each, up 2,744 wins combined. Of 32,295 retries, 23,552 cleared with previous goals in mind and 22,783 cleared in the paired control. All 260 deals recorded wins. Later deals can change even without growth or animals because campaign pace and practice carry over.

* On 185 wins increased from 23 to 182 of 512. Of 330 losses, 303 left Salt and 279 left Vines. These overlap. On 093 the most common unfinished goal was Scrolls (193), on 217 and 240 it was Lead (174 and 151). On 220 and 250 only one loss each left Vines. Gilding remained in 159 losses on 220. Lead and elastic bands remained in 118 and 110 on 250.
* On 168 wins rose from 153 to 217. Unfinished animal goals fell from 240 to 92, but Canals remained unfinished in 236 losses. On 139 and 198 the animal remained away in every loss. Review access to home separately from other objectives on mixed boards.

#### Review of the 19 remaining misses

The owner requested a [deal-by-deal diagnosis](diagnosis-119.md) before changing the boards. The [paired results](diagnosis-119.csv) include a second sample with a seed offset of 20000. Review simulator choices first on 093, 139, 185, 198, 217, 240 and 250. Review the budget or tier first on 025, 047, 076, 161 and 187. Evidence remains mixed on 017, 108, 121, 148, 220, 221 and 243. All 19 remain open. The diagnostic trials changed no production or simulator code in the checkout.

#### Replay checks

Replayed the first 32 seeds of each cohort through the campaign, retaining the original set of 33 misses for comparison. Earlier outcomes affect practice and pace later in the campaign, so these differences include that carryover.

* On the 21 Ink and Vine deals, wins rose from 682 to 958 of 1,344 attempts. There were 384 new wins and 108 lost wins. No takeover occurred. In a depth-three search the simulator passed up 2,863 available hits, down from 5,963. On 185 wins rose from 2 to 23 of 64.
* On the 12 animal deals, wins rose from 517 to 531 of 768. There were 77 new wins and 63 lost wins. Unfinished animal goals fell from 133 to 107. Results varied. On 141 wins fell from 32 to 30.
* On 168, a first revision measuring direct distance reduced wins from 21 to 16 of 64. On seeds 0 and 10001 the earlier player took E3–E4–F4 toward H3. The first revision chose another action. The route bypasses the occupied harness and carriage on F3 and G3, yet leaves the direct distance unchanged. Accounting for detours raised wins to 25 and reduced unfinished animal goals from the original 27 to 11.

#### Cost of prioritising containment

For each of the 59 Ink and Vine deals, replayed the first 64 seeds per cohort with and without the new credit for preventing spread. Both arms kept the same immediate hit values, sampling, previous campaign history, practice, pace and refill seed. Only the revised simulation carried outcomes to subsequent deals. Its win counts matched the average-player choice report on all 59 deals. Later moves and draws within a deal can diverge.

Across 7,552 attempts per arm, the credit raised wins from 4,972 to 5,596. It saved 1,082 losses and cost 458 wins. Wins rose on 41 deals, fell on 12 and stayed level on six. Neither arm saw a takeover. On 185 it saved 45 and cost four. On 220 it saved ten and cost 25. On 250 it saved 21 and cost 24. Inspect Gilding on 220 and Lead and elastic bands on 250 alongside containment. The benefit is uneven and does not establish how people will play.

### Calibration before the loss review

- [x] Both groups finished without a stall. The [baseline audit](goal-review-119.csv) records 48,912 and 49,169 wins across 133,120 first attempts. Each level had at least one win. Of 35,039 retries, 24,647 cleared with missed goals in mind and 23,303 cleared in the paired control. The unchanged [usage check](../../bin/mechanic_balance.py) passed. The companion gap at 253 fell to 1.60687 with a limit of 2.
- [ ] The [difficulty test](../../test/element_play_calibration_test.dart) failed on 33 confirmed misses. Of 260 deals, 176 were within band and 51 more fell outside without confirmation. Keep thresholds, cohorts and production seeds unchanged. These results measure simulated choices and cannot establish human difficulty.

| Result | Deals |
|---|---|
| Confirmed low (22) | 093, 107, 112, 114, 127, 139, 141, 147, 163, 164, 165, 168, 184, 185, 193, 198, 200, 217, 219, 235, 240, 247 |
| Confirmed high (11) | 017, 025, 047, 108, 121, 148, 157, 187, 201, 221, 243 |
| Unconfirmed low (35) | 022, 040, 044, 053, 059, 066, 083, 088, 106, 113, 119, 120, 128, 132, 136, 138, 150, 158, 159, 179, 181, 189, 196, 206, 220, 224, 227, 230, 233, 237, 239, 244, 250, 257, 259 |
| Unconfirmed high (16) | 033, 054, 069, 072, 076, 086, 089, 091, 099, 100, 103, 161, 218, 229, 234, 248 |

**Diagnostic sample.** Replayed the first 32 seeds from each group in order through the campaign. Inspected every confirmed miss and 239. A second engine replay checked visible moves before each choice, with traces through depth three for containment and depth two for animal routes. These counts are lower bounds on legal alternatives. They do not say what a human noticed.

* The 21 confirmed misses with Ink or Vines had 682 wins in 1,344 attempts. All 662 losses exhausted moves. No takeover occurred. On 1,018 turns a numbered tap could hit growth without an optional power. On 233 of those turns the selected move left growth untouched.
* On 185, both cohorts together won 23 of 512 attempts. Of the 489 losses, 476 left Vines and 438 left Salt. These overlap. In the smaller sample, 2 of 64 attempts won. Players hit Vines on 1,137 turns and chose another move on 485 turns with a visible hit available. Only 14 of those 485 turns offered a direct numbered response. Check the cost of postponing a cut while collecting Salt before adding supply.
* On the 12 confirmed misses with animals, 517 of 768 attempts won. An animal remained away from home in 133 of the 251 losses. On 139, 141, 168 and 198 the unfinished animal appeared in 21, 28, 27 and 25 of 64 attempts. Review these separately from 017, 025, 047 and 108 where the animal usually arrived and win rates exceeded the intended band.

#### Why the blind player lost · version 119

The owner requested a diagnosis before changing boards. The [paired review of all 33 confirmed misses](choice-review-119.csv) reproduced the original average player's win count on every deal. All 1,825 losses in 4,224 baseline attempts exhausted the available moves. None ended in takeover. The difficulty check remains open. The experiments below ran in temporary copies of the simulator and left the catalog, player, assistance and thresholds unchanged.

| Confirmed result | Deals | Baseline wins / attempts | First response in sample, saved / cost | First response outside sample, saved / cost | Sustained priority, saved / cost |
|---|---:|---:|---:|---:|---:|
| Low, Ink or Vines | 18 | 1,099 / 2,304 | 349 / 166 | 360 / 186 | 772 / 164 |
| High, Ink or Vines | 3 | 296 / 384 | 27 / 39 | 19 / 16 | 28 / 63 |
| Low, animal | 4 | 252 / 512 | 63 / 59 | 101 / 129 | 150 / 89 |
| High, animal | 8 | 752 / 1,024 | 73 / 129 | 161 / 238 | 148 / 277 |

**Growth.** On the 18 low deals the simulator hit growth on 17,962 turns in losing attempts. It passed up a hit on 8,783 more, including 4,767 where the recorded sample lacked that option. On 4,867 of the 8,783 turns the chosen move had positive estimated goal progress. The [player](../../test/blind_player.dart) rewards affected cells but counting hits alone misses the value of preventing the next spread. Giving hits more weight throughout the deal increased wins from 8 to 101 on 185, 26 to 101 on 164 and 24 to 100 on 193. On 243 it reduced wins from 95 to 66. The effect depends on competing goals.

On 185, a single earlier cut from the sample saved four losses and cost four wins. Looking outside the sample saved eleven and cost five. For example, on seed 4 replacing F3–G3–H3 with C1–G1–G2–C2–C1 on turn 24 led to a win. On seed 10032 tapping C7 on turn 7 also worked. Repeated choices account for much more of the gap than the first passed opportunity in these trials. The separate test of other weights saved no losses on 185. It mattered on 093 (30 saved, three cost) and 217 (50 saved, six cost). Check Scroll and other competing objectives there before attributing the misses to spread.

**Animals.** On 139 and 198 every loss left the animal away from home. On 141 and 168 the counts were 62 of 78 and 58 of 89. Across these four deals 2,766 of 3,020 passed opportunities were outside the recorded sample. The player generates at most one route per animal before sampling. A legal route can move sideways or leave a blocked approach. Taking the first short alternative outside the sample cost more wins than it saved. On 201 the animal arrived in every attempt, including all 43 losses. The full audit found unfinished Lead and Scrolls there.

**Next simulator check.** Compare visible progress across goals each turn. Test whether a cut prevents growth and whether an animal route improves access to home while leaving useful moves for other goals. Inspect candidate retention separately from scoring. Neither automatic animal priority nor a fixed high reward for hits worked across the catalog. Keep the same cohorts and evaluate the whole campaign before drawing balance conclusions. These trials do not measure human choices.

**Reading the paired review.** Replay seeds 0–63 and 10000–10063 through the campaign with the average persona. Fork before each reviewed deal with identical prior practice, pace and refill seed. Only the baseline affects later deals. Each saved count is a baseline loss turned into a win. Each cost is a baseline win turned into a loss. Trials overlap and cannot be added.

* On losing attempts, `takeover` and `away` count outcomes. The next five columns count unhinted turns while growth or an animal remained. A response hits Ink or Vines in any wave or leads an animal. Record a chosen response as `taken`. Otherwise look for legal responses without optional powers in the sample reported by the accepted choice, then in engine options through trace depth three. Record the first successful search or `no_response_found`. The search is bounded. Absence from the sample can reflect generation, filtering or sampling. The overlapping `passed_with_gain` counts passed responses where the selected move had positive engine-estimated progress.
* In independent trials on wins and losses, replace only the first passed move in each category (`in` or `outside`). Use the shortest input, breaking ties by cell labels, then resume normal decisions. Verify identical choices through the point of substitution.
* For `priority`, raise the growth reward from 4 to 15 per affected cell and the extra Ink reward at 16 or more stains from 4 to 8. On animal deals instead try the first available non-power animal route before comparing other choices on each initial attempt. For `other_weights`, change only half-open Scrolls (4 to 55), goal Flowers (4 to 80), Shutters (8/4 to 16/8) and Canals (4 to 9) together. These are sensitivity tests. Later board states and random draws can diverge.

## Refill recovery and board accessibility

December 30 · branch based on `acb7cf8` · board version 118

- [x] Reproduced the [reported failures](#move-recovery-investigation) with the live catalog, including the exception on 179 before the correction. Applied the owner’s [playability clarification](../mechanics.md#arcana-reserve) across the campaign. Moved the repair search into [recovery](../../lib/fool/element_recovery.dart) and retained the separate checks after the fall, growth and shape adjustments.
- [x] The [seed 101 regression](../../test/refill_safety_test.dart) follows the tutorial, suggestion or first depth-three option through every deal. It checks for an independent action after each unfinished turn. On 179, E1–F1 remains available for the last five moves. On 188, D1–E1 is available with one move left. Taking the short pairs spends the remaining moves and loses both deals normally.
- [x] [Board drawing](../../lib/fool/element_page_drawing.dart) now evaluates cell eligibility once per build for both the accessibility button flag and tap action. No cross-turn cache. The first 66 board, input, obstacle and guide tests passed.
- [ ] No mobile frame measurements or physical screen reader check. See the separate host timing samples below.

## Documentation and engine review

December 30 · board version 118 · local `acb7cf8`

- [x] Compared all 260 chapter table rows with the catalog, including IDs, tiers, parsed dimensions, move budgets, named numeric quotas, total goal counts and compulsory inputs. All matched. Corrected stale prose alongside the tables. Kept earlier playtest evidence under its original version.
- [x] Flutter analysis and 211 host tests passed after the compact heading landed. Coverage included current routes, classification, marks, move order, input, guide, goal sizes, board footprints, saves and compatibility. No gameplay or calibration changes.
- [x] Reproduced both [recovery failures](#move-recovery-investigation) at `54edbaa` with refill seed 101. The engine and catalog are unchanged at `acb7cf8`. Keep these paths separate from the passing recorded routes. The rectangle fallback checks `_hasRefillMove` before accepting a repair. The adjacent-pair and donor branches return without that check. Verify the resulting legal action after each repair, including a shuffle that must preserve pieces, before closing this issue.

### Reference clears and timing

At `54edbaa`, played the [clear route](../../test/element_replays.dart) for every deal three times in a temporary Flutter host test. Each pass used a fresh deal per route and 5,044 strokes. Counted a move as multi-wave when `inspect(path).resolutions.length > 1`. All three passes agreed.

| Deals | Clears with any multi-wave move | Clears ending with one |
|---|---:|---:|
| 001–260 | 129 of 260 | 30 of 260 |
| 201–260 | 36 of 60 | 9 of 60 |

This measures one recorded clear per board. It misses reactions inside a single wave and cannot show whether a later wave was necessary to win. See the [chain proposal](../design-notes.md#finishing-goals-through-chains).

Timed `inspect(path)` and then `play(path)` separately with a stopwatch after parsing each path. The latter includes its own inspection. Ranges span the two passes after warm-up. The route suite ran alongside the probe.

| Operation | Median | 95th percentile | 99th percentile |
|---|---:|---:|---:|
| Inspect | 2 µs | 37–38 µs | 87–98 µs |
| Play | 144–146 µs | 751–765 µs | 1,300–1,343 µs |

- [ ] Measure frame times and allocations on phones before drawing conclusions about animation or input latency. The probe excludes widget builds, drawing and rasterization.
- [x] Before the refactor in [board drawing](../../lib/fool/element_page_drawing.dart), `canVisit(i)` ran twice per cell for the accessibility button flag and tap action. For covered pieces, Bells and Iron it could allocate an extended path and inspect it twice. The refactor computes eligibility once per cell per build.
- [x] Review recommendation for [the engine](../../lib/fool/element_deal.dart), isolate the repair search from committing board mutations. Preserve candidate order, random draws, historical behavior and the distinct checks after growth and shape resolution. Resolve the missing recovery rule before changing fallback behavior.

## Compact heading and gameplay icons · December 30 · version 118

- [x] On the owner’s request, carried the [heading, goal spacing and artwork](../product-requirements.md#scoring-display) onto the rebalanced campaign. Superseded the six-column assumption from version 114. The combined catalog has 27 deals with seven goals. Use the same column pitch for fewer goals. The campaign, rules and save version are unchanged.
- [x] The 74 layout, reserve, artwork and guide tests passed on the combined branch at `54edbaa`. Checked long objectives, increased text scale and crowded rows in English, Portuguese and Spanish, including 320 × 568, 360 × 640 and 375 × 667. The reserve award now fits above the gauge in the short split layout without shifting the tray.
- [x] The 90% and 60% builds each passed 55 focused tests, including input during motion, fast and reduced resolution, haptic requests and card geometry. The default uses the larger art. Connected Iron uses the same sheet for isolated and joined states. Removed the two unused standalone images.
- [x] Seven audio integration checks passed on both iOS and Android. The rebalanced openings at 135 and 197 no longer exercise the former combinations. Formed the necessary cards through legal gestures at 136 and 227, checked the Rite over Tin and the reflected Seven, and retained the cue, volume and playback assertions.
- [x] Opened 006, 025, 077, 208, 234 and 258 with the default art in the iOS simulator and Android emulator. Repeated all six at 90% and 60% on iOS. Traced the Moth, Squirrel and Lion and observed a committed move with wingbeat, paw step and heavy step respectively at each size.
- [x] Flutter analysis passed. The 42-file presentation and feedback run passed 1,348 checks. Two award checks reported missing assets during concurrent mobile builds. All nine checks in the separate rerun passed, including both failures, the three languages, the exact asset manifest and leaving and returning to play.
- [x] Before local promotion from `54edbaa`, Flutter analysis and all 1,350 tests across the 42 files passed in one run without concurrent mobile builds. The campaign catalog and save version stayed unchanged.
- [ ] Physical vibration, speaker quality, human touch accuracy and screen reader playback remain unverified. The mobile checks sample representative deals and do not cover every frame of every campaign move. See the separate [move recovery investigation](#move-recovery-investigation).

## How to Play scrolling · December 30 · version 118

- [x] On the owner’s request, checked persistent scrollbars in the index and lessons, independent scroll positions, fixed controls and horizontal paging in English, Portuguese and Spanish at 360 × 700 and 820 × 1180. Flutter analysis and all 20 guide tests passed on the branch based on `7f8d443`.
- [x] Opened 018, selected Squares and rectangles from the index and scrolled it on the Tarot Duo Tests iOS simulator and shared Android tablet emulator. Verified the scrollbar visually on iOS. Physical devices remain unchecked.

## How to Play · December 30 · version 118

- [x] Checked the [level-specific guide](../product-requirements.md#how-to-play) on the rebalanced catalog at `46b5e80`. Exercised first visits and replays across all 260 deals in English, Portuguese and Spanish. Compared the index and captions with learned topics, the active companion, level supply, usable trumps and the order of introductions.
- [x] Checked the opening, falls and intermediate waves of a recorded clear for each deal. Checked blank variants against the refill selector. Exercised the page controls and sampled the animated guide on 018 after later unlocks. Verified the shared shape page on an iOS test simulator.
- [x] Flutter analysis and 67 focused tests passed. The wider app run reported a missing ink shader in the English award test. All three localized award cases passed on a separate rerun. No calibration run for this guide-only change.
- [ ] No physical-device or Android run. The campaign-wide checks inspect generated pages and engine states. They do not capture every animation frame on every device.

### Move recovery investigation

- [x] Reproduced before the [recovery correction](#refill-recovery-and-board-accessibility). A second run with random supply reached `ElementDeal._restorePair` with no connected pair of playable cells on 179 and 188. The other 258 deals finished this check. This run used the unchanged version 118 engine, standard pace and refill seed 101. Each turn used the current tutorial step, otherwise the suggested stroke, otherwise the first option at trace depth three. The last move of each sequence throws. Gameplay changes are outside the guide review.

Both failures were reproduced against `7f8d443`. After the final fall neither board had a legal move, even with optional powers included. The ordinary recovery in [ElementDeal](../../lib/fool/element_deal.dart) tries a rectangle with four pip corners, a pip beside another pip or ordinary blank, then a pip pair using another exposed pip as a donor. Each board had only one exposed pip and no adjacent ordinary blank. Neither had Ink or Vines. The fallback threw instead of satisfying [refill safety](../mechanics.md#arcana-reserve).

| Deal | Last trace | Moves left | Only exposed pip | Diagnostic result |
|---|---|---:|---|---|
| 179 | E7–F7, Coins | 5 | E1, Swords | Swapping B1 Tin with G1 Salt enabled B1–B2. A matching Sword instead of F1 Silver also enabled E1–F1. |
| 188 | D8–E8, Swords | 1 | D1, Coins | No single swap of exposed movable pieces restored play. A matching Coin instead of E1 Tin enabled D1–E1. |

These were temporary board probes, not changes to the supply or approved recovery rules. A swap-only fix would miss 188. A candidate for review is to revise an incoming piece only when ordinary recovery has failed, then check the resulting move with the engine. Any change needs campaign-wide verification, including targets that rely on the displaced material.

- 179, move 31 — `A2 A3;A2 B2;B2 B3;B2 B3;B1 C1;D2 D3;F2 G2;G2 H2 H3 G3 G2;B1 C1;H2 H3;G3 G4;G3 G4;A7 B7;C6 D6 D7 C7 C6;F1 F2;A2 B2;B3 C3;B3 C3;E1 F1;B4 C4;F4 G4;E1 F1;A6 A7;G6 G7;G1 G2;G2 G3;A7 B7;B1 C1;B5 C5;B1 C1;E7 F7`
- 188, move 23 — `G3 F3;F3 E3;C1 D1 D3 C3 C1;F2 F3;G6 H6;H6 H7;F7 F8;F4 G4;A8 B8;C1 D1;C1 D1;E1 F1;E1 F1;B2 B3;B2 B3;F6 F7;F2 G2;C3 D3;C1 D1;A5 B5;A1 A2;C7 D7;D8 E8`

## Campaign rebalance · December 30 · version 118

- [x] The owner requested a full rebalance under the integrated planner and unchanged calibration rules. Starting from version 117, changed 217 deals, including 147 opening grids, 134 goal maps, 112 sets of random refill intervals, 88 move budgets and 19 numbered opportunities. These counts overlap. Kept the original seeds, tier assignments, companions, compulsory moves, optional suggestions and adaptive tuning.
- [x] Updated the [plan](mechanic-plan.csv) before assigning goals. Replaced Gilding with Canals on 074, Tin on 147 and 203, and Silver on 245. Changed Shutters to Silver on 209, Lead to Tin on 234 and Mirrors to Tin on 246. All 260 sets are eligible. The plan audit and 67 Python checks passed.
- [x] Enforced the owner’s [quantity decision](../mechanics.md#campaign-goals) at startup and in the supply audit. Checked 260 deals at all ten paces. The minimum starting quantity is three. All 254 deals with multiple numeric goals have at least two different quantities at every pace. The other six have one numeric goal. The owner included 008 in the correction. It opens with 16 Coins and 20 Cups. On 017 the player needs five Salt and three Scrolls before adjustments.
- [x] Rechecked openings with 19 seed settings per pace. Every refillable quota needs arrivals. Kept both independent Canal gates on 219 and all three on 253. Adjusted a card on 228 to retain a return route after the Squirrel escapes. The resolution check on 254 follows the armed card through an intervening Zinc discharge.
- [x] Retained 217 version 117 board patches. All 1,927 historical routes kept their outcomes. Replayed 1,928 current routes, including escorts, and checked outlet use and multi-goal moves against the [per-deal evidence](goal-review-118.csv).
- [x] Ran the [refill audit](README.md#refill-timing) at every pace using seeds 0, 1, 10000 and 10001. Of 260 deals, 250 have refillable goals. None of the 20,600 sampled quotas were fully available at the opening. The table counts quotas by the first substantial refill cycle when enough pieces had arrived. The last two columns count pieces held back in an instrumented copy of the running deal, excluding previews.

| Pace | Before cycle 3 | Cycle 3 or later | Never observed | Early reserve | Missed goal pause |
|---|---:|---:|---:|---:|---:|
| standard | 546 | 1511 | 3 | 5396 | 3381 |
| confident | 544 | 1515 | 1 | 5374 | 3510 |
| skilled | 549 | 1510 | 1 | 5359 | 3329 |
| blazing | 522 | 1536 | 2 | 4216 | 3492 |
| master | 516 | 1542 | 2 | 4224 | 3724 |
| supported | 1409 | 649 | 2 | 0 | 0 |
| retryClose | 1298 | 761 | 1 | 0 | 0 |
| retry | 1356 | 704 | 0 | 0 | 0 |
| retryAgainClose | 1384 | 675 | 1 | 0 | 0 |
| retryAgain | 1393 | 667 | 0 | 0 | 0 |

The [refill rules](../mechanics.md#playable-fool-prologue) release the reserve for support and retries. The 13 shortages occurred on lost attempts. Twelve involved Salt on 012, 021, 030, 102, 115, 151, 213 and 249. One involved Silver on 246. A different sequence of legal moves won each of those 13 deals with its original pace and refill seed. No production seed or calibration result changed.

- [x] The uninstrumented supply report matched all 20,600 observations byte for byte. Flutter analysis and the 35 blind mechanics and player tests passed. Both 256-player cohorts completed the campaign with 100,868 wins in 133,120 first attempts. All 260 pooled estimates were in range. The three calibration tests passed. The usage report lists 6,015 minimums met and 235 shared actions.
- [x] The host run passed 2,198 checks and caught a stale route report on 219 while the evidence was being regenerated. The route check passed on rerun with the corrected report. Shape availability passed the unchanged 2–8% follow-up square check. The matching simulation recorded 647 new squares in 8,516 eligible cases (7.60%).
- [x] The owner authorized local promotion after rotation reconciliation. The rebase onto `ecfdcf4` already included the planner from `0dea74f`. All 260 live mechanic sets, including authored trumps, matched the plan. Version 118 supersedes main’s version 116 through the version 117 integration. Separate preview, artwork and header work remains outside this change.
- [x] On December 30 the promotion run passed Flutter analysis, 67 Python tests and all 2,237 Flutter tests, including the route check. The two cohorts reproduced the recorded results exactly. All 260 estimates remained in range.
- [ ] Combined iOS and Android playthroughs, physical haptics and human difficulty checks remain outstanding.

## Object classification · December 30 · version 117

- [x] Integrated the owner’s [classification decision](../mechanics.md#object-classification) with the goal planner, elastic paths and directional interior hits from `ecfdcf4`. The separate header, artwork and preview worktrees are outside this check. Promotion is on hold.
- [x] Resolved all eleven Gilding and Canal conflicts. Kept the Canal routes on 078, 085, 104, 114, 120, 126, 151, 167, 173 and 187. Kept Gilding on 251. Retained an Ink and Gilding pairing on 165. The [plan](mechanic-plan.csv) changes 41 family sets. The catalog changes 127 opening grids, 91 goal maps and 86 move budgets. These groups overlap. Each of the 260 deals keeps its original number of goals, tier, production seed, companion assignment and lesson or suggestion steps.
- [x] Checked all 260 family sets against planner candidates and the prior deals. The plan audit and all 67 Python tests passed, including 43 rotation checks. The object and stage tables agree with the runtime, the planner and the independent blind player checks. No appearance limits changed.
- [x] Reconstructed version 116 from 202 saved board patches and compared it with the entire prior catalog. All 1,926 previous routes retained their outcomes. Rechecked all 1,927 live routes, including 150 companion paths, and every triangular outlet. The [combined moves](goal-review-117.csv) advance at least two numeric goals from 011 onward. The `goals_changed` column compares quotas and families with version 116.
- [x] Flutter analysis and 35 blind mechanics and player checks passed before calibration.
- [ ] The remaining host suites passed 2,195 checks, including adaptive and return calibration. The only failure was shape availability. After a square, 10.47% of ordinary refills offered a new square, compared with 8.60% in version 116. The accepted range is 2–8%. A trial varying suits on 62 boards lowered that rate from 10.86% to 9.39% across eight experienced players. Average players won 1,009 of 1,984 first attempts on those boards against 1,335 in the paired comparison. Discarded the trial.
- [x] The first two calibration runs stopped when 218 could no longer restore a playable pair. Replacing Mercury with Copper reproduced the failure. The final layout keeps Mercury, replaces Silver with a Bell and puts the Scrolls over both Tin pieces and Sulfur. The full run finished with 214 and 212 wins on 218, or 83.20% overall. Player seeds, recovery rules and tier targets stayed unchanged.
- [ ] Both cohorts completed the campaign with 97,025 wins from 133,120 first attempts (72.89%). All 260 deals had wins. The [per-deal results](goal-review-117.csv) show 86 estimates in range and 87 outside with inconclusive evidence. Both groups confirmed 55 below and 32 above their bands, compared with 161 total misses in version 114. Start with 055 (Scrolls and Gilding), 089 (Scrolls and escort), 153 (Ink) and 221 (91.60% on Hard). On 111, wins rose from zero in version 114 to 267 of 512, still below Normal.
- [ ] The free-play use check failed for taps at 199 checkpoints, first at 060. Across 041–060, 36.84% of attempts used a tap against a 45% target. Other tracked minimums passed. The calibration test stopped at the usage assertion. Difficulty counts above come directly from its exported cohorts.
- [ ] Rebalance the remaining misses and retest shape availability, use and difficulty on the combined campaign before promotion. Confirm guided and independent play, feedback, sound, haptics and reduced motion on the combined mobile build.

## Interior hits · December 30 · version 116

- [x] The owner requested [one hit inside each outline](../mechanics.md#interior-hits), corrected the direction rule and chose the newer campaign for promotion. Based on `d495cfc`, retained the entire version 115 catalog, including goals, limits, supply, seeds and bands. The earlier tuning and difficulty measurements used a superseded catalog. Historical moves through 115 retain the previous enclosure rule. Checked incompatible resets during and between deals and compatible resumes.
- [x] Replayed all recorded wins, losses and companion routes. Verified the [combined moves](goal-review-116.csv) against live progress and wave counts on every deal. Each example from 011 advances at least two numeric goals. Checked activation, directional defenses, exposed and covered pieces, gate progress, overlapping hits, later blasts, blind play, three languages, motion and reduced motion.
- [x] Flutter analysis passed. On the Tarot Arcana Review iOS simulator, closed C1–E1–E5–C5–C1 on 015. The enclosed Scroll opened halfway for one move.
- [x] The broader host run passed 1,942 checks and reported 23 failures. After updating routes, score expectations, previews and chapter version labels, nine of those passed in reruns of 453 and four checks. The suites overlap.
- [ ] Reproduced 13 failures on unchanged `d495cfc` in board marks (3), Archivist rules (4), the reserve book (1), Chariot (1), Justice (3) and the Strength and Tin cover test (1). They include the Canal length on 114, cover priority on 038 and seed targeting on 212. Keep these checks open. The owner deferred balancing. Normal refills made a new rectangle after 8.60% of sampled squares, above the existing 8% ceiling. Retain the outstanding difficulty and use checks from the [goal review](#campaign-goal-counts--december-30--version-114).
- [ ] Keep the separate object, artwork and header work out of this promotion. Repeat affected checks on integration, including Android, physical sound and haptics.

## Elastic bands · December 30 · version 115

- [x] Integrated the [owner correction](../mechanics.md#elastic-bands) on `0dea74f`. Preserve the 113 and 114 goal history. The only catalog edits rearrange the same pieces on 249, 250, 257 and 260. Salt blocked the lesson on 249, and several ends had no legal opening partner. Verified all 260 goal maps, move limits, seeds and supplies against 114. Each end has a legal opening connection.
- [x] Verified 29 band replays, including four losses, last-move wins on 249 and 257 and winning uses of the triangular outlets. Checked [combined strokes](goal-review-115.csv) through the campaign route suite. The table records goal changes relative to 114 and omits the earlier difficulty figures.
- [x] Checked the revised opening gesture, blocking, backtracking, alternate routes, timing, stationary rings and the snap through a bend. Tested the blind player, saves after each pair, historical routes and incompatible resets during and between deals. Flutter analysis and 48 Python rotation and goal checks passed. The Flutter run passed 975 tests and failed three localized errand checks on stale generated text. Regenerated localization files and passed all 328 tests in the overlapping rerun, including all three errand checks.
- [ ] Keep the [deferred campaign review](#campaign-goal-counts--december-30--version-114) open at its existing thresholds. Discarded the earlier balance trials on the superseded catalog. Repeat difficulty, usage and shape checks after concurrent gameplay changes land.
- [ ] The development checkout had iOS and Android gesture checks and an iOS animation check on 249. Recheck on devices with the combined artwork, shape and header changes, including physical sound and haptics.

## Campaign goal counts · December 30 · version 114

The owner requested local promotion of the goal changes on December 30 and deferred rebalancing until the other gameplay changes land. Keep the outstanding difficulty, usage and shape checks open with their existing thresholds. This revision advances main from catalog 112 to 114 through the goal review’s intermediate 113. The separate Elastic and compact-header catalogs must reconcile their save versions against this history when integrated.

- [x] Applied the owner’s [introduction and ordinary deal mix](../product-requirements.md#practice-and-rotation) across all 260 deals. Compared each deal to version 113 and changed 132 goal maps. Kept 001–024 unchanged. The [per-deal audit](goal-review-114.csv) records counts, families, phase and a winning stroke. All 250 deals from 011 have a verified stroke advancing at least two counters. On 173, C5–C6–B6 on turn five of `outlet1` advances all seven over four waves.
- [x] Checked all 54 introductions from 025, 182 ordinary deals, 48 companion boards and every obstacle practice window. Eight ordinary deals through 037 need one suit after reserving other boards’ practice. None later needs one. The planner tests redraw every existing count and simulate 100 future ordinary deals across new chapters, a new element and a new rank.
- [x] Rechecked opening supply, target minimums, first-refill variation and guidance after restoring Sulfur on 092. Restored a Salt-free deal in the Magician and reduced Shutter returns to stay below the initial practice rate. Replayed the winning and losing paths through the live engine. Reran the blind-player prerequisites.
- [x] Exercised preview and play in English, Portuguese and Spanish at 320 × 568 and 360 × 640 in Flutter. Checked seven numeric goals with two double-digit counters and six numeric goals plus a companion. Verified counter alignment, icon hit tests, edge tooltips and the reserve control. No tray layout change was needed.
- [x] Flutter analysis passed. The campaign, tray, live teaching, motion, sound, route, save and player suites passed 994 tests. Verified the new combined strokes through the engine and route test. Both Python discovery patterns passed 67 tests combined.
- [x] Ran `test/blind_difficulty.dart --choices` directly after the Flutter wrapper timed out at 15 minutes. The unchanged simulator completed 133,120 first attempts with 87,230 wins. The [audit](goal-review-114.csv) includes both cohorts and the independent move median where wins exist. Relative to 113, move limits rose from 9 to 15 on 097, 26 to 36 on 111 and 29 to 36 on 227 to support winning routes.
- [ ] Difficulty remains outside the target bands on 161 confirmed deals, 101 low and 60 high. Prioritize 111. Neither 256-player group won on the first attempt, though two retries succeeded. Vines remained on 491 losses, Scrolls on 484 and Stone on 418. The previous five-goal board had 323 first-attempt wins. The seven-goal revision adds Scrolls and Stone. On 088 and 097 only six of 512 first attempts cleared each board. Check independent work again after rebalancing.
- [ ] The simulated usage audit flagged taps at 103, rectangles at 122 and numbered cards at 213. Keep the use thresholds in place.
- [ ] Normal refills produced new rectangles on 9.40% of eligible draws after a square, exceeding the 8% ceiling. The previous 113 result was 8.60%. No changes to the threshold, seed lists or refill rules.
- [ ] Repeat the device checks after integration. The separate `codex/compact-game-header` worktree changes the catalog, planner, artwork and tray and also uses 114 for a different catalog. Reconcile the boards, history and version before promoting those changes. The `codex/preview-18` changes also overlap the puzzle definition and checklist. Neither worktree is part of this run.

## Goal combinations · December 30 · version 113

- [x] Compared all 260 deals against version 112 on `160dfaa`. Preserved onboarding, scheduled debuts and the companion track. Changed 227 goal maps. The [per-deal review](goal-review-113.csv) records the pool, pip fallback and a scored example for each level. The [goal rule](../mechanics.md#campaign-goals) and [compatibility rule](../mechanics.md#companion-goals) reflect the owner’s December 30 corrections.
- [x] Checked all three contaminants with Gilding and Flowers alongside Vines and Gilding. Verified live openings, refill supply, guide paths, minimum targets, replay outcomes, Bell and Lion interactions, takeover in both motion modes, save compatibility and localized teaching and goal tooltips. The blind player now prefers another endpoint after a rejected gesture. This changes calibration decisions only.
- [x] Tested 48 average-player histories using seeds 920000–920023 and 930000–930023, with practice and pace carried forward. Every deal had a win. This sample does not establish the difficulty bands.
- [x] Ran the default difficulty audit across all 260 deals. Every deal had wins. The full run completed after the blind player change and stopped at the availability assertion. Both cohorts confirmed 82 deals below their bands and 49 above. The [per-deal results](goal-review-113.csv) include attempts, target bands and median independent work. A separate check of the sampled usage against the same bounds also flags taps at 106 and rectangles at 141.
- [x] Verified a multi-counter stroke on 248 of the 250 deals after onboarding. On 119 and 174 the winning examples advance Mercury and Iron separately. On 251 the tap at E4 on turn 11 advances all six counters over two waves. On 252 D1–E1–F1 on turn five advances five counters across seven waves.
- [x] Reviewed each side of each flagged rotation limit against the previous boards with both sets of rules. See [candidate changes](README.md#mechanic-rotation). No new boundary has been applied.
- [x] The December 30 owner decision retired the historical bounds in favour of goal variety. Keep the [30 differences](rotation-review-113.csv) as historical evidence. No gameplay or catalog change accompanies this correction.
- [ ] The Normal shape check measured 8.60% new rectangles after a square on draws without a shape roll, above the 8% ceiling.
- [ ] Rebalance the confirmed misses and recheck independent work, recovery and use rates. Check named route characteristics separately from wins and losses. Repeat device checks for controls, optional actions, motion, feedback, haptics and layout. Reconcile concurrent work on the header and preview before any promotion.

## Goal combinations · December 30 · version 112

- [x] [Review all 260 goal sets](goal-review-112.md) on `160dfaa`. Compare live and experimental openings, check trial quotas and guide paths, and isolate the Silver placement on 247. No playable changes.
- [ ] Before adopting revisions, validate full routes, later waves, adaptive supply, independent work, calibration, localized objectives, controls, feedback and saves on the combined catalog.

## Gameplay artwork · December 30 · version 114

- [x] The owner’s fixed spacing supersedes full-row distribution. Verified 50-pixel centers where space allows and a six-column fit on narrow rows. At 258 logical pixels the signed 208 drawing band now measures 23.18 pixels instead of 24 to preserve clearance. The 49-pixel trial left the magpie too small. Checked the raised heading, larger stacked title and unchanged objective style on 006, 025 (Portuguese), 077, 174 and 208 on both mobile simulators. All 16 focused tests and Flutter analysis passed.
- [x] Checked the owner’s full-row goal spacing with the first goal aligned to the grid. Verified 006, 077, 174 and 208 on iOS and Android. The 16-test rerun passed, including symbol clearance, equal spacing where space permits, localized tooltips and compact layouts in all three languages at normal and double text size. Flutter analysis passed. The earlier heading remains unchanged. On the 390-pixel iOS layout, 006 used one line and 077, 174 and 208 stacked.
- [x] Inspected the wider Shield grip on 169 and 208 on the iOS simulator. After adjusting the goal columns, checked 077, 174 and 208 on iOS and Android. The 22 focused tests covered directional pieces, goal sizing, localized taps and board layouts including double text at 320×568, 360×640 and 375×667. Both sizing cases passed again with the 208 full-height check at 258 logical pixels. Flutter analysis passed.
- [x] Checked the larger progressive Phosphorus glow on 202 and 208 on the iOS simulator. At 48 pixels, the glow area at alpha 16 or above increased by over 50% per stage. All 32 focused tests and Flutter analysis passed. Android was not rerun for this adjustment.
- [x] Checked the flat-topped Phosphorus revision in the 202 lesson and on 208 on the iOS simulator. Verified size, centering, sign clearance, glow progression, goals and localized help (32 focused tests). Flutter analysis passed. Android has not been rechecked for this shape.
- [x] Owner correction superseding the smaller Phosphorus trial below. Restored the Phosphorus size, increased its glow again and reduced Stone obstacles. Verified wall spacing, studs, damage and refill in the wall fixture and checked help, goals and Phosphorus stages (35 focused passes). Inspected the adjacent Stones on live 202 and unobstructed Phosphorus on 208 on the iOS simulator. Flutter analysis passed. Android was not rerun for this revision.
- [x] Rechecked the smaller Phosphorus and stronger seam on 202, 208 and 258 on the iOS simulator. Compared 208 with the previous capture. All 32 focused tests and Flutter analysis passed. Android was not rerun for this artwork adjustment.
- [x] Reviewed the revised Phosphorus on 202, 208 and 258 on the iOS simulator. Checked increasing light, peak opacity, centering, sign clearance, goals and localized teaching. The first host run missed three assets during precaching. The full focused rerun passed (32 tests) and Flutter analysis was clean. Earlier Android captures predate this revision.
- [x] Checked both element midlines, sign clearance across stages, connected Iron, goal sizing, help and arrow-free Cogwheel facings (41 tests). Checked 113 and 258 at 320×568, 360×640 and 375×667 in English, Portuguese and Spanish (18 layouts). Ran 077 after a Copper move and opened 113, 137, 208, 233, 248 and 258 on both the iOS simulator and Android emulator. Inspected the missing teeth and corner signs on 258 on both platforms.

- [x] Checked the [approved illustrations](../product-requirements.md#scoring-display) on the shared branch based on `160dfaa`. Inspected both travel poses during gestures on 208, 234 and 258. Checked transparent frame margins, all material stages and signs, connected masks, wall damage, Bell marks, Mirror facings, goal sizing and localized goal hints. Corrected Bell sizing and Stone stud contrast and reran the affected checks. Flutter analysis passed.
- [x] Ran 077 after the first move and opened 137, 202, 208, 213, 233, 234, 249 and 258 on Android and iOS. Also inspected 159, 235 and 248 on iOS. Android preceded the final change to the clipping of parted shutters.
- [ ] Recheck the combined artwork, elastic alignment and layered covers after concurrent changes before promotion. Device captures sampled the campaign and did not exercise every intermediate cover animation.

## Gameplay heading and suit scale · December 30 · version 112

- [x] Checked the owner's [compact heading decision](../product-requirements.md) on the iPhone simulator. English 006 shared a line. Spanish 012, Portuguese 025 and English 027 stacked, with a wrapped objective on 025. Inspected the original suit drawings on 006 and 018.
- [x] Repeated the four heading checks on the Android emulator. The objective wrapped on 025 and 027. Confirmed the title and objective occupied separate rows on 012 and shared a line on 006.
- [x] Flutter analysis and all 90 tests in the app, board UI and board card suites passed on rerun after transient image and shader lookup failures. Checked crowded goals and long objectives in English, Portuguese and Spanish at 320×568, 360×640 and 375×667 at normal and double text size. Verified all four full suit sources and proportions at five sizes.
- [x] After the owner requested less vertical padding, confirmed 64 logical pixels for the one-line panels on 006 and 249 and 84 for the stacked panels on 012, 025, 027 and 218 on both the iPhone simulator and Android emulator. Inspected the six iPhone examples. The final word on Portuguese 025 occupies its own line. Analysis, 11 board UI tests including the compact and double-size text cases, and nine focused app tests passed. The grid stayed fixed across the height change.
- [x] After the owner requested more side padding, measured both edges of each title and objective for the same six examples on iOS and Android. All cleared the inner rules by at least 12 logical pixels. Inspected native 3× iPhone captures. The objectives on Spanish 012 and Portuguese 025 each ended with one word on the last line. All 11 board UI tests passed with the new edge checks.
- [x] After the owner flagged readability, checked the larger semibold objective and full chapter ink. On both simulated phones 006 stayed at 64 and the other five examples used 94 logical pixels, including 249. The Spanish and Portuguese examples now end with several words on the last line. Reviewed native 3× iPhone captures. Analysis and 20 focused app and board tests passed, including compact sizes and double text.
- [ ] Physical devices and screen reader playback remain unchecked. Reconcile the separate goal review edits to this checklist and the product requirements before promotion.

## Square element illustrations · December 30 · version 112

- [x] Reconciled the artwork with `774d48a`, retaining Scroll bounds, Flower behavior and board version 112. Regenerated localizations. Analysis passed and 101 tests passed across 12 suites, including goal sizing and English, Portuguese and Spanish tooltips.
- [x] Inspected the Salt stages, both Sulfur colours, both flames and the Phosphorus progression together on a temporary 028 comparison board on the iOS phone simulator. The flame and spark checks passed. No catalog changes.
- [ ] Android and physical screens remain unverified.

## Flower correction · December 30 · version 112

- [x] Inspect all eight openings at `e030675` against the [owner correction](../mechanics.md#flowers). Version 111 put a piece under each of 25 Flowers, including every Lead ingot on 217 and 240. Place the Flowers in separate cells, preserving the exposed elements. Keep the original deal seeds. Use `✿` because the initial trial symbol collided with a retired piece on 179 in version 62. Preserve the historical openings through 106.
- [x] In 80 average campaign histories at offsets 860000 and 870000, all 80 won on 212, 217 and 250 with the original limits. Compare 96 and 128 histories at the same offsets with revised limits and quotas. Change the openings of the Shields at A4 and F6 on 225. In the first two cohorts of 256 at offsets 0 and 10000, 217 and 250 missed low. Sulfur remained in 185 of 202 losses on 217 and Salt in 156 of 175 on 250. Allow three more moves on 217, lower Salt by two and add a move on 250. Also raise Sulfur by one on 213 and allow three more moves on 225, where all 142 losses left Shields.
- [x] Check the seed priorities, two-stage hits, 5:4 relative weight, Scroll timing, a later numbered wave, ordinary refills, the minimum of three units per numeric goal and seeded replay. Exercise fast, slow and reduced motion on 240 in the Tarot Duo Tests simulator. Confirm the three seeds in flight. Verify the opening hint and help in English, Portuguese and Spanish.
- [ ] Listen to the release and impact sounds and confirm haptics on hardware. The Android emulator was offline.
- [x] Confirm main at `e030675` still uses 111. The separate square artwork worktree changes illustration guidance and earlier checklist entries. It has no competing catalog edits and stays separate.
- [x] Run Flutter analysis, live opening and refill checks, all recorded routes, rotation, blind mechanics and player tests, compatibility resets, two saves and a restart on each Flower level, motion and reduced motion through a later wave, localized teaching, layout and help. Run the device checks separately from the host suites to avoid contention over Flutter’s test assets.
- [x] Run the full simulated action and mechanic usage audit before promotion. All three checks passed in 281 seconds. The difficulty results matched the earlier run exactly. All 128 average profiles used Flowers on each of the eight deals. The appearance review uses the authored plan and supply. Of 49 deals from 212 to 260, 44 include suit goals. Six of the eight Flower deals include a suit goal, totalling six of 38 counters. The plan averages 45/8 core mechanics on Flower boards and 223/41 elsewhere in this range. No Flower board uses Gilding or Ink. The owner requested a separate campaign review.

**Test scope.** The 603 regression checks took 78 seconds, separate from calibration. On the owner’s request, consolidate the Flower opening, miss and restore checks, keep the direct gesture in move resolution and the later wave in the introduction suite, and cover all nine weight outcomes with nine deals instead of 4,096. The focused rerun passed 21 checks in five seconds. Flutter analysis and all 56 Python checks passed.

**Standard difficulty.** Two cohorts of 256 average players start from 001 at offsets 0 and 10000. Each carries practice and pace. First clears include all star ratings. Retry wins are conditional on a first loss. Recovery counts wins after passing up a scoring move. The intervals are the combined 95% Wilson intervals. No Flower deal cleared in four or fewer independent moves.

| Deal | Wins by cohort | Clear rate (95%) | Moves min / median | Stars 1 / 2 / 3 | Retry wins | Recovery | Left on losses |
|---|---|---|---|---|---|---|---|
| 212 | 210 + 215 | 83.01% (79.51–86.01) | 12 / 22.0 | 265 / 101 / 59 | 70/87 | 422/509 | wand=64 salt=30 flower=3 |
| 213 | 133 + 154 | 56.05% (51.73–60.29) | 11 / 15.0 | 233 / 49 / 5 | 134/225 | 127/283 | salt=183 sulfur=84 flower=1 |
| 217 | 219 + 212 | 84.18% (80.77–87.08) | 15 / 23.0 | 302 / 101 / 28 | 70/81 | 358/433 | sulfur=72 lead=9 |
| 225 | 196 + 209 | 79.10% (75.37–82.40) | 10 / 19.0 | 63 / 73 / 269 | 83/107 | 363/462 | shield=107 |
| 226 | 108 + 126 | 45.70% (41.44–50.03) | 6 / 14.0 | 135 / 48 / 51 | 135/278 | 163/424 | salt=168 sword=104 antimony=99 silver=71 flower=15 |
| 232 | 219 + 213 | 84.38% (80.98–87.26) | 9 / 19.0 | 115 / 128 / 189 | 74/80 | 401/480 | lead=46 salt=40 |
| 240 | 207 + 210 | 81.45% (77.85–84.57) | 7 / 19.0 | 206 / 127 / 84 | 86/95 | 378/471 | lead=77 silver=16 coin=7 |
| 250 | 200 + 209 | 79.88% (76.19–83.13) | 9 / 20.0 | 103 / 110 / 196 | 99/103 | 279/363 | salt=87 cup=13 lead=6 |

**Separate skill sample.** Sixteen histories per profile from 900000 with ordinary pace changes and one retry after a loss. The beginner stops after 030. Percentages are first clears followed by conditional retry clears across all eligible deals in each tier.

| Profile | Onboarding | Normal | Hard | Extra Hard |
|---|---|---|---|---|
| Beginner | 96.88% / 80.00% | 81.25% / 77.78% | 56.25% / 42.86% | — |
| Casual | 96.88% / 80.00% | 75.81% / 78.00% | 54.69% / 52.71% | 16.07% / 19.15% |
| Average | 96.88% / 80.00% | 78.72% / 81.56% | 51.12% / 52.51% | 21.43% / 20.45% |
| Experienced | 100.00% | 91.40% / 94.59% | 68.30% / 71.83% | 40.18% / 59.70% |
| Expert | 99.38% / 100.00% | 96.63% / 95.69% | 86.61% / 83.33% | 66.96% / 59.46% |

All 260 levels recorded wins and no confirmed misses across 133,120 first attempts. Individual estimates outside their bands remain open for human review.

## Combined campaign · version 111

The owner requested local promotion after reconciling the three independent trials below with the element artwork at `400e03b`, Scrolls through `3ed1db1` and obstacle goals through `f28ada0`. The combined results here supersede the open integration items in those trials. Only the existing historical test data through 106 is maintained. No intermediate catalog is archived.

- [x] Merge each goal by key. Keep 087’s F2 and G5 Scrolls. On 124 move the irreplaceable Mercury from B8 to A8. Test the B3–D3 row and B8 against alternatives. In 60 paired campaign histories beginning at offset 600000 the original combination cleared 32% and B1, B3, G2 and G4 cleared 77%. On the larger validation sample the latter cleared only 60.94%. Move B1 to D6 and compare the revised board again. Move the remaining Sulfur under the new Scroll on 032 and put Mercury under the added Shutter on 096. On 181, place the Scrolls at C2–E2 over the magpie’s opening path, leaving B3–C3–D3–E4 playable. Compare the later Scroll trial’s 23 moves on 194 with 24 and use 24 on the combined deal.
- [x] Check casts from beside Gilding, ray contact and a disconnected diagonal. Keep the sealed horizontal roll in the tray and use the closed roll’s actual bounds for the shared height. Update award, takeover, wildcard, companion and cascade replay gestures to use the combined board.
- [x] The initial refill trial exceeded 8%. Compare seven pip arrangements with 24 experienced histories, keeping supply, seeds, obstacle counts, guides and tiers intact. The next trial gave 654 new squares in 8,560 ordinary clears. Then compare budgets and placements with 56 and 60 average histories at offsets 585000 and 600000. Resolve the overlapping limits on 046, 087, 126 and 231 at 35, 33, 17 and 27 for the first trial. After check 510000, compare 104 histories at offset 640000 and reduce 126 to 16.
- [x] On the test phone simulator and Android tablet emulator exercise the 021 square, 013 suggestions, alternate stroke and reduced motion, and the Bell hit on 151. All five checks passed on both platforms. The later balance edits leave those three boards unchanged.
- [x] The first 510000 attempt stalled at 137 with only power moves. Incorporate the refill fix from the variable goals trial after shape settlement, retaining the Scroll reveal. Check the two original Pope routes under their original plain Scroll rules. The repeat run completed all 260 boards and confirmed 16 target misses. Revise layouts and limits, including moving the two powers away from the narrow Canal entrance on 078 and allowing 32 moves on 137. Preserve the original teaching actions, production seeds and tier bands.
- [x] At offset 0 the next run confirmed high on 050 and low on 063, 175, 186 and 244. Tap usage was 34.92% for 047–066. Retain the checks. Compare 96 paired histories at offset 806000. At 32 and 26 moves, 050 and 186 cleared 80% and 79%. The numbered openings on 063 and 175 cleared 74% and 80%. Moving the Scroll from E1 to F3 on 244 gave 77%. Reject the numbered openings because they exceed the 21-board budget. Retain 32 and 26 moves and the F3 Scroll.
- [x] The validation at 720000 found misses on 074, 106, 107 and 242. Compare 104 histories at 820000 for Salt on 074 and Iron on 106 and 107, and set 242 to 31 moves. Reposition the existing blanks on 054 and 175. On 063 put the lower Stone at B6 and the cracked blank at B3, keeping F6 playable and F7 masked. Keep the opening-card cap, the original demonstrations and the usage threshold.
- [x] The bridge test rejected an isolated Iron on 106. Compare connected groups with 120 histories at 830000, then use A1–A3 on 106 and F6–G6–G7 on 107. The next choice audit measured a cumulative tap shortfall of 2.025 at 108 against a maximum of 2. Compare existing blank positions on 105 and 107 with 128 histories at 840000. Move the Cup stamp from C5 to C3 on 107 and retain the Iron group. Rerun all 2,144 host checks outside the separate campaign audit. All passed, including all routes, opening-card limits, shape availability, lessons, save resets and blind-player cases. Analysis was clean. All 56 Python checks passed. All three campaign audit tests passed, including simulated use. The shortfall at 108 was 1.97031.
- [x] On the final 260 deals, the standard difficulty check at offset 0 recorded wins on every deal and zero confirmed misses in 133,120 attempts. Of 33,228 losses, 23,350 cleared on retry. Across 29 Gilding deals, 11,017 of 14,848 cleared first time and 13,591 within two attempts. Median winning lengths ranged from 8 to 27 moves. Two wins on 021 and one on 165 used four independent moves.
- [ ] Review the 43 low and 25 high point estimates in human play. For Gilding these were 035, 049, 082, 094 and 133 low and 023, 065 and 126 high. Confirm timing, sound and haptics on physical devices. The simulator and emulator checks above cover selected interactions.

## Obstacle goals and Lion landings · December 30 · version 110

- [x] On the separate version 107 base, implement the owner’s [authored quantities](../mechanics.md#campaign-goals), [Bell damage](../mechanics.md#the-bell) and [Lion correction](../mechanics.md#strength-design). Randomly draw additional placements during design, compare difficulty within each tier and keep accepted draws in the catalog. No production seeds changed. Of 260 deals, 84 changed, including 79 with larger obstacle goals and 47 with new move limits. The added obstacles account for 118 extra goal units. All 14 registered obstacle families have at least two target values. Thirteen Scroll boards increased. Eight boards now have more than one Bell.
- [x] Check all 260 deals across ten pace settings and 19 draws, including the authored opening. Match settled units to goals and verify that refillable targets require arrivals. Exercise simultaneous Bells, later waves, separate marks, a last Echo before victory, the three sounds, localized help and resume. Verify the version break both during and between deals. The 484 focused host checks passed before the Lion correction. The 219 checks after it include every recorded campaign route, the blind player, save history, audio, Lion controls and all four Lion boards.
- [x] Keep connected Iron on 103 and restore the original group on 117, verify the Emperor-free win on 116 and compare six alternative placements on ten boards. The first placement trial exceeded the 8% ceiling. On the final layouts with compulsory teaching powers only, 24 experienced-player histories produced 724 new squares after 9,287 ordinary square clears (7.80%). Keep the 2–8% band and the live refill rules unchanged.
- [x] Check Lion geometry on 241, 248, 254 and 258. For each of the 32 obstacle configurations across these levels, replace movable pieces with ordinary cards and traverse every reachable landing from the start. Every such landing has a route to the den. This isolates permanent barriers. It does not guarantee an immediate jump with live pieces.
- [x] Replay 40 blind draws per Lion level, seeds 0–39. Of 1,783 turns with the Lion outside its den, 171 had no jump. All 171 had another legal board action. The counts by level were 30, 22, 87 and 32. In a separate search, 110 could restore jumps in one move and another 21 in two moves. Longer or alternate searches found recovery for 28 more. Six had only one move left. In the other six, on 254 and 258 with two to four moves left, the bounded search found no recovery before the limit. No guarantee of a win or of recovery on every random draw. Keep the C3 and F6 recovery examples as regression cases.
- [x] Analysis clean. The final 32 Strength checks passed, including both recovery examples. Played the Bell hit on 151 and checked the Lion's landing highlights and blocked jump on 241 on the test iPad simulator and Android emulator. Both interactions passed on each platform. Sound and haptic timing have automated coverage. Physical playback remains unverified.
- [x] Earlier diagnostic only, superseded by the compulsory teaching decision. Probe 241, 248, 254 and 258 in order after changing Lion landings. Forty campaign histories beginning at 001 with seeds 85000–85039 produced 31, 33, 28 and 38 first-attempt wins including 3, 4, 8 and 1 three-star wins. Separate samples of 128 histories beginning at Strength produced 80, 89, 82 and 94 wins. Keep those samples separate from the two standard cohorts.
- [x] Under the [compulsory teaching restriction](../mechanics.md#arcana-reserve), 230 left only the Hermit available to experienced players at turn 9 with seed 10003 and turn 6 with seed 10010. Removed the two extra Iron pieces and retained the fourth Shield. The same 24 full histories now finish. Keep the existing hard stop on stalls. Replay both positions on the original crowded board to verify the [refill correction](../mechanics.md#arcana-reserve) preserves the Hermit and produces a playable alternative. Keep the original takeover test for Ink and Vines.
- [x] After the refill correction, 130 host checks passed, including both blind suites, the Emperor, Magician, campaign and both Hermit regressions. Another 428 passed for live teaching in English, Portuguese and Spanish, shape availability, rotation, Strength, Wheel, save recovery and related campaign checks. Analyzer clean. The earlier optional-power audit is superseded. Free-play power checks are separate from calibration.
- [ ] Reconcile the concurrent Gilding 108 and Scroll 109 catalog changes, histories, supply and routes before integration. The initial overlaps include 094, 126, 133, 186, 216 and 231 for Gilding, plus 018, 046, 050, 060, 087 and 124 for Scrolls. Merge goals by key. Preserve the extra Stone on 094 and 126, both extra Stones on 133, the extra Stone on 186 and both extra Mirrors on 216 alongside the Gilding material increases. Recalibrate competing move limits on 126, 231, 046 and 087. On 087 preserve the inscription relocation from E2 to F2 and the extra Scroll at G5. On 124 preserve the new B3–D3 alignment and the extra Scroll at B8. Recheck the actual merged diff and use a fresh version if an intermediate 110 build has been played. Rerun the checks on the combined board and rules.

## Scroll inscriptions · December 29 · version 109

- [x] Audited the version 107 catalog. All 54 deals with Scrolls have three placements and a goal of three. The board loader requires the goal to equal the number placed.
- [x] Implemented the [inscription decision](../mechanics.md#campaign-goals) and the corrected roll sequence on branch codex/scroll-inscriptions from d18c534. Tested four axes, chains, one shared counter, protection of irreplaceable stock, neighbour selection, reclosure, movement through later waves, replay and save reset. Checked every recorded route, move orders, campaign openings, blind mechanics and rotation. Both Python rotation suites passed 37 checks.
- [x] Compared all 54 Scroll deals on the first version 109 trial. Two cohorts of 256 with offset 0 confirmed misses on 017, 050, 060, 068, 087, 124, 168, 181, 190, 204 and 234. Probed alternative placements and budgets with 40 and 64 players, then revised those deals and regenerated affected routes. Kept production draws, teaching gestures, tiers and acceptance thresholds.
- [x] The next 512 attempts per deal at offset 40000 confirmed high rates on 043, 046 and 088 and low rates on 052, 055 and 175, plus 187 without Scrolls. An 80-player comparison at offset 65000 informed shorter limits on the three high deals and replacement placements on the three low deals. On 088 keep the historical 14-move Master check for version 108 and verify that the unchanged cap yields 13 on version 109.
- [x] Two fresh cohorts at offset 70000 cleared 043, 046, 052, 055, 088 and 175 at 84.57%, 76.37%, 76.76%, 77.34%, 21.88% and 74.80%. Only 175 fell outside its band, without a confirmed miss. Confirmed high on 018 and 062 and low on 047 without Scrolls. A 128-player comparison at offset 94000 informed 32 and 29 moves for 018 and 062. At offset 0 the next full audit confirmed one miss, 194 at 34.96% (95% Wilson interval 30.96–39.19%). A comparison of 128 players at offset 96000 informed a 23-move budget on 194. All 431 selected Flutter and 37 Python checks passed. The full choice audit hit its 15-minute timeout twice on intermediate builds and again after changing 194 during concurrent calibration.
- [x] Checked 013 by touch on the iOS phone simulator and Android tablet emulator, including the suggested pair of gestures, detour and reclosure. After a skipped frame under load on Android, explicitly finish opening before advancing the strike. Both platforms passed all three cases with centred covered pieces. The owner chose the earlier horizontal closed roll and small star seal for both board and tray, then requested consistent line work. Rechecked the refined curl contours, paper trim, seal and printed glyphs on iOS and in 43 lesson, help and board tests. The Android pass preceded the last artwork refinements. The owner requested centred rolls at every stage and a spell printed into the sheet. Verified the sealed icon in the tray and the mid-cell inscription with the piece centred behind the paper at covered opacity on the iOS phone. Localized lesson and help checks cover English, Portuguese and Spanish, including reduced motion. Analyzer clean.
- [x] Final direct difficulty check with the standard two groups of 256, offset 0, reported no confirmed misses across 260 deals. This repeats the standard seeds after revisions. On 194, 116 and 115 wins give 45.12% (95% Wilson interval 40.86–49.45%). Scroll deals outside the band for review were 020 (74.22%), 022 (74.41%), 038 (87.30%), 087 (86.33%), 100 (73.63%), 124 (73.63%), 146 (88.67%), 154 (71.88%), 155 (90.04%), 175 (73.83%) and 260 (86.13%).
- [x] Of 27,648 attempts across 54 Scroll deals, 20,912 won, including 11,797 three-star and 3,823 two-star results. Winning move medians ranged from 11 to 30 and independent medians from 9 to 30. The fifth percentile of independent moves ranged from 6 to 24. One win on 019 used four independent moves. Distinct winning openings ranged from 13 to 213 and most frequent opening counts from 13 to 416. Scrolls remained on some losses on every deal, Salt on 28 and companions on 11. Of 25,664 attempts passing up immediate progress, 25,633 resumed progress after a median of one to two moves and 19,244 won. Of 6,736 retries, 4,896 won with renewed attention and 4,626 in the paired control. Repeat Scroll losses numbered 897.
- [x] December 30 local promotion onto 400e03b. Reconciled the element artwork and retained save version 109. The tray still measured the previous unfolded sheet, so the horizontal roll rendered at 7.5 logical pixels against 18.25–19.5 for its neighbours. Corrected the visible bounds and kept the same proportional ink width at both scales. Analyzer clean. Passed 30 blind preflight tests, 547 regression and layout tests, both goal size tests, 37 Python checks and all three calibration tests. The full choice audit finished in 10 minutes 32 seconds with zero confirmed misses. Its target report matched the earlier direct run byte for byte. Replayed all three 013 checks on the iOS phone simulator and Android tablet emulator with the final tray artwork.
- [ ] Gilding and variable obstacle goals remain separate. Recheck the combined catalog, save version, fixtures, lessons, campaign simulation and device interactions when integrating them. Scroll quantities remain at three in version 109. Physical devices and subjective sound and vibration quality are unverified.

## Gilding · December 29 · version 108

The owner’s playtest correction and follow-up on traceable removals apply to all 29 [Gilding](../mechanics.md#water-and-obstacles) deals. Branch `codex/gilding-contact` starts at `9464dd3`. The separate artwork, Scroll inscriptions (109) and variable obstacle goals (110) work overlaps the UI, resolution, catalog, replays and chapter tables. Reconcile save versions and repeat validation on the combined build before promotion.

- [x] Check a side start in both directions, a diagonal, a crossing from outside, a distant blast, late contact on the second of three waves, falls and the [twelve trumps](../trumps.md#gilding). Keep the former connection rule available to historical replays. Distinguish Gilding from Gold and nuggets in the engine tests and player wording.
- [x] Compare a square sweep with a diamond. Check branching paths, a connected outline, an isolated match, Salt and a surviving crystal. On 021 on the shared iOS test simulator, begin with Gilding at E4 and trace A2–D2–D5–A5–A2. The sweep reached the outline through E5, then spread beyond it to A1. Verify 17 gilded cells, 31 left and 28 moves remaining.
- [x] Earlier measurements of contact alone and one-step shape removals predate the owner’s clarification. Discard those rates for acceptance. A 64-player pilot of connected paths found frequent fast clears, including four independent moves on 157. Review the budgets and collection goals while preserving every layout, tier, seed and Gilding target.
- [x] Adjust move limits on all 29 deals and collection targets on 18. At offset 0 the connected sweep put 119 and 157 above their bands and 145 below. Keep two counters on 119 by replacing the Mercury target with 32 Wands. Mercury remains on the board. Use 28 each of Swords and Wands on 145 and 49 Wands on 157. At offset 260000 they cleared at 82.42%, 82.42% and 47.07%. On 216, 92.38% cleared and Salt was the most common unfinished goal. In a matched pilot 93, 82 and 77 of 100 cleared with six, eight and nine Salt respectively. Choose eight.
- [x] Update 174 recorded routes and check all 260 deals. Exercise English, Portuguese and Spanish help, live guidance, normal and reduced motion, the blind player and the first adaptive refill. Check incompatible saves during and between deals reset to 001 with settings and logs retained. Per owner instruction, add no archived catalog for 107.
- [x] Flutter analysis clean. All 351 focused tests passed. With offset 360000, the two independent groups of 256 average players won 5,638 and 5,639 Gilding deals in 14,848 first attempts. Of those wins, 3,679 earned three stars and 2,902 earned two. Every win required at least five independent moves. Of 8,976 attempts passing up immediate progress, 8,881 resumed progress and 6,542 won. Of 3,571 retries, 2,415 won with goal attention and 2,304 with ordinary attention.
- [x] No confirmed Gilding misses. 17 in range including 216 at 80.86%. Review low 082 (74.61%) and 231 (72.85%) and high 021 (85.55%), 023 (86.91%), 026 (85.16%), 028 (88.09%), 031 (86.33%), 053 (85.94%), 115 (87.50%), 126 (55.66%), 199 (87.11%) and 203 (86.91%).
- [ ] Campaign check failed on 194 (34.57%, no Gilding). Across 133,120 attempts on 260 boards, 191 were in range, 36 low and 33 high. Earlier runs also flagged 015, 020, 061 and 181 outside Gilding. Recheck on the combined build, including the full profile and choice audit.
- [ ] Physical sound, haptics, Android device play and human difficulty remain unverified.

## Square element illustrations · December 30 · version 107

- [x] Widened both Salt crystal stages by 8%. Measured the mound at 95 × 61 pixels and both crystals at 66 × 61 pixels on the temporary iOS 028 comparison board. All 49 focused tests passed across the board, help, lessons, Fool and goal sizes. Analysis clean.

- [x] Fresh Salt shares the Sulfur drawing in ivory. Checked both powders’ palettes and increased shading variation on kindled Sulfur. The yellow mound matched the previous iOS 028 comparison capture pixel for pixel. All 55 focused tests passed across six suites. Main at 774d48a includes overlapping page and goal changes. Combined and physical device checks remain open.

- [x] Softened Sulfur highlights while retaining contrast and average colours. Confirmed both original comparison crystal assets by checksum and kept the Phosphorus glow. Inspected the iOS 028 comparison board. After an asset load failure during a concurrent simulator build, all 54 focused tests passed separately and analysis was clean.

- [x] Matched visible Salt heights and centers while retaining the low mound. Checked both Sulfur colours for higher contrast, palette and matte highlights. All 55 focused tests passed across six suites. Inspected all stages side by side on the temporary iOS 028 board. Main has advanced to 774d48a with Flower changes. Combined checks and Android and physical device review remain open.

- [x] Revised fresh Salt shading, removed Sulfur glints and removed the decorative lines and glow strokes on all four Phosphorus stages. Checked the palette, highlight limits, progressive glow and sign clearance in 54 tests across six suites. Reviewed the temporary 028 comparison board on the iOS phone simulator. No campaign edits.

- [x] Checked the shared flame shape and blue layers, including the help illustration and the 026 burnout. Verified 79 board, Magician, help, lesson and move resolution tests. Inspected blue burnout and orange mixed fire together during a live trace on a temporary 028 comparison board on the iOS phone simulator. The campaign layout is unchanged.

- [x] Matched the new Sulfur mounds to the original 400e03b palette. Checked the rendered mean colour of all four powder states within six units per RGB channel. Inspected the fresh, kindled and blue flame row in How to Play on the iOS phone simulator. Analyzer clean and 51 tests passed across the board, Magician, goals, help and lessons, including burnout on 026.

- [x] The owner selected the original Salt proportions and shorter mound drawings in goals, superseding the taller profiles below. Confirmed the Salt file matches 400e03b, softened its rim at render time and reviewed the new two-mound Sulfur and Salt on 029 on the iOS phone simulator. Fixed vertical sign placement for the low piles. All 45 board, goal size, help and lesson tests passed with the revised proportions.

- [x] Raised the rear-left Sulfur peak. Confirmed the Salt file is unchanged and all visible Sulfur pixels below the edited tip match the previous artwork. Checked 029 on the iOS simulator and passed the 45 board, goal size, help and lesson tests.

- [x] The owner’s later correction supersedes the rounded piles below. Restored the flared profiles of the original Salt and Sulfur within the square. Inspected the board and goals on 029 on the iOS phone simulator. All 45 board, goal size, help and lesson tests passed.

- [x] On codex/square-elements based on 400e03b, checked the [element illustrations](../product-requirements.md) across material stages, sign visibility, goal sizes and Iron connections. Flutter analysis was clean and 61 tests passed in nine suites, including help and goal explanations in English, Portuguese and Spanish.
- [x] Played B5–C5–D5 on 113 and inspected the material stages together on a temporary 240 comparison board on the iOS phone simulator. No catalog or save changes.
- [x] After the owner’s shape and glow review, verified the rounded Salt and Sulfur silhouettes, increasing light across all four Phosphorus stages and symbol clearance. All 48 tests passed across the board, goals, help, lessons and Hermit suites. Inspected all stages together on the iOS phone simulator using the temporary 240 comparison board.
- [x] Repeated the affected checks after integration with version 112 above.

## Element illustrations · December 29 · version 107

- [x] Local promotion check against d18c534 for smaller uniform signs, larger Sulfur and molten Copper, and slightly bent Iron. Analyzer clean and all 68 tests passed across nine suites covering connected art, Iron, the board, goals, lessons, help and Orchard. The separate gilding, scroll and variable goal changes remain outside this revision. Save version 107 is unchanged. Physical screens remain unverified.
- [x] Following the owner's request for a slight bend, reduced the center drop from 24 to 10 artwork pixels on the sizing branch based on d18c534. All 45 focused checks passed after measuring the bend against the beam's natural slope. Analyzer clean. Played B5–C5–D5 on 113 with signs off and on using the Android tablet emulator and iOS phone simulator. The iOS run passed separately after a shader compilation failure during concurrent builds. Inspected the iOS close-up. Physical screens remain unverified.
- [x] Reduced the bend by 20% following the owner's legibility review on the sizing branch based on d18c534. Checked both ends, the center and all 64 frames. All 45 focused tests passed after rerunning the artwork tests with the revised depth measurements. Analyzer clean. Played B5–C5–D5 on 113 with signs off and on using the iOS phone simulator and Android tablet emulator. Inspected the shallower curve beside both straight beams on iOS. Physical screens remain unverified.
- [x] The owner's simple bend supersedes the twist and crack studies on the element sizing branch based on d18c534. Checked all 64 frames for fixed chain endpoints and symbol clearance. Inspected the curved beam beside straight beams on 113 after B5–C5–D5 on iOS. The hit passed with signs enabled and disabled on the iOS phone simulator and Android tablet emulator. Analyzer clean and all 45 focused tests passed. Physical screens remain unverified.
- [x] Legibility revision on the element sizing branch based on d18c534. Checked the pale forked crack against the dark center with all 16 link arrangements and verified the twist and connections across 64 frames. Inspected the phone-size rendering and the iOS close-up after B5–C5–D5 on 113. The same hit passed with signs on and off on the iOS phone simulator and Android tablet emulator. Analyzer clean and 45 focused tests passed. Physical screens remain unverified.
- [x] Owner correction on the element sizing branch based on d18c534. Replaced the V and fragmented collision studies with one twisted beam, one dent and a branching crack. Verified opposite end rotation, intact metal and fixed connections across the rendered sequence. Played B5–C5–D5 on 113 with signs on and off on the iOS phone simulator and Android tablet emulator and inspected the iOS close-up. Analyzer clean. All 45 focused tests passed on a separate rerun after updating the rotation measurement and checking two Path assets that failed to load during overlapping builds. Physical devices remain unverified.
- [x] Superseded V study on d18c534. Checked the deeper Iron bend and fixed chain endpoints across all 64 rendered frames. Played B5–C5–D5 on 113 with signs enabled and disabled on the iOS phone simulator and Android tablet emulator. Inspected the linked corner on iOS. Analyzer clean. All 45 focused tests passed on a separate rerun after Wild and Silver failed to load during overlapping builds. Physical devices remain unverified.
- [x] After the comparison review on d18c534, enlarged both Sulfur piles and molten Copper and reduced the signs. Verified both sign dimensions, center, clearance and visible illustration size across all material stages. All 75 focused tests passed and analysis was clean. Rendered the 24-cell comparison on the iOS phone simulator and Android tablet emulator and inspected the iOS image. Physical devices remain unverified.
- [x] Applied the owner's [element sizing and sign placement](../product-requirements.md) request across the shared artwork, including the Salt stages and Mercury conversions. Checked every material stage for visible size, sign alignment and clearance, and stable placement with signs hidden. Analyzer clean and 75 focused tests passed across the board, goals, help, Iron and Orchard.
- [x] Opened 142 with symbols on and off on the iOS phone simulator and Android tablet emulator. Also checked 232 and 255 on iOS. Physical devices remain unverified. Gameplay and catalog data are unchanged.

## India ink clearance · December 29 · version 107

- [x] The owner requested a visible gap around exposed artwork and small droplets in white space. Apply the same [Ink presentation](../mechanics.md#playable-orchard) to the live board and help demonstrations. Check the full outline of a surrounded obstacle during growth and the placement of droplets beside pips, Salt and the Bell. Changes to neighboring tiles repaint the pool without replaying spread.
- [x] Inspect 200 after 13 moves on the dedicated iOS simulator with the last drag through the controls. Verify the gap around both Stones, the Bell and adjacent cards. All 130 focused checks passed, including goal sizing, help, takeover and obstacle interactions. The spread rules and campaign data are unchanged. Physical-device appearance remains unverified.

## Campaign difficulty review · December 29 · version 107

The owner requested a diagnosis and correction of all confirmed misses. This pass uses the unreleased audit rules on `codex/code-audit` and supersedes the earlier version 107 calibration results below. The release baseline remains version 106.

- [x] Establish the baseline on the same rules before changing content. The standard cohorts confirmed 161 low and five high. On the 161 low boards the most frequent leading unfinished goals were Salt on 26 boards, companions on 25, Gilding on 21 and Scrolls on 18. A 64-player trial with longer budgets within tier and smaller collectible quotas still left 63 of those boards more than ten points below target. On 055, 58 of 64 attempts still missed Scrolls.
- [x] Revise 209 deals, including all 166 confirmed misses. Changes overlap across 144 budgets, 183 sets of goals and 91 tile grids. Keep every tier, production seed, compulsory gesture and difficulty threshold. Retain the schedule and the opening card budget. The extra Eight on 224 is the only new ready-made opening rank. The chapter tables give the resulting standard goals and budgets.
- [x] Check the authored openings against the existing family, supply, cover and teaching rules. Reject layouts that expose lower-priority cards under covers, break a live teaching action, or lose the Elastic detour. On 250 restore the detour and give Salt and Copper distinct chances to arrive from the first draw. On 092 move the two remote Vines beside the teaching rectangle. Keep the Cup at B4 under the first Vine.
- [x] Keep historical replay inputs in the test fixture. Record the version 106 differences before applying earlier overrides so the new layout cannot supply unrelated cells to an old replay. Refresh the current engine routes and exercise the changed gestures through the controls. Preserve the score through the four-wave finale on 006, a reserve award on the closing move at 020 and the reflection sound on 192.
- [x] The owner spotted Gilding and Ink together on 200. Correct the one conflicting board and enforce [spreader exclusivity](../mechanics.md#companion-goals) in the planner, campaign loader and live plan checks. A return on 203 alone would put Gilding over the allowed gap at 202. Offer it on 199 and 203 to bridge 186 and 216. On 199 replace the Mirrors with Gilding to keep Tin and Silver together within six core mechanics. Keep the Phosphorus lesson on 202 free of Gilding.
- [x] On 019 a separate run at offset 80000 found 345 first clears in 512 trials. Of the 167 losses, 141 still needed Scrolls. Keep the ten Salt target, three Scrolls, 36 moves and both Fool appearances. Reject a trial that already offered matching shapes before the shuffle. With Scrolls together on C2–E2, 395 of 512 additional trials cleared on the first attempt in a focused simulation through 019, using groups starting at 180000 and 190000. Exercise both taking and declining the independent diamond.
- [x] Check the owner-selected India ink style on 200 after 13 moves on the dedicated iOS simulator. Verify that the Bell and Stone remain visible with no Gilding, including the final drag through the game controls. Check the size of the Ink goal against adjacent icons in preview and play.
- [x] Review the [25 changed limits](README.md#spreader-eligibility-review--version-107). Run both Python test patterns, covering 56 checks. Verify that the planner preserves the minimums through a 100-level extension and that the published tables match the catalog.
- [x] Inspect 055 after D3–E3 on the dedicated iOS simulator. This is a simulated-device check of the playable board. Physical haptics and human difficulty still need separate evidence.
- [x] On the combined catalog, Flutter analysis was clean and all 2,088 host checks passed together. The 30 blind checks passed before the final calibration. All 18 calibration checks passed, including adaptive and return tests. All 6,015 usage minimums passed. The 235 shared-action rows record use without separate quotas. New follow-up rectangles appeared in 725 of 9,176 opportunities (7.90%). Retain the one-in-twenty exception and 8% ceiling.
- [x] The final standard groups recorded 100,249 first clears in 133,120 attempts (75.31%) and 123,410 clears within two attempts (92.71%). No confirmed misses. Observed rates outside the bands included 26 low and 15 high. Review the single win in four independent moves or fewer on 165. First clears averaged 96.42% for onboarding, 79.44% for Normal, 48.84% for Hard and 24.11% for Extra Hard.
- [x] Repeat the full campaign at offset 80000 after correcting 019. The first-clear rate on 019 rose from 67.38% to 77.73%. Across 260 deals, 100,069 of 133,120 cleared on the first attempt (75.17%) and 123,415 within two (92.71%). No confirmed misses. Observed rates included 47 low and 23 high. No wins took four independent moves or fewer. This is a regression run on the groups that identified 019. Keep the additional 019 trials and human playtests separate.

## Spread targets and Ink rendering · December 29 · version 107

The owner protected all other obstacles from both spreaders, including both stages of Iron, and asked to cover present and future cards. See [spread targets](../mechanics.md#playable-orchard). The change overlaps the family review below on the same unreleased version.

- [x] Reject overlapping openings, skip other obstacles during ordinary growth and flood only eligible squares at takeover. Exercise wildcards under both spreaders. Check the Bell on 200 and surviving Scrolls on 112 in all three languages and both motion settings.
- [x] Replay 1,792 routes after repairing 29 recordings on 180, 184, 200, 206, 219, 227, 247 and 259. Keep production seeds, quotas and budgets unchanged.
- [x] On the dedicated iOS test simulator, play the final gesture on 112 and 200 and inspect 219 after five moves. The Magician and three Iron pieces remain visible beside the joined wash. Verify goal icon alignment on the host and inspect the result on iOS.
- [x] The owner distinguished trumps from cards. Exercise every trump orientation, all card variants and all fixed obstacles against both spreaders. Check a clamped blank and a clamped numbered card after release. Scroll openings retain their separate rule.
- [x] Match 8,320 attempts against the saved 106 reference. Both versions won 3,462 and lost 3,398. Version 107 lost 761 wins and gained 699. Seven attempts changed pace and none were unmatched.
- [x] Flutter analysis, 12 Python checks and 1,807 host tests passed, including follow-up shape availability and localized help. The 30 blind checks passed before running both 256-attempt cohorts on all 260 levels. All 6,015 usage minimums passed, including all 132 Bell windows. Adaptive and return checks passed.
- [ ] The separate difficulty assertion still fails. First clears were 50.41% and clears within two attempts were 70.17%. First-clear rates changed on 37 levels versus the family review. The same 161 levels remained confirmed low and five high. Campaign-wide changes to goals or move budgets still need owner approval.

## Mechanic families · December 29 · version 107

The owner asked for a review of exceptions left over from earlier introductions. This revises the same unreleased catalog as the code audit below. Local main still uses 106. Keep the earlier measurements separate.

- [x] Check all tile forms and all 260 opening and supply definitions against [the family tests](../../test/mechanic_families_test.dart). Cover setup, growth, tap and drag eligibility, material targets, reactive elements, registered trumps, help and the blind vocabulary. Keep explicit distinctions for pressed blanks, automatic Rite, non-traceable elements and fixed obstacles.
- [x] Separate the trace families used for move estimates. Gold nuggets and Phosphorus shared one bit. Check mixed paths, wildcard corners, inherited credit, no fire through balls, covered elastic anchors and an empty Advance. The owner approved unrestricted Chariot placement on eligible pips and spending the move with zero hits.
- [x] Repair eight recordings on 066, 118, 125 and 205 and replay all 1,792 routes. Leave goal counts, budgets, production seeds and the follow-up exception unchanged.
- [x] On 055, perform the Mercury wildcard gesture on the iOS simulator and Android emulator. Capture the running app on iOS with its original theme. Recheck the joined Ink wash and Vine exclusions on 200 and 112. Earlier host illustrations substituted Georgia and do not represent the app’s typography.
- [x] With the saved 106 reference, 8,320 matched attempts yielded 3,466 shared wins, 3,396 shared losses, 757 lost wins and 701 gained wins. Seven changed pace. No attempt was unmatched.
- [x] Flutter analysis and 12 Python checks passed. The combined host suite passed 1,799 tests in 2m46s. A final separation of the two cover predicates passed all 69 focused checks. The fast comparison after consolidating eligibility and adding the elastic guard reproduced the same CSV byte for byte.
- [x] The 30 blind-player checks passed before the full run. Both cohorts of 256 attempts per level finished in 8m12s including the profile run. All 6,015 minimum checks passed, including 132 Bell rows. The adaptive and return tests passed. The simulator ran before the final consolidation of equivalent reaction and supply predicates, the covered elastic start guard and help and feedback updates. No current deal has a covered elastic start or a spreader that can grow onto one.
- [ ] Difficulty still fails at the confirmed-miss assertion. First clears were 50.41% and clears within two attempts were 70.17%. Against the earlier audit candidate, 32 levels changed first-clear rates. The two cohorts confirmed 161 low and five high. Only 075 changed confirmation, from confirmed high to unconfirmed high. Of the four levels needing route repairs, 066, 118 and 125 were in range and 205 was low at 42.58%. No approval for a campaign-wide quota or budget retune.
- [ ] The focused mobile checks used simulated devices. Physical haptic strength, frame times and a full cross-product of every mechanic on devices remain unverified.

## Code audit · December 29 · version 107

Work in progress on `codex/code-audit`, rebased onto local main through `b1f6e4c`. The main checkout also had a separate pubspec edit and the owner's untracked audit. Neither is included here. The host suite split and audio build reuse landed during this work. The replay helper merged cleanly. Check the catalog version again before promotion.

- [x] Exercised the rule regressions, blind actions, campaign routes, live teaching and save reset. The combined host run passed 1,732 checks in 3m19s, including the follow-up rectangle ceiling, adaptive and return calibration, with full difficulty simulation running separately. Analysis, 12 Python tests and the separate panorama invalidation regression passed.
- [x] Ran 110 spreading boards on iOS Simulator and the Android emulator before layout changes. Rechecked the kitten, the five revised boards and both takeover results on both platforms. The focused runs passed 15 checks each, including English, Portuguese and Spanish in both motion settings.
- [ ] Full device coverage after layout revisions, physical-phone frame timing and a before/after memory profile remain open. The earlier Android release build was 226.7 MB. Compressed art accounted for 71,077,510 bytes, audio 84,661,302 and the live catalog 26,715. Chapter sources were absent. Lossless recompression enlarged a sample panorama and saved about 8 KB on a 2.37 MB sound. Kept the originals. These figures predate final catalog edits.
- [ ] The old boards, checkpoint reader and Fence replay implementation live in test fixtures and helpers. The shared engine still has replay policy hooks and compatibility branches.
- [x] The full simulation on the same engine snapshot completed in about 7m20s. The mechanic balance report passed all 132 Bell rows. All 260 boards recorded a win.
- [ ] The difficulty gate remains red. The report checks on the completed simulation found 161 confirmed low and six high, compared with 155 low and five high in 106. First clears were 50.43% and clears within two attempts were 70.19%, down from 51.12% and 70.97%. On 212, one of 512 first attempts won. Wands remained on 499 losses and Salt on 410. Review same-version human play before a broader retune.

### Diagnosing changes

Run `python3 bin/compare_campaign.py /path/to/baseline > build/audit-pairs.csv` from a prepared candidate checkout with both package configurations available. Add `--save-baseline build/reference.json` once and pass that file instead of the checkout on subsequent runs to repeat only the candidate. Preserve the two revisions and any local edits alongside the report. Each checkout runs its own blind player, learning and pace history. The default sample uses the first 16 decision seeds of each cohort and checks matching supply seeds. Different decisions can still consume draws differently. Report both directions of change, goals left on newly lost attempts, pace changes and unmatched rows. Never treat unmatched attempts as losses. For pairs that lost twice, compare the goals left both times with those newly unfinished. A level can exchange one bottleneck for another without changing its clear rate. A player can contribute to several goal counts.

Use this small first-attempt sample to locate changes. Confirm them with both full cohorts, including retries, and compare with human play on the same boards and version. Inspect persistent misses separately. Keep the absolute difficulty and mechanic checks across all levels. The simulator now shares one catalog snapshot between its workers and report writer.

The 106 to 107 comparison with existing suit assistance matched all 8,320 first attempts. Both won 3,469 and both lost 3,400. The candidate lost 754 prior wins and gained 697. Pace changed in seven pairs. The largest net drops in this sample were ten on 077 and 254. Scrolls remained on all 12 new losses on 077. Swords remained on all ten on 254. Reusing the saved baseline reproduced the CSV byte for byte.

A separate experiment extending element assistance to suits lost 1,034 and gained 1,177 against 106. It broke the sparse pair regression and historical replay. The owner rejected this experiment and confirmed the [tested assistance rules](../mechanics.md#refill-variety). No campaign-wide quota or move changes. The confirmed engine matches the calibration snapshot. Analysis and 109 focused tests passed, including assistance for all eight refillable elements before and after quota completion, the Phosphorus trace on 202, the sparse suit pair and historical puppy replay.

## Host test timing · version 106

On December 29 the owner asked to split the interface suite, remove repeated scenarios and reuse unchanged native audio builds. Checked on `codex/focused-test-timing` from `2c23f7c`. No change to gameplay, catalog or saves.

- [x] Split the element suite into board, Fool, haptics, help, lessons and reserve files. Exercise the help controls once per navigation method, check each demonstration in English and check the complete title order and captions in all three languages with selected live pages. Share the reserve help check, prepare the second Fool lesson in the engine for the alternate interactions, and exercise only iOS and Android haptic branches. Check rotation after a single accepted move.
- [x] Compare the earlier 155 tests in 13 files (73.4 seconds) with 145 tests in 18 files including the same engine routes, 30 resolution cases and 36 layout cases. Both default runs passed in 26.5 and 45.2 seconds of runner time (28.1 and 47.0 seconds wall time). Eight workers passed in 49.6 seconds (52.2 seconds wall time). The machine was under variable load. Keep the default worker count.
- [x] Trace host startup. The cold SoLoud hook took 39.3 seconds. With the [shared cache](../../README.md#local-storage), the branch launcher reported a skipped SoLoud build on the main checkout and again on return to the branch. Test reporting started after 1.4 and 1.6 seconds respectively. Check invalidation and fallback with the [cache tests](../../test/test_host_hooks.py).
- [x] Before local promotion onto `2c23f7c`, reproduce the separate `0.46.0+4640` version edit without staging it. Flutter analysis, four cache checks and all 145 tests passed. Flutter skipped SoLoud compilation. With a one-minute load average near 64, the runner took 70.3 seconds (74.9 seconds wall time). The separate code audit changes `checkLongElementTrace` in the shared test helper and proposes catalog 107. This promotion changes `checkArcanaReserve` and retains 106.
- [ ] Measurements cover local macOS host tests. Device builds, physical playback and archives were outside this change.

## Focused interface checks · version 106

On December 29 the owner revised [level validation](../product-requirements.md#level-validation) during promotion of `4f51c6d` onto `9a4034c`. The catalog and save writer are unchanged.

- [x] Stop the redundant full touch replay and layout sweep after more than 11 minutes. Run the recorded outcomes for all 260 boards in the engine and check 36 board layouts across three languages and six sizes. The focused 13-file run took 72 seconds. Flutter analysis passed. Of 155 tests, 153 passed together. Two image-loading failures in the Magician and orchard suites occurred during a concurrent simulator build. Both files passed separately, 10 tests in 8 seconds. The cause was not isolated.
- [x] Check the 30 move-resolution cases and the Gold preview on 182. A temporary widget probe exercised the other 15 selected openings. The iOS simulator passed the reduced-motion wave on 005 and the opening Zinc gesture on 242. Derive the speed prompt from the selected opening, including when it differs from the start of a chapter capture.
- [ ] The revised device entry points outside 242 have host coverage only in this run. No bulk captures, physical devices or new Android runs.

## Move resolution · version 106

The December 29 owner correction requires [one move at a time](../mechanics.md#one-move-at-a-time). On `codex/animation-audit`, base `9a4034c`, remove the touch shortcut that stopped a refill on contact with a settled cell. Apply the same busy state to the reserve, keyboard and accessibility controls. Keep cover feedback concurrent with settlement. The [presentation requirements](../product-requirements.md#one-scene-one-puzzle-state) describe the timing and reduced-motion cues.

- [x] Reconcile the concurrent card retirement and keep the version 106 catalog and writer. Retain the removed rank goal only in the historical audit below. The current 192 mirror setup uses A5–B5 so D1–D2 remains playable. Check the actual 241 and 255 openings as well as explicit numbered-card cases. Give the Lovers choice two eligible targets in its fixture.
- [x] Flutter analysis passed after generating the updated localizations.
- [x] **Device coverage.** All 30 [resolution cases](../../test/move_resolution_test.dart) passed as Flutter widgets, on the Tarot Arcana Review iOS simulator and on the Android API 37 phone emulator. Each ran 001, 005, 053, 057, 072, 092, 153, 192, 229 and 240 in Fast, Slow and reduced motion. The tests use recorded or prepared positions and real gestures. They check the trace and accessibility actions during settlement, hold a finger through the unlock and start a fresh legal gesture. On 005 they check waves before the speed choice. Reduced motion on 001 has no extra delay for an ordinary refill. Reviewed the iOS frames for reduced-motion targets, flowers, opening shutters and automatic rotation.
- [x] **Results.** The old 022 fixture used retired tiles. With suited cards and a three-Wand stroke, all four win and loss cases passed across normal and reduced motion. The reduced-motion win showed a still closing wave before the result.
- [x] **Combined checks.** On the combined app, 1,199 tests passed across 27 files, including the 001–260 Android-size replay and six layout sizes in English, Portuguese and Spanish. Only the two obsolete 022 cases failed. The focused rerun passed all 34 cases after the fixture update. All 30 resolution cases passed again with the held-finger assertions. Flutter analysis, formatting and whitespace checks passed.
- [ ] Physical devices, device audio, tablet motion and exhaustive visual review of historical saved deals remain open.

## Board animation audit before corrections · version 106

On December 29 the owner requested a check of gameplay animations. The following observations describe revision `f39592e`, deals 001–260, before the motion fixes and card retirement. See the checks above for the current state.

- [x] **Outcome comparison.** A temporary Flutter probe replayed all 1,792 recorded routes, including companion routes, with and without intermediate spread frames. Board tiles, progress maps and win state agreed after each of 45,501 paid moves. The sample included all 19 move kinds and 1,465 multi-wave moves on 191 deals, starting at 005. These counts describe recorded play, not every possible interaction.
- [x] **Opening controls.** A second probe traced the first recorded clear gesture on each deal through ElementPage at 360 × 740 in both motion settings. All 520 gestures settled with one move spent. This checks input and settlement only.
- [ ] **Reduced motion loses wave order.** On 005, play the recorded clear route through the fifth move (tap F4). Sampling the live widget every 20 ms from release, the second wave’s refill frame appeared at 240 ms on Fast and 480 ms on Slow. The board was idle by 840 ms and 1,660 ms respectively. With reduced motion it was idle on the first frame, with no intermediate wave. Both multi-wave openings in the separate opening check had spent the move by 80 ms in reduced motion and neither had in normal motion. In [ElementPage](../../lib/fool/element_page.dart), the opening, paid and final cascade paths skip the visual wave loop with reduced motion. Paid moves also skip intermediate spread frames. The held preview, final board and spaced haptics cannot show the individual impacts after release. Verify successive still highlights at the actual source and targets, including refills and the final cascade.
- [x] **Growth after a later wave.** A widget probe prepared each position from the [recorded routes](../../test/element_replays.dart) and played the indicated gesture through the board in both settings. Mercury (053, `fillStamp` move 14), canals (072, `withoutDiamond` move 14), Vines (092, `longFill` move 18), Ink (153, `loss` move 14) and Flowers (240, `loss` move 17) matched the expected final tiles and coverage. Only normal motion showed an intermediate wave in the 40 ms samples.
- [ ] **A flower blocks its cell before it arrives.** On 240, trace G1–G2–H2 at the step above. At 880 ms on Fast, the board accepted a new trace elsewhere and ignored G4. Its pollen was still about 66 logical pixels from the cell centre and the underlying piece remained visible. Check that newly blocked cells are identifiable as soon as input resumes, without revealing a spread before it resolves.
- [ ] **Abrupt transitions.** [Shutters](../../lib/fool/element_mark_art.dart) paint closed or parted panels and disappear on removal. There is no panel movement. [Mirrors and cogwheels](../../lib/fool/element_wheel_art.dart) redraw at the next angle without turning through it. Recorded play included 804 shutter openings and 799 removals beginning at 057, and 1,750 moves changing facing beginning at 169. The timing of obstacle resolution is unchanged.
- [x] **Continuous replay.** The Android-size Flutter widget replay completed 001–260 at 393 × 852. It uses reduced motion for most actions and switches to normal motion for selected frame checks.
- [ ] **Regression failures.** Across 20 test files, 834 checks passed and 12 failed on the audited revision. Four concerned the 020 reserve award. All four passed separately with the corrected test from `b268759` against the audited code. The concurrent launch artwork changes in `26ea3b8` were outside the tested build.
- [ ] **Eight unresolved checks.** The 080 orchard test expects a Four chaining a Two at E2, where the current opening has a Wand. The directional tests accept only one of two strokes in all three languages. On 241 the lion arrives without the expected Six in three languages, and the substituted Lovers test spends the move before the expected choice. Reconcile these fixtures with the current catalog before using them to judge the effects.

### Rendering inventory at `f39592e`

| Interaction | Evidence from the rendering code |
|---|---|
| Traces, shapes, blanks, numbered cards and slides | Trace halos, shared hit lights, formation, charged edges, rays, dissolution and falling pieces. Simple moves without a resolution go directly into settlement. Check the source of a build as well as the landing. |
| Salt, Sulfur, Copper, Mercury and the Popess | Salt ripples and vapour, fire and Mercury reactions have effects. Ordinary ageing replaces the glyph, including Copper stages and the Popess axis. |
| Ice, roots, presses, stamps, cracked cards and wilds | Static marks over the underlying piece, shared hit and refill effects, a drop for transmutation and a burst for cracked fire. Check whether each changed mark reads through the next drop. |
| Stone, Iron, Bell, shield, mirror and cogwheel | Wall damage, bending and breaking links, ringing and echo, directional faces and reflected beams. A whole-board Revolution has its own rotation, separate from automatic turns. |
| Tin, Silver, Lead, Gold, Phosphorus, Antimony, Zinc and Elastic | Shared impacts, reflection, gravity and transformation effects, upward trails, arcs and elastic paths. Check that a heavy landing, a split and a blocked hit are recognizable with audio off. |
| Scrolls, shutters, gilding, canals, Vines, Ink and Flowers | Scroll release, wave-based gilding, flowing water, clipped growth, spreading pools and pollen flight. Check growth sources and later-wave timing before, during and after impact. Older fence art draws the remaining rails. |
| Powers, companions and feedback | All twelve trumps use shared or dedicated effects. Companion travel uses species-specific poses. Reserve gauge, wheel, hints, help and result displays have separate motion handling. |

- [ ] **Visual review.** Widget timing and engine equality do not establish legibility. Phone and tablet checks on iOS and Android remain open for fast, slow and reduced motion, including subsequent waves, results and historical replay art. No physical device or simulator was used.

## Board card retirement · version 106

On December 29 the owner confirmed that the [retirement](../mechanics.md#campaign-goals) includes legacy implementation and tests. Reviewed on `codex/card-illustrations` at `b268759` with the card revisions.

- [x] Check all 260 current deals and their companion overrides. No retired tiles or rank-only goals occur. Keep the live catalog, checkpoint version and refill sequences unchanged.
- [x] Inspect the remaining faces together on Tarot Arcana Review. Verify all suited ranks, inset stamps and the edge-to-edge split. Check the goal tooltips in English, Portuguese and Spanish.
- [x] Run Flutter analysis, the blind player and mechanic checks, the affected game and widget suites and the Python rotation tests. Check compatible replay and rejection of unsupported boards. Version 82 is the first archived set with all 260 boards readable.
- [x] Check the promotion against local main at `b268759`. The separate animation audit remains outside this change. Its edits to `element_effects.dart` and `element_page.dart` merge cleanly in a preview. Its extra opening values belong to the retired rank-counter test in `magician_board_ui_test.dart`.
- [x] The [combined checks](#move-resolution--version-106) on the animation branch retain the retirement, both documentation entries and the updated suited cards. The Android emulator ran the resolution cases. Device audio remains open.

## Board card illustrations · version 100

On December 29 the owner requested clearer illustrations for card types and ranks. The [board card presentation](../product-requirements.md#cards-on-the-board) on `codex/card-illustrations` keeps the Fine Ink suit assets and changes only the faces drawn in play, goals and guide diagrams.

The owner found the repeated pips difficult to read and the border too sharp, then specified `Nsuit`. The owner then pointed out that the horizontal pieces had lost their card shape. The upright revision keeps the number and suit together across the middle of a portrait card. The owner then requested clear space around the required suit and matching frames for stamped and broken cards. The owner clarified that the break must still reach the borders.

- [x] Check the revised split on 112 on Tarot Arcana Review and the Android phone. Verify dark ink at both side borders in the painter test and inspect the gold ornaments above and below. All 15 focused tests passed.
- [x] Reconcile the card revisions with campaign 106 at `b268759`. See the retirement review above.

**Earlier spacing checks**

- [x] Check portrait proportions, cell clearance and the order, separation and alignment of the number and suit for all 36 ranked cards in a 42-point cell. Check all four stamps for clearance inside the seal and the cracked card for matching proportions. Flutter analysis and 20 focused tests passed.
- [x] Check the upright faces in 017, 112, 124 and 244 on Tarot Arcana Review and the Android test phone. Inspect the split and stamped Coin together on 112, the stamped Wand on 124 and Tens on 244.

**Earlier presentations**

- [x] Open the horizontal design in 017, 112, 124 and 244 on Tarot Arcana Review and the Android test phone. Inspect the rank and suit side by side on 124 and the two-digit Tens on 244 on both devices.
- [x] The wider run started before the final pip contrast adjustment. The 260-deal layout checks in six layouts and three languages and the Android-size replay passed. Of 212 tests, 211 passed together. The English award test could not load the Material ink sparkle shader. All three award language cases passed on a separate rerun.
- [ ] Recheck the cards with the new chapter paintings on main at `0151463`. This review used `37e7b17` as its base. No rules, saves or deal data changed.

## Building numbered cards · version 106

On December 29 the owner asked to reduce ready-made cards and separate what a level offers from how players clear it. This work on `codex/full-campaign-balance` keeps the version 105 plan and distinguishes three checks.

- [x] **Availability.** Check 4,738 rolling observations independently of simulated choices. Pass 35 Python rotation checks. Reconstruct all 260 version 105 boards from the 204 changed entries. Keep lessons, difficulty tiers, seeds and companions. Count 22 ready-made cards on 20 of 208 numbered openings (9.62%), including the two demonstrations with two cards each. The previous openings contained 843.
- [x] **Reachability.** Replay all recorded outcomes and verify a clear for each of 260 boards. Repair the routes on 141, 157 and 253, including move changes on 157 (16 to 24) and 253 (24 to 36). No production seed selection. Check opening and quota supply separately from winning.
- [x] **Arrivals.** Sample 16 attempts per level. On numbered boards, 6,531 direct fills and 1,938 other creations account for 68.6% of all numbered cards. The remaining 352 were in openings and 3,529 arrived ready-made. From Two to Ten the incoming counts were 1,540, 943, 482, 244, 154, 100, 45, 19 and 2. Unlock dates and caps affect these observed totals.
- [x] **Player model comparison.** On the earlier draft before the three route repairs, 24 players per level cleared 70.24% within two tries using the average model, 71.49% with extra attention to future builds and 85.77% using the experienced model. These are matched simulation samples. The separate version 105 benchmark gave 76.06% on the first try and 93.28% within two. Keep delayed learning separate pending playtest data.
- [x] **Compulsory play.** The initial audit stalled on 005 with refill seed 3475964917. A chain replaced C1 on move five, invalidating move seven. Preserve the incoming Cup for the required square and verify 10,000 start and retry sequences. Pass 41 campaign and blind checks and 86 supply and save tests after the correction. Flutter analysis passed. The earlier combined engine run passed 1,061 tests before the C1 repair.
- [x] **Touch.** Pass 260 individual Android-size widget replays to the Path after repairing the fixtures and 005.
- [ ] The continuous Android-size run stopped at a missing replay before the fixture repairs. Continuous play and physical device coverage remain open after the individual replays.
- [ ] **Difficulty.** Version 106, 512 first attempts per deal, 51.12% first clears and 70.97% within two. Both cohorts confirmed 155 low and five high clear rates against the existing bands. On 212 there were zero first clears and one successful retry. Wands remained unfinished in 496 first attempts and Salt in 410. Compare with human play on the same build before broad retuning.
- [ ] **Observed use.** Bell usage missed the existing threshold at nine checkpoints beginning at 210. Keep the finding separate from the passing availability report. The full simulation wrote all 260 rows and returned a failure on usage.
- [x] Rebase on `0151463` for local playtesting. Retain the fitted goal columns, companion alignment and chapter paintings with the shared tap hints. Verify Flutter analysis, the independent availability report, 35 Python rotation checks and 701 Flutter checks including all 260 individual touch replays, companion slots, goal explanations, board layouts in three languages, save compatibility and recorded routes. Inspect 072 at 393 × 852. The rebase changed presentation only. Keep the version 106 calibration findings above open for human playtests.

## Variety and two-sided review · version 105

On December 29 the owner asked to redistribute excessive appearances, enforce both directions and keep variation high. The previous audit measured excess but only failed minimums. Keep the introduction schedule, budgets by tier, scoring, companion rules, random seed policy and whole-run reset on incompatibility. The [distribution evidence](README.md#distribution-evidence) compares the same windows in both versions.

- [x] Change 11 mechanic sets. Return Scrolls on 032 and 072, Salt on 073, Copper on 086, 103 and 158 and numbered cards on 159, 171 and 180. Give 064 a rankless escort and remove Gilding on 206. Keep the Scroll on 088 and its Master budget. Mercury falls from seven offers to five on 070–089. Numbered cards rise from 13 to 15 on 158–177. The mix of core cards, elements and obstacles changes on 243 of 259 transitions, up from 241. The 241 full windows contain 4,115 distinct core combinations when counted separately within each window, up from 4,100. Across the campaign as a whole there are 173 distinct core sets, down from 175. The improvement is local.
- [x] Check all 260 openings, including the 30 deals where the initial draft put covers on pips before eligible elements. Preserve both opening Zinc spans on 243. Inspect 072 on a 393 × 852 layout. Only Canal is new and only its hint appears automatically. Tapping the Scroll counter asks for an explanation of the earlier lesson from 013.
- [x] Verify 38 changed deals, reconstruct all 260 version 104 boards and compare with the previous source. Verify every chapter table. Pass 630 engine, campaign, replay and blind-player checks. The regression test reconstructs the Mercury cluster and catches excess despite passing the minimum. Check the rolling extrema separately for each rotating mechanic, including partial windows. The [baseline](rotation-baseline.csv) records the reviewed build. It does not establish that every remaining difference is unavoidable.
- [x] Pass 32 Python rotation tests and Flutter analysis. Replay all 38 revised deals through touch controls to the Path. The first 37 were covered by 383 interface, teaching, localization, resume and feedback checks. Replay 056 with its final budget alongside audio checks (23 passed). Across 7,296 refillable goal observations each target exceeded opening supply and was at least three. All 46 observations without enough supply by the end were losses.
- [x] Keep delayed learning separate from calibration pending playtests. Across 16,640 first attempts per mode the simulated benchmark cleared 76.07%, delayed learning 76.71% and retained learning 76.89%. Multi-goal turns accounted for 14.76%, 14.90% and 14.90% of unprompted turns respectively. These small differences cannot establish how real players learn.
- [x] Recheck all 260 deals with 512 first attempts per deal in each run. Earlier drafts placed 159 too high and 056 too low. With 27 moves on 056, Gilding clears rose from 75.00% to 80.27% in the standard run. At fresh offset 3,350,000 the deal cleared at 77.34%. Deal 159 cleared at 77.54% and 77.73%, and 072 at 79.88% and 82.03%. Standard results put 258 deals in band, one low and one high. Fresh results put 231 in band, 20 low and nine high. Neither run had a confirmed miss and no deal missed on the same side across runs. Every deal had a three-star win in the standard run. Fresh players missed three stars on 030.
- [x] Compare all 1,347 planned appearances with independent use. Only the compulsory Magician on 045 lacked free use. The Fool on 168 saw free use without a sampled winning use. Keep both distinctions visible when reviewing human results.
- [ ] Review the remaining shortage of numbered cards on 192–211, Mercury concentration on 196–215 and Copper on 086–105. The latter rose as Copper returned on 086 and 103. Keep independent human results by build, day, exposure and attempt. Recheck physical-device feedback and reconcile the separate goal sizing on main before promotion.

## Returning mechanics and calibration · version 104

On December 29 the owner asked to improve uneven distribution and difficulty, including bringing back older mechanics alongside newer ones. Revised 36 deals, including all 26 outside the pooled bands in version 103. No debut, tier, companion schedule, production seed or scoring rule changed. Keep the delayed-learning experiment separate until human playtest data arrives.

- [x] Compare the [rolling windows](README.md#distribution-evidence) from every debut. The largest shortfall fell from 5.41 to 4.13 appearances, the largest excess from 4.16 to 3.79 and mean absolute deviation from 1.019 to 0.927. All 28 Python rotation tests passed, including the counts and feasible shares of the published returns. Each chapter uses the same cumulative rates.
- [x] Return Stone at 064, 066, 071 and 075, Salt at 064, 069, 079 and 146, Scrolls at 046, Sulfur at 100 and 107, Shutters at 108, numbered cards at 144, 224 and 245 and Silver as an objective at 247. Retain the elephant’s numbered cascade at 121 and the second Mirror exercise at 193. Keep Lead on 224 alongside numbered cards. Lead can push an armed card upward, as on C6. Check for a frame strictly between the source and destination in either direction.
- [x] Pass 585 campaign, engine and blind-player checks. In 7,272 observations of refillable goals across three paces and four draws, every quota exceeded its opening supply and was at least three. All 43 observations that never loaded the quota were losses.
- [x] Reconstruct all 260 version 103 boards from the version 104 catalog and compare with the prior source. Check all 260 chapter table rows against the live catalog. Correct the stale 233 entry to 36 moves with Sulfur in place of Wands. Pass Flutter analysis, the 36 revised touch replays through Path return, the Wheel chapter including the upward swap, all live teaching and goal explanation checks in English, Portuguese and Spanish and 102 audio and resume checks. Inspect the Stone counter and pointer on the 393 × 852 layout of 064.
- [x] Run 64 separate campaign simulations per learning model. Across 16,640 first attempts per model the benchmark cleared 75.92%, delayed recognition 76.69% and delayed recognition with retained retry practice 76.70%. Multiple goals advanced on 14.77%, 14.95% and 14.92% of unprompted turns. These include incidental gains. The models combine attention and recognition changes and do not establish human comprehension.
- [x] Run the full campaign calibration test and an independent check with `dart test/blind_difficulty.dart --check --offset=1650000`. Each run used two groups of 256 players per level. An earlier draft confirmed an easy 242 at 92.38% and 91.80%. Change 242 from 26 to 24 moves, 075 from 23 to 24 and 247 from 32 to 33. Repeat the 585 checks, then both audits and 274 interface, teaching and audio checks. The standard run improved from 234 to 257 pooled rates in range. Of the original 26 outliers, 25 returned to band. The remaining observations outside the bands were 173 at 55.86%, 242 at 85.55% and 256 at 74.22%. Fresh players gave 227 in range, 17 low and 16 high. Neither audit found a statistically confirmed miss. Only 242 was outside on the same side in both runs, with 86.13% in the fresh sample at the Normal move floor. Prioritise that lesson in human testing. The standard sample informed tuning, so retain the independent results separately.
- [x] Check 128 average players per level for use. All 7,677 minimum checks passed. Mixed traces remain a shared action on 235 deals. Winning free decisions used 1,346 of 1,347 planned appearances. The other is the required Magician gesture on 045, checked through live teaching. Every deal had a three-star win in the standard sample. Fresh players had none on 030 and 103. Track these and the isolated wins with at most four independent moves on 011, 074, 109, 124, 165, 181 and 204.
- [ ] Review numbered cards on 158–177 and Mercury on 070–089 with human attempts. The feasible mix estimates differ from the scheduled minimums. Keep early practice, physical restrictions and use checks in force. Track unfamiliar players and repeat attempts separately by day and build.
- [ ] Verify device sound and haptics. Reconcile the separate goal sizing change on main before promotion and repeat layout checks on the combined version.

## Hint pointers · version 103

The owner spotted the missing pointer on the foals’ goal explanation on 174 and required a pointer on every hint. The original test expected a plain rectangle on tap. It verified colour and type while accepting a missing pointer.

- [x] Require an anchor in the [shared bubble](../../lib/hint_bubble.dart) for guidance, awards, goals and controls. Check the actual painted tip and both sides of it. Verify all four screen corners and reject direct tooltip constructors and built-in button tooltips outside the renderer in the [pointer tests](../../test/hint_bubble_test.dart).
- [x] Inspect 174 on a 393 × 852 phone layout. The bubble shifts right and its pointer remains centred on the foal portrait. Verify the Ink lesson and tapped explanation on 152 in English, Portuguese and Spanish on both the iOS simulator and Android emulator.
- [ ] Reconcile the updated goal sizing in main commit `37e7b17` before promotion. Repeat the pointer and layout tests after combining the changes.

## Available mechanics and delayed learning · version 103

On December 29 the owner requested a rolling comparison with what players have actually unlocked. They allowed consideration of an earlier debut for a large disparity and kept delayed learning separate pending playtest data. No lesson moved. The 38 revised deals retain their tiers, refill draws and scoring rules. Version 103 resets an incompatible run.

- [x] Compare all 260 deals using the [distribution report](README.md#distribution-evidence). Fit each obstacle’s first practice period across the available boards. Independent per-board estimates initially overallocated Stone during 029–053. The fitted total is eight. From 102 to 103 the largest surplus fell from 7.38 to 4.16 appearances and mean absolute deviation from 1.066 to 1.019. Mercury fell from 11 to six on 054–073 and seven to five on 091–110. Press fell from eight to five on 185–204, with new practice at 175. Cracked blanks fell from eight to five on 190–209. Scrolls fell from 14 to ten on 034–053, against a revised expectation of 12.09.
- [ ] Review residual concentrations with playtest evidence. Mercury appears six times on 141–160 against a feasible mix estimate of 1.84 and a scheduled minimum rate of four per 20. Stone appears four times on 064–083 against 9.41 in the mix. Six Shutter offers and four Canal offers compete for obstacle space. An earlier debut would not supply more slots. The signed comparison describes relative demand. The gap checks remain independent.
- [x] Pass 27 Python rotation tests, Flutter analysis and 585 engine, campaign and blind-player checks. Validate saved board history, all recorded route outcomes, available supply and actual board contents. Across 7,248 quota observations at three paces and four draws, each quota was at least three and exceeded opening stock. In 42 losses supply had not reached quota by the final observed move. No win showed that condition.
- [x] Pass 426 interface tests including live lessons, optional alternatives, English, Portuguese and Spanish goal interactions, companion sizing and resume. The earlier full layout sweep used the preceding draft. It exposed a coordinate rounding problem in the 174 test, fixed by comparing rendered sizes. The separate goal sizing worktree continued changing preview alignment and spacing after this branch took its snapshot. Reconcile those edits and rerun the layout matrix on the combined version before promotion.
- [x] Run `dart test/blind_difficulty.dart --check --choices` and apply the three calibration assertions to that CSV. Two groups of 256 average players per deal produced 234 pooled rates in band, 14 below and 12 above, with zero confirmed misses. Below the band on 059, 082, 108, 134, 159, 169, 197, 203, 209, 214, 224, 243, 245, 249. Above the band on 027, 064, 075, 101, 104, 150, 151, 160, 180, 220, 238, 242. On 054 the first replacement fell to 37.89%. Six Salt and 19 moves brought it to 52.93%. Every board had a sampled three-star finish. Only 030, 103 had three or fewer in the first group. On 225 earlier Tin and a 25-move limit gave six. After onboarding the first group had at least seven distinct winning openings per deal and 12 wins with four or fewer independent moves.
- [x] Check 128 average players per deal for use. Of 1,347 scheduled appearances, 1,346 occurred during free decisions on winning routes. The compulsory Magician gesture on 045 was checked through live teaching. Moving the Press on 097 gave four winning uses in the sample. All 7,677 minimum checks passed. Track the 235 mixed-trace observations from 026 separately.
- [x] Run `dart test/blind_variants.dart 32` over eight draws. Clear rates were 75.00% authored, 74.69% with alternate refills and 74.43% with setup variation. Seeds varied on 249 deals and opening suits changed on 218. On 157 the refill spread narrowed from 5–22 wins per 32 to 7–18. On 017 it remained 4–16. Check those boards with human attempts before drawing conclusions about refill sensitivity.
- [x] Replay 260 deals individually with touch input at 393 × 852 and reduced motion through Path return. Repeat 054, 097 and 225 after the final edits in a 96-test pass covering the wheel, saved deals, icon sizes and tapping goals. Confirm the shared Ink lesson and tapped goal in all three languages on the dedicated iOS simulator and a read-only Android emulator.
- [x] Run `dart test/blind_learning.dart 64` separately. Across 16,640 first attempts per model the benchmark cleared 75.64%, delayed recognition 76.67% and delayed recognition with retry practice retained 76.51%. Multi-goal progress occurred on 14.71%, 14.90% and 14.86% of unprompted turns. Each model returned to more than 99% of deferred objectives. This counts counter changes, including incidental ones. A deferred goal does not establish that the player failed to understand it. The extra focus slot and slower recognition change together, so these results cannot isolate either effect.
- [ ] Check physical-device sound and haptics, animation timing and human first attempts. Keep human builds, days, prior exposure and retries separate.

## Shared hint renderer · version 102

On December 29 the owner requested one renderer across the entire game and classified Gilding as a player-driven spreader. The planner retains the existing footprint, automatic growth and animal constraints. All 24 rotation tests passed. No boards, supplies or difficulty inputs changed in this revision.

- [x] Apply the [shared decoration](../../lib/hint_bubble.dart) to guidance and the app tooltip theme. Verify the displayed text, frame and absence of independent scaling on localized lessons, goal taps, reserve awards and a long-pressed Help control.
- [x] Check the [Ink lesson and goal on 152](../../integration_test/hint_bubble_test.dart) in English, Portuguese and Spanish on the Tarot UI Tests iOS simulator and read-only Medium Phone API 37 Android emulator.
- [x] Check live introductions on a 360 × 740 viewport. After removing text scaling, shorten affected prompts on 001, 005, 021, 095, 109, 202 and 255. Of 448 Flutter checks, only the Spanish 255 overlap remained. Correct it and pass all 24 follow-up checks covering the seven lessons and Strength gestures in all three languages.
- [ ] Recheck with the separate goal sizing changes before promotion. Physical devices and enlarged accessibility text remain unverified.

## Animal boards and hint styles · version 102

On December 29 the owner separated [spreaders and contaminators](../mechanics.md#companion-goals), excluded Gilding from animal deals and retained the puppy on 022. These checks cover `codex/full-campaign-balance` based on `93a0f09`.

- [x] Compare all 260 plans with the live boards. Change 37 deals and retain all 48 animal encounters on the same levels, four per chapter. Remove 11 Vine, four Ink and four Gilding conflicts. Mercury appears with 17 animals. Flowers are eligible but no current animal board uses them. Test both combinations in the planner and enforce the single growth slot and 8 × 8 footprint. Enlarge only 206. Move Gilding practice to 023.
- [x] Check the puppy cascade on 022 and the magpie’s opening on 181 after moving obstructing Scrolls. Replay the changed deals through Path return at phone size with reduced motion. Retest 188 and 220 after adjusting their difficulty. Check the recorded routes against the full catalog and verify the [run reset](../mechanics.md#moves-lives-and-progress).
- [x] Check the shared paper, ink, border and shadow for hints. Keep the pointer for directed guidance. Exercise the localized introductions, alternative gestures and goal explanations described in the version 101 audit below. Check the revised 097 Vine and 100 eaglet openings. Run static analysis and all 23 Python rotation tests.
- [x] Run `dart test/blind_difficulty.dart --check --choices` on version 102. At offsets 0 and 10000 the two groups of 256 players per level gave 232 pooled rates in range, 18 low and 10 high, with no confirmed misses. The first draft missed on 188 and 220. Give 188 two more moves and adjust Vine positions, Salt supply and the budget on 220. Final rates were 81.64% on 022, 43.75% on 181, 49.02% on 188 and 85.55% on 220. The final check reused the tuning cohorts. Apply the campaign test assertions to those reports and run the separate [setup and refill study](README.md#setup-and-refill-sensitivity).
- [x] Review 15 wins with at most four independent moves after onboarding, across 011, 074, 109, 124, 157, 165, 181 and 204. Every post-onboarding deal had at least seven distinct winning openings. With 128 average players per level, 1,357 of 1,358 planned appearances occurred in free play. Recheck the compulsory Magician and the separate Press and Fool wins described below. All 7,677 rolling target rows were on pace. Track mixed traces in 235 shared-action rows.
- [x] Repeat the [five-level device sample](../../integration_test/goal_explanations_smoke_test.dart) in English, Portuguese and Spanish in preview and play on the Tarot UI Tests iOS simulator and a read-only Medium Phone API 37 Android emulator.
- [x] Check [refill timing](README.md#refill-timing) at three paces and four seeds. All 7,164 sampled quotas were at least three and exceeded opening stock. In 45 losing observations the measured supply never reached quota. Six concerned changed boards, with Salt on 032 and 134 once each and Wands on 157 four times. Review those draws in human play.
- [ ] Check physical-device sound and haptics, full-motion transitions and human first attempts. Reconcile the separate `codex/goal-icon-sizing` changes to the tray and repeat affected checks before promotion.

## Teaching and goal explanations · version 101

On December 29 the owner requested a campaign-wide review and approved [explanations for every goal](../mechanics.md#goal-explanations). These checks cover `codex/full-campaign-balance` based on `93a0f09`. The audit changed presentation, test fixtures and how we count offers. It left the playable catalog, rules and calibration inputs unchanged.

- [x] Compare all 260 deals with the [plan](mechanic-plan.csv) and version 101 choice sample of 128 average players per deal. Of 1,358 planned appearances across 43 mechanics, 1,357 appeared in free decisions. The compulsory Magician on 045 was exercised through the real control. No registered use was early or outside the plan. The sample included Press on 097 and Fool on 168 only in losses. Separate winning runs used them at seeds 197 and 161 respectively. These checks do not change the sample rates. Exclude inactive legacy Fool intervals from the count on 020, 022, 024 and 029. Verify practice on 019 and both reserve suggestions on 020. All 22 Python rotation checks passed, including the published table.
- [x] Exercise [66 live introductions and 35 alternative decisions](../../test/live_teaching_test.dart). Check the English, Portuguese and Spanish prompts, board anchors and accessibility hints, and verify each guided gesture leaves independent work. The alternate gestures run in English. Check the 102 localized hint strings per language for sentence count. Navigate all 60 Help demonstrations in each language. Correct stale errands including the suit on 018, the premature Four on 027 and the Bell now taught on 129.
- [x] Tap the icon and remaining count for every one of the 29 active goal types and the portraits of all 12 companions in preview and play in all three languages. Check [visible explanations and accessibility hints](../../test/goal_tooltips_test.dart) and unchanged move counts. Rank goals are absent from the live catalog. Check their message mapping separately. Run the [device sample](../../integration_test/goal_explanations_smoke_test.dart) on 003, 077, 153, 161 and 242 in all three languages on the Tarot UI Tests iOS simulator and a read-only Medium Phone API 37 Android emulator.
- [x] The full Android-size reduced-motion Flutter touch replay passed during the audit before the last wording and layout edits. Three subsequent test failures while packaging mobile assets reported missing images. The isolated 241-test rerun passed, including Justice 146–200. Final static analysis and 30 targeted copy, lesson and Help checks passed.
- [ ] Reconcile the separate goal sizing work before promotion. Repeat the full journey on the combined build. The device sample does not verify every motion setting, physical feedback or screen reader output.

## Campaign calibration · version 101

- [x] Verify the [pre-1.0 reset rule](../mechanics.md#moves-lives-and-progress) on version 101. The startup checks cover missing and mismatched versions between deals, stale checkpoints and a current checkpoint paired with an older or newer campaign version across all 260 deals. All 81 compatibility and resume tests passed, along with static analysis. Installed upgrades remain unverified.

On December 29 the owner requested a rebase and further calibration. The first independent check of the version 99 balance draft used groups starting at 20000 and 30000. Of 260 levels, 192 pooled rates were in range, 38 low and 30 high. Both groups confirmed high rates for 171 and 176 and low rates for 173 and 224. The original groups had confirmed none.

- [x] Compare alternatives using matched decision and refill draws. Revise 42 deals with 23 quota changes, 17 budget changes, opening ranks on 021 and 022 and the Silver interval on 176. The 021 change covers both ranks and a quota. Retain every mechanic assignment, tier and production seed. Preserve the puppy escape and two-wave rectangle on 022 and the ten-piece limit on 176.
- [x] Rebase onto version 100 at `93a0f09`. The repeat rebase preserved the entire diff. The version 100 and 98 patches reconstruct every original board. Keep the results for earlier drafts separate below.

- [x] Run the strict check twice after the last corrections on 123, 126 and 171. Each run used two groups of 256 average players across all 260 levels. At offsets 0 and 10000 the pooled rates gave 237 in range, 13 low and 10 high. At 20000 and 30000 the rates gave 221 in range, 22 low and 17 high. Neither run confirmed a miss. The comparison groups informed tuning. They do not provide a fresh validation sample. All 7,677 targeted rolling rows passed using the standard choice sample. Companion use peaked at 1.904 deals of shortfall. Track 235 shared action rows separately.
- [x] Run analysis, 21 Python rotation checks, 30 blind-player checks and 656 Flutter checks. Replay all 42 changed deals through Path return at phone size and repeat the final three changes. Check the puppy escape, cascade timing with both motion settings and crowded-board caps.
- [ ] Review 022 (72.46% and 70.51%) and 181 (56.45% and 61.33%) with players. Verify installed upgrades, physical audio, haptics and motion on devices.

## Campaign rotation · version 99

The December 29 owner review requires uninterrupted checks from each debut, including lessons and the existing catalog. See [sustained use](README.md#sustained-use) for rolling targets, the chapter schedule, spreader capacity and shared mixed traces. The first pass missed Gilding and Scroll droughts because the old audit ignored the first 220 deals. The rotation planner also dropped their outstanding shortages. Both checks now carry history forward.

- [x] Rebase onto connected Gilding and red Sulfur at `9477182` and integrate the uncommitted version 97 opening and shape changes in the balance worktree. Include the later changes to 052 and 141. Keep separate historical definitions for 96, 97 and 98. Run the save and restart suites with the current writer.
- [x] Check all 260 openings and supplies against the plan. Verify every offer gap, all four animal encounters in each chapter, board and objective distributions, first appearances, teaching, board covers and refillable stock. The [offer audit](README.md#distribution-evidence) includes all authored appearances from debut. All 21 Python rotation tests, 676 Flutter tests including the last two phone replays and Flutter analysis passed. The original absences now fail at 142 and 191 in the regression test. Checked every chapter table against the current quotas and limits. Reconstructed all 260 boards for each of 96, 97 and 98 with zero differences from the three source catalogs.
- [x] Run the blind player and mechanic tests before calibration. The first combined simulation found 67 confirmed difficulty misses and ten use shortfalls. That run preceded tuning and the final version 97 change to 141. Do not reuse those measurements for the revised catalog.
- [x] Replay every current stored clear and loss in the engine. Check the slide outlets, workshop reprises, audio events, Bell and companions together. The combined tests include the [route check](../../test/campaign_routes_test.dart) and restored connected Gilding puppy routes. The earlier fixtures remain separate from the current route selection.
- [x] Run `dart test/blind_difficulty.dart --check --choices` after the final redistribution and calibration. All 7,677 offer and use rows with targets passed. The remaining 235 rows measure mixed traces from 026. Companion use peaked at a shortfall of 1.888 deals against a limit of two, with the full chapter target retained. Two cohorts of 256 average players completed 133,120 first attempts. No level missed on the same side with confirmation in both groups. The pooled percentages put 202 in range, 29 low and 29 high. The remaining variation warrants playtesting, including 022 at 67.58%. The final changes gave 119 a more connected shoreline and moved the Ink pool on 220. Their pooled clear rates were 85.35% and 80.27% respectively.
- [x] Exercise preview, play, result and Path return for all 260 deals at Android phone dimensions with reduced motion in Flutter. The 380-test run passed after isolating the asset build. After the next adjustments replay 022, 031, 108, 119, 148, 161, 214, 228 and 258 again. Those nine routes passed. Repeat 119 and 220 after the final tuning, then run all eight shape supply tests again. All passed. Inspect the running 153 opening with Tin, Ink and the new quotas.
- [ ] Verify both motion settings on devices, physical audio and haptics, Android and iOS installed upgrades and independent player experience. Reconcile any subsequent changes to the card-density branch before promotion.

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
- [x] Flutter analysis, 908 regression tests and 54 blind-player and pace tests passed. The [955 pace checks](../../test/campaign_pace_test.dart) used 937 expert attempts and 18 explicit test replays. None of these examples supplies a production draw or a move to the blind campaign simulation. The [version 92](#combined-goals-and-refills--version-92) Master limit on 088 preserves three-star routes at all retry stages. The one-Knot historical board retained its earlier limit.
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
- [x] Each of the 260 reference routes earned three stars on the standard deal. The replay audit checked 1,841 stored lines through win or loss, including the companion routes. Four additional [last-pair routes](../../test/element_replays.dart) completed 249, 250, 257 and 260 in 12, 9, 15 and 17 moves. Each reference clear finishes the bands before another objective.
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

**Initial Fool and Magician artwork preview · board version 90, based on `bafc726`.** The [December 28 studies](../artwork.md#character-references) anchor the twelve scenes covering 001–050. The reviews in `fool-gameplay-v3/README.md` and `magician-gameplay/README.md` compare the paintings, launch cards, phone boards and tablet boards. The Fool’s eye corrections fit within 26 × 18 pixels of each painting. The initial Magician 025 painting matched the study byte for byte. The 030 and 040 face corrections each fit within 88 × 92 pixels. The rest of both paintings stayed unchanged.

**December 28 single downsample check.** The user flagged softness at phone size. Five portrait and twelve landscape exports previously shrank the subject. All 24 panoramas matched the source pixels in the unfaded area before compression. The launch view and gameplay use the same framing grid. The 006 and 030 iPhone screenshots in `native-gameplay/` match the earlier board areas pixel for pixel. All twelve scene openers passed launch and board checks on the Tarot Arcana Review simulator.

Flutter analysis and 102 repository tests passed, including all panorama decodes, board footprint checks and board composition in English, Portuguese and Spanish for both chapters. Three additional comparison checks captured 030, 040 and 045 before their landscape images decoded. The repeat verified the painter was present after loading and passed all 36 launch, portrait and landscape comparisons at the same tolerance. Landscape evidence comes from Flutter tablet viewports. Visual acceptance remains open.

**Magician brushwork revision.** The user found the figure softer than the Fool after the single downsample check. The first brushwork pass used the revised paintings in `magician-brushwork/`, including a new rendering of the 025 pose. The original study remains unchanged. Compared 030 with the Fool’s 006 and checked the profile and body against 025. All twelve Magician panoramas preserved the unfaded source pixels before compression. Inspected all eighteen launch, phone and tablet crops, including the pearl, plumes, boots and curtain edges. The review index is `magician-brushwork/README.md`.

**Magician colour and hand correction.** The user requested a slight contrast reduction, the original complexion and a check for extra fingers. The current [artwork workflow](../artwork.md#character-references) points to `magician-colour/README.md` with twelve hand details. Replaced awkward trailing fingers in 025 and 035 and simplified the overlapping fingertips under the pearl in 040 and 045. The hand edits left all six face regions unchanged after the colour correction. All twelve panorama exports passed the source pixel check before compression. An intermediate 040 image preload failed. The final export passed all eighteen launch, phone and tablet crop checks and the six scene checks on the Tarot Arcana Review iPhone simulator. Flutter analysis and 99 focused tests passed, including Magician board composition in English, Portuguese and Spanish.

**Follow-up detail review.** The user flagged remaining problems in the illustrations. Checked hands, faces, footwear and props in twelve paintings. Revised the Fool’s open hands in 001, 006 and 021, the Magician’s palm and floating pearl in 025, 030, 035, 045 and 050 and her trailing boot in 030 and 050. Source changes stayed within eleven local areas. All sixteen revised panoramas matched the unfaded source pixels before encoding. Reviewed the eight sets of launch, phone and tablet views in `detail-review/README.md`. The twelve opening scenes passed on the Tarot Arcana Review iPhone simulator. Flutter analysis and 102 focused tests passed, including both chapters’ board composition in English, Spanish and Portuguese. User review remains open.

**Popess artwork review, 051–075.** The user requested the next chapter and reaffirmed the archivist’s [androgynous presentation](../artwork.md#character-references). The first pass used the original 051 study byte for byte. Compared all six faces at matched scale and checked the silhouette across poses. Refined hands in 056, 061, 066 and 071, then adjusted the 056 wrist join and 051 paper fade. All twelve panoramas matched the unfaded source pixels before encoding. Reviewed the eighteen launch, phone and tablet views in `popess-gameplay/README.md`. All six scene openers passed on the Tarot Arcana Review iPhone simulator. Flutter analysis and 99 focused tests passed, including Popess board composition in English, Spanish and Portuguese. Visual acceptance remains open.

**Popess hand review.** The user requested a second check and called out an overlong finger. After checking all twelve hands, shortened and curved the fingers supporting the open books in 051 and 061. Adjusted the page pinch in 051 and the grip around the spine in 056. The original study is unchanged. Pixel checks confined the revisions to four local areas and verified the unfaded source in six panoramas before compression. Reviewed the nine updated launch, phone and tablet views indexed in `popess-hands/README.md`. All six scenes passed on the review iPhone. Flutter analysis and 17 panorama and board footprint tests passed. Visual acceptance remains open.

**Empress artwork review, 076–100.** The user requested the next chapter and a smoother [waistcoat](../artwork.md#character-references). Started all six paintings from the original 076 study. Checked all twelve hands and corrected the resting hand at 081 and reaching hand at 086. Repainted the upper waistcoat in each pose. Pixel checks confined that revision to the vest area and verified the unfaded painting in all twelve panoramas before encoding. Reviewed the eighteen launch, phone and tablet views in `empress-gameplay-tailoring/README.md`. All six scene openers passed on the Tarot Arcana Review iPhone simulator. Flutter analysis and 99 focused tests passed, including Empress board composition in English, Spanish and Portuguese. The following review supersedes the waistcoat in this set.

**Empress waistcoat follow-up, 076–100.** The user requested smaller buttons and more definition through the fabric. Checked three muted gold buttons in every pose, about 9 pixels across in the 1774-pixel paintings. Verified that source changes stayed within the vest area and checked the unfaded pixels in all twelve panoramas before compression. Reviewed all eighteen launch, phone and tablet views in `empress-waistcoat/README.md` and verified all six openers on the review iPhone. Flutter analysis and 99 focused tests passed, including English, Spanish and Portuguese board composition. The subsequent profile review retains this waistcoat.

**Empress profile review, 076–100.** The user flagged changes to the face and especially the complexion. Kept 076 unchanged. Verified an exact 110 × 102 pixel match to the selected 076 profile before encoding in 081, 086, 091 and 100. Checked the right-facing 096 portrait against 076 at equal scale. The changes were confined to the head and neck area. Verified ten panoramas against the finished paintings before compression and reviewed fifteen updated launch, phone and tablet views in `empress-profile/README.md`. All six openers passed on the review iPhone before the final paper cleanup above the crown in 091. Rechecked the three 091 views after that correction. A Path image load at 161 failed during the export. With exports finished, Flutter analysis and all 99 focused tests passed, including board composition in English, Spanish and Portuguese. The following complexion review supersedes these profiles.

**Empress complexion and mouth, 076–100.** The user found the skin uneven. Interpreted “mount” as the mouth and replaced the red corner mark with a soft lip line. Adjusted the face and neck in all six paintings including 076. Kept the selected study intact. Confirmed the same central face pixels in all five left-facing paintings and reviewed 096 separately at equal scale. Verified all twelve panoramas against the unfaded paintings before compression. Reviewed the eighteen launch, phone and tablet views and checked all six openers on the review iPhone. The complete paintings and the Royal Audience capture are in `empress-complexion/paintings` and `empress-complexion/iphone`. Flutter analysis and 99 focused tests passed, including English, Spanish and Portuguese board composition. The anatomy review below supersedes three of these paintings.

**Empress anatomy review, 076–100.** At the user’s request, reviewed all twelve hands, arm and leg proportions, boot placement, shield support and contact with props. Corrected the sceptre grips in 076 and 100 and separated the fingers behind the lantern ring in 096. Pixel comparisons confined the edits to the three grips. Reviewed launch, phone and tablet views for all six paintings and verified all six openings on the review iPhone. The three updated paintings and the level 100 screenshot are in `empress-grips/paintings` and `empress-grips/iphone`. Flutter analysis and 99 focused tests passed, including board composition in English, Spanish and Portuguese. Visual acceptance remains open.

**Emperor artwork review, 101–120.** The user requested the next chapter, then corrected the settings, colour and pulley support. Kept West Pier byte for byte. Compared faces, hands, props and the blue washes with the [opening study](../artwork.md#character-references). Restricted the final support edit to the masonry area. Verified the unfaded source pixels before encoding ten panoramas and reviewed launch, phone and tablet crops for all five paintings. Flutter analysis and 99 focused tests passed, including Emperor board composition in English, Spanish and Portuguese. After softening the side fades on 106 and 120, rechecked both sets of crops, analysis, 17 panorama and footprint tests and all five openers on the review iPhone. See the numbered masters in `emperor-gameplay/paintings` and level 111 in `emperor-gameplay/iphone`. Cart removal applies to the illustrations. The existing 119–120 text still refers to the cart. Visual acceptance, short phone, portrait tablet and Path transition review remain open.

**Emperor character review, 101–120.** The user flagged colour drift and asked for a check of body shape, limbs and scale against West Pier. Kept the opener byte for byte. Reviewed the figures at matched scale and the hands and props at native resolution. Adjusted four poses, corrected the 116 crown and reframed 106 and 120. Compared skin and apron samples separately. On a 402 × 874 portrait board the approximate crown-to-boot heights in scene order were 140, 134, 139, 134 and 145 logical pixels. Verified all eight changed panoramas against the unfaded source before encoding. Checked the four revised launch, portrait phone and landscape tablet crops and all five openers on the review iPhone. The paintings and level 106 capture are in `emperor-character/paintings` and `emperor-character/iphone`. Flutter analysis and 99 focused tests passed, including Emperor board composition in English, Spanish and Portuguese. Visual acceptance remains open.

**Emperor masonry review, 101–120.** The user flagged yellow and ivory casts across the structures. Kept West Pier byte for byte and matched the other four paintings to its stone. Compared highlights, midtones and shadows separately. Corrected the grey patches beneath the hanging block and softened the joins around the boot shadows. Verified unchanged face and torso samples against the previous masters. Checked the revised launch, portrait phone and landscape tablet crops, then opened all five scenes on the review iPhone. See `emperor-stone/paintings` and `emperor-stone/iphone/116.png`. Flutter analysis and 99 focused tests passed, including Emperor board composition in English, Spanish and Portuguese. Visual acceptance remains open.

**Pope artwork review, 121–140.** Continued the user’s chapter pass with the selected 121 painting unchanged. Compared the new poses, skin, clothing, bell grips and steps with the study. Refined the two open hands in 140 and verified that the rest of the master was unchanged. Checked the unfaded pixels before encoding all ten panoramas. Inspected each launch with and without stars and each portrait phone and landscape tablet view. The review iPhone passed launch and gameplay checks on 121, 125, 126, 130, 131, 135, 136, 139 and 140. See `pope-gameplay/paintings` and `pope-gameplay/iphone/136.png`. Flutter analysis passed. The first focused run passed 98 checks, including Pope board composition in English, Spanish and Portuguese. The texture test still expected the old widths. Registered all five pairs of native widths and reran the panorama suite. All nine passed. Visual acceptance and a separate visual review of the Path transitions remain open.

**Pope hand proportions, 121–140.** The user spotted overlong hands. Compared all five figures at similar head size. Shortened the trailing hand at 121 and 131 and both open hands at 140. Preserved the original study and the bell grips. Verified exact master pixels outside the four local edits and the unfaded areas in six panoramas before encoding. Reviewed the revised launch, portrait phone and landscape tablet views. The review iPhone passed 121, 125, 131, 135 and 140. Flutter analysis and 14 focused tests passed, including the English Pope board checks. See `pope-hands/paintings` and `pope-hands/iphone/140.png`. Visual acceptance remains open.

**Lovers artwork review, 141–160.** Continued the user’s chapter pass with the selected 141 unchanged. Matched the boatbuilder and ferryman to the study and checked their proportions against the dance. Corrected the supporting arm and rope grip at 146 and separated the skin tones in the clasp at 160. Checked the edit boundaries and the unfaded source pixels in all ten panoramas. Reviewed the five launch, portrait phone and landscape tablet views and the corrected 146 with replay stars. The review iPhone passed launch and play checks at 141, 145, 146, 150, 151, 155, 156, 159 and 160. See `lovers-gameplay/paintings` and `lovers-gameplay/iphone/160.png`. Flutter analysis and 16 focused tests passed, including the Lovers board in English, Spanish and Portuguese. Visual acceptance and separate visual checks of the Path transitions remain open.

**Lovers reflection, 141–145.** The user spotted the ray starting at the rim. Preserved the selected study and changed only the reflected light in the gameplay painting. Checked the ray from the centre of the mirror glass to the middle of the ripples and verified the unfaded pixels of both panorama exports. Reviewed the launch, portrait phone and landscape tablet crops. The review iPhone passed 141 and 145, including launch with replay stars. Flutter analysis and 14 focused tests passed. See `lovers-reflection/paintings/141.png` and `lovers-reflection/iphone/141.png`. Visual acceptance remains open.

**Lovers mirror angle trial, 141–145 (superseded).** I misinterpreted the focal point correction and tilted the mirror, changing both grips. Checked the edit boundaries, the unfaded pixels in both exports and the ray from glass to ripple centre in the launch, phone and tablet views. The review iPhone passed launch and play at 141 and 145, including replay stars at 145. Flutter analysis and 14 focused tests passed. See `lovers-mirror/paintings/141.png` and `lovers-mirror/iphone/141.png`. The user requested the original mirror and grips back.

**Lovers ray, 141–145.** The user requested the previous upright mirror with only the light corrected. Compared the master to the original and verified that changes stayed within the two ray paths. Checked the glint, rim crossing and centre of the ripples in launch, phone and tablet crops. Verified both panorama exports before compression. Launch and play passed on the review iPhone at 141 and 145, including replay stars at 145. Flutter analysis and 14 focused tests passed. See `lovers-glint/paintings/141.png` and `lovers-glint/iphone/141.png`. The user found the glass still faced up.

**Lovers mirror perspective, 141–145.** The user spotted light leaving the wrong side. Kept the original hand positions and tall oval. Moved the visible thickness of the frame to the upper left so the glass faces the water. Verified the edit boundary and the unfaded pixels of both panorama exports. Reviewed the ray in launch, portrait phone and landscape tablet crops. Launch and play passed on the review iPhone at 141 and 145, including replay stars at 145. Flutter analysis and 14 focused tests passed. See `lovers-facing/paintings/141.png` and `lovers-facing/iphone/141.png`. Visual acceptance remains open.

**Chariot artwork review, 161–180.** Continued the user’s chapter pass. Verified that the 161 master matches the selected study byte for byte. Compared the four new poses with the study and walking figure. Checked the healed scar, hands, bridles, traces and hooves. Corrected the chariot connections at 171 and 176 and removed an extra tail at 180. Verified the unfaded source pixels of all ten panoramas, then reviewed the five launch, portrait phone and landscape tablet crops and replay stars on the four shared scenes. The review iPhone passed launch and play at 161, 165, 166, 170, 171, 175, 176, 179 and 180. Flutter analysis and 16 focused tests passed, including the Chariot board in English, Spanish and Portuguese. See `chariot-gameplay/paintings` and `chariot-gameplay/iphone/171.png`. Visual approval and a separate visual check of Path transitions remain open.

**Justice artwork review, 181–200.** Continued the user’s chapter pass. The 181 master matches the selected toll bridge study byte for byte. Checked the four new poses against the study and walking figure, adjusted the warm midtones and refined the resting hand at 186 and sword grip at 200. Used a common scale and measured the head position and ground line in the exports. Verified the unfaded pixels of all ten panoramas. Reviewed first launch, replay stars, portrait phone and landscape tablet crops for all five settings. Launch and play passed on the review iPhone at 181, 185, 186, 190, 191, 195, 196, 199 and 200. Flutter analysis and 16 focused tests passed, including the Justice board in English, Spanish and Portuguese. See `justice-gameplay/paintings` and `justice-gameplay/iphone/196.png`. Visual acceptance and a separate visual check of Path transitions remain open.

**Justice press and ribbon, 191–200.** The user flagged the red ribbon and the perspective of the coin press. Turned the press frame and base together, kept both grips unchanged and checked the vertical screw over the die and coin. Matched the tribunal ribbon and seal loop in honey gold. Checked that the changes stayed within the intended areas and verified the unfaded pixels of all six panorama exports. Reviewed launch, replay stars, portrait phone and landscape tablet crops. The review iPhone passed launch and play at 191, 195, 196, 199 and 200. Flutter analysis and 16 focused tests passed, including the Justice board in English, Spanish and Portuguese. See `justice-mint/paintings` and `justice-mint/iphone/191.png`. Visual acceptance remains open.

**Panorama coverage audit, 001–260.** The user asked whether every illustration has enough scenery for different screen sizes. On the artwork branch based on `bafc726` (board version 90), all 128 gameplay textures decoded. The 64 scene openers passed the English board framing checks in ten Flutter configurations each, including compact and standard phones at two text scales, both Duo and tablet orientations, an 818 square and a 1366 × 1024 tablet. The checks verify the defined focal areas. They do not establish continuous scenery.

The 29 scenes through 120 have painted backgrounds across both exports. All 35 scenes from 121 onward have flat paper at both sides in both exports. For each WebP, measured the span from the first to last column with a vertical range greater than three in any RGB channel. Mapped that span to the screen up to the tray in side-by-side layouts. At 191 it covered about 99% of the 402 × 874 phone width and 77% of the space left of the tray at 1194 × 834. The 20 revised scenes from the Pope through Justice and the 15 older scenes from the Hermit through Strength still need continuous scenery and visual review. No paintings or layouts changed in this audit. These measurements use Flutter viewports and do not verify the combined app.

**Continuous scenery, 121–200.** Following the coverage audit, the user requested the 20 scenes from the Pope through Justice with the same figures, colours and resolution. On the same artwork branch, replaced 20 references and 40 gameplay panoramas using [the original foregrounds and four chapter backgrounds](../artwork.md#export-and-frame). At 176 softened the harbour wash beside the road and checked both crops again. The stored dimensions match all 60 previous exports. The foregrounds matched the unfaded master pixels at their original positions before encoding. In the decoded panoramas, sampled the dark foreground inside the focal rectangles (mean RGB below 178 in the previous files). Across these samples the largest per-image mean absolute channel difference was 1.20 or less on a 0–255 scale. The largest absolute mean shift in any channel was below 0.04. The WebPs grew by 8.42 MB in total.

Checked the full width of every decoded panorama with the same column measurement as the audit. All 40 now have painted variation across the sheet. Inspected the updated crops at the measured 320 × 640 phone and 834 × 1194 and 1194 × 834 tablet layouts. Keep the 15 scenes at 201–260 open for their own revisions.

Flutter analysis and 25 focused tests passed, including the four English chapter layouts, Path figures, launch framing and a new check for flat paper at 65 columns across each of the 98 revised panoramas through 200. Verified launch and gameplay at all 36 distinct scene starts and ends on the review iPhone simulator and a 1194 × 834 Flutter tablet viewport. The tablet check verified that the painter loaded after the initial wait stalled. Recaptured 191 with the app fonts. See `continuous-scenery/iphone/121.png` and `continuous-scenery/landscape/191.png`. User review, visual inspection of scrolling Path transitions and verification after integration remain open.

**Hermit, 201–220, first review.** The user requested the next chapter and corrected the direction to [abstract scenery and two colours plus neutrals](../artwork.md#character-references). Kept the selected opening study and revised five chapter paintings, five portrait panoramas and five landscape panoramas. For all ten panoramas, checked the unfaded region against the corresponding colour master in `hermit-gameplay/paintings` before compression. All matched at native placement. Every column of each decoded sheet has a vertical range above three in at least one channel. The regression check now samples 65 columns per sheet through 220, covering 108 revised panoramas. Reviewed both sheets, both launch crops and the framing at the measured 320 × 640, 834 × 1194 and 1194 × 834 layouts. The remaining ten scenes at 221–260 await their own review.

Flutter analysis and 21 focused tests passed, including the Hermit board in English, Portuguese and Spanish. The first English run could not load the 206 landscape asset during a concurrent test build. The complete suite of 21 passed on a separate rerun. Checked launch and gameplay at the nine distinct scene boundaries on the hidden review iPhone simulator and in a 1194 × 834 Flutter tablet viewport. See `hermit-gameplay/iphone/211.png` and `hermit-gameplay/tablet/220.png`. User acceptance and visual review of scrolling Path transitions remain open.

**Hermit, 201–220, costume and perspective revision.** The user requested [a single teal costume, distinct backgrounds and a corrected beacon angle](../artwork.md#character-references). Kept the opening study unchanged. Updated the five paintings and both panoramas for each, matching the foreground in `hermit-gameplay-v2/paintings` pixel for pixel before compression. In each master the median hue of teal shadows and midtones was 188.3° (blue minus red above 24 and weighted brightness under 156 on a 0–255 scale). Reviewed the full widths, launch crops with and without stars, and framing at the previously measured short phone, portrait tablet and landscape tablet sizes. Adjusted the quay sky and matched the horizon across the beacon scene. Every column of each decoded panorama passed the same range check.

Flutter analysis and all 21 focused tests passed on this revision, including the English, Spanish and Portuguese Hermit boards. Checked launch and gameplay again at the nine scene boundaries on the review iPhone simulator and a 1194 × 834 Flutter tablet viewport. Verified the ten bundled iOS panoramas against the new exports. See `hermit-gameplay-v2/iphone/220.png` for the beam and `hermit-gameplay-v2/tablet/216.png` for the staircase. User review, scrolling Path transitions and verification with current main remain open.

**Hermit, 201–220, tonal separation.** The user found the previous costume too uniform. The [revised palette](../artwork.md#character-references) separates the pale tunic, midtone trousers and darker cloak with a small brass clasp. Checked the five masters in `hermit-gameplay-v3/paintings` against the previous set. The beacon and boat region of 220 was unchanged. All ten panoramas preserved the unfaded pixels before encoding and passed the full-width column check. Inspected both launch crops and the phone and tablet framing, including the clasp by the braid. Verified the ten panoramas in the iOS bundle. The nine launch and gameplay boundaries passed on the review iPhone simulator and landscape tablet viewport. See `hermit-gameplay-v3/iphone/201.png` and `hermit-gameplay-v3/tablet/220.png`. Flutter analysis and all 21 focused tests passed, including the Hermit board in all three languages. Visual acceptance, scrolling Path review and combined verification remain open.

**Hermit, 201–220, portrait and anatomy review.** The user approved the clothing colours and requested [a closer face match and a check of the limbs and fingers](../artwork.md#character-references). Used the opening study directly for 201 and as the reference for four close-up edits. Inspected all ten hands, joint positions, grips and foot contacts. Redrew the lantern grip at 201 and open palm at 220. Restored the shadow between the legs at 211. Compared all five masters against the previous version. No pixel changed outside the five portrait areas, two hand areas and chart shadow. All ten panoramas matched the unfaded source before compression, had scenery across the full width and matched the iOS bundle. Checked both launch crops, short phone and both tablet orientations. Verified the nine scene boundaries on the review iPhone simulator and landscape Flutter tablet viewport. See `hermit-gameplay-v4/iphone/211.png` and `hermit-gameplay-v4/tablet/220.png`. Flutter analysis and 21 focused tests passed, including all three languages. User review, scrolling Path review and combined verification remain open.

**Wheel of Fortune, 221–240.** The user requested the next chapter and flagged excessive realism in the foreground. Reviewed the [repainted clockmaker](../artwork.md#character-references) against the preserved opening study and the Fool’s brushwork. Checked all five faces and poses, both hands in each scene, the props and the ground beneath the sandals. Exported five chapter paintings and ten panoramas from five 1774 × 887 masters. Both the 4996 × 1082 and 6167 × 1336 sheets matched each unfaded foreground pixel before compression. Checked all columns for scenery, both launch crops, a short phone and both tablet orientations. All 15 WebPs matched the iOS bundle. Verified nine scene boundaries on the review iPhone simulator and landscape Flutter tablet viewport. See `wheel-gameplay-brushwork/phone-review/226.png` and `wheel-gameplay-brushwork/tablet-review/240.png`. The framing test caught insufficient top clearance at 236. Tightened the portrait focus by four grid units at top and bottom and checked the adjusted crops and both ends of 236–239 on the simulator. The localized board tests covered all 20 levels in English, Portuguese and Spanish. Rechecked the four affected levels in all three languages after the adjustment. Flutter analysis and the 21 focused follow-up checks passed. Art approval, a visual check of the scrolling Path, the Strength revision and combined verification remain open.

**Strength, 241–260.** The user requested the next chapter following the Wheel foreground correction. Used the [selected opening study](../artwork.md#character-references) directly at 241 and as the reference for the four remaining scenes. Reviewed the keeper’s profile, grips, feet and the lion’s gait, paws and tail. Verified that the final detail corrections changed only the tucked foot at 251, the braced foot and gate chain at 256 and the open palm at 260. The ten 4996 × 1082 and 6167 × 1336 panoramas matched the unfaded areas of the five 1774 × 887 paintings before compression. Checked scenery across every column, the joins, launch crops with and without stars, short phone and both tablet orientations. The iOS bundle matched all 15 WebPs. Verified nine scene boundaries on the separate review iPhone simulator and landscape Flutter tablet viewport. See `strength-gameplay/phone-review/246.png` and `strength-gameplay/tablet-review/260.png`. Inspected the Path midway through the transition from 240 and at 241. The unchanged walking pose still has a berry sash. The opening study and gameplay scenes have a coral sash. Flutter analysis and 21 focused checks passed, including all 20 Strength boards in English, Spanish and Portuguese. The panorama test now checks scenery for all 128 textures. User approval and combined verification remain open.

**Chapter artwork integration, 001–260.** The user requested the twelve completed chapters through Strength and excluded the Hanged Man. The individual reviews above used board version 90. Reconciled the artwork guide, product requirements and this checklist with `37e7b17` on board version 100. The catalog, save format, walking poses and deck are unchanged.

Checked launch and gameplay on the review iPhone simulator at 006, 042, 061, 086, 114, 126, 141, 171, 191, 220, 226, 246 and 260. All 64 chapter paintings and 128 panoramas in the iOS bundle matched the reviewed exports byte for byte. See `integrated-chapters-v100/246.png`. The density test for later chapters expected every texture to match the 4096 × 887 framing grid. Both rendering and density tests now check each export at its own resolution.

Flutter analysis passed. The app, archive, panorama and board checks covered all 260 levels across six viewport and text settings in English, Portuguese and Spanish. Additional checks covered board bounds, guided introductions, hints, saved deals and campaign compatibility. The combined run did not repeat every scrolling Path transition or the full device playthrough of badges, lessons, effects and refills. No calibration was run for this artwork change.

**Preview alignment and asset review, 001–260, board version 106.** The user requested centered first visits, identified the left-aligned objective strip on 006 and approved excluding unused art. The preview now centers the illustrations without stars and groups the icons and counts under the painting. The gameplay row keeps its grid alignment. The 64 standalone references stay in the repository. The retired tray and star are in the artwork archive. The 66 exclusions total 23,750,134 bytes before packaging. No Hanged Man chapter material entered the game. The existing card and board icon remain in use.

After integrating the new goal hints and catalog from `f39592e`, measured the preview with and without stars across 32 Flutter configurations and checked each of the 64 focal groups against the available space. Checked all 260 level crops against the measured anchors for their grid shapes, including asymmetric insets, large text, square windows and both tablet orientations. The 11 grid shapes gave 352 live layouts and 8,320 level and viewport combinations. Ran 006, 086, 141 and 246 on the iPad simulator and Android phone emulator and checked that the objectives centered under the illustration. See `chapter-alignment-v106/006.png`. All 230 files under `assets/art/` in each built app matched the expected set byte for byte. No physical device or new difficulty calibration was used.

The version 106 clear for 020 now ends in a trace that earns no reserve charge. The four closing-award tests failed to draw a card. Verified the first 24 moves and replaced only the last gesture in those tests with the winning C1–D1–D2–C2–C1 rectangle. Confirmed the draw ran and the saved balance held the expected card. All four cases passed on rerun. The other 108 checks passed in the combined run, including goal taps and previews in all three languages. Flutter analysis passed. The shared replay, level and reward rules are unchanged.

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
