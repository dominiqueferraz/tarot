# Level notes

See the [campaign implementation checklist](campaign-checklist.md) for open verification work.

Every level, shipped or planned, uses the same entry. Each chapter has one file. [The Fool](00-the-fool.md) · [The Magician](01-the-magician.md) · [The Popess](02-the-popess.md) · [The Empress](03-the-empress.md) · [The Emperor](04-the-emperor.md) · [The Pope](05-the-pope.md) · [The Lovers](06-the-lovers.md) · [The Chariot](07-the-chariot.md) · [Justice](08-justice.md) · [The Hermit](09-the-hermit.md) · [Wheel of Fortune](10-wheel-of-fortune.md) · [Strength](11-strength.md) · [Later chapter sheets](../campaign.md#chapter-sheets)

## Companion playtests

The [scheduled levels](../campaign.md#companion-goals) use the companion settings in the element catalog. Deals started before the escape update keep their original objectives, positions, budgets and escape rules until the next attempt. The [companion checks](../../test/companion_test.dart) exercise escorts, escape and restore on live draws. Older chapter tables describe their own versions. Use [stochastic validation](../product-requirements.md#level-validation) and the [version 96 tutorial checks](campaign-checklist.md#tutorials--version-96) for the revised deals. Stored gestures are interaction fixtures only.

### Earlier companion checks

These historical results predate reserve-only placement. They show both spending and saving an opening trump. The counts give the moves to win.

| Deal | Opening trump | Used | Saved | First use |
|---|---|---:|---:|---|
| 040 | Fool | 18 | 21 | F7 on move 3 |
| 058 | Fool | 17 | 24 | A6 on move 6 |
| 064 | Fool | 19 | 23 | C8 on move 6 |
| 064 | Magician | 19 | 23 | F7 on move 13 |
| 070 | Magician | 22 | 17 | G5 on move 5 |
| 070 | Popess | 22 | 17 | B5 on move 3 |
| 084 | Popess | 14 | 21 | A3 on move 3 |
| 089 | Magician | 15 | 23 | G1 on move 4 |
| 100 | Empress | 17 | 18 | D5 on move 12 |
| 108 | Fool | 17 | 18 | F6 on move 5 |
| 108 | Popess | 17 | 18 | D4 on move 3 |
| 118 | Emperor | 14 | 20 | E4 on move 3 |
| 118 | Magician | 14 | 20 | B5 on move 10 |
| 128 | Magician | 16 | 16 | F6 on move 5 |
| 134 | Popess | 20 | 24 | F2 on move 6 |
| 139 | Fool | 17 | 19 | F2 on move 3 |
| 139 | Popess | 17 | 19 | E3 on move 2 |
| 142 | Fool | 19 | 16 | D7 on move 13 |
| 155 | Magician | 16 | 21 | G5 on move 5 |
| 158 | Empress | 17 | 10 | D2 on move 1 |
| 158 | Lovers | 10 | 17 | C4 A4 on move 1 |
| 168 | Fool | 18 | 15 | A5 on move 7 |
| 174 | Chariot | 13 | 24 | H6 on move 8 |
| 178 | Chariot | 8 | 12 | D3 on move 2 |
| 188 | Magician | 15 | 16 | F6 on move 13 |
| 194 | Chariot | 18 | 17 | H3 on move 2 |
| 194 | Magician | 18 | 17 | A3 on move 4 |
| 198 | Justice | 15 | 27 | E7 on move 6 |
| 198 | Popess | 15 | 27 | G7 on move 3 |

Run `dart test/blind_difficulty.dart --check` to measure the campaign. The two groups of 256 average players carry practice and pace through the campaign. By the December 30 owner correction, consider animal moves throughout play. Compare them with other moves using the [visible route and urgency estimates](../product-requirements.md#blind-player-coverage). If it finds no other move, it checks for a visible escort route again. The loss report counts an unfinished animal separately. The [campaign audit](#playable-campaign-calibration) includes [escapes](../mechanics.md#companion-goals). These simulations do not measure human success rates.

| Deal | First wins | Holdout wins | Clear rate |
|---|---:|---:|---:|
| 003 | 254 | 254 | 99.22% |
| 009 | 255 | 254 | 99.41% |
| 017 | 141 | 124 | 51.76% |
| 022 | 213 | 197 | 80.08% |
| 026 | 195 | 190 | 75.20% |
| 033 | 207 | 205 | 80.47% |
| 040 | 211 | 204 | 81.05% |
| 047 | 198 | 203 | 78.32% |
| 052 | 193 | 196 | 75.98% |
| 058 | 209 | 206 | 81.05% |
| 064 | 206 | 213 | 81.84% |
| 070 | 198 | 201 | 77.93% |
| 077 | 205 | 198 | 78.71% |
| 084 | 216 | 206 | 82.42% |
| 089 | 217 | 198 | 81.05% |
| 100 | 211 | 214 | 83.01% |
| 103 | 203 | 194 | 77.54% |
| 108 | 218 | 215 | 84.57% |
| 113 | 216 | 206 | 82.42% |
| 118 | 199 | 198 | 77.54% |
| 122 | 204 | 204 | 79.69% |
| 128 | 201 | 197 | 77.73% |
| 134 | 207 | 205 | 80.47% |
| 139 | 199 | 219 | 81.64% |
| 142 | 204 | 197 | 78.32% |
| 148 | 208 | 205 | 80.66% |
| 155 | 213 | 205 | 81.64% |
| 158 | 204 | 213 | 81.45% |
| 162 | 214 | 199 | 80.66% |
| 168 | 209 | 224 | 84.57% |
| 174 | 212 | 220 | 84.38% |
| 178 | 216 | 205 | 82.23% |
| 182 | 212 | 210 | 82.42% |
| 188 | 211 | 212 | 82.62% |
| 194 | 197 | 202 | 77.93% |
| 198 | 203 | 189 | 76.56% |

The [moth journeys](09-the-hermit.md#replay-checks), [squirrel journeys](10-wheel-of-fortune.md#replay-checks) and [lion journeys](11-strength.md#replay-checks) extend these checks through 260. See the first-attempt counts for [the Hermit](09-the-hermit.md#first-attempts) and [Wheel of Fortune](10-wheel-of-fortune.md#first-attempts).

## Where things live

The app reads the current [catalog](../../assets/puzzles/elements.json). The optional `tuning` object holds the lesson hint, compulsory supply, early follow-up odds, pace floors and recovery settings. Test only the live catalog. Follow [save compatibility](../mechanics.md#moves-lives-and-progress) for version checks.

| Information | Home |
|---|---|
| Board, supply, goals, moves, guide | [Element campaign](../../assets/puzzles/elements.json) |
| Titles, goals, hints | [Locale files](../../lib/l10n/) |
| Current routes | [Element deals](../../test/element_replays.dart) and [escorts](../../test/companion_replays.dart) |
| What the level is for | The chapter file here |
| Rules | [Mechanics](../mechanics.md) and [trumps](../trumps.md) |

The catalog owns the board data. Each chapter’s **Playable deals** table is a snapshot labelled with its board version. Check the tier, parsed grid dimensions, move limit, objectives and compulsory move count against that version of the catalog. Exclude optional suggestions from the move count. Use the notes to explain the decisions a level asks the player to make. Keep older routes and results under their original version.

## Sound effects and haptics

**For every level.** Existing mechanics carry their feedback into any deal. Use the shared [campaign audio rules](../product-requirements.md#campaign-audio) and [haptic rules](../product-requirements.md#one-scene-one-puzzle-state). Keep sound IDs and vibration settings out of the puzzle catalog.

1. Check that the level falls within a [campaign music range](../../lib/campaign/cascade_audio.dart). A missing range also disables board sounds during play. When extending the campaign, map the new levels to a loop and key and extend the [catalog audio test](../../test/campaign_audio_test.dart).
2. Follow the lesson, suggestion or reference clear. Identify the committed move, the outcome and the wave or landing that causes it. The [audio replay](../../integration_test/campaign_audio_test.dart) checks the opening vine cut on 092, the Bell on 129, the Rite after Tin at E4 on 135 and the reflected Seven at G1 on 197. Expect a reflection and a surviving Mirror. A trace ending on the glass should shatter it instead.
3. Try a hold and a cancellation. Neither should trigger the resolution cue. Replay with reduced motion, with effects muted and with haptics disabled separately. Record the route and any device coverage gaps with the [level validation evidence](../product-requirements.md#level-validation).

**For a new approved interaction.** Decide which outcomes need distinct feedback, which can reuse an existing cue and which stay silent. Document the decision in the product requirements. Implement it once for every level that can produce the event.

| Event | Where to implement it |
|---|---|
| Accepted move or trump | Choose the opening sound in [ElementAudio.stroke](../../lib/fool/element_audio.dart). |
| Obstacle, element or repeat | Read the [resolved wave](../../lib/fool/element_cascade.dart) and its pre-hit board in `_detail`. Use the actual result, including blocked shots and surviving pieces. Register the sound in `_accents` and test its priority against competing hits. |
| Fall, spread or companion | Use the settlement or spread helpers or `CompanionSounds` in [element_audio.dart](../../lib/fool/element_audio.dart). Deliver the cue at the corresponding stage in [ElementPage](../../lib/fool/element_page.dart). |
| New sound or impact | Add a unique `BoardSound` in [cascade_audio.dart](../../lib/campaign/cascade_audio.dart), synthesize it in [effect_synth.dart](../../lib/campaign/effect_synth.dart) and choose its strength in [BoardFeedback](../../lib/fool/shape_feedback.dart). Use the existing move, wave or event callback so the haptics switch works with audio muted. |

**Regression checks.** Add a replay assertion for the intended cue and a case where it must be absent. If a board changes, confirm the test move still produces the required outcome. Check the selected accent in both normal and reduced motion, one impact per hit wave and cancellation of queued pulses. Run the relevant checks alongside the level tests.

```sh
bin/flutter analyze
bin/test test/campaign_audio_test.dart
bin/test test/element_haptics_ui_test.dart
```

For playback changes, run `bin/test integration_test/campaign_audio_test.dart --flavor 'Tarot Squared' -d <device-id>` on a separate test iPhone simulator. Omit the flavor on Android. Verify vibration strength and feel on physical hardware.

## Mechanic rotation

The [six-obstacle study](obstacle-proposal.md) is historical. The [registry](mechanics.csv) lists every playable obstacle and element. Every deal has one definition, including its animal where scheduled. Incompatible runs reset to 001.

The [mechanic schedule](mechanics.csv) and [rank limits](ranks.csv) feed the [authoring tool](../../bin/mechanic_rotation.py). The [plan](mechanic-plan.csv) records the selected set before goals. The [rotation test](../../test/mechanic_rotation_test.dart) compares every row with the actual opening and supply, including active companions. Its `build/mechanic-rotation.csv` also lists the changes and objectives.

The live catalog has 260 deals. The deterministic checks use the playable opening and supply for each deal, including all 48 with animals. Count each scoring family and companion once. Numbered cards, trumps, slides and blank variants add no objective.

The planner checks [starting quantities](../mechanics.md#campaign-goals) before drawing mechanics. After assigning counts and placing obstacles, run `python3 bin/mechanic_rotation.py --check-goals assets/puzzles/elements.json` or supply a complete candidate catalog. The check uses the game’s parser and pace adjustments. Review the offending level and earlier levels together. Change obstacle placements and counts together, then repeat the check before sampling difficulty. The plan audit and simulation tools use the same check.

Run `python3 -m bin.goal_combinations` to compare each plan with earlier deals. The [rebalance review](goal-review-122-rebalance.csv) and the earlier main reviews for [122](goal-review-122.csv) and [123](goal-review-123.csv) are historical evidence. The [version 130 review](campaign-checklist.md#introductions--version-130) covers all 260 combinations and the 65 introductions. Compare quantities with [version 120](goal-review-120.csv) using the `goals_changed` column. The first columns record the current plan and combination review. See the [campaign checklist](campaign-checklist.md) for the player model, independent sample and remaining gaps. The [version 119 audit](goal-review-119.csv) retains the [version 118](goal-review-118.csv) goal selection history through `authored_trumps`, including `goals_changed` for that rebalance. The `numbered` column records planned construction. The comparison holds dimensions, family count, planned aids, variants, companions and compulsory appearances fixed. Version 119 refreshes the winning examples and records the baseline before the blind-player loss review. See the [revised simulation](campaign-checklist.md#blind-player-after-the-loss-review) for the later comparison. Each candidate is an unordered set of eligible families. Counts precede placement and route checks. For each deal, the five columns starting with `replay_key` show a winning replay key, turn, gesture, number of resolution waves and counters advanced. Replay keys identify stored paths. For each path check the counters against their remaining quotas before play. Prefer the stroke advancing the most distinct counters and use wave count to break ties. A single wave can advance several counters. The tray count includes companion arrivals and suit goals. The phase separates the opening ramp, introductions and ordinary deals. The last eight columns report two groups of 256 simulated players, as in the [version 114 audit](goal-review-114.csv). The `confirmed` flag requires both confidence intervals to miss the target on the same side. Changing a quota, a suit, a companion or a trump does not make a new family combination. See [campaign goals](../mechanics.md#campaign-goals) for the suit fallback.

On December 30 the owner replaced per-mechanic high and low limits with variety across the playable campaign. Use the existing variety tests on the goal families alone. At least 90% of adjacent deals should change the combination. Across all full 20-deal windows, average at least 4,115 distinct sets per 241 windows (about 17.08 per window). Include onboarding in the comparisons. Version 130 changes sets on 236 of 259 transitions and totals 4,213 distinct sets across 241 windows (17.48 per window). The earlier core comparison including numbered supply remains a separate check. If a proposed set repeats one of the previous 19, the planner tries replacing one optional family with the highest-scoring legal alternative that makes the set new. Preserve required families, urgent returns and numbered supply.

The [former bounds](rotation-baseline.csv) and [review of all 30 differences](rotation-review-113.csv) are historical evidence. The three candidate adjustments were never applied. No historical extrema constrain new plans.

### Level contents and play

Run `python3 -m bin.mechanic_balance --plan` to check goal variety and rolling availability from the plan and catalog alone. Read `build/mechanic-offers.csv` alongside the opening and refill checks in `test/mechanic_rotation_test.dart` and `test/rank_supply_test.dart`. A planned variant means a fixed opening appearance. Every unlocked blank can also fall on a numbered board. A refill cannot satisfy a missing planned opening. Run `dart test/card_arrivals.dart 16` for actual arrivals in `build/card-arrivals.csv`, counting opening stock, incoming pieces, direct fills and other creations separately.

Run `bin/test test/campaign_routes_test.dart` to replay the recorded solutions and losses. Use the separate simulation below to review player choices. A player can win without using every offered mechanic. The reference route does not prescribe a free move.

### Sustained use

Run `bin/test test/element_play_calibration_test.dart` or `dart test/blind_difficulty.dart --check --choices`. The [campaign simulation](../../test/blind_calibration.dart) samples 128 average players from the calibration cohorts. The [usage tracker](../../test/mechanic_usage.dart) counts a family at most once per attempt after compulsory steps. It records accepted traces, fills, taps, outlines and mixed fire, resolved hits including cascades, ranks built or fired, companion leads, Ink removed and falls through a slide outlet. A hit can involve several families. A blank filled by a shape or blast counts the rank it creates and a matching stamp. Only a manual fill counts as the make action. The [balance audit](../../bin/mechanic_balance.py) reads those counts from `build/element-use.csv` and writes `build/mechanic-balance.csv` with one row per measured entity per level from debut. Individual ranks remain in the raw observations for diagnosis only. Their appearance and use have no level targets.

* Sum the per-deal [rates](mechanics.csv) from debut through the current level. Divide each per-20 target by 20 before adding it. Use the chapter fraction below for companions. Actual use adds the fraction of attempts using the entity on each level. Track the share of all attempts that both used it and won separately. A rank can fall on any board from its debut. Count the planned numbered family separately for authored cards and blank construction. An action’s line starts when it unlocks. Availability of an action does not guarantee a legal stroke on every opening.
* Report offer and use percentages over the trailing 20 deals from debut, including partial windows. Sum each included deal’s target for comparison. On December 29 the owner confirmed four companion encounters per chapter. Both rates follow the [companion schedule](../campaign.md#companion-goals), four divided by the chapter length on each eligible deal. The registry gives the 20-deal chapter rate.
* On December 30 the owner requested equal representation as goal families unlock. Use the same nominal appearance rate of three per 20 for each family. This fits 25 families alongside numbered supply and companions. Cap target uses at the available appearances. Required lessons, board dimensions and practice bounds affect the feasible share. [Contaminants and spreaders](../mechanics.md#companion-goals) have separate limits. Mercury, Ink, Vines and Flowers require the full board.
* Compare each rolling offer percentage with `pool_target_pct`. For each deal, hold its core slot count, companions, trumps and required supply fixed. Enumerate feasible sets from mechanics revealed by that deal. Respect lessons, return deadlines, first-25 limits, board size, element and obstacle coverage, animal restrictions and [contaminant and spreader limits](../mechanics.md#companion-goals). Weight sets by the product of the included mechanics’ odds (rate divided by one minus rate). Fit the odds for each obstacle across its first 25 boards to stay within its practice bounds, redistributing the other slots among feasible sets. For a partial practice period reserve only what cannot wait for the remaining deals. The planner fits completed history only. The retrospective report uses all available observations in each practice period. A compulsory appearance counts as one in both the actual and expected totals. A physically impossible choice contributes zero expected offers. A card variant can use its share of numbered boards only when numbered cards are present. Slides keep their independent rate outside required practice.
* `offer_delta` measures actual appearances minus expected appearances in the window. Use its direction and magnitude to inform selection alongside the recent combinations. The minimum practice and use checks remain independent.
* On December 29 the owner confirmed that [mixed traces](../mechanics.md) are a shared action once unlocked. The `spark` event records player choices from 026 without a separate rotation slot or use quota. Its rolling use percentage still includes every deal from debut.
* A surplus cannot excuse a later drought. For each measure the gap is the previous gap plus this level’s target minus actual, floored at zero. Review a gap exceeding the smaller of two deals and three quarters of the 20-level target. `offer more` points to the plan. `improve use` points to the board. Check the supporting and winning routes before increasing a quota.
* On December 29 the owner rejected the 001–220 exemption. Fail the campaign audit at the first excess appearance or use gap for each entity from debut, even if later deals catch up. Carry the shortfall through every chapter and catalog revision. The [20-level return rule](../product-requirements.md#practice-and-rotation) also applies continuously.
* The planner measures each appearance shortfall from debut. A mechanic takes priority if another missed opportunity would exceed its permitted gap. For a shared slot, also reserve time for the other competing mechanics, using the larger group for members of both. Rank urgent requests by the fraction of their permitted gap already due. Otherwise the planner caps accrued demand at 1.5 appearances and scales it by the target frequency. Before a return becomes urgent, subtract 0.25 per excess appearance or add 0.25 per missing appearance across the previous 19 deals, up to one point either way. Subtract 0.5 for an immediate repeat or add 0.25 for a mechanic absent from the last four deals. Break close calls with less than 0.1 of seeded variation. Required lessons take precedence. The current core rates reserve 85 of the nominal 100 slots per 20 levels before Strength, 88 with Zinc and 91 with elastic bands. Variants and ranks do not each consume another core slot.
* Arcana have no appearance or use targets. Count only each introduction in the plan. Subsequent use depends on the [reserve](../mechanics.md#arcana-reserve). The [reserve tests](../../test/arcana_reserve_test.dart) verify acquisition for all pool sizes through 22 using synthetic slots beyond the implemented cards. Spending frequency has no bearing on the [award probability](../mechanics.md#arcana-reserve).

### Spreader eligibility review · version 107

On December 29 the owner authorized reviewing each changed bound after making spreaders mutually exclusive. The [review](rotation-review-107.csv) records the limiting window, version 105 bound, offer counts and revised bound. The intermediate column uses the Bell plan before correcting 199, 200 and 203 and scores it under the new eligibility rule. It isolates the change to expected shares. That plan cannot be played because it pairs Ink and Gilding on 200.

* In 24 of the 25 windows the number of offers is unchanged from 106. Each deviation shifted by less than 0.06 of one offer beyond its old bound. Excluding Gilding from sets with Ink or Vines changes the expected share of every alternative in those slots. Changes in the number of free slots and compulsory practice also affect later windows. Retain these placements.
* On 214–233 the approved Bell on 223 replaced a Mirror. The two remaining Mirrors on 216 and 227 meet the two-per-20 target. Replacing Mirrors with Gilding on 199 makes 216 compulsory to reach six Mirrors in the first 25 deals. This raises its expected contribution from about 0.17 to 1.00. Across the window the model now expects 3.31854. Keep the six practice appearances and both Bell returns.
* Update those 25 sides across 21 mechanics only. Preserve every other bound, the five-decimal comparison, all difficulty bands and all minimums for offers and uses. Check the full plan and a further 100 planner draws, including companions and competing growth requests.

### Distribution evidence

| Core mechanics and variants, all windows since debut | Minimum | Maximum | Mean absolute |
|---|---:|---:|---:|
| Rolling deviations (minimum, maximum, mean absolute) | -5.1380 | 5.9453 | 1.2554 |

These figures measure appearances, including partial windows. Across the 241 full windows of 20 deals, players encounter an average of 17.48 distinct core combinations. The mix changes on 236 of 259 transitions, counting elements, obstacles and floor goals separately from cards, companions, trumps and variants. The regression test recomputes all three from the plan. Review any change to the distribution alongside the separately scheduled companions, ranks and use checks.

The table tracks returning mechanics and the largest remaining differences. Each comparison uses the same levels in both versions. The estimated shares reflect the supply and slots in that version. Keep fractional expectations for review without rounding them into quotas.

| Mechanic | Levels | 104 offers | 104 expected | 130 offers | 130 expected |
|---|---|---:|---:|---:|---:|
| scroll | 025–044 | 7 | 9.10 | 11 | 11.37 |
| stone | 064–083 | 8 | 9.02 | 12 | 14.45 |
| salt | 064–083 | 9 | 9.84 | 15 | 14.99 |
| mercury | 070–089 | 7 | 3.21 | 11 | 8.46 |
| scroll | 063–082 | 2 | 4.55 | 14 | 14.62 |
| copper | 077–090 | 3 | 4.68 | 13 | 9.99 |
| sulfur | 100–119 | 9 | 8.73 | 13 | 11.05 |
| silver | 150–169 | 6 | 2.91 | 8 | 7.07 |
| numbered | 158–177 | 13 | 17.13 | 15 | 19.33 |
| numbered | 175–194 | 14 | 17.91 | 15 | 19.40 |
| numbered | 192–211 | 14 | 17.66 | 15 | 19.01 |
| mercury | 196–215 | 5 | 1.69 | 3 | 2.33 |

### Version 134 offers

From 025 the 54 introductions have three goals each. The remaining 182 deals have 36 trays of four, 64 of five, 55 of six and 27 of seven. The planner fills the largest cumulative deficit against the [target mix](../product-requirements.md#practice-and-rotation) across chapter boundaries. Companion arrivals count once. Numbered cards and authored trumps carry no goal.

On 027, 028, 030–032 and 035–037 the fourth goal is a suit. Adding another obstacle to any of those boards would exceed a practice limit with the other boards in place. Scrolls occupy 14 of their first 25 boards, Gilding eight and Stone eight. The audit lists combinations at the authored family count. Check the additional family separately against all reserved practice appearances before using a suit.

| Mechanic | First | Boards | Since debut | On 101–260 | Longest absence |
|---|---:|---:|---:|---:|---:|
| Companion | 003 | 48 | 18.6% | 32 | 10 |
| Sliders | 004 | 75 | 29.2% | 47 | 6 |
| Numbered cards | 005 | 228 | 89.1% | 138 | 2 |
| Salt | 011 | 130 | 52.0% | 56 | 10 |
| Scroll | 013 | 99 | 39.9% | 40 | 12 |
| Fool | 019 | 1 | 0.4% | 0 | 241 |
| Gilding | 021 | 59 | 24.6% | 26 | 12 |
| Sulfur | 026 | 125 | 53.2% | 62 | 10 |
| Stone | 029 | 73 | 31.5% | 36 | 12 |
| Stamped blanks | 039 | 49 | 22.1% | 32 | 12 |
| Magician | 045 | 1 | 0.5% | 0 | 215 |
| Mercury | 052 | 59 | 28.2% | 34 | 11 |
| Shutter | 057 | 63 | 30.9% | 44 | 10 |
| Cracked blanks | 062 | 48 | 24.1% | 38 | 12 |
| Popess | 070 | 1 | 0.5% | 0 | 190 |
| Canal | 072 | 34 | 18.0% | 28 | 13 |
| Copper | 077 | 87 | 47.3% | 67 | 6 |
| Press blanks | 082 | 45 | 25.1% | 39 | 11 |
| Vines | 092 | 34 | 20.1% | 31 | 9 |
| Empress | 095 | 1 | 0.6% | 0 | 165 |
| Iron | 102 | 44 | 27.7% | 44 | 9 |
| Emperor | 115 | 1 | 0.7% | 1 | 145 |
| Tin | 122 | 67 | 48.2% | 67 | 6 |
| Bell | 129 | 35 | 26.5% | 35 | 11 |
| Pope | 135 | 1 | 0.8% | 1 | 125 |
| Silver | 142 | 44 | 37.0% | 44 | 10 |
| Ink | 152 | 21 | 19.3% | 21 | 11 |
| Lovers | 155 | 1 | 0.9% | 1 | 105 |
| Lead | 162 | 18 | 18.2% | 18 | 9 |
| Shield | 169 | 20 | 21.7% | 20 | 11 |
| Chariot | 175 | 1 | 1.2% | 1 | 85 |
| Gold | 182 | 20 | 25.3% | 20 | 9 |
| Mirror | 192 | 16 | 23.2% | 16 | 10 |
| Justice | 195 | 1 | 1.5% | 1 | 65 |
| Phosphorus | 202 | 20 | 33.9% | 20 | 8 |
| Flower | 212 | 14 | 28.6% | 14 | 8 |
| Hermit | 215 | 1 | 2.2% | 1 | 45 |
| Antimony | 222 | 14 | 35.9% | 14 | 7 |
| Cogwheel | 229 | 9 | 28.1% | 9 | 13 |
| Wheel of Fortune | 235 | 1 | 3.8% | 1 | 25 |
| Zinc | 242 | 10 | 52.6% | 10 | 3 |
| Elastic | 249 | 4 | 33.3% | 4 | 6 |
| Strength | 255 | 1 | 16.7% | 1 | 5 |

### Keeping elements in play

The following examples come from the previous rotation study. For current placements consult the [board plan](mechanic-plan.csv).

The [rolling check](../../test/mechanic_rotation_test.dart) follows each element from its debut across chapter boundaries. The [authoring tool](../../bin/mechanic_rotation.py) reserves an element after 19 consecutive absences and also reserves numbered cards when required. The previous plan left Tin out of 157–178 and 180–203, Silver out of 184–209 and Gold out of 198–220. The revised deals keep the same objectives and introduce no new mechanics.

| Level | Change | Use in the three-star clear |
|---|---|---|
| 170 | Replace ice with Tin and shorten the limit from 24 to 21. | The Emperor at F4 triggers Tin on the first move. |
| 199 | Replace the rooted Cups at B4 and G4 with Tin and Silver. Raise the limit from 16 to 18. | The opening Wands diamond reaches both metals. Silver reflects back to Tin in the same wave. |
| 212 | Replace the Sword at E2 with Gold. Keep the 24-move limit. | The fifth move splits the ingot into two nuggets. A separate win saves the Hermit. |

The [reference clear checks](../../test/mechanic_rotation_test.dart) verify that the returning metals react during wins. All three revised boards also passed the English touch replay on the Tarot Duo Tests iOS simulator with reduced motion, including the preview, goal feedback, win and return to the path.

The change to 170 also affected later campaign pace. Level 174 keeps its opening, goals and limit with a revised refill pool. Deals saved before the rotation change retain their previous layout, budget and pool until restart.

The [choice report](../../test/blind_metrics.dart) counts each gesture family once per attempt and excludes compulsory steps. Across 128 simulated average players per deal, mixed fire appeared in 13,553 attempts across 131 levels and diamonds in 6,709 attempts across 205 levels. Players traced Phosphorus alone in 822 attempts across 10 boards. Indirect hits from other gestures do not count as traces. These figures describe simulated choices.

## Playable campaign calibration

### Comparing two builds

Run `python3 bin/compare_campaign.py /path/to/baseline > build/paired.csv` from the candidate checkout after package setup in both trees. Use `--dart` for a specific Dart executable. By default 16 players per cohort attempt every level in order on each build. Both runs use the same decision and refill seeds. The command checks the draws, carries each player's own progress and reports failures to finish as unpaired. The optional `--pairs` count applies to each cohort.

Read `lost` and `gained` separately. The same net change can hide many reversals. Compare unfinished goals on new losses with the changes to the board and the mechanics it shares. A shift in starting pace can come from earlier results. Equal pace does not guarantee identical paths, practice or supplies after play begins. The comparison includes changes to the blind player in each checkout. Keep that model fixed when isolating a rule change.

Use the small paired run for diagnosis. Keep the full target, rotation, usage and reachability checks for every affected level. Test a candidate on fresh cohorts before accepting a retune. Compare the [human playtest evidence](campaign-checklist.md) on the same board version before changing the player model.

Run `bin/test test/element_play_calibration_test.dart` to generate `build/element-targets.csv`. Each row reports the target group, authored tier and cap, the two groups’ wins, the combined first-attempt percentage, the direction of any miss and whether both groups confirm it. It also gives the median paid moves among wins, two- and three-star wins, wins in four moves or fewer and unfinished goals across losses. One loss can leave several counters unfinished. Use [the strict check](../product-requirements.md#level-validation) for promotion. The test also requires every combined point estimate to be in range. The standalone checker reports statistically confirmed misses separately.

### Diagnosing a difficulty miss

Compare the saved reference and candidate with the [paired campaign check](campaign-checklist.md#diagnosing-changes). Inspect attempts that lost twice even when the net win change is zero. Check the remaining goals against the timing of supply and the position of obstacles. For example, on 092 a pair of Vines near the top edge cost more moves to reach after the lesson than the same pair next to its rectangle. On 250, setting both element intervals to one left no variation on the first fall.

Test one cause at a time with the same player history and draws. Compare a budget change within the tier, a smaller goal that still requires refills, or an opening with a shorter path to the obstacle. Check the opening cover priority, unassisted first fall, guide, alternate gestures and mechanic plan before accepting a layout. Recheck the combined campaign because players carry practice and pace to later deals. Report the two cohort results and any smaller deviations from the band separately. Keep human attempts grouped by catalog revision and prior exposure.

### Refill timing

Version 143 applies [adaptive shape rolls](../mechanics.md#independent-shape-rolls) and [local recovery](../mechanics.md#stranded-targets) across 011–260. Keep 001–010 onboarding, authored objectives, move limits and openings unchanged. See [combined checks](campaign-checklist.md#local-recovery--version-143) before relying on earlier difficulty results.

Run `dart test/goal_supply.dart` to write `build/goal-supply.csv`. The audit checks the starting quantities, then follows four fixed seeds at every pace, including support and retries. It counts each eligible goal separately, tracks fresh arrivals through intermediate waves and records the first cycle with enough total supply. After each wave, the credited pieces plus those still present give a lower bound on supply, including pieces transformed in place. A significant refill brings at least three fresh pieces. A zero means the quota was available before the first significant refill. Compare the opening and quota columns to distinguish opening stock from small arrivals. A blank means the threshold was never observed. The finished move is independent of the supply cycle. See the [refill rule](../mechanics.md#playable-fool-prologue) and [campaign checks](campaign-checklist.md).

### Direct hits and spreading boards · 001–260

See the [version 96 tutorial checks](campaign-checklist.md#tutorials--version-96). For the previous campaign see the [version 95 calibration](spreading-boards.md#stochastic-campaign--version-95) and [all 260 results](refills-95.csv). The earlier tables describe different draws. Review the [open campaign checks](campaign-checklist.md) before accepting difficulty tags.

### Earlier Strength calibration · 001–260

The [two cohorts](../../test/element_play_calibration_test.dart) cleared 101,795 of 133,120 simulated first attempts (76.47%). All 260 levels met their difficulty bands. The first 240 matched the 94,324 wins from the free-opening revision. For the new deals, see [Strength’s results by level](11-strength.md#first-attempts).

All 128 average players in the choice sample used Zinc on 242 and 243 and traced the band on 246 and 247. On 256, 125 players traced the band and 101 of those won. All 128 cut vines on 243, 249, 253 and 259. The Shield at B6 on 241 drew hits from 86 players, 76 of whom won. All 128 hit the Shield at E4 on 256.

The extension from 221 passes the sustained practice checks. At 260 the full history flags appearance gaps for companions, stone, Mercury, Shields, cracked blanks, presses, Tin, Silver, Mirrors and Gold. Stamped blanks and Threes have use gaps.

The separate [skill study](../../test/pace_targets.dart) followed 64 players per profile from seed 240000 with up to three attempts per deal. Players carried practice and pace between deals. Beginners stopped at 030. The tier columns count first attempts at all starting paces. Each retry column counts only players who reached that attempt.

| Profile | Tutorial | Normal | Hard | Extra Hard | First retry wins / attempts | Second retry wins / attempts |
|---|---:|---:|---:|---:|---:|---:|
| Beginner | 99.69% | 75.24% | 45.31% | — | 185 / 279 | 51 / 94 |
| Casual | 99.13% | 76.02% | 47.40% | 19.01% | 2,775 / 4,469 | 843 / 1,694 |
| Average | 99.36% | 79.77% | 47.85% | 23.57% | 2,561 / 3,949 | 720 / 1,388 |
| Experienced | 99.94% | 85.15% | 59.83% | 27.21% | 2,422 / 3,049 | 376 / 627 |
| Expert | 100.00% | 93.88% | 83.20% | 47.92% | 1,161 / 1,430 | 188 / 269 |

Casual players fell just below the Extra Hard band. Experienced players exceeded the Normal and Hard bands, and experts exceeded all three non-tutorial bands. The per-level acceptance check uses the two larger groups of average players. The skill differences need human playtests.

### Free openings and wave effects · 001–240

Board versions 74 and 75 apply [free-play refills](../mechanics.md) from the first optional stroke. The hidden hint on 095 is gone. Earlier saves keep their previous supply and interaction rules until restart. The [campaign checks](../../test/campaign_consistency_test.dart) cover Echo on 138 and 200, the two effects on 208 and the surviving crystal beside Ink on 239. The [Bell checks](../../test/bell_test.dart) also cover a second hit from Tin.

On 071 the Salt stock rose from two to three and the limit fell from 35 moves to 27. On 142 the Salt refill interval fell from three to two. The Salt goal on 151 fell from eight to six. The limits on 166 and 171 rose from 29 to 33 and from 26 to 32 respectively. The refill pools changed on 077, 096, 131, 136, 146, 152, 164, 210, 214, 223, 230 and 231.

The two groups of 256 simulated players won 94,324 of 122,880 first attempts. All 240 combined rates fell within their target bands. The separate choice sample recorded winning cuts on all 44 vine deals. The [move-order replays](../../test/element_move_orders_test.dart) found a winning alternative on all 3,069 free reference turns and a pair of interchangeable scoring strokes on every deal. The chapter tables give the results by deal. Human difficulty remains unmeasured.

The [Flutter touch replay](../../test/element_board_ui_test.dart) cleared 001–240 in English with the engraved deck at 393 × 852 logical pixels using Android platform settings. The [layout checks](../../test/board_ui_test.dart) exercised all three languages at six viewport settings. The [audio checks](../../test/campaign_audio_test.dart) verified the events emitted during play. This pass did not measure speaker output or physical vibration.

### Campaign vines · 081–238

Board versions 72 and 73 put [vines](../mechanics.md#playable-orchard) on all 44 former fence deals, including 11 companion journeys. Earlier saves keep their original boards until restart. Root Nursery (081) teaches the cut and the rectangle in two strokes. Espalier Wall (082) lets players choose between scoring Wands and stopping growth.

The [goal replays](../../test/obstacle_goals_test.dart) track each trapped card until the board is clear. Pear Bench (085) starts at six and goes to seven, six, five, two and zero. The Pewter Cup (125) starts at seven and goes to eight, nine, six, four, one and zero. Neither goal can be cleared on the first move. Ink remains the obstacle goal on 154 and 164.

All 240 deals met their individual bands with 94,437 wins from 122,880 simulated first attempts. In the separate sample of 128 average players, each deal with vines recorded winning cuts. Every win on 085 and 125 counted the mechanic once. The [move-order checks](../../test/element_move_orders_test.dart) found a winning alternative on every free reference turn of the 44 deals, a pair of scoring strokes playable in either order and two possible goal orders per deal. Human difficulty remains unmeasured.

The [iPhone replay](../../integration_test/orchard_vines_test.dart) rejected a covered trace on 082 without spending a move, then grew four branches to seven. It cleared all 44 deals with the engraved deck. The [goal replay](../../integration_test/obstacle_goals_test.dart) followed all four counters from preview to victory on iPhone and Android. The [audio replay](../../integration_test/campaign_audio_test.dart) confirmed that holding or cancelling B5–B6 was silent and that committing the cut played the release sound.

### Earlier growing obstacle goals · 085, 125, 154 and 164

Board versions 70 and 71 add [live obstacle counters](../mechanics.md#playable-fool-prologue) on four deals. Existing saves keep their old goals and supplies until restart. [Pear Bench](03-the-empress.md) opens with six rails and [The Pewter Cup](05-the-pope.md) with seven. [The Beacon](06-the-lovers.md) starts with four stained squares and [The Iron Grille](07-the-chariot.md) with five.

The [reference routes](../../test/element_replays.dart) on 085 take eight moves whether the Magician transforms A4 immediately or stays in reserve. On 125 the Magician at E3 on turn one gives a nine-move clear. Spending the Popess there on turn five or keeping both trumps takes twelve. On 164 the Popess at G3 on turn five gives an eight-move clear against ten on the route that saves her. The losing routes on 125 and 154 meet every other goal with one rail or one stain left.

All 240 deals met their difficulty bands with 94,385 wins from 122,880 simulated first attempts. In the separate mechanic-use sample, every win on the four deals credited the obstacle once. The [move-order audit](../../test/element_move_orders_test.dart) found a winning alternative at each free decision on all four deals. On 164 this held for both the seven-move and nine-move routes. The latter also allowed G3–H3 and C4–D4 in either order on turn seven.

The [touch replay](../../integration_test/obstacle_goals_test.dart) cleared all four deals in English with the engraved deck on an iPhone 17e simulator and the Shared Tablet API 37 Android emulator. It checked the preview, moves, counters, victory and return to the path. The [rules and audio checks](../../test/obstacle_goals_test.dart) cover growth, removal, saved counts above the opening, silent fence growth, rail breaks and both Ink cues. Flutter checks held, cancelled and released the first reference stroke on each deal with ordinary settings, reduced motion, muted effects and disabled haptics in separate runs. Only the release changed the counter and triggered resolution feedback. Physical vibration strength remains untested.

### Earlier orchard fences · 001–240

The [fence](../mechanics.md#playable-orchard) replaces roots on the same 44 deals in board versions 68 and 69. That revision kept the existing goals. On 200, the only opening rail is G4–G5 so the Bell starts with an open approach from E5. Pear Bench (085) allows 27 moves, up from 24. The squirrel journey on The Hollow Shaft (234) allows 36, up from 33. Its base deal still allows 32.

The new refill pools cover 083, 085, 110, 114, 120, 125, 132, 135, 143, 145, 157, 185, 186, 192, 193, 195, 198, 205, 208, 226, 234 and 238. Existing deals keep their previous boards and supplies until restart.

All 240 deals met their individual difficulty bands in 94,377 wins from 122,880 simulated first attempts. The [move-order audit](../../test/element_move_orders_test.dart) found winning alternatives at each free decision on all 44 deals. On Lamp Oil (165), the reference clear finishes Copper first. The [Salt-first route](../../test/element_replays.dart) reverses the order in 18 moves.

The fence touch replay cleared all 44 deals in English with the engraved deck on the Tarot UI Tests iPhone simulator. The [Bell replay](../../integration_test/bell_campaign_test.dart) checked 200 again with the final rail. On both that simulator and the Shared Tablet API 37 Android emulator, the [Clay Mould replay](05-the-pope.md) verified a naturally enclosed Wand, a blocked crossing and release on the next clear.

On 081, the [iPhone audio replay](../../integration_test/campaign_audio_test.dart) held and cancelled B5–B6 in silence, then released the same trace to hear the rail break. The [cascade check](../../test/element_orchard_rules_test.dart) puts the break on the second wave. Growth on 082 leaves the break cue silent. The [haptic checks](../../test/element_board_ui_test.dart) verify a medium impact in Flutter. Physical vibration strength remains untested.

### Bell and Echo

The [Bell replay](../../integration_test/bell_campaign_test.dart) cleared all 15 deals on a background iPhone 17e simulator. It used the English Scenic board with engraved cards and reduced motion, enabling animation for the first pulse. The replay at Android phone dimensions in Flutter checked the cascade frames. Both covered the path preview, board gestures, progress, win and return to the path. The [widget checks](../../test/bell_ui_test.dart) cover the hint, remaining marks and accessible labels in English, Portuguese and Spanish. The [rules tests](../../test/bell_test.dart) cover overlapping hits, the final pulse, goal selection, random fallback and deterministic resume. Earlier saves keep their original boards until restart.

The [audio replay](../../integration_test/campaign_audio_test.dart) on the same simulator held D6–E6–E5–E4, cancelled it and repeated the gesture. Only release on the Bell started the ring. The [campaign audio checks](../../test/campaign_audio_test.dart) compare every hit wave with its cue, including later hits and the reduced-motion accent. The [impact tests](../../test/element_board_ui_test.dart) check medium feedback and disabled haptics. Physical vibration strength remains unverified.

Seven deals include the Bell from 136 through 160, followed by eight through 240. On 137, 138, 149, 169, 179, 190 and 209 the [directional checks](../../test/mechanic_rotation_test.dart) also break the Shield. On 159, 229 and 237 the Bell takes the Shield’s place.

Before fences, the two groups of 256 simulated players won 94,465 of 122,880 first attempts. All 240 levels met their individual bands. On 179, increasing the Coin goal from 68 to 74 kept the 24-move budget and brought the clear rate to 80.86%. On 190, raising the limit from 21 to 23 moves brought the rate from 37.70% to 52.73%. In the 128-player choice sample, every player rang the Bell on 136 and 137. At 240 its appearance gap was 0.3 and its use gap was 0.3. Human first-attempt rates remain unknown.

### Shields and Mirrors

Before the Bell revision, the [replay checks](../../test/mechanic_rotation_test.dart) cleared all 56 Shield boards and all eight Mirror boards with the obstacles broken. The two sets overlap at 212. The chapter tables give paid moves, losses and winning alternatives. On the [directional routes](../../test/element_replays.dart), the table shows which move broke each obstacle, including indirect hits. Companion boards use their [first live win](../../test/companion_replays.dart).

The two groups of 256 simulated average players won 94,454 of 122,880 attempts. All 240 deals met their own bands. Earlier results carry into later deals. On 188 the live magpie limit fell from 33 to 32 moves after 436 wins in 512 attempts. At 226, Salt remained on all 135 losses at 29 moves. Allowing 31 moves raised wins from 377 to 395 of 512. In-progress saves retain their old layouts, supplies and limits until restart.

The English engraved touch replay passed on the Tarot Duo Tests iOS simulator for 056 and 176 and at Android phone dimensions in Flutter for all 63 obstacle deals. Coverage includes the path preview, gestures, goal feedback, win and return to the path. The [lesson checks](../../test/directional_obstacle_ui_test.dart) cover English, Brazilian Portuguese and Spanish.

| Deal | Move and obstacle | Moves to win |
|---|---|---:|
| 056 | 1. A5 → Shield B5 | 6 |
| 057 | 3. B3 → Shield B5 | 16 |
| 062 | 1. E1 → Shield D1 | 12 |
| 063 | 1. E5 → Shield E3 | 12 |
| 065 | 1. C5 → Shield C6 | 12 |
| 072 | 1. C4 → Shield D4 | 21 |
| 075 | 1. F4 → Shield F3 | 8 |
| 078 | 1. D5 → Shield D6 | 11 |
| 082 | 1. C2 → Shield C3 | 15 |
| 085 | 1. A3 → Shield B3 | 14 |
| 088 | 1. E7 → Shield C7 | 3 |
| 089 | 1. E5 → Shield G5 | 17 |
| 099 | 1. A2 → Shield A3 | 15 |
| 106 | 1. A1 → Shield G1 | 15 |
| 108 | 1. D4 → Shield G4 | 18 |
| 110 | 1. E2 → Shield D2 | 15 |
| 112 | 1. B6 → Shield C6 | 15 |
| 114 | 1. E5 → Shield D5 | 13 |
| 117 | 1. B3 → Shield B4 | 8 |
| 120 | 1. B2 → Shield H2 | 6 |
| 124 | 2. D2 G5 D8 A5 D2 → Shield D3 | 6 |
| 129 | 1. C6 → Shield C7 | 5 |
| 133 | 7. F4 → Shield F5 | 8 |
| 137 | 1. C1 → Shield C3 | 8 |
| 138 | 1. H5 → Shield F5 | 10 |
| 144 | 1. E4 → Shield F4 | 11 |
| 148 | 1. H3 → Shield E3 | 11 |
| 149 | 1. D1 → Shield G1 | 6 |
| 152 | 2. E5 → Shield E4 | 12 |
| 153 | 1. A1 → Shield A4 | 9 |
| 154 | 4. G2 → Shield F2 | 9 |
| 157 | 1. B2 → Shield G2 | 14 |
| 159 | 1. B4 → Shield B3 | 9 |
| 160 | 1. D8 → Shield F8 | 15 |
| 167 | 1. G5 → Shield F5 | 9 |
| 168 | 1. F7 → Shield G7 | 19 |
| 169 | 1. A3 → Shield B3 | 14 |
| 172 | 1. G3 → Shield H3 | 13 |
| 173 | 1. E3 → Shield E4 | 9 |
| 176 | 8. E6 F6 F5 G5 G6 H6 → Mirror H6 | 12 |
| 177 | 3. E1 E2 E3 E4 F4 F5 G5 → Mirror G5 | 6 |
| 179 | 4. H3 → Shield A3 | 5 |
| 182 | 2. G4 → Shield G7 | 4 |
| 187 | 1. G5 G6 F6 F5 → Mirror F5 | 7 |
| 188 | 1. C3 → Shield H3 | 15 |
| 190 | 1. F1 → Shield C1 | 12 |
| 192 | 1. E3 F3 F2 → Mirror F2 | 16 |
| 197 | 1. F4 G4 G3 → Mirror G3 | 13 |
| 199 | 1. G1 H1 H2 → Mirror H2 | 11 |
| 202 | 2. E5 → Shield B5 | 12 |
| 203 | 1. F1 → Shield E1 | 15 |
| 204 | 1. D5 → Shield G5 | 12 |
| 208 | 1. G4 → Shield A4 | 15 |
| 209 | 1. B3 → Shield E3 | 11 |
| 211 | 4. F5 → Shield D5 | 16 |
| 212 | 1. D2 → Shield C2, 2. B6 C6 D6 → Mirror D6 | 8 |
| 213 | 1. B2 → Shield B3 | 9 |
| 222 | 7. D5 → Shield F3 | 10 |
| 225 | 1. E4 → Shield A4 | 6 |
| 229 | 1. E4 → Shield E7 | 11 |
| 231 | 3. F4 E4 D4 → Mirror D4 | 20 |
| 233 | 1. G4 → Shield G6 | 9 |
| 237 | 2. E3 → Shield G3 | 10 |

The [rotation audit](../../test/element_play_calibration_test.dart) passed the extension checks from 221. At 240, the full history still shows gaps in appearances for companions, Salt, Mercury, cracked blanks, presses, Tin, Silver, Mirrors and Gold, and gaps in use for stamps and Threes.

### Earlier Wheel of Fortune · 001–240

All 240 boards met their individual bands. The two groups of 256 simulated average players won 94,526 of 122,880 attempts. The [chapter evidence](10-wheel-of-fortune.md#first-attempts) gives the 20 new deals separately, including the four squirrel journeys. All extension checks pass from 221. Over the full campaign, the offer gaps at 240 cover companions, numbered cards and their ranks, Salt, Mercury, cracked blanks, presses, Tin, Silver, Shields and Gold. Stamped blanks still have a use gap.

The [directional obstacle replay](../../integration_test/directional_obstacles_test.dart) cleared the 15 obstacle deals plus 178, 182, 183, 201 and 234 on an iPhone simulator and an Android tablet emulator. Each obstacle broke on a winning route. In the 128-player choice sample, 104 players broke the Shield at 176 and 88 of them won. At 206, 80 broke the Cogwheel and 63 of them won. Both obstacles appeared six times in their first 25 levels. The [rotation tests](../../test/mechanic_rotation_test.dart) check their spacing, introductions, independent practice and winning routes.

The ram deal at 113 now keeps the base quota of three Fours. The triangular hatches at 223, 225, 228, 233 and 236 now have playable feeders. At 233 the revised opening yielded 472 wins in 512 attempts at 35 moves and 437 at 29. The 27-move deal yielded 427 wins (83.40%). Saves from before the revision keep their original boards, quotas and limits until restart.

English Scenic touch replays cleared 101–120 and 221–240 on the Tarot iPad Tests simulator and the Medium Phone API 37 Android emulator, including the preview, objective counters and return to the path. The iPad run also opened the Empress lesson on 113.

The move limits fell from 28 to 27 at 183 and from 18 to 17 at 199. They rose from 24 to 26 at 227 and from 27 to 31 at 231. The Shield and Cogwheel lessons use Twos, and the Gold lesson opens without the Magician. The Shield lesson now asks for three Salt in 31 moves. The Cogwheel lesson allows 25 moves.

The campaign simulation carries recent gestures into later deals. After the new demonstrations, the foal journey at 178 now asks for four Salt in 35 moves. The limits at 207 and 234 rose to 32 and 33 moves. The Cups targets fell to 22 on 199 and 31 on 239. The moth journey at 201 now asks for 42 Wands. Saves from before these changes retain the prior layouts and limits until restart.

### Companion openings · 001–220

The [schedule](../campaign.md#companion-goals) keeps the puppy at 003. In the nine following chapters the animal arrives first, the guided mechanic follows and the third board offers independent practice. The 32 revised deals include later adjustments to move limits, goals and refill pools. Existing saves keep their deals until restart.

All 220 deals finished within their target bands across two groups of 256 simulated players per deal. They won 87,066 of 112,640 attempts (77.30%). The chapter tables give the two groups’ win counts. The move-order checks found a winning alternative on every free reference turn. English iPad replays covered all nine openings through practice, including the preview, gestures, win and return to the path. The final adjustments on 079, 109, 113, 124, 141, 165, 194 and 201 also passed on device.

### One hit per wave and element rotation · 001–220

The [shared hit rule](../mechanics.md#playable-fool-prologue) changes how Salt survives mixed fire, how far Tin and Silver reach and how the later metals respond. We replayed the full campaign because earlier results affect pace. The reaction update adjusted 127 deals. Of those, 70 changed a board, objective, budget or supply setting and 94 changed refill pools. These groups overlap. At 051 the Coin at B6 demonstrates Mercury spread. On 202, 209, 216 and 217 the tile above each affected triangular slide now provides a landing.

The English, Spanish and Portuguese lessons and help now share the [reaction rules](../mechanics.md#playable-fool-prologue). The [save checks](../../test/resume_deal_test.dart) cover the transition to the new boards. The [order checks](../../test/element_move_orders_test.dart) found a winning alternative at all 3,016 free decisions on the reference clears.

The most frequent outstanding goals on losses were Salt (9,473 attempts), Wands (2,695) and Fours (2,640). An attempt can leave several goals unfinished. The chapter tables give results for each live level. All 220 combined rates met their bands. During tuning we compared candidate pools on the first group and reran both groups to identify remaining misses. The second group was checked repeatedly, so these are regression results. Human difficulty remains unverified.

| Group | Deals | Wins | Attempts | Clear rate |
|---|---:|---:|---:|---:|
| Tutorial | 27 | 13,769 | 13,824 | 99.60% |
| Normal | 164 | 67,145 | 83,968 | 79.96% |
| Hard | 19 | 4,867 | 9,728 | 50.03% |
| Extra Hard | 10 | 1,246 | 5,120 | 24.34% |

The [touch replay](../../test/element_board_ui_test.dart) covered level previews, strokes, wins and returns to the path at 393 × 852 with Android gestures and reduced motion. The mixed fire and Mercury lessons also ran on the iOS test simulator. The later pool adjustments affect sampled refills. The touch replay uses the saved routes. No physical device run was performed.

### Local Salt hits · 001–220

With [local Salt hits](../mechanics.md) on the first 200 boards before Gold, 66 levels missed their target bands. The Crossing dropped to 87.70%, the Four lesson at 023 to 61.33% and Compositors’ Gallery to 11.13%. We adjusted 63 levels and replayed both groups from 001 because results affect later pace.

* At 011 the guide collects five grains. The goal fell from 15 to 13 and refill stock rose from eight to ten. At 023 the opening Four leaves six of nine grains to collect, with eight in stock and 36 moves in total.
* At 017 the puppy route needs five grains. The expert simulation missed three stars at Blazing in 15,000 attempts. A [13-move route](../../test/campaign_pace_test.dart) verifies that three stars remain possible at Blazing and Master.
* At 022 the revised refill seed brought fresh follow-up squares inside the campaign limit. Six refill grains and 33 moves keep the puppy deal inside the Normal band.
* At 049 the Three at B4 can now break C3 on its own. E5 still needs two hits. At 061 the Sulfur goal fell from four to three and the refill pool changed. At 124 the standard budget rose from 21 to 23 and Master from 16 to 18.
* With Gold in place, 186 cleared in 349 of 512 attempts. Every loss left Salt unfinished. Increasing the refill stock from four to five and spacing out Salt draws raised the clear rate to 83.40% without changing the Ten or either ingot.
* The five [Hermit deals with Salt goals](09-the-hermit.md#replay-checks) met their targets on the existing boards. The revised paths account for individual hits.

The two groups of 256 simulated average players recorded 43,421 and 43,534 wins with companions active. All 220 levels met their bands. Of 112,640 first attempts, 86,955 cleared (77.20%) and 31,015 earned three stars.

| Target | Levels | Wins | Clear rate |
|---|---:|---:|---:|
| Tutorial | 27 | 13,762 | 99.55% |
| Normal | 164 | 67,059 | 79.86% |
| Hard | 19 | 4,812 | 49.47% |
| Extra Hard | 10 | 1,322 | 25.82% |

### Gold · 181–200

The [campaign audit](../../test/blind_difficulty.dart) recorded 39,854 and 39,904 wins in two groups of 256 simulated average players, or 77.89% across 102,400 attempts. The [Justice replays](08-justice.md#replay-checks) include the results for each deal. Gold appears on four of the twenty boards since its debut. All four require a numbered supply.

### The lighthouse · 001–220

The two groups recorded 43,677 and 43,742 wins across the full campaign. All 220 levels met their individual first-attempt targets. The [Hermit results](09-the-hermit.md#first-attempts) list the 20 new boards separately.

| Target | Levels | Wins | Clear rate |
|---|---:|---:|---:|
| Tutorial | 27 | 13,774 | 99.64% |
| Normal | 164 | 67,575 | 80.48% |
| Hard | 19 | 4,808 | 49.42% |
| Extra Hard | 10 | 1,262 | 24.65% |

### Opening refills · 001–200

The [opening refill change](#follow-up-squares) increased the supply of follow-up squares on 001–010. We ran both groups through the whole campaign because earlier wins affect later pace. On 013 the average players cleared 381 of 512 first attempts. Salt was unfinished in 104 of the 131 losses. One extra move raised the result to 398 of 512 (77.73%). Deals saved before this revision keep the 35-move budget until restart.

On 031, four of the six losses fell short on Fours and three fell short on stone. Expanding the pool from 12 to 16 refill seeds kept the lesson and quotas intact. The result rose from 506 to 508 clears in 512 attempts. This two-win difference is within sampling noise.

The [campaign audit](../../test/blind_difficulty.dart) recorded 39,841 and 39,828 wins in two groups of 256 simulated average players with companions active. All 200 levels met their first-attempt targets. Together the groups cleared 79,669 of 102,400 deals (77.80%).

| Target | Levels | Wins | Clear rate |
|---|---:|---:|---:|
| Tutorial | 26 | 13,262 | 99.62% |
| Normal | 148 | 61,002 | 80.50% |
| Hard | 17 | 4,292 | 49.31% |
| Extra Hard | 9 | 1,113 | 24.15% |

The [skill study](../../test/pace_targets.dart) used 64 players per profile starting at seed 240000 and included all starting paces. Beginners stopped at 030. Tier percentages cover first attempts. The last column combines the first and second retries.

| Profile | Tutorial | Normal | Hard | Extra Hard | Retry wins / attempts |
|---|---:|---:|---:|---:|---:|
| Beginner | 99.58% | 77.16% | 41.41% | — | 239 / 353 |
| Casual | 99.52% | 76.50% | 50.37% | 21.88% | 2,644 / 4,421 |
| Average | 99.64% | 80.55% | 51.19% | 23.09% | 2,361 / 3,781 |
| Experienced | 99.94% | 84.23% | 61.03% | 16.67% | 2,192 / 2,905 |

In this smaller sample, beginners fell below the Hard band. Experienced players exceeded the Hard band and fell below the Extra Hard band. Check these groups in playtests. The per-board acceptance check uses the larger average-player study above.

### Slides and blank variants · 001–200

The [touch harness](../../test/element_touch_replay.dart) replayed all 200 final deals in groups of twenty at 393 × 852 logical pixels with English labels and the engraved deck. Each check entered from the path, opened the preview, played the clear, verified progress and returned to the path. The first group used the full cascade timing checks. The other groups exercised the gestures without inspecting intermediate cascade frames. The iPad simulator check covered the Tribunal launch painting at 196. The [panorama tests](../../test/chapter_panorama_test.dart) checked both gameplay orientations and the five preview baselines.

The [rotation checks](../../test/mechanic_rotation_test.dart) replay winning fills of every special blank type on boards without a rank objective. For example, 045 offers a stamp with Wands and Sulfur goals, 072 offers a cracked blank with Sulfur and Cups, and 107 offers a press with Cups and Swords. The [shape availability check](../../test/shape_availability_test.dart) samples four consecutive experienced-player seeds in each cohort, keeping the 2–8% range for fresh squares after a square on Normal boards from 011 onward.

Across 200 levels, the first group won 39,850 attempts and the holdout group won 39,829. Together they cleared 79,679 of 102,400 attempts (77.81%). Both groups used 256 simulated players with companions active. Every level met its own first-attempt target. The [chapter notes](#where-things-live) show the affected openings and winning routes.

| Target | Levels | Wins | Clear rate |
|---|---:|---:|---:|
| Tutorial | 26 | 13,254 | 99.56% |
| Normal | 148 | 60,986 | 80.48% |
| Hard | 17 | 4,325 | 49.69% |
| Extra Hard | 9 | 1,114 | 24.18% |

The slide at 005 follows the first example at 004. At 019 and 031 the refill choices stay the same in a different order. On 165, raising Salt from nine to ten brought the clear rate from 85.16% to 77.34%.

After replacing rank goals on 20 boards with special blanks, we replayed the campaign to account for practice carried into later deals. We added one Sword to the target at 088, cut one move each at 097, 104, 144, 154, 159, 175 and 199, and cut two moves at 200. At 129 the 32 refill seeds include two with verified three-star routes. The simulated clear rate there moved from 30.66% to 25.20%.

### Mechanics before objectives · 001–200

The first and holdout groups won 79,915 of 102,400 simulated attempts (78.04%). Every level met its own band. The two groups each used 256 attempts per level with companions active. The 200 move-order checks found winning alternatives on every reference turn in free play. The 393 × 852 English engraved touch replay covered 001–200 in sections. The dedicated iPad simulator also opened 194 with the magpie.

On 129 the first layout met the overall target but made three stars too difficult. The revised opening exposes more Copper and Sulfur. On 188, moving the nest to E3 and opening a Coin route from G3 gave the magpie a choice of direct and delayed arrivals. On 194 both trumps now leave the Lead lanes free. Saved versions through 42 keep their previous deal until retry.

### Earlier equal rotation · 001–200

The two groups won 79,471 of 102,400 simulated first attempts (77.61%), previously 78,810 (76.96%). All 200 levels fell within their individual target bands. This audit predates the Gold lesson. The magpie still debuts at 182. See the [companion results](#companion-playtests).

The engraved English campaign replay passed at 393 × 852 logical pixels with Android styling. Before the Gold lesson, after tuning the last chapter, we replayed 181–200 again at those dimensions. We also checked the opening of 116 on the iPad simulator. This pass did not cover physical devices.

Before this rotation, the English engraved app replay cleared 101–180 on the iPad simulator, including each preview, the winning gestures, progress and return to the path. The [touch harness](../../test/element_touch_replay.dart) used reduced motion and skipped individual cascade frame inspections. This pass did not cover Android. All 200 levels passed the [move-order checks](../../test/element_move_orders_test.dart). A saved deal retains its former board and budget through the current attempt.

### Element pair cooldown · 001–180

With the [refill rule](../mechanics.md) in effect, 60 deals needed adjustments to their allowances, goals, companion settings or refill seeds. Level 023 uses twelve refill seeds. Its two guided strokes leave five Salt and two Fours to collect. Deals already in progress keep their original rules and targets until the next attempt.

The two groups of 256 simulated players won 71,070 of 92,160 first attempts (77.12%). All 180 deals fell within their target bands. Clear rates were 99.58% for tutorials, 79.09% for Normal, 50.95% for Hard and 24.26% for Extra Hard.

A separate check tracked 32 average players through the campaign. In 5,103 of 5,760 attempts at least one refill supplied two matching neighbours together. No attempt had consecutive paid moves with a refill completing a pair, even when counting matches with surviving pieces and intermediate falls. These figures describe simulated play.

In a separate recovery sample, 32 average players used decision seeds 0–15 and 10000–10015 with campaign pace and fresh refill draws. They won 3,493 of the 4,532 attempts in which they noticed a scoring stroke and chose a move without visible goal progress. Across eight draws per level with 32 players each, the [variation check](../../test/blind_variants.dart) measured 76.79% clears on authored deals, 76.34% with refill changes and 76.46% with setup changes.

The [pace tests](../../test/campaign_pace_test.dart) verified three-star clears at Skilled, Blazing and Master. The [order audit](../../test/element_move_orders_test.dart) found a winning alternative at each free decision on the reference routes. Before integration with the revised slides, the [phone widget replay](../../test/element_board_ui_test.dart) covered all 180 levels with English engraved cards at Android phone dimensions, with a separate rerun of 023 on its twelve-seed pool. The [iOS simulator replay](../../integration_test/element_campaign_test.dart) passed all 19 checks including the paths through 050. After integration, the phone widget replay covered 004, 007, 013, 014, 019, 021, 023, 029, 031, 036, 163 and 173.

### Earlier harbour road · 001–180

The two groups of 256 simulated players won 72,470 of 92,160 (78.63%) first attempts across the campaign and 8,130 of 10,240 (79.39%) in the [Chariot chapter](07-the-chariot.md#replay-evidence). Every deal fell within its band. After correcting Advance to move Lead over occupied cells, levels 172 and 177 exceeded the Normal target range. Shortening those deals brought them back into range.

The [pace tests](../../test/campaign_pace_test.dart) verify a three-star expert clear on each of the 180 deals at Skilled, Blazing and Master. The [order audit](../../test/element_move_orders_test.dart) checks both orders of a scoring pair and a winning alternative at each free decision on the reference line.

The [skill study](../../test/pace_targets.dart) followed 128 simulated players per profile from seed 240000, including all starting paces. Beginners stopped at 030. The four tier columns show first-attempt wins. The last column pools wins and attempts across tiers for retries 1–3, each available only after a loss.

| Profile | Compulsory lesson | Normal | Hard | Extra Hard | Retry wins / attempts |
| --- | ---: | ---: | ---: | ---: | ---: |
| Beginner | 99.32% | 79.39% | 44.14% | — | 484 / 721 |
| Casual | 99.22% | 77.15% | 45.81% | 19.88% | 5,099 / 9,013 |
| Average | 99.67% | 81.03% | 50.45% | 24.57% | 4,473 / 7,454 |
| Experienced | 99.94% | 83.22% | 54.07% | 25.78% | 4,357 / 5,867 |

Beginner Hard and Casual Extra Hard fell below their bands. Both warrant attention in playtests.

In a subset of 2,560 Chariot first attempts (the first 64 average players in each group), 536 lost and 352, 312 and 1,360 earned one, two and three stars respectively. One of the 2,024 wins took four or fewer paid moves (0.05%). On 1,793 attempts a player spent a free-choice turn without advancing a quota despite considering a move that would have advanced one. Players still won 1,391 of those attempts (77.58%).

### Earlier shared first-attempt targets · 001–160 · 24 December 2026

The [pace tests](../../test/campaign_pace_test.dart) verify three-star routes for all 160 boards at Skilled, Blazing and Master, and all 13 boards eligible for Supported. Each seed selects both the expert player and the refill draw. The [average-player audit](../../test/element_play_calibration_test.dart) used two groups of 256 players. Both informed tuning. Every board met its own band.

| Tier | Target | Average clears | Range across levels | Three-star wins |
| --- | ---: | ---: | ---: | ---: |
| Tutorial | 99–100% | 12,751 / 12,800 (99.62%) | 99.02–100% | 9,909 |
| Normal | 80% | 47,173 / 58,368 (80.82%) | 75.20–84.96% | 14,743 |
| Hard | 50% | 3,205 / 6,144 (52.16%) | 48.24–54.49% | 517 |
| Extra Hard | 25% | 1,211 / 4,608 (26.28%) | 22.46–29.10% | 80 |

The [profile check](../../test/pace_targets.dart) used `dart test/pace_targets.dart 384 120000 1 beginner casual average experienced`. Each profile starts with no history. The player carries experience across an ordered pass with the audit refill sampler, including every starting pace. These are tier aggregates across all boards reached by the profile. The beginner check ends at 030, with Hard deals on 017 and 024 only. The blind player never spends reserve cards.

| Profile | Tutorial | Normal | Hard | Extra Hard |
| --- | ---: | ---: | ---: | ---: |
| Beginner | 99.38% | 77.34% | 44.79% | No deals |
| Casual | 99.30% | 75.97% | 46.51% | 21.50% |
| Average | 99.44% | 81.11% | 51.78% | 24.65% |
| Experienced | 99.94% | 81.35% | 52.82% | 25.98% |

Beginner Hard was 344/768, two wins below the 45% lower bound. A larger independent follow-up with unchanged settings (`dart test/pace_targets.dart 1536 130000 1 beginner`) produced 1,429/3,072 (46.52%) on Hard, 78.33% on Normal and 99.28% on tutorials. Both samples cover just two Hard boards. Monitor those boards in human first attempts.

### Gradual Master retries · 24 December 2026

The [retry study](../../test/pace_targets.dart) used `dart test/pace_targets.dart 256 160000 4 experienced`. Players carry practice and campaign pace through all 160 levels with up to four attempts per board. Only losses reach the next column. Decisions restart with the player seed plus one million per retry and the refill sampler takes a fresh draw. The table includes every starting pace for the experienced profile. The [Master retry rules](../mechanics.md#campaign-pace) only intervene after a Master loss on Hard or Extra Hard.

| Tier | First attempt | First retry | Second retry | Third retry |
| --- | ---: | ---: | ---: | ---: |
| Hard | 1,620/3,072 (52.73%) | 903/1,452 (62.19%) | 392/549 (71.40%) | 144/157 (91.72%) |
| Extra Hard | 590/2,304 (25.61%) | 611/1,714 (35.65%) | 524/1,103 (47.51%) | 335/579 (57.86%) |

Hard met the 60–65% and 70–75% goals for the first two retries. Returning to Standard after three losses put the fourth attempt above the proposed 80–85% range. Extra Hard met its 35–40% first-retry goal. The [route tests](../../test/campaign_pace_test.dart) verify three-star clears for each of 21 boards at all four partial relief settings. These simulations cannot predict human retry rates. The earlier trial used different seeds, and the players reaching later attempts differ between trials.

Before gradual relief, the separate retry check used `dart test/pace_targets.dart 96 60000 3 beginner average experienced`. It uses fresh decisions and refill draws, carrying practice and the actual pace across up to three attempts. Only losses enter the next attempt. Experienced Hard clears were 53.91%, 88.51% and 90.16% on attempts one to three. Experienced Extra Hard clears were 27.08%, 63.33% and 55.84% on attempts one to three. Average Hard clears were 54.43%, 54.10% and 57.68% on attempts one to three. Average Extra Hard clears were 24.31%, 22.32% and 23.62% on attempts one to three. Those results motivated the gradual steps above.

### Earlier pace trial · 24 December 2026

Before the longer-term effort history, each of 160 levels met its own band across the two groups of 256 average players. Both groups informed tuning. The [pace tests](../../test/campaign_pace_test.dart) retain a three-star route per level at Skilled and Blazing. Tight budgets on 054, 083 and 097 and four simultaneous counters on 119 limited how far the targets could be raised while retaining demonstrable routes.

| Tier | Average target | Revised average clears | Range across levels |
| --- | ---: | ---: | ---: |
| Tutorial | 99–100% | 12,750 / 12,800 (99.61%) | 99.02–100% |
| Normal | 80% | 47,203 / 58,368 (80.87%) | 75.20–84.96% |
| Hard | 50% | 3,083 / 6,144 (50.18%) | 47.07–53.91% |
| Extra Hard | 25% | 1,206 / 4,608 (26.17%) | 22.27–29.10% |

A separate experienced-player comparison used decision seeds 40000–40511, the audit refill sampler and one ordered pass through 001–160 per player. Both versions include the Salt and rank recovery below. The table includes only deals that started at Skilled or Blazing in each version. Earlier outcomes affect who reaches each pace, so the denominators differ.

| Tier | Earlier clear rate | Revised clear rate | Revised attempts |
| --- | ---: | ---: | ---: |
| Tutorial | 99.75% | 99.76% | 2,492 |
| Normal | 89.78% | 86.50% | 9,176 |
| Hard | 77.66% | 70.11% | 1,181 |
| Extra Hard | 56.96% | 46.90% | 435 |

Hard and Extra Hard remained slightly above the exploratory upper bounds of 70% and 45% in that subset. Across all starting paces, experienced clears were 85.79% on Hard and 58.75% on Extra Hard. These simulations do not establish human win rates.

### Salt and rank recovery · 24 December 2026

Build 3126 recorded 31 attempts by a returning player on 001–024. The previous refill rules reproduced all 575 paid moves. Both losses on 020 ended with four crystals and the Threes complete. The subsequent win took 13 moves. At the first change along the first losing route, move 17 now offers B1–C2–B3–A2–B1. The diamond on move 8 of the second loss was already playable. On 012 a Two at C1 can hit B1 after move 11 of the loss. The next attempt offers two ways to make a Three after move 9. The [regressions](../../test/campaign_pace_test.dart) cover the new move-17 diamond and both 012 positions. Subsequent player choices are unknown.

The [recovery adjustment](../mechanics.md#recovery-before-sulfur) leaves targets, star cutoffs and move limits intact. Compared with `ca821cc`, the two calibration groups produced 64,301 wins instead of 64,254 across 81,920 attempts, with 25,265 three-star wins instead of 25,271. All 160 combined rates met their bands. Both groups informed tuning. The [updated routes](00-the-fool.md#replay-evidence) preserve move counts, loss shortfalls and goal orders. The Blazing expert route on 017 now uses seed 155. The [chapter widget replay](../../test/element_board_ui_test.dart) passed at Android phone dimensions (393 × 852), including preview, strokes, win and return to the Path. No physical device or native simulator run was performed for this adjustment.

| Level | Previous wins | First group | Second group | Revised rate | Three stars before → after |
|---|---:|---:|---:|---:|---:|
| 012 | 414 | 215 | 213 | 83.59% | 214 → 208 |
| 017 | 239 | 118 | 126 | 47.66% | 14 → 14 |
| 020 | 422 | 216 | 218 | 84.77% | 280 → 284 |
| 022 | 433 | 213 | 221 | 84.77% | 178 → 172 |
| 023 | 507 | 255 | 254 | 99.41% | 446 → 450 |
| 024 | 244 | 126 | 127 | 49.41% | 109 → 108 |

A separate check played 001–024 with decision seeds 20000–20511 and the campaign refill sampler, carrying practice and pace. Across 012–024, average players won 5,328 → 5,331 of 6,656 attempts and experienced players won 6,183 → 6,165. Runs of at least 15 moves without counter progress occurred in 395 → 379 average attempts and 97 → 107 experienced attempts. This counts quota progress only. On the fresh average sample, 017 cleared 219/512, 020 cleared 438/512 and 022 cleared 442/512, outside the calibration bands. Monitor those levels on repeat play.

To check access separately, compare the first differing settled board on each revised average route with the same actions under the previous refills. Among 1,162 changed deals, an available stroke reached an isolated crystal on 483 old boards and 1,047 revised boards, including 106 → 190 of 191 on 020. The check enumerated strokes to trace depth five and counted cells in their effects. The number of distinct blanks accepting a needed rank grew on 124 boards and shrank on 21. These are opportunities. The check does not establish that players notice them or that every stall is shorter.

### Multiple suit goals in The Fool

The [saved routes](00-the-fool.md#replay-evidence) finish the two suits in either order on 004, 006 and 008. On 010 they reverse the order of Wands and Coins before finishing Swords. In-progress single-suit deals keep their original targets until retry.

| Deal | First wins | Holdout wins | Median moves in wins | Three-star wins |
|---|---:|---:|---:|---:|
| 004 | 256 | 255 | 17 | 326 |
| 006 | 255 | 255 | 21 | 350 |
| 008 | 255 | 254 | 16 | 283 |
| 010 | 256 | 256 | 15 | 371 |

All 160 levels met their bands with 64,254 wins in 81,920 simulated attempts. Both groups informed tuning after an earlier version fell one win short on 023. These rates describe the simulation on the tuning seeds. Human first attempts remain unmeasured for the new goals.

### Adaptive targets · 23 December 2026

The [pace tests](../../test/campaign_pace_test.dart) replay a three-star expert clear on each of 001–160 at Skilled and Blazing. Each seed selects both the player and the refill draw. These are selected successful routes. In the separate 512-player campaign audit all 160 levels met their bands with 64,268 clears and 24,976 three-star wins in 81,920 attempts, including 507/512 clears on 023. The audit’s move limit column gives the authored budget. Each attempt uses the [live adjustments](../mechanics.md#campaign-pace).

Both December 23 exports predate these targets. Replaying their original builds reproduced 1,070 paid moves across 64 attempts. To isolate the adaptive change, use the boards from `8e45280` for both settings, reconstruct pace from the recorded results and original limits, and reuse the exported refill seeds. Exclude two unfinished visits. On build 2882 four winning paths on the baseline still played through but left goals outstanding. On 3086 eight did. Another one and three respectively became illegal before the last recorded stroke. A changed path gives no evidence of a loss.

For each resolved attempt, fork 64 experienced players with the same practice and decision seeds (0–31 and 10000–10031). Carry the baseline practice forward. These simulated counts compare each export against itself.

| Build | Paired deals | Wins before → after | Three stars before → after |
|---|---:|---:|---:|
| 2882 | 2,496 | 2,345 → 2,294 | 1,657 → 1,447 |
| 3086 | 1,472 | 1,415 → 1,370 | 1,017 → 779 |

On 023 both recorded seeds leave seven Salt and two Fours after the two compulsory moves on the revised board. With an empty reserve, the engine generated 28,704 pairs of free strokes across the two recorded seeds and four paces. None cleared the level. On the later 023 seed, 62 of 64 experienced players still earned three stars, down from 64. Raising Salt above 15 brought the campaign audit below the tutorial floor. On the later 017 seed, 51 of 64 won but none earned three stars. Check both on the next human run.

### Repeat play through The Landing Table, 23 December 2026

One player recorded 001–023 twice on iOS. Build 2882 (catalog `96d13196`) took 420 moves including two losses on 022. Build 3086 (`5b9b43f3`) took 355 without a loss. Winning attempts alone took 358 and 355 moves, with 19 and 21 three-star clears. The two catalogs, prior practice and differing refills prevent attributing the change to any one cause. Levels 024–035 appear only in the earlier [opening review](#opening-salt-and-escorts-23-december-2026).

| Level | Winning moves, 2882 → 3086 | Observed decision |
|---|---:|---|
| 009 | 11 → 11 | The added puppy reached home on the first stroke. The Coin goal also dropped. |
| 017 | 29 → 16 | The same opening had two returns and then one. The second run finished Salt on move three. |
| 021 | 9 → 9 | Both runs finished in less than half par. |
| 023 | 8 → 12 | In the later run the two compulsory strokes collected eight Salt and fired one Four. The next stroke finished Salt. |

The [new routes](00-the-fool.md) extend the two escorts and leave more Salt to collect after the opening effects. On 017 the faster staged Salt supply offsets the shorter Hard budget. On 021 the nine recorded strokes from 3086 now finish one Salt short. On 023 the two guided strokes leave seven Salt and two Fours. The blank at F6 gives a follow-up target. Keep 003 as the first escort and leave 022 at Normal for now. Its later win used the full three-star allowance.

The [blind audit](../../test/element_play_calibration_test.dart) compared the 3086 catalog on `57b708c` with the revised deals. Both runs started at 001 with the same two groups of 256 seeds. The baseline covered the first chapter. The revised campaign recorded 64,301 wins in 81,920 simulations, with all 160 levels in range. These samples informed tuning. Neither human export covers the revised deals.

| Level | Wins out of 512 | Median moves on wins | Three-star wins |
|---|---:|---:|---:|
| 009 | 509 → 509 | 16 → 22 | 506 → 335 |
| 017 | 425 → 234 | 26 → 22 | 169 → 16 |
| 021 | 512 → 508 | 14 → 18 | 485 → 400 |
| 023 | 507 → 507 | 11 → 15 | 480 → 445 |

On 017, 213 of 278 losses lacked Salt, 101 lacked Threes and 34 ended away from home. These counts overlap. Check stalls and return timing on the next human run. In the separate expert sample, all 128 runs on each of 021 and 023 earned three stars. These remain compulsory lessons and can still be quick for returning players.

The English engraved touch replays covered the Path preview, live board, win and return to the Path on the Tarot iPad Tests simulator (iOS 27.0) and at Android phone dimensions (393 × 852, widget test). Both covered 009–023. The iPad replay repeated 017–023 after the final adjustments. No physical Android device was tested. The [checkpoint tests](../../test/resume_deal_test.dart) keep earlier goals, doors and openings until restart.

### Ace goals after the first rank lesson

The longest stretch without a suit goal fell from 29 deals to 11. Coins return at 065 and 105, Swords at 073 and 119, Wands at 087 and 143, and Cups at 098 and 135. Each chapter now asks for at least two different suits. The numbered cards on these boards remain available for setting up sweeps and clearing obstacles. The campaign audit below includes these changes.

### Salt openings and the Municipal Press

The [opening check](../../test/element_campaign_test.dart) counts every Salt stage on the live board after companion settings apply. Each of the 17 openings identified in the [December review](#opening-salt-and-escorts-23-december-2026) now needs at least two more grains from refills. The Crossing keeps its seven guided moves with two fewer opening grains. Slack Water’s suggested rectangle now avoids the puppy. [Resumed deals](../../test/resume_deal_test.dart) keep their earlier board, supply and objectives until retry.

The [campaign audit](../../test/element_play_calibration_test.dart) recorded 64,449 wins in 81,920 simulated attempts. All 160 deals met their bands. The same seeds informed tuning, so the results describe the revised catalog. The separate beginner sample flagged drops at 024 and 026. Salt was unfinished in 52 of 73 losses at 024 and Threes in 22 of 34 at 026.

| Level | Wins in 512 before → after | Median moves on wins | Three-star wins |
|---|---:|---:|---:|
| 014 · The Night Cord | 395 → 412 | 11 → 17 | 390 → 269 |
| 035 · Municipal Press | 250 → 275 | 18.5 → 19 | 3 → 54 |

The Night Cord requires repeated collections after the opening pairs. All 100 losses still lacked Salt. Municipal Press remains Hard. More time and one fewer Three shifted the main constraint to Salt, unfinished in 218 of 237 losses. Only 21 losses lacked Threes. These counts can overlap.

The [move-order tests](../../test/element_move_orders_test.dart) verified alternatives at 2,198 free decisions across the 160 reference routes. The fastest clears observed by that check on the revised deals are listed below. These are recorded wins, with no claim of optimality.

| Chapter | Level and paid moves |
|---|---|
| Fool | 011 (14), 013 (18), 014 (9), 018 (7), 020 (5), 022 (10) |
| Magician | 027 (8), 035 (13), 049 (10) |
| Popess | 065 (14), 073 (10) |
| Empress | 087 (12), 098 (13) |
| Emperor | 105 (14), 119 (14) |
| Pope | 123 (12), 128 (14), 132 (13), 135 (16), 139 (15) |
| Lovers | 141 (9), 142 (12), 143 (10), 147 (8), 155 (12), 158 (10) |

The [touch harness](../../test/element_touch_replay.dart) replayed the 26 changed deals individually at 393 × 852 logical pixels with English labels, engraved cards, Android widgets and reduced motion. Each run opened the preview, checked the board and counters through the winning gestures, and returned to the path. An iPhone simulator also showed the new opening on 014. Physical devices remain untested.

### Mixed fire at every stage

[Mixed fire](../mechanics.md#magician-chapter-elements) now clears hardened Salt in one move. We replayed levels 025–160 and adjusted move limits, quotas and refills where the faster clears changed the difficulty. On 040 the wall at C5 now has two studs and F4 has one. The campaign audit recorded 64,919 wins in 81,920 simulated attempts across 160 levels. Each level met its target band. The [companion results](#companion-playtests) include all 28 companion deals.

### One stud per wall hit

The [wall tests](../../test/element_wall_test.dart) check the cracks, intact studs, last hit and refill at both speeds. The [saved routes](../../test/element_replays.dart) cover 202 regular attempts on 031–038, 040–042, 044–045, 047, 049–050, 053, 063, 071–075 and 096. Each reference clear earned three stars. The [kitten routes](../../test/companion_replays.dart) cover the companion versions of 033, 040 and 047 separately.

Before the mixed fire revision, the opening Four on 031 left C3 with two studs. More frequent Salt refills kept that lesson within its tutorial band. At 040 the wall at C5 started with one stud and F4 had two. The Salt goals on 049, 050 and 063 were four, seven and four. The other adjustments changed move limits, including one more move for 038 after 383 of 512 simulated players cleared at 32 moves. The [campaign audit](../../test/element_play_calibration_test.dart) recorded 404 clears at 33 moves. All 160 levels met their bands. English engraved touch replays at 390 × 844 in the Flutter widget harness reached the result and returned to the path on all 24 checked deals.

### Slide practice

The current sequence starts at 004 and repeats immediately at 005. See the [mechanic plan](mechanic-plan.csv) for every appearance. The table below records the earlier slide study.

The [Fool](00-the-fool.md) introduces a diagonal fall that completes a rectangle. The [Magician](01-the-magician.md) combines it with Sulfur and opposing slopes. The [Chariot](07-the-chariot.md) keeps the slides outside the Lead columns. Each new slope replaces a square hatch. Existing deals keep their original lanes, goals and move limits until retry.

| Level | Feeder → landing | Balance change | Simulated wins out of 512 |
|---|---|---|---:|
| 004 | B2 → C3 | Set up a Wands rectangle with two Swords | 512 |
| 007 | B1 → C2 | 33 → 35 moves | 510 |
| 014 | F3 → E4 | 29 → 24 moves | 428 |
| 019 | E5 → F6 | 11 → 9 Salt | 390 |
| 029 | A6 → B7 | Same goals and limit | 393 |
| 036 | A2 → B3, G2 → F3 | Retired the opening hint | 399 |
| 163 | H3 → G4 | Same goals and limit | See chapter |
| 173 | H5 → G6 | Same goals and limit | See chapter |

The [touch harness](../../test/element_touch_replay.dart) replayed these eight deals individually at 393 × 852 logical pixels with Android styling, English and engraved cards. Each run opened the Path preview, played the three-star route by touch and returned to the Path. Chapter-wide checks for straight strokes and shape cascades were omitted from the individual runs. No physical device was used. The [move-order checks](../../test/element_move_orders_test.dart) found a winning alternative at every free decision and two scoring strokes that work in either order on each board.

### Triangular hatches after 055

This earlier study predates the removal of slides at 103, 122 and 147 in the five-mechanic rotation. The original boards reused existing gaps. Each slide has a playable feeder and a distinct landing. The [slide tests](../../test/slide_test.dart) check that winning replays move pieces through every landing. The second slope at 103 was exercised on the recovery route. The [save tests](../../test/resume_deal_test.dart) check that older attempts retain their original lanes until retry.

The [campaign audit](../../test/element_play_calibration_test.dart) ran two groups of 256 average players with ordinary refills and campaign pace. Each revised board met its Normal target of 75–85%. The counts below are simulated first attempts. The [move-order tests](../../test/element_move_orders_test.dart) found a winning alternative at every free decision on the three-star reference clears and verified opposite scoring and goal orders. Chapter replay tables give the individual move counts and losses.

| Level | Landings | Move limit, old → new | First group wins | Holdout wins | Clear rate |
|---|---|---:|---:|---:|---:|
| 062 | F2 | 35 → 36 | 196 | 193 | 75.98% |
| 074 | B2, G5 | 27 | 189 | 201 | 76.17% |
| 089 | E3, B5 | 32 | 203 | 209 | 80.47% |
| 093 | B4, G4 | 27 → 28 | 212 | 199 | 80.27% |
| 103 | B6, F6 | 24 → 25 | 197 | 196 | 76.76% |
| 114 | B4 | 36 | 202 | 201 | 78.71% |
| 122 | B4, E4 | 28 | 203 | 214 | 81.45% |
| 127 | E5 | 24 | 202 | 211 | 80.66% |
| 135 | C6, E6 | 34 | 188 | 208 | 77.34% |
| 147 | D6 | 36 → 34 | 217 | 204 | 82.23% |
| 153 | C6, F6 | 31 → 35 | 197 | 191 | 75.78% |

The [touch replay](../../test/element_touch_replay.dart) exercised each revised level from its Path preview through the win and return to the Path in the Flutter widget harness at 393 × 852 logical pixels, Android styling, English and engraved cards. At 153 the charged card crosses a slope before firing. No physical device was used for this check.

### Mercury containment

The revised [Mercury spread](../mechanics.md#playable-city-archive) keeps the original move limits and goals. Two extra beads in the opening at 051 preserve the four-bead lesson after the flame burns away. The [blind audit](../../test/element_play_calibration_test.dart) recorded 63,635 wins in 81,920 simulated first attempts. All 160 levels met their bands. The [move-order audit](../../test/element_move_orders_test.dart) found winning alternatives at all 2,188 free reference turns.

The [touch replay](../../test/element_touch_replay.dart) cleared the 13 Mercury boards individually at 393 × 852 logical pixels with English, engraved cards, reduced motion and Android widgets. These were 051, 052, 057, 064, 066–068, 074, 075, 088, 097, 135 and 156. The iPhone simulator also verified the 051 preview and burst and both routes to the map reveal at 075 in separate runs. No physical devices were tested.

### Suit and rank variety

The first five numbered goals in build 2327 all asked for Twos. The Ferry Bell now gives the player a Three to fire before asking them to build more. The Broken Road carries that idea into staged play, where the opening Two can soften Salt but cannot satisfy the rank goal. Eight later boards return to suit sweeps. No numbered rank appears as the objective three times in a row. Across 160 deals, Two goals fell from 40 to 25 and Five and Six goals rose from 21 to 30 combined.

The [campaign audit](../../test/element_play_calibration_test.dart) recorded 63,650 wins in 81,920 simulated first attempts. All 160 boards met their bands. The beginner review flagged 024 and 026, with Salt the most frequent unfinished goal on each. The [move-order audit](../../test/element_move_orders_test.dart) verified alternatives at 2,185 free reference turns. The [touch harness](../../test/element_touch_replay.dart) replayed all 28 affected deals individually, including four with budget changes only, at 393 × 852 logical pixels in English with Android widgets, engraved cards and reduced motion. These checks did not cover physical devices. [Resume checks](../../test/resume_deal_test.dart) cover the original opening and goals through retry.

Repeating the 32 paired journeys through 028 described below gave average players 806 clears with or without history. Experienced players went from 873 to 861 clears and from 682 to 658 three-star clears. Blazing applied to 170 experienced deals and 21 average deals.

### Campaign pace after connected fire

The results in this section precede the suit and rank revision.

The [pace regression](../../test/campaign_pace_test.dart) applies the recorded move counts to the revised boards. The first three clears qualify for Confident and the first five for Blazing. On the saved single-suit version of 006, seed 515882292, tap F4 then trace F3–E3–D3. With Blazing, E1 is a Coin where Standard supplied a Wand. The goal progress is identical. Applying the recorded outcomes to the current limits would drop the player to Confident after the 015 loss and Standard after the 019 loss. These are counterfactual settings. The player might choose different strokes after the first changed refill.

Run `dart test/refill_pace_calibration.dart` for 32 simulated journeys per profile and setting through 028. Decision seeds are 0–15 and 10000–10015. Each matched deal uses the same refill seed, 1000 times the decision seed plus the level number. Practice carries across levels and the reserve stays empty. Each row covers 896 attempts. A recovery is a win after considering a scoring move and choosing a move without progress at least once. A deliberate setup can meet this definition.

| Profile and setting | Clears | Three stars | Paid moves | Recoveries / attempts with a miss |
| --- | ---: | ---: | ---: | ---: |
| Average, previous catalog | 802 | 479 | 18,360 | 537 / 600 |
| Average, revised catalog without history | 810 | 478 | 18,469 | 541 / 600 |
| Average, revised catalog with history | 805 | 479 | 18,453 | 538 / 603 |
| Experienced, previous catalog | 868 | 684 | 14,916 | 576 / 601 |
| Experienced, revised catalog without history | 871 | 668 | 15,025 | 571 / 595 |
| Experienced, revised catalog with history | 864 | 643 | 15,402 | 558 / 587 |

On identical revised boards, [campaign pace](../mechanics.md#campaign-pace) reduced experienced three-star clears by 25 and total clears by seven. Experienced players started 153 deals at Blazing and average players started 16. The recorded player sometimes overlooked good moves. This comparison measures changes in simulated play and cannot establish how noticeable the change feels.

**Budget review.** Each change applies equally at every pace. The 015 stock trial and 022 recovery adjustment are [documented below](#early-trials-before-connected-fire). With history, 018 exceeded its band at 34 moves and 024 fell below at 23. Set them to 33 and 24 respectively. After connected fire, 026 still fell short at 35 moves (379/512) and 105 missed by one win at 25 moves (383/512). Allow 36 and 26 respectively. The earlier [Fool](00-the-fool.md), [Magician](01-the-magician.md) and [Emperor](04-the-emperor.md) routes were rechecked against these limits.

For a later check, 16 experienced players per setting played 001–160 with the campaign audit's refill draws, decision seeds 0–7 and 10000–10007 and no reserve. On 100–160, history raised the pace on 400 of 976 deals (250 Confident, 125 Skilled, 25 Blazing). Total clears went from 922 to 909, three-star clears from 601 to 565 and paid moves from 18,045 to 18,522.

The [campaign audit](../../test/element_play_calibration_test.dart) recorded 63,358 wins in 81,920 simulated attempts. All 160 boards met their bands. Two beginner drops remain worth watching. On 022 beginners won 86 of 128 attempts and lacked Salt in all 42 losses. On 024 they won 55 of 128 and fell short on Salt in 51 losses and Fours in 43, with overlap. The [move-order checks](../../test/element_move_orders_test.dart) found winning alternatives at all 2,207 free reference decisions. The [touch replay](../../test/element_board_ui_test.dart) cleared 001–160 in the Android widget configuration at 393 × 852 logical pixels. A repeat through 035 verified the final move limit on 026.

### Connected mixed fire

[Mixed fire](../mechanics.md#magician-chapter-elements) affects 025–160. The first two groups of 256 simulated players placed 26 boards outside their target bands. The [catalog](../../assets/puzzles/elements.json) adjusts 18 move limits, seven Salt quotas and five supplies, with some boards receiving more than one change. On 067 Salt was the most frequent unfinished goal. Allowing more live grains made the deal too easy, so the final version also asks for more Salt. On 061 one refill seed accounted for two failed lessons with an unfinished Five goal. Replacing that seed brought the simulated rate from 98.83% to 99.02%.

The [campaign audit](../../test/element_play_calibration_test.dart) recorded 63,430 wins in 81,920 simulated first attempts. All 160 boards met their bands, including 067 at 28.32%. These are simulated results for the tuned catalog. The [replay suite](../../test/element_campaign_test.dart) covers 1,412 saved routes, with a three-star reference clear for every board. Existing saves replay their earlier moves with the previous interaction and retain their original budgets and quotas until retry.

The [move-order checks](../../test/element_move_orders_test.dart) verified a winning alternative at each free reference turn and two scoring strokes in either order on all 160 boards. The [touch replay](../../test/element_board_ui_test.dart) cleared 001–160 at 393 × 852 logical pixels using the Android widget configuration with reduced motion. The engraved Orchard Gate animation was checked separately with motion enabled. These checks did not cover physical devices.

### Opening Salt and escorts, 23 December 2026

The iOS build 2882 export covers one player, 34 wins, five losses and two departures through 035. Seven wins took half par or less (006, 009, 010, 014, 016, 021 and 023). Of these, only 014 is outside the tutorial target group. Its 11-move win matches the median win in the [campaign audit](../../test/element_play_calibration_test.dart) at `c6bbe7b`, against a recorded par of 23. The simulation cleared 395 of 512 attempts. All 117 losses lacked Salt. Review how the opening separates quick clears from stalls before tightening the move limit.

The export showed the full Salt quota on 011, 013, 014, 018, 020 and 027. Counting all Salt stages on the settled opening of each of the 160 deals at `c6bbe7b`, with companion overrides applied, adds 022, 049, 123, 128, 132, 139, 141, 142, 147, 155 and 158. Visible stock alone predicts neither access nor clear time. In the export, 021 and 022 both showed eight of nine Salt. The player cleared 021 in nine moves and lost twice on 022 short by three and two Salt.

The puppy returned twice on 003 and 017. The kitten returned once on the 026 win. The export predates the companions on 009, 022 and 033. Across the 26 non-tutorial companion deals at `c6bbe7b`, simulated clears ranged from 76.95% to 84.96%. Check human escort effort separately before changing tiers. On Hard 035 the three observed losses lacked only Threes, by three, three and one. The revised deal still missed Threes in 243 of 262 simulated losses. Only three of 250 simulated wins earned three stars.

### Assisted diamonds

The [refill rule](../mechanics.md#playable-fool-prologue) controls when assistance can complete a diamond. To measure what players actually see, four simulated average players played the campaign with decision seeds 0, 1, 10000 and 10001. Each run carried practice and pace between deals and used the campaign audit’s refill draws. Count each decision after at least one free move on a board with diamonds unlocked, excluding the practice level. Include shapes made by gravity or kept from earlier turns.

| Assistance rule | Decisions with a diamond | All eligible decisions | Share |
|---|---:|---:|---:|
| Every third move | 1,207 | 12,414 | 9.72% |
| One in twenty | 1,062 | 12,373 | 8.58% |

Both samples use the same catalog with 28 companion deals, one pip per stone hit and connected fire at every stage. The [blind audit](../../test/element_play_calibration_test.dart) informed the supply changes. The revision replaces selected refill seeds on 020, 035, 061 and 064. Levels 047 and 092 each draw from eight refill seeds. The layouts, goals and move limits stay the same. The repeat audit recorded 64,734 wins in 81,920 attempts. All 160 boards met their target bands. The same two cohorts informed the adjustments, so these results describe simulated play on the tuned catalog.

### Follow-up squares

**Historical opening-level comparison.** These figures predate the [retirement of the onboarding rate target](../mechanics.md#onboarding-follow-ups). The comparison counted each free-play square or rectangle once if the deal continued. A new opportunity required an available square or rectangle with at least one changed corner value. A surviving outline alone did not count. The [refill settings](../mechanics.md#playable-fool-prologue) raised this rate from 545 of 13,394 (4.1%) to 2,876 of 13,907 (20.7%) on 001–010. Players chose squares or rectangles on 15,486 of 90,775 free turns (17.1%), up from 14,829 of 93,978 (15.8%).

Both runs used the two [campaign audit groups](../product-requirements.md#level-validation) with varied refills and companions active. On 009, leaving four rolls in twenty untouched gave 91 new opportunities in 759 eligible clears (12.0%). Six rolls gave 127 in 760 (16.7%). These are simulated first attempts.

The [touch replay](../../test/element_touch_replay.dart) cleared 001–040 in Flutter widget tests at 393 × 852 with the engraved deck and English labels. The [move-order tests](../../test/element_move_orders_test.dart) found a winning alternative at each free reference turn and a pair of scoring moves playable in either order on every opening board.

| Level | New opportunities / eligible clears | Rate | Wins / 512 |
|---|---:|---:|---:|
| 001 | 426 / 1,813 | 23.5% | 510 |
| 002 | 332 / 1,551 | 21.4% | 510 |
| 003 | 412 / 1,932 | 21.3% | 510 |
| 004 | 294 / 1,398 | 21.0% | 512 |
| 005 | 339 / 1,777 | 19.1% | 511 |
| 006 | 310 / 1,514 | 20.5% | 509 |
| 007 | 347 / 1,732 | 20.0% | 510 |
| 008 | 134 / 781 | 17.2% | 510 |
| 009 | 127 / 760 | 16.7% | 510 |
| 010 | 155 / 649 | 23.9% | 512 |

**Earlier campaign comparison.** The original refill check aimed for roughly one new square or rectangle in twenty decisions. Eight experienced simulated players used decision seeds 0–3 and 10000–10003. Each played the campaign in order. The comparison with `ec698ed` covers 115 non-tutorial Normal levels and excludes clears that ended the deal. A turn counts once when any available square or rectangle has at least one corner whose piece differs from the same cell before the clear.

| Refills | New before | New after | Any available before | Any available after |
|---|---:|---:|---:|---:|
| Authored seed | 1,084 / 1,430 (75.8%) | 64 / 1,238 (5.2%) | 79.0% | 17.4% |
| Varied by attempt | 1,129 / 1,469 (76.9%) | 72 / 1,200 (6.0%) | 80.3% | 19.5% |

With varied refills, the simulated players actually chose consecutive squares or rectangles on 55 of 1,200 opportunities (4.6%), down from 332 of 1,469 (22.6%). The [current checks](../../test/shape_availability_test.dart) protect a prepared square on 001 and a short setup trace on a controlled board. These are simulated choices. Human play may differ.

A further sample of 32 average players with varied refills recorded 509 new follow-ups in 7,756 eligible clears (6.6%). Free play on tutorial boards had 117 in 1,490, Normal had 354 in 5,735, Hard had 33 in 384 and Extra Hard had 5 in 147. This excludes compulsory moves and diamond practice.

Before rebalancing, 54 levels fell outside their difficulty bands. The revised catalog changes 45 move limits and nine Salt quotas. On 018 the live Salt limit rises from two to three to keep a refill possible before completing the quota. On 061 the live Sulfur limit falls from three to two to leave room to build Fives. All 160 combined results met their bands with 62,986 clears in 81,920 simulated first attempts (76.89%). The campaign tests replayed 1,412 saved routes. Earlier saves keep their original board settings and replay past moves with the previous refill rules. New free moves use the revised check.

### Early campaign follow-up, build 2327

The 22 December 2026 00:50 UTC iOS export matches the catalog before the follow-up square revision (`5679527006aa`). Across 32 attempts the player cleared 27 boards, 25 with three stars. Count the earliest entry per board as the first recorded visit. Prior exposure is unknown. The player left 022 with nine moves remaining, so 23 of 27 completed first visits were wins. The four repeat visits all earned three stars on different refill seeds. There was no second visit to 028.

| First visits | Wins | Losses | Left | Moves spent / available including exits |
| --- | ---: | ---: | ---: | ---: |
| 001–010 | 10 | 0 | 0 | 116 / 269 |
| 011–022 | 9 | 2 | 1 | 246 / 402 |
| 023–028 | 4 | 2 | 0 | 104 / 189 |

**Refills that set up a win.** The player reported that some refills supplied everything needed. On 004, 006 and 010 the board went from too few Wands to enough for the entire remaining quota, with a winning outline ready. The player used one on the next move in all three cases.

| Level | Move before the win | Wands before → after | Wands still needed after | Unblocked winning squares or rectangles |
| --- | ---: | ---: | ---: | ---: |
| 004 | 6 | 11 → 18 | 16 | 5 |
| 006 | 16 | 9 → 17 | 12 | 3 |
| 010 | 3 | 16 → 22 | 20 | 2 |

Count distinct sets of four matching corners with no fixed obstacle along the perimeter. The totals include surviving pieces. On 010 the preceding chain also scored three Wands. The export shows the settled result but does not identify which arrivals came from assistance. Track how often a refill leaves an immediate win alongside clear rate and move cost. For rank goals, separate finding a prepared fill from arranging one and firing the resulting card.

**Salt recovery on 015.** On seed 3072637405 the player collected five of eight Salt in four moves. A1 and B1 offered a fresh pair before move five. After that move no settled board offered adjacent Salt. Coins reached quota on move 13, leaving 19 moves without goal progress. The next visit took 20 moves. Check how often passing up that early pair leaves isolated crystals on this rest board. Salt was unfinished in 103 of the 106 blind losses.

**Building Threes.** All 110 blind losses on 019 left Salt unfinished. The player finished Salt on move 31 but ended two Threes short. On seed 2500667831 every decision from move 8 through 36 offered three orthogonally connected matching pips leading into a blank. The player made five Twos during that stretch and made a Three on the last move. On 022 the player left two Threes short. On 028 a Three fill was available before every move, yet two Salt and one Three remained. These counts inspect the recorded boards before each stroke. They do not predict the falls after a different choice. Check recognition of the fill and the move needed to fire it before increasing budgets.

**Far Bank and the reserve.** On 024 the player went 12 moves without goal progress after move three and lost with five Salt and one Four outstanding. The next visit took 14 moves. The only reserve placement in the export was a Fool after move 20 of the loss. The player ended 028 holding eight Fools. The blind comparison above uses the build 2327 calibration report with an empty reserve. One playthrough cannot establish the effect of the reserve or a change in population difficulty.

**Player feedback on difficulty and the Fool.** The player sometimes missed good moves and felt no increase in difficulty when playing well. Applying the [ahead-of-pace rule](../mechanics.md#playable-fool-prologue) to the recorded counters gives 16 qualifying turns among 476 unguided moves that left the deal open and were not shuffles. On ten of those turns the skipped setup had no eligible goal left to help. Only six turns could have changed the board through this adjustment, all involving Salt on 015, 018, 019 or 022. The export cannot show whether ordinary setup would actually have changed those falls. Rank-fill help continued independently.

Only 024 felt tangled enough to prompt use of the Fool. The player found it largely irrelevant elsewhere. The shuffle on move 21 and the two subsequent rectangles left progress unchanged at six Salt and two Fours. The next visit cleared without the reserve. This distinguishes a rare reason to use the Fool from a shortage of cards. It does not establish how an earlier shuffle would have played out.

#### Does playing ahead change the deal?

Replaying the 32 exported attempts with the catalog from `ec698ed`, the recorded refill seeds and the earlier square rules reproduced all 535 settled move boards. For each move, compare the same stroke with the ahead-of-pace reduction disabled, then restore the recorded board before continuing. Only move eight on the second visit to 022 changed. F2 held a blank instead of Salt. The player cleared that visit in 17 moves. This measures the immediate refill difference. It cannot tell us which stroke the player would have chosen next.

#### Early trials before connected fire

Applying the stronger reduction to all 160 boards put 50 below their target bands. That trial restricted the [reduction in automatic setup](../mechanics.md#playable-fool-prologue) to 012–015, 018–020, 022 and 026–030. These are Normal practice boards through the beginner review, excluding lessons and staged refills. The adjustment responds to the current deal. Persistent player profiles remain in the [experimental review](../product-requirements.md#experimental-calibration-review).

- **004, 006 and 010.** The [follow-up square revision](#follow-up-squares) affected all three levels. In 128 experienced journeys on the revised budgets, count visits where a square or rectangle took the board from too few goal pips to enough for a winning outline and left that outline ready. With the previous and current square rules respectively, 004 fell from 52 visits to four, 006 from 28 to one and 010 from 30 to three. The decision seeds were 0–127, with refill seed 1000 times the decision seed plus the level number. Keep the current teaching budgets. The blind median winning costs were 19, 22 and 15 moves.
- **015.** Allow four live Salt grains. After the first five strokes of the recorded loss, F3–F4 remains traceable. With the higher stock, limits of 28, 29 and 30 moves produced 377, 406 and 441 wins out of 512. Use 29. The saved clear costs 18 and the alternate costs 28.
- **019, 022 and 028.** Keep the need to build Threes. On the second 019 seed, the sixth move leaves Coins at A1 and A2 instead of preparing Cups. On 022 the original 28 moves yielded 74.22% clears under the revision. Allow 30 for 76.17%. The revised recovery takes 28. On 028 the original limit gave 83.01%.
- **024.** Replaying the recorded shuffle revealed a diamond and four paths into a blank to make a Four. No move found at trace depth five advanced a counter immediately. The player had two moves left. The initial trial retained the Fool and the Hard budget. With stronger reduction 024 fell to 43.55%. With the existing support it reached 45.12%.

### Early campaign playthrough, 21 December 2026

Build 2297 recorded 40 attempts through 033, before the Salt ageing revision. On first visits the player cleared 10 of 10 boards at 001–010, spending 107 of 269 moves. At 011–022 they cleared 10 of 12 and spent 245 of 398. At 023–033 they cleared 6 of 11 and spent 267 of 361. On 024 they made their last Four with one firing still needed. Both losses on 032 cleared all three walls and fell two Twos short. The reserve awarded two Fools on 022, on moves 11 and 16. One player on an earlier build cannot establish current population difficulty.

The revised opening chapters ask for more suit progress on 003, 004, 006 and 010. Three Salt boards pair the element with a suit. Several openings exchange requested cards for other ranks. Teaching a pure Sulfur trace before the mixed trace retains practice in both. With the revised guides, openings and budgets, the two blind cohorts cleared 62,552 of 81,920 attempts. All 160 levels met their bands. Median winning moves rose from 11 to 14 on 003, 13 to 15 on 004 and 14 to 17 on 006. The model starts each deal with an empty reserve, so these results do not measure the new gauge or placement behaviour. Prior saves retain their original deal until retry.

The [touch replay](../../test/element_touch_replay.dart) cleared 001–160 at 393 × 852 logical pixels with reduced motion. The iOS simulator replay cleared 001–050 with the revised goals and guides. After the wheel changed, the iOS simulator and Android emulator both verified earning a trump, placing it from the gauge, charging with a diamond and playing the revised guides. Android also checked the Four refill during Sulfur burnout. These checks used English and engraved cards.

### Salt ageing

With [reversible Salt stages](../mechanics.md#playable-fool-prologue), 62,589 of 81,920 simulated first attempts cleared (76.40%). All 160 levels met their target bands. The revision adjusted move limits on 44 boards, goals on 47 and Salt stock on six. Existing saves replay their original moves with the previous rules and retain their budgets and goals until retry. Salt resumes normal ageing from its restored stage.

The campaign and move-order tests verified 1,412 saved routes and the alternatives on each reference clear. The touch replay covered levels 001–160 in eight batches at Android phone dimensions (393 × 852, engraved cards). A separate iOS simulator check played the first five moves of the Salt regression on 018. Physical devices were not tested.

### Diamond sweeps and interior blanks

With [the revised shapes](../mechanics.md#playable-fool-prologue), 64,033 of 81,920 simulated first attempts cleared (78.17%). All 160 levels met their target bands. Salt goals changed on 018, 019 and 060, and Sulfur on 061. Move limits changed on 022, 037, 070, 078, 087, 089, 096, 099, 124 and 140. Saved deals retain their budgets and goals. Replaying saved moves uses the shape rules in effect when each move was made. New moves use the current rules.

### Diamond and Arcana supply revision

The [diamond and reserve rules](../mechanics.md#arcana-reserve) changed shape resolution and removed trumps from ordinary refills. The empty-reserve campaign audit recorded 77.58% clears over 81,920 simulated first attempts. All 160 boards met their target bands. Rebalancing changed the Salt quota on 024 and the move limits on 046, 048, 050, 091–093, 108, 112, 114, 118 and 131. Checkpoints from earlier versions keep their original quotas and move limits. The old diamond and trump arrival rules reconstruct moves already saved, then the current rules apply. [Campaign audit](../../test/element_play_calibration_test.dart) · [Catalog](../../assets/puzzles/elements.json)

### Varied free-play refills

Both 256-player cohorts used the [same seed selection as the app](../mechanics.md#playable-fool-prologue). All 160 deals met their target bands over 81,920 simulated first attempts. The overall clear rate was 77.41%, with three-star clears on 27.33% of attempts. The catalog uses calibrated seed sets on 45 deals. Six deals also needed a quota or move-limit change. Saved routes use the authored seed so their board states can be replayed exactly.

### Default adaptive refills with the authored seed

The [reduction in refill assistance when playing ahead of pace](../mechanics.md#playable-fool-prologue) is part of the normal campaign. Rebalancing changed move limits or quotas on 17 deals. Two matched cohorts of 256 simulated average players placed every level within its target band. First-attempt clears were 76.51%, with three-star clears at 27.07% of all attempts. The saved routes cover the current refills, with the previous budgets and targets retained for resuming in-progress deals.

### Campaign goals with one card counter

The [playable goal rule](../mechanics.md#playable-fool-prologue) changed the first ten boards and five later deals. Before Salt debuts, the goals use a single Ace suit. On the five later boards, the elements available at that point already had counters. Adjusting their quotas kept the existing element variety and debut schedule. Play across the revised campaign also led to one extra move on 020 and 034.

The blind audit ran both 256-player cohorts through 160 boards in order. All 160 combined estimates fell within their target bands. The five boards with revised numbered-card goals cleared at 76.56% (019), 51.76% (024), 82.62% (033), 79.30% (042) and 24.41% (049).

### Earlier comparison of refill assistance

Two matched cohorts of 256 simulated average players attempted all 160 deals with each setting. Before rebalancing, with the [reduction in refill assistance](../mechanics.md#playable-fool-prologue) enabled, first-attempt clears fell from 76.39% to 76.07%. Three-star clears as a share of all attempts fell from 27.21% to 26.61%. Of 160 boards, 16 crossed a standard-setting band boundary in the combined estimate. The largest drop was 4.10 percentage points on 123. This measures the simulated campaign. Human playtesting remains separate.

### Earlier blind campaign audit for 001–160

With the [revised free-play refills](../mechanics.md#playable-fool-prologue), the [blind campaign audit](../../test/element_play_calibration_test.dart) ran two cohorts of 256 average players through all 160 deals in order. Practice carried forward. All 160 combined estimates fell within their target ranges across 81,920 first attempts.

| Group | Wins | Attempts | Clear rate |
|---|---:|---:|---:|
| Tutorial | 13,264 | 13,312 | 99.64% |
| Normal | 45,404 | 58,368 | 77.79% |
| Hard | 2,793 | 5,632 | 49.59% |
| Extra Hard | 1,089 | 4,608 | 23.63% |

Compared with the board-wide sweep revision (`fadc1e3`), 49 limits fell, 64 rose and 47 stayed the same. The total fell from 4,627 to 4,615 moves. With fewer ready shapes, many later deals needed another move or a smaller quota. Quotas changed on 72 boards. Layouts, tiers, opening pieces and compulsory lessons stayed fixed.

**Free choices on Normal deals.** A separate comparison used the same 32 experienced simulated players on each version, with decision seeds 0–15 and 10000–10015. They played the full campaign with practice. The comparison counts legal moves before each decision on the 114 non-tutorial Normal boards. A turn counts once per category even when several outlines match. Diamond rates exclude locked turns. Follow-up rates exclude strokes that end the deal.

| Available choice | Before | Revised |
|---|---:|---:|
| Square or rectangle | 78.3% | 58.6% |
| Diamond | 26.0% | 11.8% |
| Multiple outlines | 57.0% | 33.3% |
| Another outline immediately after a shape | 93.8% | 83.2% |

Of 26,929 turns without a shape, 26,924 offered a two-piece trace and 25,237 offered a three-piece trace. Open traces include element combinations. A trace can make space without advancing a counter. Experienced players cleared 3,562 of 3,648 Normal deals (97.6%) and averaged 11.4 moves left on wins. These figures describe the simulation. Human difficulty still needs playtesting. The [current shape availability test](../../test/shape_availability_test.dart) checks Normal play separately from onboarding.

[Campaign replays](../../test/element_campaign_test.dart) verified a three-star reference clear, a different clear, recovery after a weaker stroke and a loss on every board. The [move-order tests](../../test/element_move_orders_test.dart) verified an alternative at every free reference turn and two scoring moves playable in either order. The goal-order column gives the lengths of opposing finishes from that check when two goals remain. Run it to regenerate `build/element-move-orders.md` with the full strokes.

The [touch replay](../../test/element_touch_replay.dart) covered all 160 levels in chapter groups on a 393 × 852 logical-pixel Flutter test surface, with English text, engraved cards and reduced motion. It checked launch previews, gestures, counters, results and the return to the path. This check ran in the widget test host. It does not measure performance on a physical phone.

### Earlier study of five Salt deals in The Fool

On the previous boards, 682 of 683 losses left Salt unfinished. In 678 of those 682 losses the player could still see a grain at the start of the last turn. While Salt was owed, the board started 91.7% of turns at or above its live Salt limit and 1.1% with no Salt. Reaching that limit leaves no room for another arrival until one is collected. Extra refill opportunities alone have limited effect while those grains harden. In particular, 019 had a fully crystallised grain on 70.6% of turns with Salt outstanding.

The search varied footprint, quota, moves, Salt interval and live limit. It retained the rank goals, starting cards, unlocks, tiers and deal seeds. Each revised board extends the original by one row or column. The [Fool replay table](00-the-fool.md#replay-evidence) verifies alternatives separately. The audit and fresh columns use 512 average players each, with fresh decision seeds 50000–50255 and 60000–60255. The deal streams stayed fixed.

| Level | Before | Audit | Fresh | Visits with a productive 3+ wave combo before → after | Main change |
|---|---:|---:|---:|---:|---|
| 013 | 74.22% | 81.25% | 78.12% | 54.88% → 85.94% | A sixth row extends the lower basin. Both opening Salt pairs have three-star routes. |
| 015 | 74.61% | 83.59% | 80.86% | 48.24% → 59.96% | A seventh column gives the right pair another approach. Three grains can remain in play. |
| 018 | 71.48% | 78.52% | 81.25% | 84.38% → 86.91% | A longer channel adds room for shapes. The refill interval drops from 14 to 13. |
| 019 | 72.46% | 78.32% | 82.23% | 86.91% → 88.28% | Four live grains and a longer refill interval leave more room for the two rank goals. |
| 020 | 73.83% | 81.25% | 81.25% | 89.45% → 88.48% | A third live grain and a shorter budget reduce the time spent finishing Salt alone. |

Across 2,560 matched visits per revision, turns with only Salt outstanding fell from 10.77 to 8.78 per visit. The average number of goal units removed by combos of three or more waves rose from 2.58 to 3.53. Distinct gesture types per visit rose from 5.09 to 5.15. On 020 they dipped from 5.12 to 5.05, while long combos collected 4.03 units per visit, up from 3.50. The number of winning first paths on 020 stayed at 40, counting direction separately. These are simulation results.

The engraved English app replay covered launch, gestures, counters and return to the path on 013–024 at 393 × 852 logical pixels. The iPhone Duo simulator also verified the opening Salt trace at B1–C1 on 013. The other four revised boards were checked in Flutter.

### Initial audit with the progressive player model

The [progressive player model](../product-requirements.md#experimental-calibration-review) was audited against the unchanged connected Salt catalog. Two groups of 256 average players made 81,920 simulated first attempts. Of 160 combined estimates, 155 were in range. Five fell below the Normal floor of 75%. None met the stricter criterion for a confirmed miss in both groups. The per-level test still fails on the five point estimates.

| Group | Deals | Wins / attempts | Clear rate | In range |
|---|---:|---:|---:|---:|
| Tutorial | 26 | 13,292 / 13,312 | 99.85% | 26 |
| Normal | 114 | 47,163 / 58,368 | 80.80% | 109 |
| Hard | 11 | 2,834 / 5,632 | 50.32% | 11 |
| Extra Hard | 9 | 1,173 / 4,608 | 25.46% | 9 |

Salt remained unfinished in 131 of 132 losses on 013 (74.22% clears), all 130 on 015 (74.61%), all 146 on 018 (71.48%), all 141 on 019 (72.46%) and all 134 on 020 (73.83%). A loss can leave other counters unfinished too.

A separate comparison used the same 512 decision seeds for each profile through 030. Beginners and average players matched on each attempt through 015, clearing 99.91% of 001–011 and 76.22% of 012–015. Across 016–030 the beginner rate was 77.84% and the average rate 82.21%. At 024 the rates were 36.52% and 49.41%, at 026 they were 72.66% and 80.86%, and at 029 they were 71.48% and 77.54%. The ordinary choice report still samples 128 players per profile. These simulations measure model behaviour and need comparison with human play.

### Earlier connected Salt comparison

The following Salt, setup, refill and beginner transition results predate the progressive player model.

The [blind campaign player](../../test/blind_difficulty.dart) remembers lessons and practice across one visit to each deal. The two groups of 256 players made 81,920 first attempts. All 160 combined estimates met their individual targets.

| Group | Deals | Before connected Salt | Wins / attempts after | After | Lowest to highest after |
|---|---:|---:|---:|---:|---:|
| Tutorials | 26 | 99.86% | 13,295 / 13,312 | 99.87% | 99.22–100.00% |
| Normal | 114 | 80.64% | 47,391 / 58,368 | 81.19% | 76.37–84.96% |
| Hard | 11 | 50.20% | 2,832 / 5,632 | 50.28% | 45.90–53.13% |
| Extra Hard | 9 | 24.78% | 1,173 / 4,608 | 25.46% | 21.48–29.69% |

With [connected Salt](../mechanics.md#playable-fool-prologue) on the previous catalog, 92 levels exceeded their upper bounds and two fell below their lower bounds. The final revision adjusted 98 levels, changing quotas on 61, budgets on 66, Salt intervals on 20 and Salt stock limits on six. Some boards needed more than one change. Every layout, lesson path, goal type, difficulty label and refill seed stayed the same. Candidate comparisons used simulated decisions. Saved solutions verify play separately. The fixed decision groups were rerun during tuning, so these results describe the calibrated sample.

### Setup and refill sensitivity

Run `dart test/blind_variants.dart 32 > build/variants.csv`. Each of eight draws pairs the same 32 blind players across three campaigns. The first uses the catalog. In version 102 the second varies the deal seed on 249 boards, retaining the original stream for multi-step lessons whose later strokes may rely on a particular fall. The third uses the second campaign’s streams and exchanges two different unnumbered suits on each of 218 boards without scripted lessons. This preserves the suit counts and all special pieces. The seed can also affect shuffles and other random effects. The changed flags distinguish direct variation from earlier learning. These experiments run outside the app.

Sample within the chapter’s existing rules. Try changes to budget and quotas together. On teaching boards, test the availability of an extra matching card or a slower supply before lengthening a sequence. Compare results on the same decision seeds, preferring levels with several viable openings and frequent goal progress inside long combos. Recheck the full campaign after selecting candidates. Keep the replay evidence independent of selection.

Version 102 samples 66,560 first attempts per condition. This sensitivity study plays each board without campaign pace history. Use the [two campaign cohorts](campaign-checklist.md#animal-boards-and-hint-styles--version-102) for the difficulty decision.

| Simulation | Tutorials | Normal | Hard | Extra Hard |
|---|---:|---:|---:|---:|
| Authored | 97.97% | 79.11% | 42.22% | 31.36% |
| Varied stream | 98.28% | 79.31% | 40.95% | 26.00% |
| Varied stream and opening | 98.28% | 78.72% | 41.85% | 27.62% |

The following earlier comparison used levels 001–160, with varied streams on 148 boards and changed openings on 132.

| Simulation | Tutorials | Normal | Hard | Extra Hard |
|---|---:|---:|---:|---:|
| Authored | 99.8% | 81.1% | 50.0% | 26.0% |
| Varied stream | 99.8% | 81.3% | 51.8% | 26.6% |
| Varied stream and opening | 99.8% | 81.0% | 52.1% | 27.3% |

The largest deviation with varied streams was 035 at 66.80% against its 50% target. The authored bands do not guarantee the same difficulty for every draw.

Across 38,400 paired visits per revision on 011–160, the share with at least one free combo of three or more waves advancing a goal changed from 78.17% to 77.80%. Those long combos removed 4.82 to 4.89 goal units per visit. The mean number of productive combos changed from 2.89 to 2.83 and the mean number of distinct free gesture types from 6.58 to 6.47. These are simulated actions. Player satisfaction still needs human testing.

The calibration test writes `build/element-choices.csv` from 128 campaign attempts per blind profile and level. Both reports run without saved solutions. The [campaign replays](../../test/element_campaign_test.dart) and [move-order checks](../../test/element_move_orders_test.dart) verify regressions separately.

The [experimental calibration review](../product-requirements.md#experimental-calibration-review) covers blind players, adaptive refills and returns after an absence. Adaptive and return experiments run separately from the campaign audit.

### Beginner transitions and replay coverage

Across 2,560 first attempts on 011–030, blind beginner wins changed from 533 to 681. At 012 they changed from 37 to 23 out of 128. At 022 they changed from 0 to 16. The simulation skips the optional reserve example there. Inspect the profile rows for individual transitions even outside the beginner review window.

The English Flutter app harness exercised all 150 Salt levels using the engraved deck, including launch, gestures, progress, stars and return to the path. The Tarot Duo Tests simulator also exercised the shared Salt hint at 011 on iOS. The seven [replay files](#where-things-live) contain 1,469 routes, including a clear, alternate, recovery and loss for each deal.

### Earlier transfer from guided to independent play

Run the [journey collector](../../test/blind_journey.dart) with 128 seeds per profile. On turns without any displayed example, `noticed` lists gesture types in the sampled options and `unaided` lists types actually played. Both are sets per visit. A fallback gesture can be played when the sample is empty. Count visits with a gesture at least once, including losses. A mechanism that can trigger passively, such as Rite, has no separate gesture count.

The comparison below uses identical deals and decision seeds before and after adding [lesson memory](../product-requirements.md#experimental-calibration-review). It includes the visible suggestion at 041 and all subsequent changes to practice and board state. Model changes affect how often players clear and how many turns they have to use a gesture. These simulations do not establish human success rates.

| Profile and unprompted gesture | Visits | Considered before → after | Used before → after |
|---|---:|---:|---:|
| Beginner · fill on 006–010 | 640 | 635 → 619 | 541 → 491 |
| Beginner · diamond on 017–020 | 512 | 31 → 131 | 23 → 118 |
| Casual · diamond on 017–020 | 512 | 116 → 266 | 104 → 245 |
| Casual · stamp on 042–050 | 1,152 | 88 → 111 | 35 → 58 |
| Casual · ice trace on 057–060 | 512 | 204 → 184 | 106 → 81 |
| Casual · cracked blank on 072–075 | 512 | 489 → 488 | 319 → 398 |

A visit can lack a matching opportunity. For example, the stamp figures include every visit in the window, even on deals without a stamp. Consideration can fall when another move takes a slot or the player clears sooner. The ice figures count deliberate traces only.

On 012–030 blind beginners made a requested rank by direct fill in 1,910 of 2,432 visits, up from 1,471. Clears rose from 155 to 370. On 024 only two of 128 cleared. On 031–160 casual clears rose from 4,745 to 9,877 of 16,640 and average clears rose from 12,415 to 15,106. The large change warrants comparison with human first attempts before using these profiles to change budgets. The separate difficulty calibration still sets the budgets.

### Rank goals and learner checks before lesson memory

Levels 126, 127, 128, 134, 139, 140, 146, 149, 157 and 160 now request a Two, Three or Four in place of a Seven or Eight. The high cards remain available. The following comparison uses 128 first visits to each board per profile, with practice carried from 001. Both versions use the same decision seeds. Budgets also changed, so the comparison measures the whole revision. Builds count attempts with a direct fill of a still-needed rank. A card supplied by a shape or changed by Grow is outside that count.

| Blind campaign profile | Builds / 1,280 | Clears / 1,280 | Productive combos / all combos | Goal units per combo | Three or more waves |
|---|---:|---:|---:|---:|---:|
| Casual | 222 → 915 | 179 → 282 | 4,194 / 5,682 → 4,410 / 5,304 | 3.81 → 4.09 | 3,463 → 3,304 |
| Average | 539 → 1,196 | 559 → 935 | 4,356 / 7,292 → 4,964 / 6,200 | 3.09 → 3.71 | 4,466 → 3,895 |

Sum the decreases in unfinished counters across all free combos and divide by the number of those combos. Other free strokes removed 0.41 units for casual players and 0.62 for average players on the revised boards. These are observed differences between chosen actions. They do not isolate the effect of an extra wave. The decline in long combos is a cost to watch. On 149 only six casual attempts cleared the Extra Hard deal.

The learner check now covers 001–030. With one fewer Salt on 021, learner clears rose from 209 to 237 out of 512. One more move and a different refill seed on 024 raised clears from 162 to 208. Two extra moves on 026 raised clears from 217 to 256. The existing learner jump on 012 remains the only review flag. Across all 160 deals the move-order check found a winning alternative at each of 1,245 free reference decisions. The background iPhone touch replay cleared all 13 changed deals. Before lesson memory the separate blind beginner profile saw only 4, 0 and 2 clears in 128 visits to those boards. That version sampled three gestures and gave no value to deliberate setup. Keep this failure visible alongside the calibrated learner results. The casual profile keeps its practice after 030. Persistence here means continuing after losses, without assuming extra foresight or a return from a hiatus.

### Mechanic distribution across 001–160

After the five opening changes below, a second pass compared all 160 deals. The Fool chapter keeps its guided progression. In the six later chapters, 22 deals bring back one familiar component apiece. The new placements keep every objective, first lesson, refill seed and chapter power. A stamped blank can move before the matching trace reaches it. Each new stamp has a winning fill in the replay tests.

Count a mechanic once per opening, regardless of how many cells it occupies. The gap counts consecutive boards without it after its debut, including the run through 160. The last column counts average blind attempts using a matching free gesture at least once across the campaign. A wall can break in several ways, so it has no dedicated gesture count.

| Mechanic | Openings before → after | Longest gap before → after | Attempts using gesture before → after |
|---|---:|---:|---:|
| Suit stamp | 1 → 8 | 119 → 31 | 76 → 267 |
| Stone wall | 30 → 34 | 62 → 20 | — |
| Ice | 10 → 13 | 56 → 23 | 376 → 491 |
| Cracked blank | 11 → 14 | 39 → 25 | 995 → 1,222 |
| Mercury | 12 → 13 | 58 → 37 | — |
| Roots | 10 → 11 | 24 → 17 | — |
| Tin | 21 → 22 | 12 → 7 | — |

Transmute on 123 and the Fool on 142 can both be saved for the whole board. The average player used them in 92 and 43 of 128 attempts respectively. Count these separately from trumps offered later by the supply.

**Choosing the deals.** Sample locations among eligible cells on unguided levels. Compare the unchanged deal and candidates with the same decision seeds. Look for different winning starts, casual clears, three-star finishes and actual use of the returning mechanic. For footprint trials, sample an edge and a connected pair of pips, or shorten a board while preserving its key cells. Draw nearby budgets within the tier band. Try higher difficulty only where the four-Normal spacing allows it and a delayed decision justifies it. Recheck every candidate at its own cap because supply pacing can change. Select the catalog before generating replay proofs. The draws happen during authoring. The numbered deals stay stable on retry.

| Level | Footprint | Moves | Tier | Average calibration wins / 512 |
|---|---|---|---|---:|
| 043 | 8×7 → 8×8 | 32 → 24 | Normal → Hard | 237 |
| 110 | 6×6 → 6×7 | 29 → 28 | Normal | 406 |
| 119 | 6×6 → 7×6 | 26 → 27 | Normal | 389 |
| 130 | 6×7 → 7×7 | 28 → 29 | Normal | 413 |
| 136 | 7×8 → 7×7 | 29 → 28 | Normal | 372 |
| 147 | 6×8 | 36 → 35 | Normal | 418 |
| 148 | 8×7 → 8×6 | 36 → 35 | Normal | 413 |

On 043 spending the long Wand row on a Four changes which Wands can reach the stamp after the fall. The Hard deal cleared in 122 and 115 average attempts across the two cohorts. Learners cleared only 76 of 512. The 24-move Hard trial on the original footprint of 062 cleared in 185 of 512, so it stayed Normal. The campaign uses 12 footprints and 22 distinct move limits.

**Blind campaign check.** With 128 attempts per profile per level, average wins went from 15,496 to 15,359 of 20,480. Casual wins went from 6,889 to 6,868. The average profile’s mean effective number of winning opening types stayed at 3.70. The leading opening’s mean share rose from 21.8% to 22.0%. Practice carries over between boards. Treat these as simulated comparisons. They cannot establish player satisfaction.

Check the difficulty jump at 043 and the stamp on 139 in human play. Only four average attempts filled that stamp. On 147 average wins fell by 22 of 128 even though the effective number of winning opening types rose from 3.84 to 4.43. The calibration and campaign profiles have different attention and practice models.

The move-order checks found a winning alternative at all 1,229 free decisions on the 160 reference clears before the rank changes. The Scenic touch check on the background Tarot Duo Tests iPhone covered each revised board, including the preview, gestures, completion and return to the path.

### Combos on a single trip through 001–160 before the rank changes

Run `dart test/blind_journey.dart 128 | python3 test/summarize_journey.py > build/journey-windows.csv`. The [collector](../../test/blind_journey.dart) follows beginners through 030 and the four other profiles through 160, retaining practice and taking one attempt per level even after a loss. The [summary](../../test/summarize_journey.py) computes windows of 1, 5, 10 and 20 levels within each journey before averaging across journeys. Add `--vary-seeds` after 128 to draw fresh decision seeds at every stop. Both modes keep the authored refills and omit the reserve. The standard mode matches the campaign comparison above.

Each free stroke that the game presents as a cascade counts as one combo. The first wave counts towards length. A shape followed by one firing therefore counts as two waves. Report three or more waves as a separate measure of longer chains. Count a combo as productive if at least one unfinished counter advances over the stroke. This can miss useful setups. Required guide turns are separate. Optional suggestions count as free play. The player gets no forecast of the cascade from this instrumentation.

For the average profile, each percentage below counts attempts including losses. Early means a combo in the first five free turns. Quiet means at least ten consecutive free turns without one, even on a board with a long combo earlier. Longer attempts have more opportunities for both. The first four levels precede card building.

| Chapter | Clear | Any combo | 3+ waves | Early | Quiet | Combos per attempt |
|---|---:|---:|---:|---:|---:|---:|
| Fool | 91.0% | 78.2% | 59.5% | 42.2% | 46.7% | 2.1 |
| Magician | 70.7% | 98.4% | 83.5% | 44.9% | 54.0% | 3.3 |
| Popess | 68.8% | 98.3% | 78.2% | 41.8% | 58.4% | 3.1 |
| Empress | 78.8% | 93.8% | 67.0% | 46.2% | 60.6% | 2.7 |
| Emperor | 77.6% | 97.1% | 75.4% | 52.1% | 62.2% | 2.8 |
| Pope | 64.4% | 98.9% | 89.0% | 74.8% | 45.9% | 4.2 |
| Lovers | 72.3% | 99.9% | 92.3% | 88.9% | 43.2% | 4.2 |
| Campaign | 75.0% | 94.7% | 77.3% | 54.4% | 53.3% | 3.1 |

**Where to playtest.** Focus on the transition from the archive to the orchard. On 071–075, 74 of 128 casual journeys lost all five first attempts. Across 076–080 average players won 595 of 640 attempts but only 272 produced three waves. Keep the lesson on 076 and the rest on 080. Try an earlier payoff for a deliberate fill on 077. At 083, only 13 of 128 average attempts produced three waves. Fours were unfinished in 75 of the 83 average losses. Test a route from the rooted outline into a fill that creates the next Four.

On 107 only 12 of 128 average attempts had an early combo and only 131 of 329 combos advanced a counter. The Six quota was unfinished in 52 of 53 losses. Try leaving a six-pip path to the cracked blank after the first chain. At 139 every average attempt reached three waves, with seven combos per attempt and only 53 wins. The Seven quota remained unfinished in 73 of 75 losses. Check whether Rite can help earn a needed Seven. On 126 every one of the 66 average losses still needed Sevens, even though 126 of 128 attempts reached three waves.

**Variety and difficulty.** Rectangles and numbered taps started 57,864 of 64,459 average combos. Rectangles alone started 80.1% on 016–025. Taps started 66.0% on 098–107. Repeating a gesture can reinforce a lesson. Check whether the player has a reason to alternate between triggers later. A three-wave combo occurred in 76.5% of average wins and 79.6% of average losses. This measures exposure to a possible highlight, not enjoyment or the likelihood that a player will return. Casual players saw ten quiet turns in 77.6% of attempts, compared with 20.6% for experienced players. Observe each group separately.

**Decision seed check.** Changing the decision seed at every level left 076–080 as the lowest five-level stretch for three-wave combos after onboarding (42.8% against 42.5%). On 071–075, 76 of 128 casual journeys lost all five attempts with fresh draws. Forced progression lets us examine later boards even after failures. It does not predict how often people will retry or give up.

The window columns `trigger_share` and `progress_share` measure the largest share from a single gesture type within each journey, zero when there were no events. Progress counts individual units of quota gained. `multiple_options` measures turns with two or more gesture types in the player's sample. These can still lead to similar outcomes. `stalled` counts attempts with three consecutive free turns without quota progress, including deliberate setups. `stalled_win` and `near_limit_win` are shares of all attempts. The latter counts wins with at most two moves left. `all_losses` measures whole windows.

### Element interactions on the same journeys

A long chain can still leave the player needing a specific card. Of 5,121 average losses, 3,470 ended with at least one required rank unfinished. In 2,764 of those losses, the player had already triggered three or more waves. The corresponding counts with independent decision draws were 3,514 and 2,771 of 5,098. The window columns `rank_unfinished` and `chain_and_rank_unfinished` use all attempts as the denominator. Count each failed attempt once even when several ranks remain.

The offline interaction study followed casual, average and experienced players on the standard seeds. Results below use average players. Co-occurrence means both pieces were present before a free stroke at least once. Joint credit means both counters advanced on the same stroke. A secondary hit can occur even where a counter is absent or already complete.

- **Salt and Sulfur.** Of 34,843 mixed traces, 26,442 advanced multiple goals. Only 2,640 hit a numbered card with a spark. These traces usually pay off through collection.
- **Tin and Copper.** The two appeared together in 1,408 attempts. Tin reached additional Copper in 1,345 and both counters advanced together in 1,214. The additional Copper was outside the original hit set, including reflections.
- **Silver.** A reflection armed a numbered card outside the initial hit set and queue in 1,151 of 2,560 attempts with Silver. Of 1,564 such strokes, 1,186 reached three waves. On 153 Silver reached Tin in 90 of 128 attempts, but no Tin line added another piece. On 148 a reflection reached Tin and resonance added metal in the same stroke in 48 attempts. These effects can overlap without the reflection being the sole cause.
- **Mercury.** Mercury converted Salt in 754 of 1,664 attempts with a bead present. The combined Salt and burning Sulfur effect occurred in 262 attempts. Mercury and Iron never appeared together before a free stroke and no explosion hit Iron.

**Matched tests in a disposable engine copy.** For each unguided board, fork the incoming practice state and reset the same decision seed. Compare a single modified effect with the normal deal. Carry only normal practice forward. All 61,440 normal deals matched the unmodified journeys on stars, moves, combos and long combos. The comparisons include subsequent differences in decisions and falls. They are screening results from fixed boards, not player ratings or adopted rules.

| Effect withheld | Unguided deals | Average clears with → without | Attempts with 3+ waves with → without |
|---|---:|---:|---:|
| Silver reflections | 18 | 71.1% → 66.2% | 92.2% → 89.8% |
| Tin lines | 20 | 64.9% → 61.7% | 90.4% → 88.3% |
| Rite echoes | 10 | 58.4% → 55.5% | 96.7% → 93.1% |

On 11 unguided Mercury deals the trial that protected one-hit Salt from conversion raised average clears from 50.2% to 53.3%. Explosion exposure fell from 14.2% to 10.0%. On 027, 055, 072, 074, 075, 077, 083, 107, 122, 126, 139, 148 and 157, choosing randomly among numbered cards on each spark line when available raised card-hit exposure from 11.2% to 27.3%. Three-wave exposure stayed at 66.7%. On 075 it rose from 50.0% to 63.3%, while on 074 it fell from 85.2% to 79.7%. Test local placement first. Keep the distinction between a reliable source of progress, a dramatic chain and a hazard that creates pressure.

### Earlier five opening changes across 001–160

The [blind campaign comparison](../product-requirements.md#experimental-calibration-review) used 128 attempts per profile on the catalog at `8d689bf` and again after the five opening changes. Both runs used the same corrected Purification estimate. Practice carries between levels, so later differences can include earlier learning. No move limits, goals or live supply seeds changed. Each pair below runs from the original to the revised opening. Opening measures use the average blind profile.

| Level | Casual wins | Average wins | Effective opening types | Leading opening’s share of wins |
|---|---:|---:|---:|---:|
| 026 | 15 → 13 | 89 → 89 | 4.30 → 5.47 | 27% → 19% |
| 060 | 45 → 62 | 106 → 100 | 1.00 → 1.23 | 9% → 7% |
| 095 | 33 → 46 | 117 → 120 | 2.56 → 2.55 | 74% → 75% |
| 140 | 12 → 11 | 42 → 59 | 4.42 → 4.32 | 31% → 20% |
| 145 | 75 → 78 | 116 → 119 | 4.00 → 3.85 | 19% → 15% |

**Independent check.** Each profile also played 512 isolated attempts on each version of these levels. Use the first 512 draws of Dart’s `Random(20261219).nextInt(1 << 30) + 50000` with a single generator, reusing that sequence across boards, versions and profiles. Both comparisons used zero extra interest in complex moves.

- **026.** The new rectangle accounted for 44 of 381 average wins. Effective types rose from 4.49 to 5.30. Casual wins fell from 62 to 51. Check whether the extra opening distracts new players.
- **060.** Average attempts using diamonds rose from 76 to 145. Sparks still opened 396 of 411 wins. This is a change in mid-deal play more than in opening strategy.
- **095.** Casual wins rose from 148 to 168. These runs included the former Sulfur suggestion on this rest level.
- **140.** The improvement in campaign wins did not repeat in isolation. Average wins went from 201 to 198. Experts opened 499 of 512 wins with the same rectangle on both versions. The encounter still needs human review.
- **145.** Average players used Transmute on 328 attempts and won 485 deals, up from 467 wins. Only 15 wins opened with the Magician. Players usually saved the power for later.

The [move-order checks](../../test/element_move_orders_test.dart) found a winning alternative at all 1,240 free decisions on the 160 reference clears. The five changed deals passed English touch replays with the engraved deck on the Tarot Duo Tests iPhone simulator, including preview, gameplay and return to the path. Human satisfaction was not measured.

### Blind deal sensitivity

The [independent draw experiment](../product-requirements.md#experimental-calibration-review) used `dart test/blind_calibration.dart 32 --campaign --deal-seed=73` and repeated with 174, 275 and 376. All five profiles visited every level. The 28 levels with guides kept their seeds. Among the 132 remaining levels the median range between the highest and lowest average-profile clear rates was 12.5 percentage points. Fourteen levels spanned at least 25 points. Each sample is small and earlier deals can change practice.

Follow up the two widest ranges and four revised deals with fresh average blind players. Use decision seeds 20000–20511, no interest bonus and the same four deal draws. The counts below are wins out of 512 per column.

| Level | Authored | 73 | 174 | 275 | 376 |
|---|---:|---:|---:|---:|---:|
| 043 | 141 | 152 | 135 | 134 | 141 |
| 136 | 374 | 349 | 285 | 406 | 338 |
| 139 | 244 | 19 | 27 | 225 | 198 |
| 144 | 328 | 317 | 327 | 293 | 318 |
| 147 | 351 | 337 | 300 | 361 | 353 |
| 156 | 339 | 236 | 379 | 338 | 310 |

At 144 the range narrowed to 34/512, or 6.6 percentage points. At 156 it remained 143/512, or 27.9 points. The shorter staircase on 136 also varied by 121/512, or 23.6 points. Both are sensitive to the refill draw. The 043 results stayed low across all draws. Its first decision and budget deserve playtesting. The [stochastic comparison](../design-notes.md#stochastic-balancing) uses a different decision model from the tier check above.

## Earlier campaign studies

Each study describes the boards, rules and artwork at the time. References to Scenic, Minimal and Abstract identify historical runs. Current builds use the [engraved deck](../deck-reference.md#engraved-deck).

### Move budgets and ratings through 140

The Normal target from 012 fell from 80% to 75%. Of the 114 Normal boards in this range, 28 lost one move, 40 lost two, 15 lost three and two lost four. At the 24-move minimum, 012–015 ask for more suit progress, 017 and 030 ask for more Salt and 092 asks for one more Two. The other 22 Normal boards keep their goals and move limits. Onboarding, Hard and Extra Hard retain their goals, limits and clear targets. All boards use the [remaining-move rule](../mechanics.md#playable-fool-prologue).

Across both cohorts the average profile cleared 44,146 of 58,368 Normal attempts from 012 (75.6%). Of 114 boards, 113 landed in the 70–80% band. On 012 the average profile cleared 410 of 512 (80.08%). The two samples were 202 and 208 wins out of 256. The learner profile dropped from 512 of 512 on 011 to 331 of 512 on 012 (64.6%). Keep this transition under review in human playtests. Further increases to the Sword goal risk widening that gap. The board already uses the minimum move limit.

The learner profile also cleared 240 of 512 on 017 and 254 of 512 on 018. In the average profile’s holdout, 62 of the 63 losses on 017 left Salt unfinished. On 018, 41 of 63 losses left Threes unfinished. These simulations identify counters to watch when players first meet the new Salt deals.

The earlier calibration report counted these ratings among wins on the second set of decision seeds. The rates describe simulated play. The move budget alone sets each star cutoff.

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

The ten deals with a scheduled Fool kept their openings, supply seeds, goals and move limits. The earlier calibration found no regressions against the previous baseline across 140 levels. On 021 the average profile cleared 419 of 512 attempts, up from 391. The learner profile cleared 237, down from 262. From 021 the average profile sets the budget. Human first attempts remain unmeasured.

The [move-order checks](../../test/element_move_orders_test.dart) found winning alternatives at all five free decisions on 021’s reference route. The English Scenic iPad simulator replay checked the launch, the guided tap and the Salt diamond. The [touch replay](../../test/element_board_ui_test.dart) cleared all 140 levels in English Scenic at 393 × 852 Android widget dimensions. [Fool replay evidence](00-the-fool.md#replay-evidence)

### Building requested ranks

The [campaign](../../assets/puzzles/elements.json) revision raised starting quotas on 117 boards. All 140 playable deals pass the [minimum quota checks](../../test/element_campaign_test.dart). The rank supply change affects 016–140. Move limits changed on 113 boards. All tiers, seeds and board dimensions stayed the same.

The [card checks](../../test/element_campaign_test.dart) inspect the arrivals before each blast and after the final fall on saved routes. The [move-order checks](../../test/element_move_orders_test.dart) exercise alternatives after the compulsory strokes. The [English Scenic touch replay](../../test/element_touch_replay.dart) covered all 140 levels at 393 × 852 Android widget dimensions. A separate iOS simulator run played the five-goal deal on 042 through to the win screen.

The two cohorts together give 512 simulated attempts per profile per level. From 012, the average player cleared 80.3% on the 114 Normal boards, 51.1% on the seven Hard boards and 26.4% on the eight Extra Hard boards. The combined estimates on 030, 088 and 098 were above their target bands. Those on 107 and 113 were below. None failed the two-cohort interval check. Before fitting level-specific cutoffs, the saved six-move clear on 049 earned three stars, though no average-player holdout win did.

The simulated player in that study could notice a matching fill when paying attention to a rank. To measure how much this matters, the comparison below repeats the same seeds on the same deals using the earlier random sample of card actions. Each figure counts average-player wins out of 512. Long builds are the main risk to check with human players.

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

The two earlier profiles split their attention while several counters are open. Both start with an empty reserve. Each win rate below combines two cohorts of 256 simulated attempts per board. Every learner attempt on 001–011 cleared. All 129 subsequent boards finished within five percentage points of their assigned win rate. Human first attempts remain unmeasured.

| Tier from 012 | Boards | Average-player wins | Learner wins | Three stars among average-player holdout wins |
|---|---:|---:|---:|---:|
| Normal | 114 | 81.5% | 57.2% | 7,880 / 24,058 (32.8%) |
| Hard | 7 | 52.3% | 23.8% | 133 / 972 (13.7%) |
| Extra Hard | 8 | 26.8% | 9.7% | 60 / 563 (10.7%) |

Each reference clear earned three stars under the previous remaining-move rule. The tier targets measure wins of any rating. Across the 140 average-player holdouts, 69 of 28,409 wins took four paid moves or fewer. On 010, 024 and 139 those counts fell from 48, 16 and 33 in the first small-quota pass to 3, 7 and 0 with the revised deals. The [foundry results](05-the-pope.md#earlier-playtest-checks) cover 129 and 140.

This earlier review used learner results through 020 and retained later learner scores for comparison. From 012 we compare average-player wins with the tier targets. The five later boards previously flagged for learner drops (024, 067, 083, 088 and 097) kept their deals.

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

These comparisons are historical. The [campaign audit](../../test/element_play_calibration_test.dart) now records free decisions, clears and recovery across live draws. The [observer tests](../../test/element_move_orders_test.dart) check that measurement leaves choices and campaign history unchanged.

## Entry

| Field | Question |
|---|---|
| **Level and title** | Its number, name and story goal |
| **State** | *Brief*, *authored*, *shipped*, or *recheck* when a rule change affects it |
| **Role** | Debut, practice, combination, reprise, twist, rest, hard or encounter |
| **Debut** | The one new thing, or none. It must match the [schedule](../campaign.md#schedule). |
| **Goals** | Each target, its suit, goal or requests, power and movement |
| **Supply** | Opening stock, refill sources, scoring units and any required lesson arrivals with the gesture each enables |
| **Teaching** | Live cue, compulsory or optional input, valid alternative, remaining work after required steps and after all suggestions |
| **Evidence** | Revision, saved-deal compatibility, replay and device checks, calibration where affected and any remaining gaps |
| **Decision** | What the player chooses between, and what each choice costs |
| **Payoff** | The stroke that does two jobs or completes a visible chain |
| **Losing line** | A reasonable mistake that can lose the level |
| **Recovery** | What a weak move costs and how to come back |

Chapter files show level, title, role, goals and decision in a table. Add the remaining fields under the table when a level is authored.

## Making a level

1. **Plan the mechanics.** Follow [practice and rotation](../product-requirements.md#practice-and-rotation). Choose the player’s decision within the approved set before setting objectives.
2. **Place the goals and a few cards around it.** Building backward from a satisfying fall works well.
3. **Set the lanes.** Check where pieces can fall and which goals a single stroke can advance. Set quotas with the [difficulty and move budget](../product-requirements.md#challenge-hints-and-fairness).
4. **Set the supply.** Check [adaptive refills and tutorial constraints](../mechanics.md#refill-variety) for element deals or [choose a rank mix](../mechanics.md#choosing-a-rank-mix) for ranked deals.
5. **Make at least two approaches work.** Aim for three on ordinary levels. Approaches differ in the target, resource, fall or power they use.
6. **Play a weak move and carry on.** Keep a recovery within the limit.
7. **Validate it.** Follow [level validation](../product-requirements.md#level-validation). Mark affected entries for recheck after shared changes. Reconcile open items in the [campaign checklist](campaign-checklist.md) before reporting completion.
