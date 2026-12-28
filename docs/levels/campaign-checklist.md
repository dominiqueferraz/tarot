# Playable campaign checklist

Keep the [rules](../mechanics.md) and [planned mechanics](mechanic-plan.csv) authoritative. Check off a line only after verifying the indicated build. When a rule changes, reopen its checks for the affected deals. Record the revision, catalog version, tests, device coverage and remaining gaps. Keep prior evidence under its original version.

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

### Integration checks

- [x] On `codex/campaign-compatibility` based on `288916a` (board 90), Flutter analysis and all 62 tests in `campaign_compatibility_test.dart` and `resume_deal_test.dart` passed. Checked current checkpoints across all 260 puzzles, older formats and versions, a missing version between deals, retained settings and repeat launch using simulated preferences. The earlier run on `8d79de0` included the Arcana reserve suite and passed all 339 tests. Device upgrades and the combined board revision remain unchecked.

- [ ] Preserve version 90 as the Salt revision. Goal minimum, Knot lesson, intro hints and random refills independently use 91. Assign a distinct version to the combined incompatible revision. Verify the [compatibility reset](../mechanics.md#moves-lives-and-progress) on device from both an unfinished deal and the Path. Play 001, reopen and check compatible resume and retry.
- [ ] Recheck the [Fool lessons](00-the-fool.md#teaching-and-practice) after combining layouts, goals and refill changes. Revalidate required gestures across fresh draws on 001, 005 and 026. On 019, moving a Knot can change the shuffle and remove the practice diamond. Verify that the intended exercise remains available and the hint follows its actual coordinates. Check optional follow-ups on the board actually dealt.
- [ ] Recount all live and pace-adjusted targets, including obstacles. Verify enough reachable units, matching preview and tray, progress and completion. Check every affected debut, practice deal and later wave through the app.
- [ ] Run the [blind-player and campaign checks](../product-requirements.md#level-validation) on the combined version. Rerun both cohorts across all 260 deals with adaptive play. Record shortcuts, residual misses, device checks and gaps separately from the [version 90 results](spreading-boards.md#calibration).
- [ ] Record which chapter studies and gameplay crops were reviewed, and which were accepted for replacement.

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
