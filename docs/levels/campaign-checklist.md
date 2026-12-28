# Playable campaign checklist

Keep the [rules](../mechanics.md) and [planned mechanics](mechanic-plan.csv) authoritative. Check off a line only after verifying the current build.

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

## Current review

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
