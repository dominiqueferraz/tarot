# Campaign rebalance work list

Use this list for the combined campaign on local main. The [mechanics reference](../mechanics.md) owns gameplay decisions. The [campaign checklist](campaign-checklist.md#refill-playtest--version-133) records results by build. The [validation requirements](../product-requirements.md#level-validation) apply throughout.

<a id="resume-here--human-playtesting--version-125"></a>

<a id="resume-here--human-playtesting--version-128"></a>

<a id="resume-here--human-playtesting--version-130"></a>

## Shared refill demand · version 138

See the [personal comparison](campaign-checklist.md#shared-refill-demand--version-138). Check 023 and 048 in particular for Salt availability while extending Gilding. Keep the two 7.5% roll checks separate from shape use.

## Goal parcels · version 137

Check the [hit and stock study](campaign-checklist.md#goal-parcels--version-137) before comparing new playthroughs. Separate Salt shortages, hardened pieces, risks to Gilding and late arrivals. Level 049 now gives 13 moves.

## Connected refills · version 136

See the [January 1 branch checks](campaign-checklist.md#connected-refills--version-136) for 049 and the separate Salt and Gilding outcomes. The earlier pilot below predates the refill changes.

## Human playtesting · version 133

On January 1 the owner requested promotion of the combined refill changes for playtesting and deferred rebalancing. Use local main with board version 133. The [playtest baseline](campaign-checklist.md#refill-playtest--version-133) identifies the catalog and checks. Separate these attempts from the introduction build (130) and refill pilots (131 and 132). Record whether players can connect incoming pips into longer traces and whether they use or defer authored trumps. Keep layouts, tiers, quotas and move limits unchanged during this comparison. The proposed Silver exchange on 259 was never applied.

1. Record build and device, prior exposure and whether the player starts fresh or returns. Incompatible runs reset to 001 on version 133. Follow [recording and export](../playthrough-diagnostics.md) before using Reset levels, which deletes the device’s attempt history.
2. Let players progress naturally. Keep first visits, retries, replays, departures, unfinished attempts and compulsory instruction distinct. Report how many players reached each level. Do not count unreached levels as losses.
3. For the first review, compare actual decisions on 049 and 108 with the simulated bottlenecks. On 049 check Scroll follow-through, coverage from spells, simultaneous goals and what remains with five moves left. On 137 and 191 note whether play ever appears to require an optional power. Keep any strategy explanations for after play.
4. Compare observations within a build and catalog before drawing conclusions about difficulty. Use only recorded actions and observations, leave unseen alternatives unknown and never reconstruct past deals. Retain wins as well as losses. Check where the simulated strategy diverges before resuming tuning.

The [earlier outstanding work](#consolidation--january-1--version-123) includes route and goal-review refresh, broader device checks and campaign balance. This handoff is for playtesting. It does not certify a release.

## Consolidation · January 1 · version 123

**Earlier scope.** The owner requested consolidation before any more layout experiments. Keep the current catalog and all concurrent work intact. The interrupted audit produced no totals. Both repaired audits finished. The [combined results](campaign-checklist.md#combined-audit--january-1--version-123) confirm 178 difficulty misses. Profile and rolling usage checks passed.

1. [x] Correct the independent-play failures on 137 and 191. The engine now checks actual Bell effects and can defer required Salt when every eligible number triggers Rite. Keep [Rite optional](../mechanics.md#arcana-reserve) in free play. The blind harness still reports a stall as an error.
2. [x] Both blind suites passed together after these corrections. The two additional failures in the combined run passed in a [focused rerun](campaign-checklist.md#combined-audit--january-1--version-123). Keep the same source and catalog for the audit. Repeat `bin/test test/blind_mechanics_test.dart test/blind_player_test.dart` together after further relevant changes. Consolidate equivalent cases and retain distinct outcomes.
3. [x] Verified both 256-player cohorts, the original 80 misses, first attempts, retries, paired controls and all five [choice profiles](campaign-checklist.md#profile-coverage-and-limits). The separate [rolling usage verification](campaign-checklist.md#mechanic-coverage) passed, including cracked blanks through 166 and rectangles through 219. Difficulty remains unresolved.
4. [ ] Recheck the current plan, combination exhaustion, rotations, openings, earned and pending stock, and final opportunities to hit delivered pieces. Verify the seven staged families, deadlines, cooldowns, reverse gestures, deferred material, every rank and play after all falls, spread and shape checks. Verify the ordinary drop, delayed rescue, missing-shape support, denied-outline repair, growth response and emergency tap separately. Keep the onboarding lessons and clear-rate requirement in force. Only the [onboarding follow-up rate](../mechanics.md#onboarding-follow-ups) was retired.
5. [ ] Refresh current winning, alternate, last-move, recovery and loss examples and the goal review after the engine stabilizes. Check live teaching, alternate gestures, motion, reduced motion, later waves and feedback in all three languages. Recheck save and between-deal resets with the current writer. Repeat affected analysis, Python and Flutter checks on the combined worktree. Record device coverage, remaining gaps and one current screen before handoff.

**Later work.** Rebalance every affected deal under the existing caps when layout work resumes. Repeat affected checks and both cohorts after further gameplay, tier, teaching, layout or budget changes. Preserve versioned evidence separately. Leave commits, promotion, push and release untouched.

## December 31 working record · version 122 and earlier drafts

The entries below preserve earlier work and open findings. Their status belongs to those drafts. The January 1 list above governs the next pass. See [version 122 evidence](campaign-checklist.md#goal-quantities--december-31--version-122).

- [x] Reconcile the owner’s version 122 decision with main at 5c03f64. Incorporate the covered-piece rules, Salt art, 019 and help changes. Remove archival fixtures and chapter copies. Current examples must be regenerated after a change.
- [x] Verify the voluntary diamond still clears six exposed grains on 019 with crystallised Salt and queued Scrolls. Check the hidden-piece comparison. Repeat if the opening or supply changes.
- [ ] The earlier route and calibration work remained open. The 317 checks before reconciliation applied only to the superseded build. The supply investigation included a movable Sulfur conflict on 062 and an incoming position with four blocked suit choices on 086. Preserve those constraints when evaluating current examples.

### Decisions and authoring

- [x] Diagnose why the old planner admitted 239 levels with a three and a run of 103. Add one shared quantity validator to planning, startup and recalibration, including all paces.
- [x] Vary totals across 260 deals, including obstacle quantities and Bell scoring units. Preserve the minimum of three, existing seed sources, unlocked mechanics, rank schedule and move bands.
- [x] Establish a baseline for the first 80 confirmed misses and cracked blanks. The pre-correction draft had zero confirmed misses but 109 raw misses. This does not validate the revised game.
- [ ] Reconcile the object registry, generated Dart types, planner, schedule, app and blind player. Count sliders and hatching as obstacles without adding counters. Treat Gilding as floor coverage. Verify that the new set of possible combinations is exhausted before a repeat or suit fallback.
- [ ] Check starting layouts with the live engine. Preserve 001–010 onboarding and compulsory gestures. Count optional guides as free choices. Check opening balance and [refill spacing](../mechanics.md#independent-shape-rolls). Reject oversized clears and clusters of obstacles. Protect player-created setups.
- [ ] Apply the 5% square/rectangle and independent 5% diamond checks to all incoming supply, including assistance, recovery and cascades. Measure actual new legal shapes separately from preserved setups, including rare free openings.
- [ ] Parcel objective stock. Verify counters include pending scoring units exactly once, release later batches as current pieces clear or moves run short, prefer lower separated locations and check the last batch is playable. Keep growth and floor features out of the refill queue.
- [ ] Verify Stone, Iron and Shutters stay fixed. Verify Flowers, Cogwheels, Shields, Bells and Mirrors fall, preserving state. Scrolls follow hosts and Elastic ends fall. Test successive falls, rotations, cascades, preview, save/resume and simultaneous effects.
- [ ] Update level entries, master rules, localized help and demonstrations in English, Portuguese and Spanish. Verify teaching, alternative legal gestures, motion and reduced motion, wave sounds and haptics.

### Verification after the supply changes

- [x] Test blind-player observations and decisions with the new movement and supplies. Pass both blind suites before accepting calibration results.
- [ ] Double-check adaptive planning at every pace, including the first refill, retries, carried learning, returning players, ahead/behind cases, recovery, late shortages and support. Confirm that adaptive paths cannot bypass quantity, shape, suit or batch constraints.
- [ ] Run planner, rotation, usage, rank, supply, opening and shape audits. Recheck every rolling window, including cracked blanks through 166. Keep all checks in force.
- [x] Separate in-range, low and high raw rates from the subset confirmed by both independent cohorts in the CLI, Flutter check and recorded evidence. Verify all counts against the CSV.
- [ ] Rebalance layouts and move budgets through a fresh 260-level audit with both 256-player cohorts and choice profiles. Recheck all 80 original misses, report every residual miss and repeat after changes.
- [ ] Rebuild live winning, alternate, last-move, recovery and loss replays. Verify every route and independently validate completion after guidance. Update level tables, review CSV and supply evidence.
- [ ] Use only current deals and reset incompatible saves to 001, including between deals. Preserve settings and logs. Run analysis, Python tests and affected Flutter checks on the final combined version.
- [ ] Verify the live app and capture one current screen. Report any unverified device interactions, outstanding checks and overlapping Salt artwork, help, checklist or version changes. Leave main, commits, push and release untouched.

### December 31 verification log

- The read-only adaptive review identified repeat detection, actual arrivals across waves, late stock, historical policy and reporting gaps. Recheck the full list on the final build.
- Both blind suites, moving pieces and goal checks passed together on the initial recoloured draft (71 tests). The later support changes reopen these checks. A small 40-player diagnostic on that earlier draft cleared 39.1% overall. It cannot replace either audit cohort.
- The owner confirmed that openings and refills should avoid same-suit areas. A successful roll with no placement can draw a numbered card. A denied outline that cannot be prevented by rearranging the incoming pieces can use a numbered card as a last resort. Exercise both paths and record them separately.
- The save suite exposed a missed bloom sound when a new Flower arrived on the same move. Count visible plus pending pieces when checking release sounds and demonstrations. Verify same-move arrivals in all languages.

- The previous full audit executable was no longer running and left empty output. Do not treat it as evidence. The two blind suites passed 53 tests before the latest changes. The Python discovery run passed 55 tests.
- Replaced seven obsolete recovery examples with paths from the current engine. Added explicit checks for a supplied growth response, a repaired move, progress on restore, the delayed card on 025 and a collision introduced only by the skilled pace. Verify on the final engine after any further changes.
- The unseeded replay audit found 1,321 invalid paths, 16 missing combinations and four missing outlet checks. The owner superseded historical replay. Replace invalid routes with current examples.

- The owner explicitly kept 001–010 as exceptions to opening balance and ready-shape limits. See the [supply correction](../mechanics.md#refill-variety). Count optional hints before playing them. The first diagnostic advanced through optional hints, which overstated free opening shapes.


### Rotation and stock pass · December 31

- [x] Reconcile avoidable repeats, check the full candidate pool and rerun the rotation tests. The revised plan passed all 55 Python checks. Reopen on each change to the plan.
- [x] Run both blind suites before using the revised diagnostic. The combined Flutter run passed 194 tests, including rotation, recovery, goal quantities, moving obstacles and resumed deals.
- [x] Check batch accounting after the facing correction on 234. Across 260 levels at ten paces, following the guide and then the first available move, every visible, pending and earned batch unit reconciled. No pending units remained at timeout. This does not establish that every final piece was reachable.
- [ ] Resolve 29 invalid replay paths and three missing combination examples on the current layout. Rebuild any further paths invalidated by calibration.
- [ ] Address the remaining difficulty shortfall. Check the late Ink spread on 243 and the combined workload on 049, 061, 066 and 103 before the next full audit.

### Supply and live teaching follow-up · December 31

- [x] Replace the diagnostic that stopped at the first non-shape action. Count legal shapes throughout the list. The stricter check exposed consecutive offers above the Normal limit. Recheck the final layouts after the changes to aligned pips and mid-wave Gold accounting.
- [x] Verify both blind suites before the two-cohort run on draft 143. Treat its results as diagnostic because the Tin, Iron, Shield and other teaching layouts changed afterward.
- [ ] Verify localized demonstrations after restoring teaching targets, falling labels and interaction paths. Recheck live paths for 066, 101, 103, 164 and 243.

### Opening and element stock revision · December 31

- [x] Follow the owner's instruction to keep the new cover and batch rules and test the corresponding interactions during play. Recheck the Bridge and Orchard tests after later layout changes.
- [x] Apply the later Iron decision to all 44 Iron deals. Remove every Iron reserve. Classify fixed gaps, hatches and slides, Canals, Gilding, Ink, Vines and Iron as opening-only. Verify the two hits on 102 and the remaining connected pair.
- [x] Keep Lead, Mercury and Gold as elements and distribute their authored stock across refills. Preserve delivery, conversion and splitting. Check current placements against cover priority. The owner confirmed Lead can arrive later.
- [x] Restore the immediate Vine cut on 099, Magpie steps on 188 and 198 and an opening Mirror on 192. Verify the remaining Mirror openings.
- [x] Prevent incoming Mercury batches from completing denied shapes. In 24 experienced journeys, 9,163 of 15,425 Normal turns after a free shape offered another shape (59.40%). No supplied outline failed its roll. The earlier version failed on 066, 083 and 148.
- [x] Recheck stock at all ten paces after prioritizing top-row delivery lanes and keeping two separated ingots on 187. Verify Lead, Gold and Mercury after resume.
- [ ] Finish current route examples and the fresh audit. The interrupted run at offset 880000 predates the Iron and element decisions. Do not report it as a completed cohort.


### Refill and calibration follow-up · December 31

- [x] Restore the current recovery examples for 103, 156, 179, 188, 203, 219 and 239. Replay all current outcomes and verify the move advancing two objectives from 011 onward. Exercise the 084 escort on its actual third move.
- [x] Verify delivery sounds with simultaneous falls and new Lead. Count the full height for each queued ingot. Verify later Lead, Gold and Mercury across checkpoints.
- [x] Record the owner's clarification allowing same-suit groups caused by successful random shape rolls. Keep the ordinary spacing check and reject solid lines. Check rearrangement of incoming Salt without losing its repeat history.
- [x] Run the full two-cohort diagnostic at offset 980000 and independently recompute the Wilson decisions. See the [checklist](campaign-checklist.md#goal-quantities--december-31--version-122).
- [ ] Resolve the difficulty and rectangle usage failures. The 980000 sample predates the extra rearrangement checks. Repeat after selecting layouts and budgets.
