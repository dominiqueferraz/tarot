# The Fool · opening deals

## Current campaign · 001–019

The [catalog](../assets/puzzles/fool.json) gives each level one board, guide and refill. The [campaign atlas](campaign-001-220.md#required-opening-sequence) records what each board teaches. The [replay fixtures](../test/campaign_replays.dart) record the exact routes. The [difficulty harness](../test/campaign_difficulty_test.dart) runs the clear, recovery and loss replays against the authored supply and probes for faster lines.

The engine verified all 19 reference clears, 56 alternate clears and a move-limit loss on every level. The reference counts are observed routes. Par and the move limit are the authored settings.

| Level | Board | Water cells | Par / limit | Reference clear |
|---|---|---|---|---|
| 001 · The Fool’s Step | 6 × 6 | — | 14 / 25 | 7 moves |
| 002 · Lamplighter | 5 × 6 | C3 | 12 / 22 | 5 moves |
| 003 · High Water | 6 × 7 | A1 | 9 / 18 | 7 moves |
| 004 · Quay Cord | 6 × 6 | A3, B3 | 9 / 18 | 7 moves |
| 005 · The Ferryman’s Fare | 7 × 6 | D1, D2, D3 | 11 / 20 | 8 moves |
| 006 · The Mooring | 7 × 6 | B2 | 10 / 20 | 9 moves |
| 007 · Two Pans | 8 × 8 | F3, C5 | 10 / 21 | 9 moves |
| 008 · The Mill Basins | 7 × 7 | — | 15 / 24 | 10 moves |
| 009 · Night Fishing | 8 × 8 | A3, H3, A6, H6 | 12 / 21 | 8 moves |
| 010 · Market Day | 8 × 10 | B10, F10, H10 | 16 / 24 | 9 moves |
| 011 · The Drawbridge | 5 × 7 | — | 4 / 12 | 3 moves |
| 012 · The Broken Road | 6 × 6 | C1, C2, C3 | 11 / 20 | 9 moves |
| 013 · Across the Channel | 8 × 8 | G1, H1, B2, C3, B8 | 11 / 20 | 10 moves |
| 014 · Lamp and Line | 6 × 7 | E2 | 11 / 20 | 7 moves |
| 015 · The Crossing | 7 × 7 | E3 | 15 / 24 | 9 moves |
| 016 · The Landing Light | 6 × 6 | B3 | 10 / 18 | 7 moves |
| 017 · Slack Water | 6 × 6 | C4 | 11 / 19 | 7 moves |
| 018 · Far Bank | 7 × 9 | C5, C6 | 13 / 22 | 13 moves |
| 019 · The Traveller | 7 × 7 | C2 | 13 / 22 | 13 moves |

**Diamond lesson · 006 The Mooring.** Close the 2 × 2 diamond C2 → D3 → C4 → B3 → C2. Four Swords at the tips and the four-point interior bonus cut eight strands at the bow. Swords elsewhere clear before the authored arrivals fall. Close C2 → E2 → E5 → C5 → C2 on the next move to score at both cords. The level keeps its rebalanced quotas of 48 and 52 strands.

**Diamond practice · 007 Two Pans.** Aim D4 → E4, then clear D3 → D4. The new Coin at D3 completes the 4 × 4 diamond F1 → H3 → F5 → D3 → F1, paying 10 to the east pan. Its outline goes around the pools. The reference clear uses ordinary scoring.

**Link certificate · 011 The Drawbridge.** The inlet at A3 occupies the board’s west edge. The opening, authored arrivals and every repeat of the A and B ribbons contain no Cups in those columns. An aimed Cup stroke would require Cups in A or B. A Cup rectangle reaching A3 needs an ordinary Cup corner in A. A diamond reaching A3 must use the inlet as its west tip, which requires an armed Link. The guided Wand diamond C1 → E3 → C5 → A3 → C1 creates the link, and the Cup trace E5 → D5 pays 2 to both inlets. A second pour finishes C5. The recorded loss uses the guide and spends the remaining moves without finishing C5.

The reference clears for 011–015 and 019 each advance two incomplete targets on the same linked aimed hit. Two distinct linking pairs clear 015. Separate cardless routes clear 012–015 and 019. The [touch replay suite](../integration_test/first_deal_test.dart) cleared all nineteen levels in Scenic, Minimal and Abstract across runs on iPhone 17e and iPhone 17 (iOS 27.0). It checked Link acquisition, preview silhouettes, and blocked strokes at the pools on 007. The iPhone 17 run also checked the 002 loss and retry, and language and theme persistence. A later pass replayed all recalibrated deals and checked the two Hard badges in all three themes on iPhone 17. Android replay remains unverified because Flutter could not locate an Android SDK.

### The Mooring, Two Pans and The Traveller

The replay lengths count paid strokes from a fresh deal.

| Deal | Scoring routes | Recovery | Last-move win and loss |
|---|---|---|---|
| 006 · The Mooring | Start with the diamond lesson, then use a rectangle to score at both cords. The reference clears in 9. | Clear B3 → B4 → C4 → C5 as a setup stroke that misses both cords, then recover in 13. | Finish both cords on move 20. The loss route uses the remaining moves without scoring after the guide. |
| 007 · Two Pans | Aim D4 → E4 and finish in 9, or reverse the trace and finish in 10. A rectangle enclosing both pools opens a 7-move route. | Clear B3 → C3 without paying either pan, then use the fall to clear in 10. | Fill both pans on move 21. A line that keeps favoring the east pan leaves the west at 31/48. |
| 019 · The Traveller | Link the cord at A6 and the lamp at D3. The reference shares a Wand hit, takes three ferry payments and clears in 13. The Coin-first cardless route clears in 14. | Open with A1 → B1 and miss the ferry. Finish the cord before catching later ferry visits and clear in 12. | The last Coin shot fills the fare to 17 on move 22. A setup stroke leaves the fare at 16/17. |

The [calibration records](../test/campaign_calibration.dart) capture the fastest observed clear, par, limit and named recovery for each deal. First-attempt difficulty still needs player observation.

### Opening practice and timed finishes

The guided checks on 001, 002 and 011 keep their original pace. The Drawbridge uses a diamond for its Link lesson. Far Bank and The Traveller are Hard. Far Bank asks the player to carry a Coin setup across berth changes and recover a missed pass. The Traveller asks the player to fit three ferry payments around work on both fixed objectives.

| Deal | Decision and result | Recovery and losing line |
|---|---|---|
| 003 · High Water | Clear C6 → C7 to drop the Cups for a rectangle and finish in 7. A direct Cup opening clears in 6. | Miss with E7 → E6 and recover in 7. The losing route reaches 34/43. |
| 004 · Quay Cord | Aim F3 → E3 → D3 into the cord and clear in 7. Open with a Sword rectangle to clear in 6. | Reverse the shot and recover in 7. The losing route reaches 38/43. |
| 005 · The Ferryman’s Fare | Start with the Coin rectangle across row 4 or aim F4 → E4 → D4. Both clear in 8. | Aim the same trace away from the pan and recover in 9. The losing route reaches 40/48. |
| 009 · Night Fishing | Start with a local Wand hit or come up from the lower bank. The two approaches finish in 8 and 6. | Reverse E5 → D5 and recover in 7. The losing route lights the lamp and leaves the cord at 35/39. |
| 012 · The Broken Road | The linked route takes 9. Leaving that square unarmed takes 10 along the same line. A different cardless opening clears in 7. | Spend the opening Coin row on a trace that misses both bells. Recover in 12. The losing route leaves the near bell at 25/27. |
| 013 · Across the Channel | Link the inlets at A1 and F6. The square scores zero, then a Cup aim from D6 → E6 shares progress. The reference clears in 10 and an ordinary Cup opening clears in 11. | Clear F2 → F3 away from either inlet and recover in 11. An off-target rectangle on move 20 leaves the mill inlet at 28/29. |
| 014 · Lamp and Line | Share a Sword hit and a Wand hit before Link expires. The linked route takes 7 and gains a move over the same opening unarmed. | Aim E3 → F3 away from the lamp and recover in 9. The losing route leaves the cord at 40/41. |
| 016 · The Landing Light | Aim at E1 and E2 as the lantern drifts. The reference finishes at E1 in 7 and the alternate at E2 in 10. | Spend an opening stroke on the lower bank and recover in 9. The losing route reaches 14/20. |
| 017 · Slack Water | Use the long opening Cup run and catch the barrel on a later pass. The reference finishes at E4 in 7 and the alternate at E3 in 8. | Miss from the lower bank and recover in 8. The losing route reaches 18/28. |

Each row has a separate replay that wins on the move limit shown above.

### Larger boards and staggered targets

| Deal | Target placement and supply | Verified approaches |
|---|---|---|
| 010 · Market Day | Lamp B3, inlet G6 and pan D9. Guided refill uses seed 1023 and equal suit weights. | Opening with either the inlet or the pan clears in 9. The reversed Coin shot at E9 → F9 also recovers in 9. The last-move Coin rectangle fills the pan to 34. A different rectangle leaves it at 33. |
| 013 · Across the Channel | Inlets at A1 and F6. Ribbons are `WCCO / CCW / SOWC / COSW / CCSW / COSW / CSWO / CWOC`. | The two inlets need 29 and 33 Cups respectively. Linking crosses the channel. The alternatives can fill each inlet independently. |
| 015 · The Crossing | Lamp A2, inlet D5 and pan B7. Guided refill uses seed 1528 and equal suit weights. | Each Link pairing clears in 9. A misdirected Wand shot at F2 → G2 leads to a cardless clear in 7. The last-move Coin rectangle fills the pan to 18. A different rectangle leaves it at 17. |
| 018 · Far Bank | The skiff visits E4, E5, F5 and F4 in order. Ribbons are `OWW / OSOW / OOC / OSC / OWSO / COW / OCSW`. | The 13-move routes finish at E4. One opens with a rectangle enclosing both water cells. The E5 → D5 miss recovers in 17. On move 22 the skiff can take its 26th Coin at E5. A setup leaves it at 25. |
| 019 · The Traveller | Cord A6, lamp D3 and ferry circuit E1–E2–F2–F1. Ribbons are `SSOS / WSSW / SSOW / OOOS / OOOW / OCOW / WSWO`. | The cord needs 30 cuts, the lamp 26 light and the ferry 17 Coins. The fixed targets form a Link pair at the opposite end of the board from the ferry circuit. |

## Earlier playable catalog

The layouts, routes and verification notes below describe the preceding campaign at commit 82ddd2b. That version used automatic links, Leap and randomized openings. Campaign numbering in those examples refers to that version.

## Opening variants

In the earlier playable catalog, each of the 16 Fool levels draws from four layouts on fresh entry. The layouts in the sections below are the authored reference boards. The preceding catalog stored three alternatives alongside each reference. Each rearranges ordinary suit pieces and uses the same quotas, move limit, par, hand, charges, guide and supply. Retry repeats the chosen layout and its deterministic refill.

An alternative keeps the reference counts for each suit, has at least as many pieces with an adjacent match in the full board and the lower half, and has no more two-suit checkerboards or fully isolated patches. The check counts 2 × 2 checkerboards and 3 × 3 windows with at least six pieces and no piece that can start an ordinary trace.

The [engine replays](../test/fool_deal_test.dart) check the shared winning and losing routes, guided suits, progress, links and marker timing across all four layouts. Recovery replays finish 002 in 10 moves after B1 → B2, 003 in five after A1 → B1, and 004 in seven after B2 → B3. In 008, the first alternative recovers from the missed hit in 18 moves. The other two recover from A1 → A2 in 15. The alternatives for 012 preserve the opening Cups and the skip column used in the drawbridge’s Reach certificate. The optional-card and recovery routes for 013 and 014 also work from every opening. In 015 the Leap and ordinary reference clears and the losing line work from all four openings. In 016 all four openings share two payment orders, a nine-move recovery after a misdirected fare, and last-move win and loss replays.

The earlier app replay cleared one distinct alternative per level in each of Scenic, Minimal, and Abstract on iPhone 18 Pro with Reduce Motion. It checked the preview, touch strokes, target counters and return to the path.

| Level | Shared clear | Paid strokes |
|---|---|---:|
| 001 | Six guide strokes, then the edge rectangle route | 10 |
| 002 | Score with Cups and recover from the fading lamp | 10 |
| 003 | Set up Cup rectangles around the inlet | 4 |
| 004 | Follow the linked-square guide and cut both cords | 6 |
| 005 | Start at the west pan and use Coin rectangles to finish both | 6 |
| 006 | Open with separate aimed hits, then feed all three targets | 10 |
| 007 | Fill both floats on the same stroke | 11 |
| 008 | Use eastbound hits after the ribbon setup | 14 |
| 009 | Drop Cups into the basin’s approach | 7 |
| 010 | Set up both scoring suits and use linked progress | 8 |
| 011 | Detour around the water to ring the bell | 2 |
| 012 | Make the first pour and finish with Leap | 2 |
| 013 | Use Leap from shelter and finish in the open | 7 |
| 014 | Use Leap to cut the cord and finish at the barrel’s current berth | 9 |
| 015 | Light the lamp and use Leap to pay the skiff at the sheltered berth | 9 |
| 016 | Pay both boats and cut the quay cord | 6 |

## Level 001 · The Fool’s Step

The mobile tutorial uses the six guided strokes below. It teaches play using paths, a pointer, suit marks and aim arrows printed over the board. Each guided move opens a paper hint bubble on the board with one short explanation of the stroke’s effect. The subtitle states the objective. The Wand symbol, scoring suit and fixed trail marker with its light counter appear from the start. The guidance ends after the sixth stroke. The retry control appears only after a failure. The archived web study used the title **The First Step** and revealed the marker after move three.

The Fool's first puzzle teaches single-suit shapes and how to light one objective. The animated pointer hand draws each gesture on the live 6 × 6 board. The player repeats it and watches the pieces settle. The [campaign atlas](campaign-001-220.md#0--the-fool--prologue-001019) describes the rest of the Fool's prologue.

The Fool waits below a ridge with a staff and a bundle. The dark slope, gold circle and broken diagonal take their shapes from the card. As the trail marker gains light, the same progress reveals the path in the illustration. When it reaches 30 light, the trail becomes continuous and the Fool takes the first step. [The Fool card artwork](../deck/rider-waite-smith/svg/majors/00-the-fool.svg)

### Rules in play

The mobile opening teaches horizontal and vertical traces, squares and rectangles. The current campaign teaches diamonds at 006. The archived web playtest examples below record the earlier lozenge rules.

**Objective.** Collect 30 light at E4. The 6 × 6 grid begins with the unlit marker at E4 and one suit piece in each other cell. The marker stays fixed and retains all light between moves.

**Scoring suit.** Show the Wand symbol at the start of the board’s status rail. Give it the accessible label **Wands**. The symbol identifies the suit that earns light even when the marker matches another suit as a wildcard corner. Print the light total and target on the marker’s plaque.

**Ordinary traces.** Connect two or more pieces of one suit through horizontal or vertical neighbours. The trace can turn and visit each cell once. Drag back over the previous piece to shorten the trace. Returning to the origin of an unfinished gesture should let the player choose another direction within the same drag. Release commits a valid stroke. An incomplete or cancelled gesture spends zero moves.

**Squares and rectangles.** Draw four straight sides along the rows and columns and close the outline. A square is a rectangle with equal sides. Start at a corner or along a side and draw in either direction. At least one corner must hold an ordinary piece, and all ordinary corner pieces must share a suit. The trail marker can stand in for any suit at a corner and stays on the board. The sides can pass over other pieces and the marker. The outline must stay clear of blocked cells and can enclose them. On release, pieces of every suit clear inside and along the outline, and any light earned from the rectangle goes to the marker. See the [shared gesture rules](product-requirements.md#what-happens-under-the-finger).

| Stroke | Light gained |
|---|---|
| A Wand trace ends immediately next to E4, with its final step pointing into the marker. | 1 per Wand in the whole trace. The last segment sets the aim even if the trace turns. |
| A rectangle whose ordinary corners are all Wands encloses E4 or passes over it along a side. | 4 plus 1 per Wand cleared inside or along the outline, including the ordinary corners. |
| E4 is a corner of a rectangle whose other corners are all Wands. | 1 per Wand cleared inside or along the outline. |
| Any other legal trace or rectangle, including a rectangle of Cups, Swords or Coins that uses E4 as a corner. | 0. The clear can bring pieces into position for a later hit or rectangle. |

**Settle and refill.** A committed stroke costs one move. Surviving pieces fall within their columns, past the fixed marker where applicable, and new pieces enter at the top. The six guided moves use fixed arrivals. In free play, guided refill gives Wands twice the draw weight of each other suit and favours matches in lower rows and setups for area clears. Restart restores the starting board, the guide and the refill seed. There is no timer or Undo.

**Win and lose.** Reach 30 light by the end of move 25. The six guided moves count toward the limit, leaving 19 moves at handoff. Running out of moves with the marker incomplete costs one life. When leaving an unfinished deal, choose Keep Playing to resume or Return to Path to spend one life and exit. Try Again restores the guide and opening board while a life remains. When the last life is spent, the result explains when retry becomes available. Check the campaign path or phase preview for the hearts and refill time.

| Moves used in a clear | Result |
|---|---|
| 13 or fewer | Three stars and the under-par mark |
| 14 | Three stars |
| 15–20 | Two stars |
| 21–25 | One star |

### Guided opening

| Move | What the hand draws | What the player sees |
|---|---|---|
| 1 | C1 → C2 | Two matching Wands clear. |
| 2 | D1 → F1 → F3 → D3 → D1 | The matching Wand corners close a 3 × 3 square and clear all nine pieces along and inside it. |
| 3 | A2 → D2 → D4 → A4 → A2 | The wider Cup rectangle clears twelve pieces across all four suits, including the Coin at B3 and the Cup at C3. The marker stays outside the outline at 0/30. |
| 4 | D2 → F2 → F5 → D5 → D2 | The taller Wand rectangle clears eleven pieces, including Coins and Swords, and adds 11 light to the enclosed marker from the 4-point bonus and seven Wands. |
| 5 | E2 → E3 | The Wand trace ends beside the marker and points south into E4 for 2 more light. |
| 6 | E3 → F3 → F4 → E4 → E3 | The marker matches the three Coin corners as a wildcard. All three Coins clear and the marker stays at 13/30. The hand disappears with 19 moves left. |

### Replicate the deal

Use board `001`, titled **The Fool’s Step**, with the `ridge` scene, an empty hand, 30 light required, par 14 and a 25-move limit. Columns run A–F from left to right and rows run 1–6 from top to bottom. `W` is Wand, `C` Cup, `S` Sword, `O` Coin and `L` the fixed trail marker. The playtest stores the marker as a lamp receiver at zero-based index 22, caps Wand reach at one, and gives it no fading or blessing. The mobile opening uses the authored starting board and arrivals below. The archived web implementation used seed `18` and is in `playtest/boards.js` and `playtest/engine.js`.

```text
    A B C D E F
1   S S W W O W
2   C S W W C O
3   S O C W W W
4   C S S C L O
5   W S S W W W
6   W W S S C C
```

The hand marks one gesture at a time. The playtest waits for that gesture and spends a move only when it is released successfully. The first pair can be drawn in either direction. Squares and rectangles can start at a corner or along a side and run either way. The scoring trace in move 5 must point toward E4. A valid stroke away from the marked gesture during the guide leaves the board in place and repeats the instruction.

Use these arrivals with the six routes above. In each column, the first letter takes the lowest vacancy after the surviving pieces fall. An empty entry means that column receives no pieces on that move.

| Guided move | A | B | C | D | E | F | Pieces cleared | Light after the move |
|---|---|---|---|---|---|---|---:|---:|
| 1 | | | `SS` | | | | 2 | 0 |
| 2 | | | | `WCS` | `WWW` | `OWO` | 9 | 0 |
| 3 | `SCW` | `CCW` | `WWW` | `SWW` | | | 12 | 0 |
| 4 | | | | `WWWW` | `WWO` | `OOOO` | 11 | 11 |
| 5 | | | | | `WW` | | 2 | 13 |
| 6 | | | | | `W` | `OO` | 3 | 13 |

After the large Cup clear and after the handoff, the settled layout must match these checkpoints. `L` occupies E4 in both.

```text
    After move 3     After move 6
    A B C D E F      A B C D E F
1   W W W W W O      W W W W W O
2   C C W W W W      C C W W W O
3   S C W S W O      S C W W W O
4   S S S S L O      S S S W L O
5   W S S W W W      W S S W W O
6   W W S S C C      W W S S C C
```

**Free-play refill.** The recorded mobile routes use guided refill seed 101, with twice the weight for Wands. The marker stays fixed while pieces fall through its row into vacancies below it. [Refill and recovery follow-up](#playtest-follow-ups)

### Screen, scene and feedback

![Archived web playtest after its five guided moves, with the trail marker at 6/30 and 20 moves left](images/the-first-step-board.png)

- **Layout.** Run the back-arrow rule across the screen and keep the navigation controls within the safe area. Place the title and short objective just above the ridge scene. Center a large circle containing the remaining move count beside the title block and give the count a localized accessibility label. Place the scoring-suit symbol in the board’s status rail above the grid. Align the scene and board frames with the full grid width. Use 100 × 100 logical units per cell and a 600 × 110 scene. Scale the scene and board so all 36 cells remain visible. Reuse the paper, grain, suit marks and warm inks from the archived stylesheet and drawing primitives in `playtest/style.css` and `dist/art.js`.
- **Ridge.** Use warm paper sky (`#f0dfb7`), the ochre sun (`#d5a03c`), a distant tan ridge (`#b8a17a`), the dark foreground slope and a blue facet. The Fool starts with a staff and bundle at `(142, 98)`. The trail follows `(142, 98)`, `(232, 96)`, `(321, 75)`, `(397, 54)`, `(478, 73)` and `(543, 94)` in scene coordinates. The scene marker sits just above the fourth point. Reuse the raised ochre disk and pale diamond of the grid marker.
- **Light and progress.** Show the waiting Fool, unlit markers and trail at deal time. Use the same light total to fill the disk from the bottom, grow the illustrated marker and light successive sections of the dashed trail. A directed Wand hit flashes from the endpoint into E4. At 30 light the marker blazes, the trail becomes solid and the Fool walks from the first point to the second. Reduced motion uses the settled illustration and the same tracker values.
- **Gesture timing.** The current guide traces each segment in 330 ms, with a pause of 400 ms before it starts and 650 ms after it closes or reaches the endpoint. Re-draw only the current guide gesture. The release and fall take 110 ms and 420 ms, respectively. Delay the next hand cue and hint until the fall settles. Place the hint near the demonstrated stroke on the board and clear it as soon as the player starts tracing. Reduced motion uses the still hand, marked points and a stationary bubble.
- **Controls and copy.** Accept touch and mouse drags and support arrow-key navigation with Space to select, Enter to commit and Escape to cancel. The objective reads “Light the trail marker.” Use the hand, ink outlines, arrows and the marker’s changing light to show each action. Keep the normal tile colors inside a rectangle and mark its outline and corners. Explain shared effects in suit-neutral terms and name Wands for lighting the trail marker. Localize the labels and hints in English, Brazilian Portuguese and Spanish.
- **Progression.** The playtest offers Next board after the clear. The campaign win dialog displays the first fragment of the Fool’s journey on the first clear. [Fragment art and phase assignments](campaign-001-220.md#the-fools-fragments)

### Verified reference replays

Play the six guided moves before either route. The light shown is the marker value after the stroke settles. Both routes earn three stars.

| Move | Clear after two setup strokes | Light | Direct clear | Light |
|---:|---|---:|---|---:|
| 7 | A5 → A6 | 13 | E5 → D5 → D4 → D3 → D2 → D1 → E1 → E2 → E3 | 22 |
| 8 | B4 → C4 | 13 | D5 → D4 → D3 → C3 → C2 → C1 → D1 → D2 → E2 → E3 | 30 |
| 9 | C4 → D4 → D3 → C3 → C2 → B2 → B1 → C1 → D1 → D2 → E2 → E3 | 25 | | |
| 10 | D2 → E2 → E5 → D5 → D2 | 30 | | |

### Replaying the archived prototypes

Extract `playtest/`, `dist/` and the two `tools/*.test.js` files from `Arcana-Code-and-Prototype.zip` in Downloads into the same folder, preserving their paths. The prototype card images and paper grain are included under `dist/assets/`.

- Open `playtest/index.html#001` for The First Step and `playtest/index.html#R3` for Far Wreath.
- Open `dist/index.html` for the original tableaux or `dist/first-crossing.html` for the fixed-pair ferry study.
- From the extraction folder, run `node --test tools/engine.test.js tools/input.test.js` to check the par route, the marker reveal, the 6/30 handoff, matching and direction on release, and the first free-play arrivals.

### Playtest follow-ups

- **Backtracking.** Returning to the origin mid-drag can leave the player unable to start down a different path, especially after trying a diagonal. Check that returning from an abandoned diagonal or ordinary trace restores all legal directions while the pointer is still down. Closing a valid shape should leave it ready for release.
- **Recovery.** After the guided handoff, observe whether players find Wand setups after a miss and use helpful clears elsewhere on the board.
- **Shape scoring.** Verify that Cup rectangles using the marker as a corner clear their area without gaining light. Check Wand rectangles with the marker at a corner, on a side and inside. A closed square can clear the area even when its entire stroke also connects adjacent matching pieces.

## Level 002 · Lamplighter

The Fool follows the lit ridge trail down to the quay at night, where an empty boat is tied to a mooring post. The same staff and bundle identify the Fool at the landing. The illustrated lamp grows as it fills and its reflection stretches across the water. Both recede when the lamp loses light. At 44 light the lamp blazes over the moored boat.

The fixed lamp is at C3 on a 5 × 6 board. The player has 22 moves, par 15, and free play from the first stroke. Use Cups to pour oil into the lamp. Close **B2 → D2 → D4 → B4 → B2** for 9 light or aim **A3 → B3** for 2. Both use the same shared rules as 001. The lamp dims by 1 on a paid stroke that earns no light, down to zero. An actual loss briefly dims the lamp and contracts its glow. An in-board bubble explains the effect. The bubble clears at the start of a trace. The guided refill samples four weighted fills. Cups have three times the draw weight of each other suit. Retry restores the opening and the seed.

The [puzzle catalog](../assets/puzzles/fool.json) contains the starting grid, localization keys and refill seed. The next-puzzle action after 001 opens the preview for 002. The campaign path keeps both phases accessible once 002 is unlocked.

### Archived lamp-and-bell deal

This four-move study records the original simultaneous spark and falling Coin. Its routes, ribbons and presentation ideas describe that historical version.

**Goal shown at deal time** · Call the ferry. Light the quay lamp and ring the bell.

The player starts with an empty hand, a 6 × 6 field that refills from short authored ribbons, a visible limit of four moves, free Restart and no clock. The ferry waits in a strip of river along the top border. Its dark lantern repeats the shape of the quay lamp. A fine line runs up the quay from the bell pan to the bell in the illustration. Keep both goal markers visible on the grid after their animations end.

```
      A B C D E F
  1   C S O W O C
  2   C C W S W O
  3   O W G C W S
  4   S W W O L C
  5   O S P C C W
  6   W O S O W W
```

C, S, O and W are traceable Cups, Swords, Coins and Wands. G is the loose gold Coin with a stamped ferry on it. P is its fixed bell pan. L is the fixed quay lamp. Draw the loose Coin edge-on with a milled rim so it reads differently from the ordinary Coin suit. Only the loose ferry Coin rings this bell. It strikes the first time G lands immediately above P. Both the struck bell and the lit lamp stay marked. Ordinary pieces fall past the lamp and the pan, so every open cell refills from the top. Only the pan catches the loose gold Coin. When the Coin rings the bell, the ferry takes it as its fare and column C refills. Each column refills from its own measured ribbon, read left to right in arrival order. The first arrival takes the lowest open cell. No ribbon carries a Wand, so a spent lamp group can't be replaced in time. These ribbons belong to the earlier short deal.

| Column | A | B | C | D | E | F |
|---|---|---|---|---|---|---|
| Ribbon | SOCSCOSCOSOC | OCSOSCOCSOSC | SCOOSCSOCSCO | COSCOSSCOCOS | OSCCSOCSOSCO | CSOSCOOSCSOC |

*Earlier rule, kept for a future mechanic:* the first greybox spec sealed the chambers below the lamp and pan, with four-piece dry ribbons (CSOC, SOCS, OCSO, CSOC, SOCS, OCSO). See the [sealed-chamber proposal](design-notes.md#refill-around-fixtures-decided-for-now-sealing-kept-for-later).

| Player’s stroke | What the player sees |
|---|---|
| B4 → C4 | Two Wands send the spark east across D4 into the lamp at E4. As they leave, the loose Coin at C3 drops to C4 and hits the pan at C5. Two different sounds come from two places the finger just affected. The lantern catches, the bell swings, and the ferry pushes off. |
| E2 → E3, then C4 → B4 | The first spark travels south into the same lamp. The lit quay waits for a bell. The second stroke points west and releases the Coin, ringing the bell and summoning the same ferry. |

A player can also inspect the Cup group at the top left or trace the Wand elbow at the bottom right. Let a stroke away from the fixtures settle normally. After either finish, give the same card fragment. The one-stroke route gives a designer's par of one.
- **Limit.** Four moves, which is par + 3. Each of the 22 legal directed first traces can still lead to a win within four moves.
- **Losing line.** Try B4 → B3 and then E3 → E2. Both are legal northbound sparks. After these two strokes, no continuation can light the lamp in the two remaining moves. The loss message can say “No Wand can reach the lamp in time.”
- **Stars.** The two-stroke route earns two stars, and the one-stroke route three.
- **Running out.** If all four moves pass without both goals, name what is missing ("The bell has not rung") and offer Restart.

**Payoff.** B4 → C4: one stroke lights the lamp and rings the bell.

**Historical status.** The short board used the printed ribbons and a four-move limit. Its routes concern that layout. The archived core playtest uses one trail marker and its own supply. The fixed-pair ferry study is a reference for the timing of the bell and boat.

## Level 003 · High Water

The Fool reaches a mill beside a dry intake channel. Fill the inlet at B5 with 32 units of water on a 6 × 7 board. The deal opens in free play with 18 moves and a par of 15. A Cup trace that ends facing the inlet pours one unit per Cup. A Cup rectangle can also feed the inlet under the shared scoring rules. Water carries over between strokes. As it rises, the channel fills, and the wheel turns on completion.

The opening has three ways in. These are example starts with verified clears from the [authored board and refill seed](../assets/puzzles/fool.json).

| Approach | Opening move | Example clear |
|---|---|---|
| Build a rectangle with gravity | Clear the Wands at C6 → C7. The Cups from C2 and C5 fall to C4 and C7. Close A4 → C4 → C7 → A7 → A4 to clear 11 pieces and pour 11 units. | 4 moves |
| Pour from below | Trace A6 → A7 → B7 → B6 for 4 units, then close the A1–F6 and A1–F5 Cup rectangles. | 3 moves |
| Pour from the right | Trace D4 → D5 → C5 for 3 units. Clear A6 → A7, then close the A1–F6 and B1–F6 Cup rectangles. | 4 moves |

Guided refill weights Cups three times as heavily as each other suit. Following nearby Cup pairs without checking where the final step points can exhaust the moves. Lamplighter’s completion action opens the High Water preview and saves its unlock on the campaign path.

## Level 004 · The Mooring

At the dusk dock, cut 32 strands from the bow cord and 47 from the stern cord in 26 moves, with a par of 15. The 7 × 6 board has stone walls at all four corners (A1, G1, A6 and G6). The bow cord at C3 and stern cord at E5 stand at opposite corners of a square.

| Guided move | What the player sees |
|---|---|
| C3 → E3 → E5 → C5 → C3 | The Sword square cuts 5 strands from each cord. Blue rings and a bolt join them. The link has two moves left. |
| C1 → C2 | Aim at the bow. Both cords gain 2 cuts, and the bolt flashes. The guide hands back control at 7/32 on the bow cord and 7/47 on the stern cord with one linked move left. |

Try G5 → F5 after the handoff to use the last linked move from the stern side. Each cut from an aimed stroke reaches both linked cords in full. Any paid move uses one turn, including a miss. A new qualifying square refreshes the link. Rectangles still cut the cords they cover under the shared scoring rules.

Guided refill weights Swords three times as heavily as each other suit. The reference clear uses both linked cuts, then cuts the last bow strands on move 5 and cuts the last stern strands on move 6. Clearing High Water unlocks The Mooring.

## Level 005 · The Ferryman’s Fare

Clearing The Mooring unlocks the market landing. Fill the west pan at C4 and the east pan at F4 with 40 and 48 Coins respectively in 25 moves, with a par of 15. Two stone walls frame the upper edge of the 8 × 8 board at B1 and G1. Guided refill uses seed 571 and gives all four suits equal weight. The illustrated scale tips toward the fuller pan and balances when both are paid.

The last step of a Coin trace sets its direction. E4 → D4 deposits two Coins in the west pan, and D4 → E4 deposits two in the east pan. Either opening removes the same pair and leaves the same pieces after the fall. A rectangle or square with Coin corners can feed either or both pans under the shared scoring rules. The pans keep independent counters and each caps at its own quota.

The opening Cup square C4–F7 links the two pans for two moves. Clear A6 → B6, then aim A4 → B4 to deposit two Coins in each pan on the last linked move.

| Reference approach | Result |
|---|---|
| E4 → D4, then build toward the west pan | West receives the first deposit. Both pans are paid in 6 moves. |
| D4 → E4, then build toward the east pan | East receives the first deposit. Both pans are paid in 6 moves. |
| A2 → A3 spends two Coins without a deposit | Switch to the west opening after the fall. Both pans are paid in 8 moves. |
| Fill the west pan, then spend the remaining moves without feeding the east | The deal fails at 40 west and 34 east. |
| Open with the Cup square and use aimed deposits | The first link shares 2 Coins and a later link shares another 2 while both pans still need deposits. Close the C1–F4 square to finish on move 9. |
| Open east and close the C3–H8 Coin square | The square pays 17 Coins into each pan. The C2–H4 rectangle adds 7 west and 11 east. |

[Puzzle catalog](../assets/puzzles/fool.json) · [Reference replays](../test/fool_deal_test.dart)

## Level 006 · Market Day

The ferry has crossed. On the far bank, the Fool stops at a baker’s shuttered stall before the market opens. The lantern at C3 needs 16 light from Wands, the trough at F3 needs 23 water from Cups, and the pan at C5 needs 28 Coins. Stone walls sit at B7 and F7 on the 7 × 7 board. Guided refill uses seed 613 with equal weights for all four suits. The hand is empty. The shutter opens and the Fool receives a loaf when all three targets reach their quotas. The limit is 18 moves, with a par of 12.

```text
SWOCSOC
OCSCCOW
SOLWWLC
COSOWOC
WCLCSOW
OWOOOWC
C.SOO.S
```

`L` marks a fixed target and `.` marks a wall.

| Reference route | What resolves | Result |
|---|---|---|
| Aim E3 → D3 at the lantern, then D3 → E3 at the trough | Each hit gives its target 2. Later rectangles finish all three goals. | 10 moves, under par |
| Open with the C1–F5 Coin rectangle, then close the C3–E5 square | The rectangle pays 6 and prepares matching square corners. The square links the lantern and pan for two paid moves. Clear the A2–E6 Coin rectangle, then aim A1 → B1 → C1 → C2 at the lantern. The last linked move gives the lantern and pan 4 each. The same scoring line would leave the pan at 26/28 without the shared hit. | 10 moves, under par |
| Clear D2 → E2 away from the trough | The miss still leaves time to make two Coin rectangles, then work the remaining quotas. An extended route after the same opening wins on the last move. | 9 moves, under par, or 18 on the last move |
| Light the lantern and fill the trough, then spend the remaining moves away from the pan | Both completed targets hold at quota while the pan stays at 11/28. The retry dialog shows the unfinished payment. | Loss on move 18 |

Two ordinary corners must match to reconnect either eligible pair. For example, after the C1–F5 opening the C3–E5 square can be closed twice in succession before the refill breaks the corner match. The trough can link to the lantern through a separate square.

The iPhone 18 Pro simulator replay verifies the preview, touch strokes, linked progress, loss readout, retry, and return to the path in Scenic, Minimal, and Abstract. The replays in the engine tests cover the alternate clears and last-move timing. Android was unavailable for a device replay.

Earlier catalog and replay fixtures at commit 82ddd2b.

## Level 007 · The Fair Split

Market Day unlocks the sluice. The west float at B3 needs 50 water and the east float at E6 needs 58. Bring both floats to their marks on the same move to send water through the shared channel. The 7 × 7 board gives 24 moves with a par of 13. Guided refill uses seed 743 and gives Cups twice the draw weight of each other suit.

Build the two water levels with aimed Cup traces and Cup rectangles. A float that fills alone spills and settles one unit below its mark. A Cup rectangle can score for both. The Cup square B3–E6 uses the two floats as corners and links them for two moves. During that link, a Cup trace aimed at either float feeds both.

| Reference approach | What resolves |
|---|---|
| B2 → E2 → E6 → B6 → B2, then build a shared rectangle | The opening feeds both floats. The east float spills on move 10 and holds at 57/58 with the west at 45/50. The B3–E6 square raises both to their marks on move 11. |
| Build the B3–E6 square and save its link for an aimed pour | The square on move 11 refreshes the link. Clearing B1–E6 leaves one linked move. Aim D2 → C2 → C1 → D1 → E1 → E2 → E3 → E4 → E5 to fill both floats on move 13. |
| G6 → F6, then work back toward the west float | The east gets the first two units. The B2–E6 rectangle brings both to their marks on move 12. |
| Continue feeding one float at a time near the marks | Each release spends a move. A float that fills alone settles one unit below its mark. If the final move leaves either float short, the attempt ends and offers a retry. |

[Puzzle catalog](../assets/puzzles/fool.json) · [Reference replays](../test/fool_deal_test.dart)

## Level 008 · From Behind

The west-facing lamp at D4 needs 32 light. A Wand trace scores one light per Wand when its last step is B4 → C4, aimed east into the lamp. A westbound trace from F4 → E4 still clears both Wands. A rectangle can clear around the lamp and use it as a wildcard corner. The arrow on the lamp marks the scoring side.

The 6 × 6 deal has an 18-move limit and a par of 14. Each column repeats its authored ribbon. New pieces appear when a stroke resolves, with the first arrival landing in the lowest vacancy. The lamp opens at 0/32 and the path lights up as the player feeds it. [Board and ribbons](../assets/puzzles/fool.json)

| Approach | Opening decision and payoff | Clear |
|---|---|---|
| Drop Wands from above | Clear B5 → B6. Trace F3 → F4 → E4 → E3 → D3 → C3 → B3 → B4 → C4 for 9 light. | 14 moves |
| Rebuild the approach with a rectangle | Clear D3 → E3 → E4. Close A2 → E2 → E5 → A5 → A2, then aim B4 → C4 for the first 2 light. | 13 moves |
| Recover from the wrong side | Spend F4 → E4. Clear D3 → C3 → C4 and a rectangle to set up C6 → B6 → B5 → B4 → C4 for 5 light. | 18 moves |

The [deal tests](../test/fool_deal_test.dart) replay all three routes and a loss that spends every move without setting up an eastbound hit.

## Level 009 · Keep Me a Partner

The night fishing crew stops at the landing to fill their flasks before going out. Fill the basin at D7 with 30 units of water. Its wide rim and curved sides appear in both the scene and on the board marker. The water spreads inside the rim while the boat waits at the landing.

The 7 × 7 board gives 18 moves and a par of 9. Cups refill through the usual guided supply. Aim Cup traces at the basin or use a Cup rectangle under the shared scoring rules.

| Approach | Opening decision and payoff | Clear |
|---|---|---|
| Bring partners down on the left | Clear the Wands at B6 → C6 and then the Swords at B7 → C7. Aim A7 → B7 → C7 into the basin for 3 water. | 7 moves |
| Open the right approach | Clear E7 → F7. The two Cups fall together. Trace F7 → E7 to pour 2 water. | 7 moves |
| Recover from a missed opening | Spend A1 → B1 away from the basin. The left setup still works, and a Cup rectangle using the basin as a corner fills it on move 8. | 8 moves |

A losing route makes the first pour from the right and spends the remaining moves away from the basin. The board ends with 2 of 30 water. [Board and refill](../assets/puzzles/fool.json) · [Reference replays](../test/fool_deal_test.dart)

## Level 010 · Night Fishing

The full basin from 009 sits on the same pier. The fishing crew have their water and can set out once the harbour lamp at C5 has 20 light and the mooring cord at F5 has 29 cuts. Wands light the lamp and Swords cut the cord through shared aimed strokes and rectangles. The illustration shows the lamp brightening and the line thinning as their counters rise. The boat leaves the pier when both markers are complete.

Stone walls shape both sides of the 8 × 8 board at A3, H3, A6 and H6. The board has 20 moves and a par of 9. Guided refill gives Wands and Swords twice the weight of Cups or Coins. The two pieces between the markers can serve each goal on successive strokes.

Clear B1 → C1 and B2 → C2, then close the C2–F5 square to light the lamp and link it to the cord. Aim H5 → G5 to add two cuts and feed the lamp. On the last linked turn, aim A8 → B8 → B7 → C7 → C6 to feed five more into both. Two Sword rectangles and a Wand rectangle clear the deal on move 8.

| Approach | Opening decision and payoff | Clear |
|---|---|---|
| Light the lamp and reverse direction | Aim E5 → D5 for 2 light. Swords fall from D4 and E4 into the emptied cells. Aim D5 → E5 for 2 cuts. Build the linking square and aim a six-piece Wand trace. A Sword rectangle finishes the cord. | 8 moves |
| Cut from the far side | Aim H5 → G5 for 2 cuts and C7 → C6 for 2 light. Build around the two fixtures with rectangles. | 9 moves |
| Recover from a missed spark | Aim D5 → E5 with Wands. The stroke still drops the Sword pair. Cut with that pair and find a longer Wand approach from below. | 9 moves |

A losing route feeds the lamp and spends the remaining strokes away from the mooring. At the move limit the crew are still tied to the pier. [Board and refill](../assets/puzzles/fool.json) · [Reference replays](../test/fool_deal_test.dart)

## Level 011 · The Broken Road

After Night Fishing, water cuts through the road. The bell at E4 needs 11 Coins to call the ferry. Aim Coin traces into the bell or reach it with a Coin rectangle. The bell uses the same scoring rules as the other targets. The next planned deal, [One Impossible Step](#fool-012--one-impossible-step), loans Leap at the drawbridge.

The 6 × 6 board uses repeating ribbons, with a three-move par and an 18-move limit. Water occupies C1–C4 and blocks traces and all parts of a rectangle outline. The bottom two rows connect the banks. The upper illustration shows the ferry approaching when the bell fills.

| Approach | Opening decision and payoff | Clear |
|---|---|---|
| Trace below the water | Aim A5 → B5 → C5 → C6 → D6 → E6 → E5 north into the bell for 7. The refill gives C6 → D6 → E6 → E5 for the remaining 4. | 2 moves |
| Recover from a miss | Clear A1 → A2, then aim the seven-Coin trace below the water. Close D1 → E1 → E4 → D4 → D1 to finish. | 3 moves |

In the losing replay, strokes that never reach the bell spend all 18 moves. [Board and refill](../assets/puzzles/fool.json) · [Reference replays](../test/fool_deal_test.dart)

## Lozenge playtest routes

Read columns left to right and rows top to bottom. A closed route can be drawn in either direction and started between any of its corners. For a route with a setup stroke, start on a fresh deal and play the steps in order.

| Deal | Route | What resolves |
|---|---|---|
| High Water · vertical setup | Clear C6 → C7, then close B4 → D6 → C7 → A5 → B4 | The first stroke brings existing Cups into four matching corners. The second clears seven pieces, feeds the inlet 4 and blesses it. |
| High Water · horizontal setup | From a fresh deal, clear A6 → B6, then close B2 → D4 → C5 → A3 → B2 | Lowering two columns builds a different Cup lozenge from existing pieces. It clears eight pieces away from the inlet. |
| The Wreath · one target | Close C3 → F6 → E7 → B4 → C3 | The lamp counts as a Wand corner. The stroke clears nine pieces and feeds the lamp 6. It passes over the inlet on a side. |
| The Wreath · two targets | From a fresh deal, close C3 → E5 → D6 → B4 → C3 | The lamp and inlet are both corners. The stroke clears six pieces, feeds them 5 and 1 respectively, and links them for two turns. |
| Twin Wreath · contained targets | Close C2 → E4 → D5 → B3 → C2 | Four Coins form the corners. Both targets inside the shape gain 4 and a blessing. |

To use the two-turn link in The Wreath, follow the linking lozenge with A5 → A4 → B4 → B3 → B2 → B1 → C1 → C2. The last step points into the lamp at C3, and both targets gain 8. One linked turn remains. Clearing C2 → B2 then uses the last turn without feeding either target. The lightning and countdown disappear.

### Far Wreath · the first four moves

The two goal suits are Wands and Cups. The guide marks one legal move at a time on the actual board. The 7 × 7 deal has a 25-move limit, a quota of 26 for each target, and a fade of 1 per stroke for each target the stroke leaves unfed.

| Step | Marked move | Lesson |
|---|---|---|
| 1 | D1 → G4 → D7 → A4 → D1 | Cups at the top and bottom and Wands at the sides form a mixed lozenge. It clears 35 pieces with the extra layer. |
| 2 | C1 → F4 → D6 → A3 → C1 | Four matching corners clear 16 pieces. The side passes through the inlet. Both targets gain 4 and a blessing. |
| 3 | E3 → D3 | Aim the spark left into the lamp for 4. |
| 4 | C5 → D5 | Aim the pour right into the inlet for 4. The player takes over here. |

An opening Hint on a replay can restart the guide. Once its four steps are finished, Hint explains the rules and leaves the move to the player. [Replay Far Wreath and run the tutorial checks](#replaying-the-archived-prototypes)

**Greyboxing the prologue.** The five archived briefs have recorded clears. Re-author subsequent mobile layouts for rectangles, and give each brief a shared deal on which different decisions can pay off. Replay each approach against the same supply, including an attempt that changes plans after a weak stroke. When a layout relies on a stranded pair, check whether a rectangle can clear its support or directly reach its goal. [Campaign atlas](campaign-001-220.md)

## Fool 012 · One Impossible Step

Fill the drawbridge inlet at E1 with six units of water. The 5 × 5 board has a par of three moves and a limit of 18. The water at E2 and the top-right board edge leave one direction of approach. Every rectangle that touches the inlet would cross E2.

```
      A B C D E
  1   C C C C I
  2   C W S S #
  3   O O S W S
  4   W S S O W
  5   S W S S O
```

I is the fixed Cup inlet, and # is water. The base ribbons from A through E are `C`, `C`, `C`, `C`, and `SOWC`.

| Marker progress | What the player can do | What the board supplies |
|---|---|---|
| 0/6 | Aim C1 → D1 to fill the first two units. Longer aimed traces open the same stage. | The base ribbons restore the opening Cups even if the player clears them along the way. |
| 2/6 | Open the deck in the puzzle header and choose Leap on the Fool card. Trace A2 → A1 → B1, then jump to D1 and aim east. Ordinary strokes remain available. | The finish strategy supplies a Sword at C1 and Cups at the four path cells when those cells refill. Every initial pour vacates C1 and D1. The protected Cups in A and B complete the rest of the path. |
| 6/6 | Cross the drawbridge and earn the Fool on the first clear. | The card reveal assembles the collected journey fragments into their slots, then reveals the abstract face. The dialog names Leap, explains its jump and shows one use per attempt. |

The board checks the current trace against the marker stage. A short or misdirected Leap leaves the charge available. On the final stage the board shows the live path, the aim arrow and a teaching bubble. The bubble disappears as soon as tracing starts. A later ordinary stroke runs the same refill and checker again, so the example path remains available regardless of the player's setup sequence.

**Required card · Reach, any length.** Before the finish, progress stops at 2/6. From that refill onward, E2 still blocks the northbound approach and the rectangle outlines, while the Sword at C1 breaks the only ordinary Cup approach. Leap clears the four Cups and skips the Sword. Top-up refills restore the same finish even if an ordinary trace clears the Sword or a Cup in the meantime. Repeated misses can still use up the move limit.

### Author a reusable Leap finish

Add `leapFinish` beside the base `refill` in the catalog. Set `target`, `startAt` and a valid example `path` spanning one cell with Leap. Use `skipSuit` for a skipped cell that holds a piece. The configured target must be fixed, non-fading and the only target in the deal.

The stroke checker inspects the real board. The deal caps ordinary progress at the threshold, and the threshold-crossing stroke activates the strategy for its own refill. The shared refill generates its usual supply and applies the strategy's suit overrides only to newly arriving pieces. Later ordinary strokes use the same strategy and checks. The checker verifies the example against the settled board before showing the Leap hint. It accepts a loaned Leap only if the trace finishes the marker. The successful stroke spends the charge and clears the deal together.

Author the transition so its legal scoring strokes vacate any cells that need to change suit. Verify that the base supply preserves any occupied cells needed for the witness, that the barriers rule out alternate approaches, and that other legal strokes leave the final trace available after refill. Levels without a finish strategy keep their regular scoring and refill.

### Archived drawbridge study

The archived 6 × 6 version gives three moves and one charge of Leap. The Cups sit in column D with a Wand between them and another Wand across the water.

```
      A B C D E F
  1   S O S O S O
  2   S O O C O S
  3   O W # W S S
  4   S O S C O S
  5   O S O I S O
  6   O S O S O O
```

**Archived refill.** The old layout assumes the inlet seals the D-column stack. The mobile rules refill past fixtures and gaps. Sealed fixtures are a [separate proposal](design-notes.md#refill-around-fixtures-decided-for-now-sealing-kept-for-later).

I is the fixed inlet and # is a fixed gap. Each column has a short, dry ribbon. From A to F the ribbons are SO, OS, SO, OS, SO, OS in arrival order. In the earlier model, the inlet seals the cells beneath it into a separate chamber. Leap skips one intervening cell on one straight segment. If that segment ends the trace, aim one cell ahead from the landing piece in the direction travelled.

| What the player notices | What happens |
|---|---|
| “I can reach the inlet now.” | Leap with the Cups from D2 to D4 over the Wand. The trace finishes facing D5 and pours two. |
| “That Wand is holding a Cup up.” | Leap with the Wands from B3 to D3 over the gap. Clearing the support drops the upper Cup onto D3. Trace D3 → D4 normally and pour two. |
| “I moved my other Wand out of reach.” | Clearing the Swords B5 → B6 drops the B3 Wand to B5. The horizontal Wand jump is gone. The Cups can still Leap over the support and reach the inlet, with a move to spare. |

**What the original certificate assumed.** The fixed inlet supported the D-column stack and the only other Wand sat two columns away. The two intended traces above teach different uses of Leap. An upward Cup jump spends both Cups and misses the inlet.

**Cardless clear in the archived playtest.** With the listed layout and ribbons in the web build, clear A5 → A6 and then draw the four-Sword lozenge C1 → F4 → D6 → A3 → C1. It surrounds the inlet and feeds it 4, meeting the two-unit quota in two moves without Leap. The current mobile deal uses a first pour and a separate Leap finish.

## Fool 013 · The Landing Light

Light the floating lantern with **17 Wands**. This measured 6 × 6 Hard deal gives **12 moves** and a **par of 7**.

```
      A B C D E F
  1   C W W W L C
  2   O W . W S C
  3   S . C O # #
  4   S O S W S O
  5   O C O C C S
  6   W S S O O C
```

The missing plank at C2 and water at B3 are gaps (`.`). E3–F3 are rocks (`#`). The lantern starts in the open at E1 (`L`). E2 is sheltered, and F2 is the end of the eddy. E2 and F2 start with ordinary pieces.

**Drift.** The lantern moves from E1 to E2 after a paid stroke. From E2 it can move back into the open or take one detour through F2 and E2 before returning to E1. The seed sets the detour on the authored deal. Resolve an aimed hit at the position it occupies when the trace ends. Once the lantern reaches 17, it lights and ends the deal at that cell.

**Refill.** The A–F ribbons cycle through `CSO`, `W`, `W`, `W`, `CSO` and `OSC`. The gaps and ribbons keep ordinary shots to at most four Wands per exposed visit. A Leap across C2 reaches the sheltered lantern for five light.

In these replays, **open shot** is B2 → B1 → C1 → D1, **setup** is B1 → C1, and **Leap** is D1 → C1 → B1 → B2 → D2, jumping C2.

| Route | Replay |
|---|---|
| Leap in 7 | Open shot, Leap, open shot, three setups, open shot. Finishes at E1. |
| Save Leap until move 8 | Open shot, setup, open shot, three setups, open shot, Leap. Finishes at E2. |
| Ordinary in 11 | Open shot, setup, open shot, three setups, open shot, setup, open shot, setup, open shot. Finishes at E1 with one move to spare. |
| Recover in 9 | Open with A3 → A4, then use Leap, open shot, three setups, open shot, setup, open shot. |

The Fool follows the light from the landing when the lantern is full. The board animates the lantern trading cells with each piece along its route while play continues.

## Fool 014 · Across the Weir

Cut the grate cord with **3 Swords** and fill the drifting barrel with **23 Cups**. This measured 7 × 8 Hard deal gives **13 moves** and a **par of 9**.

```
      A B C D E F G
  1   W S O C # C O
  2   O S . S R # C
  3   S O W # C C W
  4   W C O S S W O
  5   O B C C O C S
  6   W O C C W S C
  7   S W C C O O W
  8   S O C C S W O
```

R is the fixed cord, B is the barrel, `.` marks the spillway gap, and `#` marks rock. The A–G ribbons are `WSOS`, `WOCS`, `CCOW`, `CCSW`, `COSCO`, `OSCW` and `CWOS`. The grate holds the barrel at B5 and shields it from pours until the cord is cut. The barrel advances on the cutting stroke and follows B5 → C5 → D5 → D6 → C6 → B6 → B5. Filling it completes the level at its current cell.

**The cut.** B1 → B2 → D2 jumps the spillway and cuts all three strands in one move. Clearing E3 → F3 three times prepares a continuous Sword trace D4 → E4 → E3 into the cord. The grate and rocks keep the long-range rectangle from bypassing the setup.

| Route | Replay |
|---|---|
| Leap in 9 | Jump B1 → B2 → D2. Then D4 → E4, B4 → B5 → C5 → C6 → C7 → C8 → D8 → D7 → D6, D8 → D7, F3 → E3 → E4 → D4 → C4 → C5, A4 → B4, rectangle B4 → G4 → G8 → B8 → B4, B3 → C3 → C4, G5 → F5 → E5. Finishes at D5. |
| Ordinary in 13 | Clear E3 → F3 three times and cut with D4 → E4 → E3. Then D6 → D7 → D8 → C8 → C7 → C6, C3 → C4 → B4 → B5 → C5, E4 → D4 → D5, E7 → F7, rectangle C5 → E5 → E6 → C6 → C5, C4 → D4 → D5 → C5, A5 → B5 → B6, rectangle A4 → E4 → E8 → A8 → A4, B7 → C7 → C8 → D8 → D7. Finishes at D6 on the last move. |

Leap buys time to recover if a window is missed. The replay after an early A7 → A8 miss is covered in the [reference tests](../test/fool_deal_test.dart), alongside the standard routes. [Board and refill](../assets/puzzles/fool.json)

## Fool 015 · Far Bank

Light the fixed landing lamp with **13 Wands** and pay the skiff **8 Coins**. Far Bank opens after Across the Weir. It is a measured 6 × 6 Hard deal with **14 moves** and a **par of 10**. The starting hand has one charge of the Fool’s Leap. The Fool stands at the pier beside the lamp and fare slot above the board.

```
      A B C D E F
  1   O O O O B C
  2   S O . O O C
  3   W W # S # C
  4   O W W S O S
  5   W W L C W O
  6   O W W C O W
```

L is the landing lamp, B is the skiff, `.` marks water and `#` marks the pier rocks. The A–F ribbons are `OWW`, `OOOW`, `OOC`, `OSC`, `OOOS` and `COW`. The skiff stays at E1 until the lamp reaches 13. The lighting stroke moves it to E2 after refill. The route repeats E2 → F2 → F1 → E1 while the deal continues. Aim at its current berth to score. C2 and E3 interrupt the two possible ordinary firing lanes into E2.

The reference approach earns 9 light with rectangle B4 → C4 → C6 → B6 → B4. Follow with B4 → A4, F3 → F2 → F1, then rectangle B1 → F1 → F6 → B6 → B1 to light the lamp. Clear A1 → A2 → B2 and rectangle A1 → F1 → F4 → A4 → A1 as the skiff passes to F1. The shot B3 → B2 → B1 → C1 → D1 → E1 pays 6 there. Clear the rectangle D4 → E4 → E6 → D6 → D4 to bring the skiff back to E2 with 2 Coins left to pay.

| Route | Verified outcome |
|---|---|
| Leap from E2 | B1 → B2 → D2 jumps C2 and pays the fare at E2 on move 9. Earns par. |
| Wait from the same setup | Rectangle C4 → F4 → F6 → C6 → C4 advances the skiff to F2 and prepares the lane. D2 → E2 pays there on move 10. Earns par. |
| Different ordinary approach | Use different Wand setups and two Coin shots. Pays the fare at F1 on move 9. Earns par. |
| Recover from an early fare | A1 → B1 → C1 → D1 scores zero while the lamp is unlit. The recovery lights the lamp on move 8 and pays at F1 on move 11. |
| Last-move clear | The skiff reaches F2 with 5 Coins paid. E4 → F4 → F3 pays the final 3 on move 14. |
| Loss | Light the lamp, then spend the remaining strokes on setup without delivering the fare. The lamp is full and the skiff has zero Coins at the move limit. |

The engine replays record lamp and fare progress, the berth after each stroke, and the result at the move limit. The iPhone 17e touch replays check the preview and Hard rating, both counters, the skiff’s current berth, the Leap finish and the return to the path in Scenic, Minimal and Abstract. Earlier catalog and replay fixtures at commit 82ddd2b.

## Fool 016 · One Berth Between Them

Cut the quay cord with **7 Swords**, pay the outer boat **12 Coins** and pay the inner boat **6 Coins**. This Super Hard deal opens after Far Bank. It uses a measured 6 × 6 board with **11 moves**, **par 7** and one charge of the Fool’s Leap. The A–F ribbons loop as `OOSW`, `OSCW`, `OOSW`, `SWCO`, `OOOC` and `COWS`.

```
      A B C D E F
  1   O O O . X C
  2   O S O . O Y
  3   W C S C O #
  4   C S S S O O
  5   S S R S S O
  6   W W C S W W
```

R is the quay cord, X is the outer boat, and Y is the inner boat with the blue pennant. The outer boat shuttles E1 ↔ F1. The inner boat shuttles F2 ↔ F1. Both boats can receive fares from the opening and attempt their first step after the first stroke. Cutting the quay cord is an independent objective. The outer boat attempts its step first. The inner boat advances if its next berth is free when its turn comes. An aimed fare uses the pre-refill position. A paid boat continues to drift until all three objectives are complete.

**Reach certificate, any number of strokes.** At F1, a west-side shot would need D1 and a south-side shot would need F3. At F2, a west-side shot would need D2 and a south-side shot would need F3. All three cells are permanently blocked. The board edge rules out the remaining directions at both berths. Every ordinary trace has an adjacent final pair, so refill cannot open a firing lane at either berth. Rectangles and links cannot score on moving targets. From C2, Leap skips D2 to land on E2 and aim into F2. Appending earlier Coins yields the required six in the same stroke.

| Move | Inner-first replay | Cord / outer / inner | Berths after stroke |
|---:|---|---|---|
| 1 | F5 → F4 → E4 → E3 → E2 | 0 / 5 / 0 | F1 / F2 |
| 2 | A2 → A1 → B1 → C1 → C2 → E2 with Leap | 0 / 5 / 6 | E1 / F1 |
| 3 | E4 → E3 → E2 | 0 / 8 / 6 | E1 / F2 |
| 4 | E4 → E3 → E2 | 0 / 11 / 6 | F1 / F2 |
| 5 | B4 → D4 → D5 → B5 → B4 | 7 / 11 / 6 | E1 / F1 |
| 6 | E3 → E2 | 7 / 12 / 6 | E1 / F1 |

The outer-first route earns par in seven moves with both boats paid before the cord is cut. Play F5 → F4 → E4 → E3 → E2, E5 → D5, E4 → E3 → E2 and E5 → E4 → E3 → E2. Leap on A2 → A1 → B1 → C1 → C2 → E2, then play C3 → D3 → D5 → C5 → C3 and B2 → C2 → C5 → B5 → B2. The final berths are E1 / F2.

To recover from a misdirected opening fare, replay E2 → E3, B4 → D4 → D5 → B5 → B4, E6 → F6, then F6 → F5 → E5 → E4 → E3 → E2. Leap on A2 → B2 → B3 → C3 → C2 → E2, then play C5 → F5 → F6 → C6 → C5, C4 → C3 → D3 → E3 → E2, E2 → E1 and E3 → E2. The boats finish at E1 / F1 on move nine for two stars.

To check the move limit, play the first six moves of the outer-first route. Alternate E3 → E4 and E2 → E3 twice, then aim A5 → B5 at the cord. The deal wins on move eleven with both fares paid and the boats at F1 / F2. A1 → B1 on that last move loses with one strand left.

All four openings share both par clears, the recovery and the last-move win and loss. The engine replays verify that both boats move and take fares while the cord is intact. They also check occupancy, the piece displaced by two consecutive swaps, and final-move resolution. The iPhone 17e replays cover the preview, both moving fare labels, Leap and the return to the campaign path in Scenic, Minimal and Abstract. Compact portrait and landscape framing is checked by the widget suite. Earlier catalog and replay fixtures at commit 82ddd2b.

## Earlier finite-board studies (before refill)

These ten deals tested gravity, singletons and Leap before the campaign adopted physical objectives. Their solutions and minimum stroke counts apply only to these earlier clearing problems. They are reusable arrangements, not proofs for the revised campaign levels.

Every level below wins by clearing all ordinary pieces. No refill or column sliding. Coordinates use letters left to right and row numbers top to bottom. A coordinate always refers to the board *after* the previous settle. A period is empty and # is an impassable gap. A leap can pass over a gap or occupied intervening cell. Each listed stroke connects one suit; release after its last coordinate.

For these ten deals a separate exhaustive finite-state checker enumerated simple orthogonal traces of all lengths, optional single jumps, and vertical compaction per chamber. It checked shortest lengths, winning replays, and the listed dead openings. These are model checks of the proposed rules. The browser prototype currently uses a different refill model. A “dead opening” below means no complete clear even with unlimited subsequent strokes and the remaining power.

## 001 · First footprints

Three pairs. Start without cards.

```
CCO
WWO
```

**Winning sequence**  B1·A1 → C2·C1 → B2·A2.

**Minimum** 3 strokes. Empty hand.


## 002 · Around the bend

Two turning trios. Ask what would become of the third piece if the finger lifted after two.

```
CWW
CCW
```

**Winning sequence**  B2·A2·A1 → B2·C2·C1.

**Minimum** 2 strokes. Empty hand.

**Dead opening**  A2·A1. Restart restores the opportunity.

## 003 · Keep me a partner

The Cups begin vertically separated. Clearing the Wand elbow brings them together.

```
CWO
WWO
CSS
```

**Winning sequence**  A2·B2·B1 → C2·C1 → A3·A2 → C3·B3.

**Minimum** 4 strokes. Empty hand.

**Dead opening**  B2·B1. Restart restores the opportunity.

## 004 · The short way down

Clear the upper Wands before committing to the lower Cup chain.

```
SWWC
CCSS
SCSC
```

**Winning sequence**  C1·B1 → B3·B2·A2 → A3·A2 → C3·C2·D2 → D3·D2.

**Minimum** 5 strokes. Empty hand.

**Dead opening**  B2·A2. Restart restores the opportunity.

## 005 · The broken road

The gap in column B divides the upper field. Trace under it before clearing the final Cup crop.

```
S#CC
S#WC
WWWO
CCOO
```

**Winning sequence**  A2·A1 → A3·B3·C3·C2 → C4·D4·D3 → A4·B4·C4·D4·D3.

**Minimum** 4 strokes. Empty hand.

**Dead opening**  D1·C1. Restart restores the opportunity.

## 006 · One impossible step

Stop on the initially impossible position. Show the uncovered Fool, loan Leap, and award it at the win.

```
C#C
```

**Winning sequence**  C1·A1.

**Minimum** 1 strokes. Loan the Fool. A cardless clear is impossible.


## 007 · Over someone’s head

Jump the right-hand Coin. Its suit survives the trace and joins the final Coin group.

```
O#C
WWO
OOC
```

**Winning sequence**  C3·C1 → B2·A2 → C3·B3·A3·A2.

**Minimum** 3 strokes. Deal the owned Fool. A cardless clear is impossible.

**Dead opening**  A3·A1. Restart restores the opportunity.

## 008 · Far bank

Cross the break midway through the first Coin trace. The vertical alternative spends the only jump too early.

```
S#WS
O#OW
OSSS
```

**Winning sequence**  A3·A2·C2 → D2·C2 → A3·B3·C3·D3·D2.

**Minimum** 3 strokes. Deal the owned Fool. A cardless clear is impossible.

**Dead opening**  D3·D1. Restart restores the opportunity.

## 009 · The long detour

Wait until the fourth trace before jumping. The winning line depends on where the earlier supports fall.

```
WW#S
OW#S
WOCW
WWOC
```

**Winning sequence**  D2·D1 → B4·A4·A3 → C4·B4·A4 → A4·B4·B3·D3 → D4·C4.

**Reuse note.** The fourth stroke leaps over C3 after C3 has already emptied. This line is valid only if Leap skips any one cell, including empty paper. Under the narrower wording above it needs six strokes. Leaping on the third trace is also a shortest line, so the instruction to wait until the fourth is a suggestion, not a requirement.

**Minimum** 5 strokes. Deal the owned Fool. A cardless clear is impossible.

**Dead opening**  B2·B1·A1. Restart restores the opportunity.

## 010 · The traveller

The guide carries a letter across the road as the deal clears. The opening Coins can clear without the card.

```
OCWC
O#SS
WWCC
```

**Winning sequence**  A2·A1 → D1·B1 → D2·C2 → D3·C3 → C3·B3·A3.

**Minimum** 5 strokes. Deal the owned Fool. A cardless clear is impossible.

**Dead opening**  D3·D1. Restart restores the opportunity.

These studies used their own move limits. The mobile campaign uses the [current PRD](product-requirements.md#challenge-hints-and-fairness).

- **Main route** in the first chapter: par + 3.
- **Mastery leaves:** par + 1 on 008, par on 009.
- **Stars** above the first reward efficient clears.

Displaying a hint never consumes the card, and a restart restores its charge. A dead opening is the place to name the cause in one line before offering Restart, for example "The last Wand has no partner left".
