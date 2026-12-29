# Spreading boards and direct hits

## Shape refills and opening cards · version 97

On December 29, 2026 the owner reported that numbered cards crowded out Purification at the Drawbridge and requested a campaign calibration. The owner chose [independent shape rolls](../mechanics.md#independent-shape-rolls) during the review. Keep the diamond debut on 016.

The version 96 catalog had a median of three authored numbered cards per opening. We reviewed all 260 boards and selected the 26 starting with at least eight numbered cards. This threshold identifies the upper tenth of openings in that catalog. It sets no future cap. The selected openings went from 294 numbered cards to 155. Each retained every distinct opening rank. We checked the placement against matching corners, compulsory strokes and the supply needed to finish the goals. On 019 the Fool still has to shuffle before the first shape. On 020 the gauge demonstration still sets off three waves.

| Deal | Opening numbered cards | Standard moves | Other adjustments |
|---|---:|---:|---|
| 016 | 16 → 5 | 25 → 33 | suits |
| 017 | 11 → 7 | 24 | salt interval 8 → 4 |
| 019 | 11 → 5 | 36 | — |
| 020 | 15 → 6 | 36 | — |
| 023 | 8 → 5 | 31 → 35 | — |
| 024 | 8 → 6 | 24 → 23 | — |
| 027 | 13 → 5 | 36 | Scroll and Sulfur from G5 to F5, salt interval 8 → 5 / sulfur interval 13 → 10 |
| 034 | 12 → 6 | 28 → 32 | — |
| 040 | 10 → 5 | 36 | suits |
| 042 | 8 → 5 | 24 | — |
| 043 | 8 → 5 | 24 → 32 | — |
| 045 | 17 → 5 | 24 → 34 | suits |
| 052 | 18 → 7 | 34 → 36 | Salt 8 → 6 / Sulfur 8 → 6, salt interval 20 → 12 |
| 056 | 12 → 6 | 36 | — |
| 068 | 10 → 6 | 36 | — |
| 070 | 8 → 6 | 35 → 36 | — |
| 092 | 14 → 6 | 31 → 36 | suits |
| 112 | 12 → 7 | 36 | suits |
| 124 | 9 → 8 | 36 | — |
| 141 | 15 → 9 | 24 | suits, Sulfur 6 → 5 |
| 142 | 10 → 6 | 26 → 32 | suits |
| 152 | 8 → 5 | 36 | — |
| 157 | 8 → 6 | 17 → 20 | — |
| 168 | 16 → 6 | 24 | suits |
| 182 | 8 → 5 | 24 → 29 | — |
| 252 | 9 → 7 | 29 | suits |

### Shape checks

In the previous Drawbridge opening none of 512 Standard first falls offered another diamond. Cutting the cards to five in the first trial yielded two qualifying falls. Changing the suit at A4 let gravity form the [practice diamond](00-the-fool.md#016--the-drawbridge) across all 512 draws. The test uses one full-range 32-bit draw per attempt from `Random(224)`. No production seed list or extra hint is involved.

A separate control used an open 5 × 5 board of Wands, with a goal of 60 Wands and a first square at A1–B1–B2–A2. With refill seeds 0–99,999, the first free board had 4,990 successful square rolls and 4,992 successful diamond rolls. Both rolls succeeded 258 times. Each requested shape was playable. These counts isolate the rolls from the restrictions of individual layouts. The [regression](../../test/shape_availability_test.dart) also checks 010 and 011, a double success and unchanged results when neither roll succeeds.

In the [average player simulation](../product-requirements.md#level-validation), each player attempted 001–016 in sequence with the ordinary pace and lesson history. With decision seeds 0–255 and 10000–10255, independent diamond use on 016 rose from 122 to 180 of 512 attempts. Six players immediately used the second diamond. Wins that included an independent diamond rose from 105 to 147. Total wins changed from 417 to 410. This comparison between versions 96 and 97 includes both the opening and the new shape rolls. It cannot separate their effects or measure human discovery.

### Calibration with the shorter lessons

With the shorter Mercury trace from version 96, 052 initially cleared in 282 of 512 attempts. Of 230 losses, 182 left Scrolls. In a paired comparison with the first 104 players, keeping the Two at C5 brought clears from 58 to 82. That card sits directly above the Mercury row. The final opening keeps it and leaves the second gesture at B6–C6. Both the Mercury target of three and the original Scroll locations remain intact.

At 24 moves, 141 cleared in 214 of 512 reference attempts and only 182 of 512 fresh attempts at offset 600000. The fresh groups both missed low. Among the 330 losses in that sample, 243 left Scrolls and 210 left Sulfur. Comparing limits of 24 to 30 moves on the first 130 reference players gave 61 wins at 24 and 73 at 27. The trial at 27 exceeded the Hard ceiling of 24 and was discarded. Keeping 24 and asking for five Sulfur instead of six gave 71 wins on the same 130 players.

### Final simulation on version 97

Catalog SHA-256 `699fe7f24bdafa70a451d02e6ef5b0fd8c06ac096019dbe66d02164e6f0b22e1`. The [reference run](refills-97.csv) used `bin/test test/element_play_calibration_test.dart`. The [fresh run](refills-97-holdout.csv) used `dart test/blind_difficulty.dart --check --offset=700000`. Each used two groups of 256 average players starting at offsets 0 and 10000 or 700000 and 710000, for 266,240 first attempts across the two runs. The reports include uncertainty, star counts, remaining goals, independent moves, recovery and paired retries. These results describe simulated play on this branch before the connected Gilding changes.

Both runs passed the [two-group check](../product-requirements.md#level-validation) on all 260 boards. Point estimates fell outside the target band on 32 reference boards and 45 fresh boards. Sixteen were outside on the same side both times. Review low results on 017, 148, 170, 220, 224 and 236 and high results on 047, 065, 071, 081, 086, 119, 150, 156, 177 and 225. In particular 220 cleared at 70.31% and 69.53%. Its pooled interval in each run was below the 75% floor. The two individual groups did not both clear the threshold for a confirmed miss in either run.

| Deal | Reference clears | Fresh clears | Median independent moves on wins |
|---|---:|---:|---:|
| 016 | 80.08% | 79.10% | 22.0 / 23.0 |
| 052 | 76.95% | 74.41% | 23.0 / 24.0 |
| 141 | 49.41% | 40.23% | 19.0 / 19.0 |

Review 141 again after integration. The fresh run was below its band even though the reference result was close to 50%. No production draw was selected or excluded.

### Calibration trials before integrating the shorter lessons

In a paired [average player simulation](../product-requirements.md#level-validation), each player attempted 001–016 in sequence with the ordinary pace and lesson history. With decision seeds 0–255 and 10000–10255, independent diamond use on 016 rose from 126 to 189 of 512 attempts. Six players immediately used the second diamond. Wins that included an independent diamond rose from 107 to 152. Total wins changed from 415 to 406. This comparison used version 95 lessons and includes both the opening and the new shape rolls. It cannot separate their effects or measure human discovery.

The first full run had one confirmed miss. On 124 both groups cleared 170 of 256 attempts. All 172 losses left Scrolls. Moving the middle Scroll from D8 did less to improve clears in 130 trial attempts than keeping the Two on A7, which yielded 101 clears. The three Scrolls stay together at C8–E8. The revised sample also keeps a Two on D2 at 017, moves the rightmost lower Scroll on 027 one cell towards the centre, keeps a Five on G4 and adds one move on 070, and retains the Seven on F4 at 141. These adjustments use existing ranks.

## Stochastic campaign · version 95

On December 28, 2026 the owner requested stochastic validation, an average-player onboarding check through 010 and a minimum grid of 5 × 5. The [protocol](../product-requirements.md#level-validation) applies each board’s authored difficulty from 011, including compulsory lessons. Earlier versions below used a separate tutorial band.

Every board retains its version 94 dimensions. The [catalog changes](refills-95-changes.csv) cover 182 move limits, 224 sets of objectives and 202 openings with changed board rows. The live catalog removes 226 refill lists. Fresh attempts draw from the full seed range. Required teaching arrivals, scheduled pieces and ordinary adaptive rules still apply. The trial with an 8 × 4 grid at 019 was discarded. The current 8 × 6 layout keeps the first Fool compulsory and lets the player choose the next action. The Scrolls remain on 034. The run adds no new Scroll assistance.

Catalog SHA-256 `1479e10346c8c8fbfc9a11d2d8208553fa733c079fe6f89d57378a1a629b8086`. Run `bin/test test/element_play_calibration_test.dart` for [the reference groups](refills-95.csv) and `dart test/blind_difficulty.dart --check --offset=200000` for [fresh groups](refills-95-holdout.csv). Both runs use two groups of 256 simulated average players. Each conditional retry starts with the player's experience and adaptive state after a loss. The paired control receives the same fresh draw and ordinary attention. The outcomes estimate performance for this model. They do not establish human success rates or guarantee a solution for every sequence of moves.

The reference groups cleared 101,268 of 133,120 first attempts, with 239 boards inside their bands. The fresh groups cleared 101,148 of 133,120, with 225 inside. Neither run had a miss confirmed by both groups under the Wilson interval rule.

In both runs, first clears were above the band on 115, 156 and 225 and below the band on 170, 211, 220, 224 and 236. The pooled 95% interval for the fresh sample fell outside the target band on 103, 146 and 211. Review these cases even where the two groups do not independently confirm a miss.

| Fresh groups | Deals | First clears | First clear rate | Cleared by attempt two | Control by attempt two |
|---|---:|---:|---:|---:|---:|
| 001–010 | 10 | 4,982/5,120 | 97.30% | 99.90% | 99.82% |
| Normal from 011 | 215 | 88,356/110,080 | 80.27% | 96.82% | 96.04% |
| Hard | 28 | 6,901/14,336 | 48.14% | 75.02% | 72.81% |
| Extra Hard | 7 | 909/3,584 | 25.36% | 44.36% | 43.78% |
| Campaign | 260 | 101,148/133,120 | 75.98% | 93.18% | 92.28% |

Among 31,972 first losses the retry focusing on unfinished counters won 22,887 times and the control won 21,692. Both samples keep the game's existing adaptive pace. A remaining Scroll can indicate that no follow-up appeared or that a player missed one. The counter cannot distinguish the two.

### Retagging after the playtest

On December 28 the owner requested harder tags for difficult levels. We investigated the largest repeated shortfall on each tier. On Normal, 251 fell below the 75% floor in both runs (71.29% and 69.34%). The only Hard level below 45% in both runs was 237 (44.34% and 43.16%). The table compares the same reference seeds before and after the changes. The fresh run starts at offset 200000. The new arrangement keeps at least four Normal levels between harder ones. The 251 reference result remains below its band. Its fresh result is just above the 45% floor. No change to player assistance or scoring was required.

| Level | Before | First clears | After | First clears | Fresh first clears | Fresh by attempt two |
|---|---|---:|---|---:|---:|---:|
| 237 | Hard · 19 moves | 44.34% | Extra Hard · 15 moves | 27.93% | 29.49% | 48.83% |
| 248 | Hard · 24 moves | 47.46% | Normal · 28 moves | 78.71% | 81.25% | 97.66% |
| 251 | Normal · 36 moves | 71.29% | Hard · 24 moves | 42.58% | 45.12% | 69.92% |
| 254 | Hard · 24 moves | 54.88% | Normal · 30 moves | 77.34% | 78.52% | 96.88% |

At 237 the Wheel changes the direction of Antimony while surviving Cogwheels rotate after each move. Early trials at 15 moves left too little time for the original Antimony supply. Reducing its random interval from 21 to 16 retained the quota of eleven. At 251 players have to reach the backs of Shields as Vines grow and the Canal shifts pieces. In the earlier sample, Shields remained in 143 of 157 losses. Turning the Shield at F6 one quarter turn kept the full board and all six quotas. At 248 and 254, longer budgets give players room to finish the lion escort.

In a 160-player comparison using seeds 180000–180079 and 190000–190079 with the prior campaign history, moving 211 and 220 to the 24-move Hard ceiling left 26.88% and 19.38% first clears respectively. Keep their current tags and 36 moves for now. Review whether the objectives and pacing justify a redesign before shortening them.

### After guidance

The table uses fresh groups. Free moves begin after compulsory teaching. Independent moves also exclude gestures matching optional hints. Move statistics include wins only. The minimum is the fastest observed win. P05 is the fifth percentile. The last column counts wins in at most four independent moves.

| Deal | First clears | By second attempt | Required | Median free | Independent minimum | P05 | Median | ≤4 |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| 001 | 508/512 | 512 | 3 | 15.0 | 6 | 9 | 15.0 | 0 |
| 002 | 507/512 | 512 | 1 | 18.0 | 8 | 11 | 18.0 | 0 |
| 005 | 442/512 | 509 | 8 | 22.0 | 6 | 14 | 22.0 | 0 |
| 011 | 427/512 | 503 | 7 | 15.0 | 3 | 7 | 14.0 | 4 |
| 013 | 409/512 | 501 | 0 | 24.0 | 13 | 17 | 23.0 | 0 |
| 016 | 412/512 | 507 | 1 | 18.0 | 9 | 14 | 18.0 | 0 |
| 019 | 382/512 | 500 | 1 | 21.0 | 6 | 10 | 21.0 | 0 |
| 020 | 385/512 | 491 | 0 | 22.0 | 10 | 14 | 22.0 | 0 |
| 026 | 406/512 | 484 | 4 | 16.0 | 7 | 11 | 16.0 | 0 |
| 034 | 388/512 | 495 | 2 | 10.0 | 5 | 7 | 10.0 | 0 |
| 036 | 388/512 | 482 | 1 | 21.0 | 13 | 17 | 21.0 | 0 |
| 043 | 397/512 | 485 | 2 | 18.0 | 12 | 14 | 18.0 | 0 |
| 045 | 382/512 | 491 | 1 | 16.0 | 6 | 10 | 16.0 | 0 |
| 052 | 408/512 | 503 | 2 | 19.0 | 10 | 13 | 19.0 | 0 |
| 056 | 407/512 | 492 | 0 | 15.0 | 6 | 9 | 15.0 | 0 |
| 067 | 408/512 | 507 | 2 | 20.0 | 10 | 15 | 20.0 | 0 |
| 092 | 397/512 | 493 | 2 | 18.0 | 4 | 10 | 18.0 | 1 |
| 102 | 434/512 | 503 | 2 | 18.0 | 11 | 14 | 18.0 | 0 |
| 122 | 395/512 | 492 | 1 | 21.0 | 12 | 17 | 21.0 | 0 |
| 142 | 429/512 | 497 | 1 | 18.0 | 10 | 14 | 18.0 | 0 |
| 162 | 405/512 | 500 | 1 | 20.0 | 10 | 14 | 20.0 | 0 |
| 182 | 408/512 | 497 | 1 | 20.0 | 13 | 16 | 20.0 | 0 |
| 234 | 440/512 | 506 | 0 | 25.0 | 15 | 17 | 25.0 | 0 |

Of 101,148 wins, 5 took at most four moves in total, 7 took at most four after compulsory teaching and 13 took at most four independent moves. There were 28,247 three-star, 24,537 two-star and 48,364 one-star wins.

After passing up a noticed scoring opportunity, players resumed progress on 108,326 of 108,716 attempts and won 80,412. A setup can be deliberate. These counts describe what happened after the choice.

On 019, 122 first losses left Scrolls and 9 of those losses also left a Scroll after the focused retry. In neither run did 016, 019 or 034 clear within four independent moves. A separate diagnostic on the restored board before the final budget changes checked the 256 seeds from 0 through 255. On 740 turns a legal stroke of trace depth up to three ended on a half-open Scroll. Players completed a Scroll on 591 of those turns. Of 46 players who lost with a Scroll remaining, 17 had missed no such opportunity. This limited check cannot identify intent or rule out longer paths and indirect hits.

Across the fresh sample, the smallest number of winning first gestures was 9. Wins in at most four independent moves occurred on 011 (4), 074 (1), 092 (1), 109 (3), 124 (1), 137 (1), 152 (2).

In the pre-retagging fresh sample, neither 030 nor 225 awarded three stars to average players. Both occur before the first revised tag. On Standard with fresh standalone players at seeds 160000–160511, experts earned three stars on 33 of 512 attempts on 225 and none on 030. Another 4,096 expert attempts on 030 at seeds 170000–174095 earned three stars 24 times. The fastest took 19 moves against a three-star limit of 20. This establishes that these stars are attainable while leaving their rarity for human review.

In the fresh run, focusing on unfinished counters helped on 019 (118 retry wins against 104 in the control). It produced fewer wins than the control on 237 (99 against 110) and 251 (127 against 136). Prioritising one visible counter can cost progress elsewhere. Record both results without assuming every returning player will make the same adjustment.

The [skill comparison](refills-95-profiles.csv) uses 32 additional players per profile from seed 150000, with up to two attempts each. Run `dart test/pace_targets.dart 32 150000 2 beginner casual average experienced expert`. It carries actual retries into the next level and ends the beginner series at 030. Only the average first-attempt cohorts above determine per-level acceptance.

## Combined goals and refills · version 92

The December 28 integration combines the minimum of three with the first-refill correction. It keeps the authored goals and standard move limits from the minimum-goal catalog on all 260 levels. On 020 the wrapped Salt moved one cell to preserve the gauge example. See the [combined checks](campaign-checklist.md#combined-goals-and-refills--version-92) for differences between the branches.

The [campaign protocol](../product-requirements.md#level-validation) carries practice and pace across deals. The first 256 blind players compared regular intervals for elements already in each supply. We changed one interval on each of 108 boards. A second group of 256 players checked the selected settings. We reran both groups from 001 after adjusting the individual Master limit on 088 and removing the 019 diamond prompt. Neither group had access to the stored clears. These results measure simulated first attempts with an empty reserve. They do not estimate how often a returning human player will recognise an opening.

Of 133,120 attempts, 101,257 won, 30,059 earned three stars and 5 won in at most four moves. The combined rates were in range on 154 deals, high on 53 and low on 53. Both groups’ 95% Wilson intervals fell below the band on 26 deals and above it on 16. The [full report](refills-92.csv) includes each group, the outstanding goals on losses and the 64 other misses.

| Deal | Target | First group | Second group | Combined | Median moves in wins | Wins in at most four moves |
|---|---|---:|---:|---:|---:|---:|
| 011 | 99–100% | 254/256 | 255/256 | 99.41% | 24 | 0 |
| 016 | 99–100% | 244/256 | 236/256 | 93.75% | 20 | 0 |
| 019 | 99–100% | 250/256 | 251/256 | 97.85% | 21 | 0 |
| 020 | 75–85% | 81/256 | 75/256 | 30.47% | 31 | 0 |

Removing the 019 diamond prompt changed how often players practised that move. With the prompt, all 512 players cleared 019 in a median of 14 moves and 240 cleared 020. Without it, 501 cleared 019 in a median of 21 moves and 156 cleared 020. The same players carried their experience forward. The comparison measures the effect of the prompt on the simulation, including any changes in later pace.

Confirmed low on 016, 017, 020, 024, 034, 077, 088, 108, 132, 142, 152, 155, 175, 181, 182, 188, 193, 200, 209, 214, 220, 223, 234, 235, 236, 252.

Confirmed high on 042, 049, 063, 076, 119, 123, 153, 166, 171, 173, 180, 187, 194, 201, 226, 237.

Wins within four moves occurred on 074 (2), 137 (1), 156 (1), 212 (1). Through 030 the clear rate dropped by more than 25 percentage points on 017, 020, 024, 027. Salt remained unfinished in 389 of 423 losses on 017. On 020, 256 losses left Salt and 245 left Knots. A loss can leave both counters unfinished. The blind player did not spend the reserve on 020.

On 234, all 462 losses left Lead. On 252, 370 of 377 losses left Shields. On 193 and 223, both Vines and Salt remained frequent obstacles. Review the companion and obstacle results alongside the refill settings.

## Random adaptive refills · version 91

The December 28 playtest reports on 016 and 019 prompted a campaign-wide check. We removed 227 restricted seed lists and compared regular element intervals with 256 simulated players carrying practice and pace through all 260 levels. We changed intervals on 63 levels. Every opening, goal, move limit, stock limit and difficulty tier stays as in version 90. The second group of 256 players checked the selected settings. Each group uses the [ordinary campaign protocol](../product-requirements.md#level-validation).

Across 133,120 simulated first attempts, 103,392 won. Among those wins, 47,748 earned one star, 24,676 earned two and 30,968 earned three. Seventeen wins took four moves or fewer, spread across 043, 049, 074, 117, 122, 137, 156 and 226.

Combined clear rates were in range on 212 levels, high on 29 and low on 19. Both groups’ 95% Wilson intervals confirmed five misses. The strict check therefore fails. The [per-level report](refills-91.csv) lists every miss and the unfinished goals. These are estimates for the blind player. See the [open integration checks](campaign-checklist.md#integration-checks) before comparing them with playtests on later boards.

| Deal | Target band | First group | Second group | Combined | Median moves in wins | Wins in at most four moves |
|---|---|---:|---:|---:|---:|---:|
| 011 | 99–100% | 254/256 | 255/256 | 99.41% | 24 | 0 |
| 013 | 75–85% | 236/256 | 240/256 | 92.97% | 28 | 0 |
| 016 | 99–100% | 254/256 | 255/256 | 99.41% | 11 | 0 |
| 019 | 99–100% | 256/256 | 256/256 | 100.00% | 7 | 0 |
| 020 | 75–85% | 220/256 | 229/256 | 87.70% | 26 | 0 |
| 088 | 20–30% | 17/256 | 15/256 | 6.25% | 14 | 0 |
| 132 | 20–30% | 31/256 | 30/256 | 11.91% | 14 | 0 |
| 235 | 75–85% | 170/256 | 165/256 | 65.43% | 23 | 0 |
| 255 | 75–85% | 234/256 | 241/256 | 92.77% | 15 | 0 |

The first group reproduced the selected interval results on all 260 levels. In the second group 016 and 019 still had high clear rates, as required for lessons. The seven-move median for 019 leaves little independent play. Following the suggested diamond left two Salt and one Knot in every sampled Standard attempt. The [route checks](campaign-checklist.md#random-refills--december-28) measure whether a player could repeat a known clear across draws.

The largest shortfalls were on 088 and 132. Swords remained unfinished on 449 of 480 losses on 088, with only one three-star win. Wands remained on 400 of 451 losses on 132. On 235 the most frequent unfinished goals were Ink (166) and Salt (129). On the high side, 013 and 255 both exceeded 92%. The interval comparisons did not resolve these five. All five have conflicting layouts and goals in the separate minimum-goal work. Check the quotas and limits on those combined boards before drawing conclusions about further supply changes.

The [supply audit](README.md#refill-timing) tracked 7,308 refillable goals across four draws at three paces. All required arrivals beyond the opening. Sufficient stock first appeared before the third substantial refill in 1,381 observations and at or after it in 5,887. In 40 cases the audit did not observe enough stock before the loss. Salt was available early in 9 of 12 runs on 019 and 2 of 12 on 016. Availability includes pieces already collected.

## Earlier boards · version 90
The [version 93 Gilding review](campaign-checklist.md#gilding-review--version-93) covers 14 deals. The evidence below belongs to the earlier catalog.
These results predate [falling Scrolls](campaign-checklist.md#scrolls--version-94).

Board version 90 revises only [The Crossing](00-the-fool.md#011--the-crossing). Campaign pace and practice carry over, so the new simulation also changes some later results. The [schedule](../campaign.md#schedule) lists the debuts. The [board plan](mechanic-plan.csv) includes opening and refill opportunities. Saved boards retain their previous definitions until restart. Version 89 changed 57 openings, 12 sets of quotas, 14 move limits and 151 refill pools across 168 levels. These groups overlap. Level 092 allows six Salt pieces at once to reduce late shortages.

Each of the 120 spreading boards has an 8 × 8 grid and one spreading mechanic. Mercury appears on 48 boards, Vines on 42, Ink on 22 and Flowers on 8.

## Calibration

Run `dart test/blind_difficulty.dart --check --choices` after both blind-player suites pass. Each group plays 256 seeded campaigns with persistent practice and adaptive pace. The groups use separate seed ranges. The combined clear rates meet their [targets](../product-requirements.md#level-validation) on 260 of 260 levels. Both groups cleared the onboarding floor on each of the first ten levels. The two-group Wilson check found no confirmed misses.

Across 133,120 simulated first attempts, 102,873 won. Of these wins, 29,932 earned three stars and 23 took four moves or fewer. These estimates describe the blind player. Human first attempts remain the measure of actual difficulty. See the [refill audit](campaign-checklist.md#goal-supply-and-adaptive-calibration). All 260 three-star reference routes passed the phone-sized widget replay, including individual reruns. Level 038 also passed on the iOS test simulator. The full campaign has not been replayed on physical devices.

Fastest counts moves in the shortest win in the main replay sets. The reference opening gives the first two gestures of a three-star clear. A companion counts as one goal.

| Deal | Spreader | Target group | Limit | Fastest | Reference opening | First | Holdout | Clear rate | Outside band |
|---|---|---|---:|---:|---|---:|---:|---:|---|
| 001 | — | onboarding | 27 | 15 | `A4 B4;A2 C2 C4 A4 A2` | 253 | 253 | 98.83% | — |
| 002 | — | onboarding | 25 | 14 | `B2 D2 D4 B4 B2;D5 E5 E6 D6` | 253 | 254 | 99.02% | — |
| 003 | — | onboarding | 30 | 17 | `B1 B2 A2 A3;A3 A4 B4 B5 B6` | 254 | 256 | 99.61% | — |
| 004 | — | onboarding | 28 | 11 | `C3 D3;C3 F3 F4 C4 C3` | 254 | 254 | 99.22% | — |
| 005 | — | onboarding | 35 | 19 | `A4 B4 B3;B4` | 243 | 245 | 95.31% | — |
| 006 | — | onboarding | 33 | 15 | `E2 G2 G4 E4 E2;B5 B4 C4 D4` | 255 | 253 | 99.22% | — |
| 007 | — | onboarding | 35 | 22 | `D2 D1;E2 G2 G6 E6 E2` | 250 | 251 | 97.85% | — |
| 008 | — | onboarding | 24 | 10 | `B3 D3 D6 B6 B3;F2 F3 F4 E4` | 254 | 253 | 99.02% | — |
| 009 | — | onboarding | 36 | 12 | `B4 B5 C5 D5 E5;E5 E6` | 253 | 252 | 98.63% | — |
| 010 | — | onboarding | 24 | 9 | `H7 G7;B2 C2 C4 B4 B2` | 235 | 239 | 92.58% | — |
| 011 | — | tutorial | 36 | 11 | `C1 C2;A2 B2` | 254 | 254 | 99.22% | — |
| 012 | — | normal | 36 | 18 | `B1 C1 D1 E1;C1 B1 A1` | 200 | 197 | 77.54% | — |
| 013 | — | normal | 33 | 18 | `C2 E2 E3 C3 C2;D6 D5 E5 E4` | 199 | 201 | 78.13% | — |
| 014 | — | normal | 26 | 15 | `F2 F3;E3` | 206 | 208 | 80.86% | — |
| 015 | — | normal | 34 | 16 | `C3 F3 F4 C4 C3;E3 F3 G3 G4 F4` | 204 | 184 | 75.78% | — |
| 016 | — | tutorial | 36 | 6 | `C1 D2 C3 B2 C1;E5 D5 D6` | 256 | 256 | 100.00% | — |
| 017 | — | hard | 20 | 12 | `G1 F1 E1 E2 D2;F3 F2` | 132 | 125 | 50.20% | — |
| 018 | — | normal | 34 | 15 | `C6 H6 H7 C7 C6;E1 H4 E7 B4 E1` | 209 | 213 | 82.42% | — |
| 019 | — | tutorial | 36 | 4 | `A2;C3 D4 C5 B4 C3` | 256 | 256 | 100.00% | — |
| 020 | — | normal | 36 | 22 | `A2 B2 B3;D3 D2 D1` | 197 | 196 | 76.76% | — |
| 021 | — | normal | 36 | 9 | `E2 D2 D3 C3 C2;B3 G3 G4 B4 B3` | 209 | 204 | 80.66% | — |
| 022 | — | normal | 25 | 7 | `E3 E2 D2 D3 C3;B4 C5 B6 A5 B4` | 206 | 218 | 82.81% | — |
| 023 | — | normal | 24 | 9 | `F5 E5 D5;E5` | 204 | 195 | 77.93% | — |
| 024 | — | hard | 18 | 7 | `E2;D1 E1 F1 F2 F3` | 133 | 139 | 53.13% | — |
| 025 | — | normal | 28 | 15 | `A4 A3 B3;B3 B4 C4 C5 D5` | 210 | 178 | 75.78% | — |
| 026 | — | tutorial | 36 | 10 | `A2 B2;C4 D4` | 256 | 256 | 100.00% | — |
| 027 | — | normal | 30 | 13 | `D5 E5 E4;A4 A3 B3 C3 C2` | 206 | 204 | 80.08% | — |
| 028 | — | normal | 30 | 8 | `A5 A4 B4;B2 G2 G6 B6 B2` | 204 | 214 | 81.64% | — |
| 029 | — | normal | 28 | 16 | `B6 C6 C5 D5;F3 F4 F5 E5` | 207 | 202 | 79.88% | — |
| 030 | — | normal | 24 | 14 | `D3;D6 E6` | 201 | 199 | 78.13% | — |
| 031 | — | normal | 28 | 10 | `B2 C2 C3 D3 D2;D5 E5 E6 F6 F7` | 205 | 217 | 82.42% | — |
| 032 | — | normal | 24 | 12 | `C2 D3 C4 B3 C2;D6 C6 C5` | 202 | 202 | 78.91% | — |
| 033 | — | normal | 25 | 13 | `E2 D2 D3 D4;D4` | 207 | 192 | 77.93% | — |
| 034 | — | tutorial | 36 | 13 | `A5 B5 C5 D5 E5;E5` | 256 | 256 | 100.00% | — |
| 035 | — | hard | 23 | 11 | `C5 C4 B4 B3;D2 C2 C3 B3` | 129 | 128 | 50.20% | — |
| 036 | — | tutorial | 36 | 7 | `E3;F5 F4` | 256 | 256 | 100.00% | — |
| 037 | — | normal | 36 | 10 | `E5 E4 D4 C4;C7 C6 C5 C4` | 207 | 206 | 80.66% | — |
| 038 | — | normal | 32 | 9 | `G6 F6;C4 E6 C8 A6 C4` | 203 | 183 | 75.39% | — |
| 039 | — | normal | 25 | 13 | `A4 A5 B5 C5 C4;A5 A4 B4 C4` | 202 | 201 | 78.71% | — |
| 040 | — | normal | 29 | 11 | `G3 G2;E3` | 204 | 218 | 82.42% | — |
| 041 | — | normal | 25 | 14 | `E1;F2 F1` | 205 | 194 | 77.93% | — |
| 042 | — | hard | 21 | 14 | `C2;D1 D2 D3` | 129 | 124 | 49.41% | — |
| 043 | — | tutorial | 36 | 5 | `A4 B4 B3 C3 D3 D4;D4` | 255 | 256 | 99.80% | — |
| 044 | — | normal | 25 | 12 | `B5 C5 C6;E5 D5` | 205 | 210 | 81.05% | — |
| 045 | — | tutorial | 36 | 13 | `D3;G4 D4 D2 G2 G4` | 254 | 256 | 99.61% | — |
| 046 | — | normal | 29 | 16 | `D4;F3` | 203 | 212 | 81.05% | — |
| 047 | — | normal | 24 | 15 | `E1 D1 C1 B1;B1 B2` | 198 | 199 | 77.54% | — |
| 048 | — | normal | 31 | 15 | `C6 G6 G7 C7 C6;C5 C6` | 201 | 218 | 81.84% | — |
| 049 | — | extraHard | 9 | 6 | `D3;D3 D4 C4` | 64 | 51 | 22.46% | — |
| 050 | — | normal | 36 | 18 | `G7 F7 E7 D7 C7;C4 C5 B5 A5` | 199 | 203 | 78.52% | — |
| 051 | — | normal | 24 | 14 | `F2;B4 C5 B6 A5 B4` | 210 | 211 | 82.23% | — |
| 052 | Mercury | tutorial | 36 | 8 | `A1 A2;B6 C6 D6 E6` | 255 | 256 | 99.80% | — |
| 053 | Mercury | normal | 25 | 9 | `B6 G6 G8 B8 B6;A2` | 208 | 205 | 80.66% | — |
| 054 | Mercury | hard | 17 | 9 | `A7 B7 C7 C6 C5 B5;C6 C5 B5` | 137 | 124 | 50.98% | — |
| 055 | Mercury | normal | 31 | 12 | `F3 E3 D3 C3;A8 B8 B7 C7` | 203 | 213 | 81.25% | — |
| 056 | — | normal | 24 | 14 | `B4 B3 C3 D3;C3 C4 B4` | 215 | 212 | 83.40% | — |
| 057 | Mercury | normal | 25 | 10 | `D6 C6 C7;C3 C2 D2 D1` | 206 | 203 | 79.88% | — |
| 058 | — | normal | 28 | 13 | `G1 F1 F2;G3 G2 F2` | 199 | 199 | 77.73% | — |
| 059 | Mercury | normal | 24 | 8 | `A6;G4 H4 H5 G5 G4` | 210 | 201 | 80.27% | — |
| 060 | Mercury | normal | 31 | 11 | `E2;D2 D1 C1` | 211 | 223 | 84.77% | — |
| 061 | — | hard | 24 | 10 | `D2 H2 H3 D3 D2;A4` | 119 | 130 | 48.63% | — |
| 062 | — | normal | 25 | 14 | `E1 D1 D2 D3 D4;F2 G3 F4 E3 F2` | 199 | 189 | 75.78% | — |
| 063 | — | normal | 35 | 9 | `E5;E7` | 204 | 222 | 83.20% | — |
| 064 | Mercury | normal | 25 | 13 | `A8 B8 B7;B7 A7 A6` | 200 | 200 | 78.13% | — |
| 065 | — | normal | 35 | 21 | `B7 B6;C3 D3 E3` | 214 | 207 | 82.23% | — |
| 066 | Mercury | extraHard | 11 | 6 | `A7 G7 G8 A8 A7;C3 B3 B4 B5` | 67 | 69 | 26.56% | — |
| 067 | — | tutorial | 36 | 14 | `A4 A3 B3 C3 C4 B4 B5;B5` | 256 | 252 | 99.22% | — |
| 068 | — | normal | 30 | 6 | `C4;F2` | 202 | 196 | 77.73% | — |
| 069 | — | normal | 25 | 12 | `F3 G4 F5 E4 F3;B3 A3 A2` | 209 | 218 | 83.40% | — |
| 070 | Mercury | normal | 34 | 12 | `D1 C1 C2;C4` | 205 | 213 | 81.64% | — |
| 071 | Mercury | normal | 29 | 9 | `A5 B5 B8 A8 A5;E3` | 203 | 192 | 77.15% | — |
| 072 | Mercury | normal | 30 | 16 | `A6 C6 C7 A7 A6;B3 C3 C2 D2` | 209 | 216 | 83.01% | — |
| 073 | Mercury | normal | 28 | 14 | `B4 D4 D6 B6 B4;D3 D2 D1` | 207 | 204 | 80.27% | — |
| 074 | — | normal | 28 | 5 | `H3 G3 F3 F2 G2;G4` | 203 | 196 | 77.93% | — |
| 075 | Mercury | hard | 20 | 11 | `A2 B2 B4 A4 A2;D4 D5 E5 E6 E7` | 125 | 128 | 49.41% | — |
| 076 | — | normal | 25 | 14 | `A2 B2 B4 A4 A2;C4 D4 D3` | 205 | 209 | 80.86% | — |
| 077 | — | normal | 24 | 16 | `C4 D4 D5 C5;A2 B2 B3` | 207 | 215 | 82.42% | — |
| 078 | — | normal | 31 | 10 | `A3 C3 C4 A4 A3;D5` | 211 | 222 | 84.57% | — |
| 079 | — | normal | 24 | 12 | `B4 A4 A5 B5;G6 G5 G4` | 201 | 219 | 82.03% | — |
| 080 | Mercury | normal | 24 | 8 | `B1;H4 H6 E6 E4 H4` | 201 | 203 | 78.91% | — |
| 081 | — | normal | 29 | 9 | `E2 H2 H3 E3 E2;D2 G2 G3 D3 D2` | 203 | 213 | 81.25% | — |
| 082 | — | normal | 32 | 19 | `F1 F2 E2 E3;A5 D5 D6 A6 A5` | 201 | 212 | 80.66% | — |
| 083 | — | extraHard | 14 | 8 | `F2 F3 G3;H3 H2 G2 F2` | 58 | 57 | 22.46% | — |
| 084 | — | normal | 28 | 16 | `B8 C8 D8 E8 F8;F8 F7 F6` | 206 | 199 | 79.10% | — |
| 085 | — | normal | 36 | 14 | `F3 G4 F5 E4 F3;G5 F5 F4` | 209 | 207 | 81.25% | — |
| 086 | — | normal | 27 | 6 | `B1 C2 B3 A2 B1;A6 D6 D7 A7 A6` | 208 | 212 | 82.03% | — |
| 087 | Mercury | normal | 24 | 12 | `D2;A4` | 197 | 207 | 78.91% | — |
| 088 | — | extraHard | 14 | 9 | `F2 F3 F4;E7` | 57 | 61 | 23.05% | — |
| 089 | Mercury | normal | 32 | 15 | `E5;C5 D5` | 199 | 188 | 75.59% | — |
| 090 | — | normal | 30 | 10 | `E3;A6 B6 C6 D6 D5` | 208 | 214 | 82.42% | — |
| 091 | — | normal | 25 | 14 | `A3 B3 B4;C3 B3 B2 A2` | 197 | 191 | 75.78% | — |
| 092 | Vine | tutorial | 36 | 10 | `B6 B5 B4;B4 E4 E6 B6 B4` | 256 | 253 | 99.41% | — |
| 093 | Vine | normal | 34 | 8 | `E4 E5 E6;A6 A5 A4` | 206 | 205 | 80.27% | — |
| 094 | — | normal | 24 | 12 | `B4 A4 A3;A1 B1` | 210 | 215 | 83.01% | — |
| 095 | — | normal | 24 | 10 | `C5;C3 C4 B4 A4` | 195 | 204 | 77.93% | — |
| 096 | Mercury | normal | 29 | 12 | `B7 H7 H8 B8 B7;F4 F3 F2` | 205 | 199 | 78.91% | — |
| 097 | Vine | extraHard | 13 | 5 | `G5 H5 H7 G7 G5;D5` | 59 | 62 | 23.63% | — |
| 098 | Vine | normal | 27 | 7 | `C5;B1 B2 A2` | 206 | 214 | 82.03% | — |
| 099 | Mercury | normal | 27 | 6 | `A2;E5 E4` | 198 | 191 | 75.98% | — |
| 100 | Vine | normal | 26 | 15 | `F2 E2 D2;A3 B3 B4` | 207 | 213 | 82.03% | — |
| 101 | Mercury | normal | 26 | 14 | `A1 A2;G3` | 200 | 206 | 79.30% | — |
| 102 | — | tutorial | 36 | 15 | `C4;E4` | 255 | 255 | 99.61% | — |
| 103 | — | hard | 16 | 8 | `C5 E5 E7 C7 C5;F5 G6 F7 E6 F5` | 138 | 120 | 50.39% | — |
| 104 | Mercury | normal | 27 | 11 | `H3 G3 G2 F2;F1 G1` | 198 | 186 | 75.00% | — |
| 105 | Mercury | normal | 26 | 15 | `D2 G2 G3 D3 D2;H4 G4` | 206 | 211 | 81.45% | — |
| 106 | — | normal | 28 | 14 | `D5 D6;D3 D2` | 209 | 210 | 81.84% | — |
| 107 | Mercury | normal | 30 | 11 | `A4 B4 B5 A5 A4;B3` | 203 | 204 | 79.49% | — |
| 108 | Vine | hard | 24 | 15 | `F3 E3 E2;C3 D3 E3 E2` | 135 | 138 | 53.32% | — |
| 109 | — | normal | 35 | 7 | `F6 G7 F8 E7 F6;D4` | 202 | 194 | 77.34% | — |
| 110 | Mercury | normal | 35 | 10 | `F6 H6 H7 F7 F6;F6` | 207 | 215 | 82.42% | — |
| 111 | — | normal | 34 | 10 | `E5;E4 E5 F5` | 198 | 188 | 75.39% | — |
| 112 | Vine | normal | 28 | 11 | `G1 H1 H2 G2 G1;D3` | 200 | 210 | 80.08% | — |
| 113 | — | hard | 24 | 13 | `A5 B5;B5 C5` | 131 | 110 | 47.07% | — |
| 114 | Vine | normal | 27 | 15 | `C3 C2 D2 D3;E5` | 206 | 203 | 79.88% | — |
| 115 | — | normal | 27 | 12 | `A2 D2 D5 A5 A2;D4 D3 E3 F3 F4` | 207 | 209 | 81.25% | — |
| 116 | — | normal | 31 | 17 | `C4;D4` | 210 | 210 | 82.03% | — |
| 117 | — | normal | 24 | 7 | `B3;F1 G2 F3 E2 F1` | 200 | 195 | 77.15% | — |
| 118 | — | normal | 24 | 11 | `B4 B5;B5 B6 A6` | 200 | 188 | 75.78% | — |
| 119 | Vine | normal | 25 | 13 | `G2 F2 E2;B2 B3 C3 D3 D2` | 208 | 213 | 82.23% | — |
| 120 | Vine | normal | 36 | 15 | `B6 C6 C7;A3 F3 F4 A4 A3` | 203 | 206 | 79.88% | — |
| 121 | — | hard | 19 | 12 | `C5 D5 D6;D6 C6` | 130 | 134 | 51.56% | — |
| 122 | — | tutorial | 34 | 7 | `C3;F6 F5 G5` | 255 | 256 | 99.80% | — |
| 123 | — | normal | 28 | 11 | `C3 D3 D2;E5 E6 F6` | 212 | 210 | 82.42% | — |
| 124 | Mercury | normal | 34 | 14 | `B1;A5 D5 D8 A8 A5` | 201 | 194 | 77.15% | — |
| 125 | Vine | normal | 33 | 6 | `E5 F5 F4 G4;C4 C5` | 197 | 194 | 76.37% | — |
| 126 | — | hard | 16 | 9 | `B1 E1 E3 B3 B1;C3 B3 A3` | 133 | 139 | 53.13% | — |
| 127 | Vine | normal | 24 | 13 | `C1 D2 C3 B2 C1;D6` | 206 | 216 | 82.42% | — |
| 128 | — | normal | 24 | 10 | `A6 B6 B7 A7 A6;B7` | 196 | 201 | 77.54% | — |
| 129 | Mercury | normal | 24 | 11 | `D7 D6 E6 E5 E4;H2 H1 G1` | 197 | 205 | 78.52% | — |
| 130 | Vine | normal | 26 | 10 | `A3 E3 E5 A5 A3;E5 E4 D4` | 202 | 215 | 81.45% | — |
| 131 | Mercury | normal | 24 | 11 | `E5 F5 F6 E6 E5;D6 D5 C5` | 206 | 216 | 82.42% | — |
| 132 | Mercury | extraHard | 15 | 8 | `A7 A6 B6;C7 B7 B6` | 68 | 59 | 24.80% | — |
| 133 | — | normal | 25 | 9 | `E6 F7 E8 D7 E6;F3` | 199 | 212 | 80.27% | — |
| 134 | Vine | normal | 36 | 19 | `E6;C5` | 205 | 194 | 77.93% | — |
| 135 | — | normal | 24 | 13 | `E4;E6` | 198 | 203 | 78.32% | — |
| 136 | Vine | normal | 29 | 14 | `D1 E2 D3 C2 D1;D5 E6 D7 C6 D5` | 207 | 197 | 78.91% | — |
| 137 | — | normal | 24 | 3 | `C7 B7 B6 C6;E6 D6` | 194 | 211 | 79.10% | — |
| 138 | Vine | normal | 24 | 7 | `H8 G8 G7 F7;G3 H4 G5 F4 G3` | 203 | 210 | 80.66% | — |
| 139 | — | normal | 28 | 11 | `D3 C3;C4 D5 C6 B5 C4` | 201 | 222 | 82.62% | — |
| 140 | — | normal | 24 | 9 | `D2 E2 F2 F3 F4;C7` | 201 | 225 | 83.20% | — |
| 141 | — | hard | 22 | 11 | `C5 B5 B6 C6 D6 E6 E7;F4` | 131 | 140 | 52.93% | — |
| 142 | — | tutorial | 36 | 12 | `C3;E2` | 255 | 254 | 99.41% | — |
| 143 | Vine | normal | 32 | 11 | `C2 E2 E8 C8 C2;F6 E6 E5 D5` | 204 | 199 | 78.71% | — |
| 144 | Mercury | normal | 35 | 15 | `E4;F5 F6 E6 E7` | 209 | 215 | 82.81% | — |
| 145 | Vine | normal | 24 | 7 | `E6 E5 D5 D4 C4;A2` | 202 | 204 | 79.30% | — |
| 146 | Mercury | normal | 24 | 11 | `B2 B1 A1;B2 B1 A1` | 206 | 210 | 81.25% | — |
| 147 | Vine | normal | 29 | 16 | `A4 B4 B3 C3;B4` | 204 | 205 | 79.88% | — |
| 148 | Vine | hard | 22 | 13 | `F3 E3 D3 D4;D5` | 122 | 135 | 50.20% | — |
| 149 | — | normal | 26 | 12 | `C6 E6 E8 C8 C6;D3` | 205 | 212 | 81.45% | — |
| 150 | — | normal | 25 | 13 | `E7;G5 G4 F4 F3` | 206 | 216 | 82.42% | — |
| 151 | — | normal | 24 | 9 | `C5 D6 C7 B6 C5;D2` | 201 | 208 | 79.88% | — |
| 152 | Ink | normal | 29 | 6 | `A3 B3 B4;C3` | 207 | 201 | 79.69% | — |
| 153 | Ink | normal | 24 | 5 | `A4 A3 B3;C5 C4 B4` | 208 | 207 | 81.05% | — |
| 154 | — | normal | 29 | 18 | `C5 D6 C7 B6 C5;G6 G7 F7` | 208 | 216 | 82.81% | — |
| 155 | — | normal | 27 | 8 | `E4 B2;B7 B6 B5 C5` | 196 | 194 | 76.17% | — |
| 156 | — | normal | 24 | 6 | `G5 H6 G7 F6 G5;D2 D3 D4` | 203 | 197 | 78.13% | — |
| 157 | Ink | hard | 16 | 8 | `F5 G5 G6 F6 F5;D7 D2` | 136 | 126 | 51.17% | — |
| 158 | — | normal | 29 | 11 | `B6 C6 C5 C4;C4 D4 E4` | 198 | 194 | 76.56% | — |
| 159 | Ink | normal | 27 | 18 | `A5 B5 C5 C6 B6;D2 F2 F5 D5 D2` | 200 | 200 | 78.13% | — |
| 160 | Mercury | normal | 26 | 11 | `B1 G1 G4 B4 B1;B2 G2 G6 B6 B2` | 201 | 217 | 81.64% | — |
| 161 | — | normal | 24 | 13 | `C2 C3 C4 D4 D5;B2 B3 A3` | 201 | 198 | 77.93% | — |
| 162 | Ink | tutorial | 36 | 6 | `D4;G4` | 255 | 256 | 99.80% | — |
| 163 | Vine | hard | 22 | 8 | `E8 E7 E6 E5;B2 B3 C3 D3` | 121 | 110 | 45.12% | — |
| 164 | Ink | normal | 24 | 13 | `B5 C5 C7 B7 B5;B6 C6` | 206 | 205 | 80.27% | — |
| 165 | Vine | normal | 26 | 14 | `D4 D5 C5 C6;F5 E5 E4 E3 D3 D2` | 207 | 205 | 80.47% | — |
| 166 | — | normal | 36 | 17 | `G6;H2 H3 G3` | 199 | 192 | 76.37% | — |
| 167 | — | normal | 24 | 12 | `C1 F1 F6 C6 C1;E2 D2 D3` | 210 | 206 | 81.25% | — |
| 168 | Mercury | hard | 17 | 11 | `F7;B3 C3` | 128 | 131 | 50.59% | — |
| 169 | — | normal | 29 | 15 | `A3 C3 C6 A6 A3;C4` | 203 | 199 | 78.52% | — |
| 170 | — | normal | 27 | 11 | `D4 G3;B5 B4 B3 C3 D3` | 212 | 216 | 83.59% | — |
| 171 | Mercury | normal | 34 | 18 | `G2 H2 H3 G3 F3;E2 F2 F3` | 210 | 202 | 80.47% | — |
| 172 | — | normal | 24 | 11 | `D1 E2 D3 C2 D1;F7` | 214 | 208 | 82.42% | — |
| 173 | Ink | hard | 17 | 6 | `C2 D2 D1;E2 G4 E6 C4 E2` | 144 | 126 | 52.73% | — |
| 174 | Vine | normal | 36 | 18 | `E6 F6 F7 E7 E6;E4 D4 D3 D2` | 203 | 209 | 80.47% | — |
| 175 | — | normal | 30 | 11 | `D4;F5` | 209 | 200 | 79.88% | — |
| 176 | — | normal | 24 | 12 | `C5;C7` | 214 | 201 | 81.05% | — |
| 177 | — | normal | 24 | 7 | `E6 F6 F7 E7 E6;D4` | 204 | 214 | 81.64% | — |
| 178 | — | normal | 24 | 15 | `B4 C4 C5;F2 F3` | 211 | 208 | 81.84% | — |
| 179 | — | normal | 24 | 6 | `G1;D3 E4 D5 C4 D3` | 207 | 205 | 80.47% | — |
| 180 | Ink | normal | 36 | 12 | `F2 G3 F4 E3 F2;A5 A6 B6 B5` | 203 | 215 | 81.64% | — |
| 181 | Ink | hard | 23 | 8 | `B3 C3 C2 D3 E4;F4` | 122 | 138 | 50.78% | — |
| 182 | — | tutorial | 28 | 7 | `D4;G4` | 256 | 256 | 100.00% | — |
| 183 | — | normal | 25 | 11 | `G2 H2 H5 G5 G2;E2` | 199 | 197 | 77.34% | — |
| 184 | Mercury | normal | 30 | 12 | `D4 G4 G6 D6 D4;E3 E4 D4 D3` | 208 | 206 | 80.86% | — |
| 185 | Vine | normal | 36 | 17 | `F5 F4 F3 G3 G2;C6 C5 D5 E5 E6` | 198 | 206 | 78.91% | — |
| 186 | Mercury | normal | 32 | 11 | `A2 B2 B1;G3 H3 H6 G6 G3` | 204 | 203 | 79.49% | — |
| 187 | Ink | normal | 26 | 13 | `C2 E2 E4 C4 C2;F6` | 213 | 211 | 82.81% | — |
| 188 | Ink | hard | 17 | 5 | `C6 D6 D5 E5 E6;G3 F3 E3` | 135 | 140 | 53.71% | — |
| 189 | Vine | normal | 25 | 9 | `G6 G7 F7;D2 E2 F2 G2` | 199 | 198 | 77.54% | — |
| 190 | Vine | normal | 26 | 14 | `C4;G7 H7 H8 G8 G7` | 196 | 191 | 75.59% | — |
| 191 | — | normal | 29 | 13 | `E2 F2 F4 E4 E2;F5 G5 G4` | 207 | 214 | 82.23% | — |
| 192 | — | normal | 29 | 16 | `F3 E3 D3;D7 D6 D5` | 209 | 188 | 77.54% | — |
| 193 | Vine | normal | 31 | 13 | `B4;B5 B4 C4 D4` | 206 | 200 | 79.30% | — |
| 194 | — | hard | 18 | 10 | `B3 C4 D5 C5 D4 E5 F4 E4;H3` | 125 | 144 | 52.54% | — |
| 195 | Ink | normal | 27 | 7 | `C4;F2 H4 F6 D4 F2` | 200 | 205 | 79.10% | — |
| 196 | Vine | normal | 24 | 12 | `D7 E7 E8 D8 D7;G6 G7 G8` | 204 | 194 | 77.73% | — |
| 197 | — | normal | 28 | 9 | `F4 G4 G3;F2 H4 F6 D4 F2` | 210 | 205 | 81.05% | — |
| 198 | Vine | normal | 36 | 12 | `G7;D6 E6 E7 F7 F6` | 203 | 190 | 76.76% | — |
| 199 | — | normal | 29 | 15 | `C4 E4 E6 C6 C4;C2 B2 A2` | 199 | 203 | 78.52% | — |
| 200 | Vine | normal | 36 | 11 | `E1 E2 D2;B2 B3 A3 A4` | 198 | 210 | 79.69% | — |
| 201 | Mercury | hard | 19 | 12 | `B3 C3 D3 E3 F3 G3 G4 G5;G2` | 139 | 127 | 51.95% | — |
| 202 | — | normal | 28 | 10 | `F1 H3 F5 D3 F1;C4` | 210 | 213 | 82.62% | — |
| 203 | — | normal | 27 | 11 | `F1;F3 G3 G5 F5 F3` | 205 | 215 | 82.03% | — |
| 204 | — | normal | 28 | 8 | `D5;F2 E2 D2 D3 D4` | 205 | 199 | 78.91% | — |
| 205 | Vine | normal | 24 | 8 | `A1 C1 C4 A4 A1;D7` | 211 | 212 | 82.62% | — |
| 206 | — | normal | 24 | 4 | `B1 E1 E7 B7 B1;E3` | 200 | 210 | 80.08% | — |
| 207 | — | hard | 20 | 8 | `F5 F4 E4 E3;B2 C3 B4 A3 B2` | 127 | 139 | 51.95% | — |
| 208 | Vine | normal | 36 | 18 | `F6 E6 E5 E4;G4 F4 E4 D4` | 208 | 205 | 80.66% | — |
| 209 | Vine | normal | 31 | 14 | `C2 C3 D3;D3 D4 E4 F4 F5` | 208 | 215 | 82.62% | — |
| 210 | — | normal | 27 | 15 | `D2;B3 E3 E7 B7 B3` | 206 | 222 | 83.59% | — |
| 211 | — | normal | 35 | 12 | `B3;D2 F2 F6 D6 D2` | 200 | 207 | 79.49% | — |
| 212 | Flower | normal | 26 | 9 | `C5;E6` | 204 | 207 | 80.27% | — |
| 213 | Flower | hard | 16 | 9 | `B6 B5 C5 D5;G3 F3` | 129 | 115 | 47.66% | — |
| 214 | Ink | normal | 30 | 18 | `G4 G3 F3;B3 B4 C4 D4 E4` | 207 | 201 | 79.69% | — |
| 215 | Mercury | normal | 36 | 19 | `E4;D6 D7 C7 C6` | 215 | 215 | 83.98% | — |
| 216 | — | normal | 24 | 11 | `G5 F5 E5;D1 D2 E2` | 210 | 201 | 80.27% | — |
| 217 | Flower | normal | 25 | 11 | `C4;B5 F5 F8 B8 B5` | 205 | 197 | 78.52% | — |
| 218 | Vine | normal | 31 | 13 | `D4;D7` | 209 | 216 | 83.01% | — |
| 219 | Vine | normal | 28 | 9 | `B1 F1 F6 B6 B1;C3` | 203 | 206 | 79.88% | — |
| 220 | Ink | normal | 34 | 14 | `B4 B3 B2;E4` | 200 | 205 | 79.10% | — |
| 221 | Mercury | hard | 24 | 11 | `D1 F1 F3 D3 D1;E6` | 127 | 119 | 48.05% | — |
| 222 | — | normal | 24 | 13 | `B6;C5 C4 B4 B3 A3` | 210 | 209 | 81.84% | — |
| 223 | Vine | normal | 35 | 7 | `B4 B3 B2;G2 H3 G4 F3 G2` | 205 | 215 | 82.03% | — |
| 224 | Mercury | normal | 29 | 11 | `C4;D3` | 207 | 200 | 79.49% | — |
| 225 | Flower | normal | 25 | 16 | `E4;C3 D4 C5 B4 C3` | 203 | 194 | 77.54% | — |
| 226 | Flower | hard | 16 | 5 | `D6 C6 C5;G6 H7 G8 F7 G6` | 125 | 136 | 50.98% | — |
| 227 | Mercury | normal | 28 | 14 | `D1 E1 E2 D2 D1;C2 C3 C4 D4` | 203 | 210 | 80.66% | — |
| 228 | Ink | normal | 24 | 11 | `B3 C3 C2 C1;D1 F1 F8 D8 D1` | 206 | 207 | 80.66% | — |
| 229 | — | normal | 30 | 10 | `G2 H3 G4 F3 G2;E4` | 210 | 203 | 80.66% | — |
| 230 | — | normal | 24 | 9 | `B5 E5 E7 B7 B5;E5 D5 C5` | 203 | 210 | 80.66% | — |
| 231 | — | normal | 29 | 12 | `E4;E5 E4 F4 F3` | 205 | 212 | 81.45% | — |
| 232 | Flower | normal | 33 | 7 | `D2 C2 C1;G3 H3 H5 G5 G3` | 210 | 220 | 83.98% | — |
| 233 | Mercury | normal | 31 | 11 | `G4;D6 F6 F8 D8 D6` | 211 | 220 | 84.18% | — |
| 234 | Vine | normal | 36 | 13 | `F5 E5 E4;E8 D8 C8 C7 C6 C5 D5 E5` | 206 | 195 | 78.32% | — |
| 235 | Ink | normal | 36 | 20 | `B2 B2;E5` | 207 | 204 | 80.27% | — |
| 236 | Ink | normal | 36 | 13 | `E4 F4 F5;F6` | 200 | 190 | 76.17% | — |
| 237 | Mercury | hard | 18 | 12 | `E3;C2` | 128 | 109 | 46.29% | — |
| 238 | Vine | normal | 28 | 10 | `F3;D4` | 210 | 209 | 81.84% | — |
| 239 | Ink | normal | 28 | 8 | `F5 G6 F7 E6 F5;D2 G2 G3 D3 D2` | 209 | 213 | 82.42% | — |
| 240 | Flower | normal | 28 | 7 | `C6 D7 C8 B7 C6;F2` | 205 | 222 | 83.40% | — |
| 241 | Mercury | normal | 33 | 15 | `B4 C4 D4 E4 F4;C4 D4 D8 C8 C4` | 210 | 211 | 82.23% | — |
| 242 | Mercury | normal | 26 | 15 | `B4 C4;D5` | 205 | 205 | 80.08% | — |
| 243 | Vine | hard | 24 | 5 | `H4 G4 F4;D5` | 133 | 120 | 49.41% | — |
| 244 | Vine | normal | 36 | 15 | `D1 C1 C2 C3 B3;C6` | 210 | 208 | 81.64% | — |
| 245 | Mercury | normal | 31 | 17 | `G2 H2 H5 G5 G2;F1 E1 D1 D2 D3` | 209 | 198 | 79.49% | — |
| 246 | — | normal | 24 | 16 | `A3 H3 H5 A5 A3;E7 D7 C7 C6` | 206 | 206 | 80.47% | — |
| 247 | Ink | normal | 30 | 14 | `C5 D5 D4;D6 D5 D4` | 198 | 200 | 77.73% | — |
| 248 | Mercury | hard | 21 | 10 | `C5 D5 D6 D7;B2 B3 B4 B5` | 128 | 130 | 50.39% | — |
| 249 | — | normal | 25 | 11 | `C6 C5 D5;E7 E6 E5 E4 E3` | 200 | 204 | 78.91% | — |
| 250 | Flower | normal | 36 | 14 | `D7 F7 F8 D8 D7;C4 C3 D3 D4` | 199 | 208 | 79.49% | — |
| 251 | Vine | normal | 28 | 10 | `E4;C8 C7 D7 E7 F7 F6` | 206 | 209 | 81.05% | — |
| 252 | Ink | normal | 30 | 10 | `F5;C5 F5 F6 C6 C5` | 198 | 200 | 77.73% | — |
| 253 | Vine | normal | 36 | 10 | `E5;G5` | 209 | 214 | 82.62% | — |
| 254 | — | hard | 24 | 14 | `F3 H3 H4 F4 F3;B4` | 122 | 116 | 46.48% | — |
| 255 | — | normal | 25 | 9 | `D4;A5 A4 B4 B5` | 212 | 218 | 83.98% | — |
| 256 | Ink | normal | 24 | 8 | `C4;C4 F4 F7 C7 C4` | 204 | 210 | 80.86% | — |
| 257 | Mercury | normal | 30 | 11 | `D4 E4 E3 D3 C3 C4;C1 C2 D2` | 205 | 205 | 80.08% | — |
| 258 | — | normal | 32 | 18 | `B2 C2 D2 E2;E5 D5 D4` | 211 | 213 | 82.81% | — |
| 259 | Ink | normal | 28 | 12 | `F4;C4` | 205 | 203 | 79.69% | — |
| 260 | Mercury | normal | 29 | 6 | `D4 F6 D8 B6 D4;D5 E6 D7 C6 D5` | 204 | 208 | 80.47% | — |
