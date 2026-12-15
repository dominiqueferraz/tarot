# Product requirements

What Tarot Squared has to be, look like and prove. Rules live in [mechanics](mechanics.md). Powers live in [trumps](trumps.md). The order of play lives in the [campaign](campaign.md), and each level's purpose in the [level notes](levels/README.md). [All documents](README.md)

The element campaign spans the Fool, the Magician, the Popess, the Empress, the Emperor and the Pope (001–140). It centres on suit traces, shapes, numbered cards and alchemical elements. The archived catalogs also support target play. Adjacent rank-ups, jumps and pip deliveries belong to the ranked rules. [Playable Fool prologue](mechanics.md#playable-fool-prologue)

**Tarot Squared is a game about drawing paths and shapes through a changing field of tarot cards.** A player spots matching pips, decides what to trace or enclose, and looks for numbered cards that can set off a chain. The cards that leave make room for the next opportunity.

Design for a player who enjoys spotting a chain on a phone. The first level works with the sound off and without knowing tarot.

## Principles

1. **One backbone.** A trace clears matching pips or gathers elements. A shape can clear its area and fire the numbered cards it encloses. A rule taught once keeps working the same way.
2. **Depth from combinations.** Add a rule only when the known ones stop giving new decisions.
3. **Powers are on the board.** A trump is a card the player can see, move and spend. Nothing is armed from a hand.
4. **Deterministic and unhurried.** The same choices give the same result. Nothing on the board runs on a clock.
5. **Explainable failure.** A loss can be explained from what was visible.

## The delight loop

| Scale | The loop | Where the delight comes from |
|---|---|---|
| **The stroke** | Spot what cards share → draw → release → the board answers | The best strokes do two things at once, like a rectangle that collects Salt and sets off a numbered card |
| **The board** | Read the goal → take an opportunity → read the fall → adapt | Finding another use for a card or trump while there is still time |
| **The chapter** | Meet a new trump → learn where it is worth firing → use it on a later board | A familiar power opens a new move in a different layout |
| **The campaign** | Learn a rule → meet it in new combinations → meet the next | Using familiar things in a way that is new but predictable |

**Rules that protect the loop**

1. **Every stroke pays off visibly.** Even a setup stroke settles the board and gets a response from the scene.
2. **Show the gesture, then resolve it.** During the drag, show the path or outline, the aim, arcs over jumps, an arrow to the locked target, and the cells a target power or trump would change. Keep the board in its current state until release.
3. **Reward the setup the player made.** Tie each reaction to an arrangement the player can point to.
4. **Every level has a payoff stroke.** Accept any play that reaches the goal.
5. **Failure teaches, then gets out of the way.** Show the unmet goal and offer an instant retry while a life remains.
6. **Every level can be lost.** Name a losing line a reasonable player might choose, and keep a recovery.
7. **The first thirty seconds pay off at once.**
8. **Combos come from rules.** Two effects meeting resolve through the [turn order](mechanics.md#turn-order). Nothing is scripted.

## Several ways to clear a level

Aim for three different approaches on an ordinary level and two on a tightly measured board or a chapter finale. Count approaches by what the player does differently with a target, card, fall or trump. Every clear within the limit earns the same progress. Par and extra stars reward efficiency. After a plausible weak move, a clear should still be reachable within the limit.

## The play surface

Use visible text for labels, controls, titles, values, a short puzzle objective and brief explanations in guided hint bubbles. Teach play through gestures demonstrated on the live board with temporary ink paths, rings, arrows and pointer drawings. Keep the same landmarks recognizable with motion disabled and label the board and controls for assistive technologies. Offer retry only after a failed deal.

Use the board’s ivory paper and worn ink outline for dialogs and deal results. Separate the outer edge and the fine inner frame with the board’s paper gutter. Use the same frame and bordered close control for launch, help, lives, leaving, Settings, reset confirmation, and the Fool’s journey. Settings uses an unframed heading above its Game, Display and Sound tabs. Put the level medallion beside the title in launch, leave and result dialogs. Set dialog hearts directly on the paper. Use pale paper readouts for progress and fragments. Use indigo for primary actions, pale paper for secondary actions and muted persimmon for destructive confirmations. Fill the selected Settings tab with indigo. Keep action targets at least 48 logical pixels high and let them stack when the available width requires it. Use a localized close control at the top right when it provides a way to dismiss the dialog. Omit it when a labeled action provides the only way forward or back.

**How to play.** Keep the title generic. Reveal lessons as the player meets each rule. In the ranked archive, requests begin at 006, diamonds at 011 and the Fool at 016. Give each owned trump its own entry. Save revealed rules across retries, replays and launches. Reset Levels also resets the guide. Pair each rule with a small board diagram and a brief caption. Explain directional, fading and simultaneous targets once the player has met them. Give each revealed lesson a swipeable page with an animated board demonstration. Keep the title, close control, page arrows and an index of revealed lessons accessible. Show a still demonstration with reduced motion. In the element campaign, add lessons as their hints or pieces appear and retain them on the path and on replay. Restore lessons from cleared teaching levels and limit saved lessons to the part of the campaign the player has reached. Use demonstrations from the level that introduces each rule and reveal combined effects as the player meets the rules they use. Use the same localized explanations in every deck theme. Teach the [Arcana reserve](mechanics.md#arcana-reserve) with a live cascade, a filling card silhouette and highlighted placement squares. Show the reserve as a single card-shaped gauge at the top of the board beside the move counter. Give the gauge the same pale paper and worn ink edge as the counters. Align the goals to the left and the gauge and move counter to the right. Give all three the same visible height with equal gaps from the tray’s upper ink edge and the grid below. On narrow screens, split the goals into two centered lines within the same row. Keep the full character visible between the title and the board. Give the gauge a qualitative accessibility label.

A clear shows the earned stars with equal space above and below the row, any earned reward, and one action. **Return to path** takes the player back to the campaign map and brings the newly unlocked puzzle into view. The player chooses a marker to open its launch dialog.

**Orientation.** The mobile app uses upright portrait on iOS and Android. If the system supplies a wider window, center the same portrait viewport and keep the current puzzle in place.

**Board sizes.** The reference board is **six columns by six rows**. Each board fixes its own footprint from the start of the board to the end. In portrait, fit square cells to the available width and height using slim gutters and a compact status rail. Reserve space above illustrated boards for the chapter character’s full figure and the active fixtures before sizing the grid. Wide and short boards can use the full available width. Taller grids and larger accessibility text can constrain the board by height.
- **Footprint.** Each deal can choose its width and height independently. For portrait play, check reference sizes from 4 × 4 through 8 × 10. From 031, an element board can use breakable stone walls to shape its playable area, such as at a quay, tower or riverbank. Upright courses of weathered stone and crumbling joints fill each wall cell and carry the illustrated terrain into the board. Chipped stone and rubble can extend across the grid lines, leaving nearby suit symbols clear. Walls block their assigned cells and carry accessible coordinate labels.
- **Supply.** Measured boards default to 6 × 6 or smaller, so every piece can matter. Open boards and chapter finales may use the larger footprints for room to breathe.
- **Campaign mix.** Market Day at 010 introduces the 8 × 10 footprint. From 010 onward, use boards with six or seven columns and six or seven rows most often. Mix in compact boards for focused puzzles and roughly two or three larger boards per ten levels. Vary the gaps between larger boards as you author each chapter. Each numbered level keeps its footprint across entry, replay and retry.
- **The limit is legibility.** Every cell must stay visible during tracing. Every piece must still pass the thumb-size recognition test on a narrow phone, which means cells of roughly 42 points or more across at eight columns. A card at the rank limit must be readable at that size.
- **Size never earns a tier.** A bigger board is not a harder board. Like more colours, size alone never raises the rating.

Early levels arrange generous groups around a small number of targets. Leave useful groups elsewhere in the field, including the lower rows. Larger boards put targets in different areas with distinct approach lanes. Stagger three-target layouts so one shape cannot use all three as corners.

Put a quiet paper tableau in a full-screen illustrated landscape. Paint the live characters and fixtures directly into that landscape so it shows the effect of a move in the same world. Use the same storybook title plate, trail and card controls, paper board, and fine grid rules across puzzles. Set Return to Path and How to Play on worn ivory paper panels at the screen edges. Use the established watercolor suit silhouettes, with a cream-centered lozenge on the worn gold coin. Paint the settings as minimalist Japanese ink and light color on warm ivory paper. Show each place through one recognizable landmark, a few changes of ink weight and broad areas of bare paper. Reuse one action illustration per chapter in the launch previews and boards. Show the figure touching the object they use, with their weight and its supports on the same ground plane. Keep that gesture and the active fixtures legible at phone size. Use muted indigo, celadon, weathered ochre and occasional faded persimmon. Use the original board’s broken ink edge around the tray and counters, with a visible paper gutter between that edge and the finer grid frame. End the paper at the outer ink edge. Give the title its own worn outer ink line and a quieter inner rule with a visible paper gap. The move count and scoring suits sit on the tableau above the cells in matching pale-paper readouts with a worn ink edge. The move readout shows only the number and turns terracotta for the last four moves. The scoring suits keep their usual symbols. The move count has a localized accessibility label for the remaining moves. Use tabular sans-serif numerals for moves and progress, balanced padding around the move count, a quiet paper grid, and a clear outer rule. Keep progress within its target cell in a separate label. Stack the current value above the quota when an inline count would be too small to read. Center an enlarged level medallion over the top edge of the puzzle title plaque. Leave a visible gap between the Fool’s head and the title plaque. Keep his cap and face above the board. Align the banks of a stream, a tower window or the top of a shaft with the board feature it belongs to. A player should recognize a Cup by its bowl and a Wand by its cut branch at thumb size. Use Marseille numbering and untitled XIII by default. Follow the selected [deck type](deck-reference.md#deck-type) for Major Arcana names and numbering. Use English for the default card faces, interface, documentation and source text. Keep future translations in locale-specific resources.

On a phone, the goal, every row and the illustration must be readable during play. Mouse, touch and keyboard all give access to the same paths, cancellation and retry after failure.

### Cards on the board

- **Ordinary cards** repeat their suit emblem to show rank, in a clear arrangement inside one cell. The suit silhouette stays recognizable at thumb size.
- **Targets** keep their object artwork on a lightly tinted tile with a darker outline, with the scoring suit over its upper-right corner and progress below.
- **Trumps** are small framed faces. [Appearance](trumps.md#appearance)
- **Blank cards** show where a suit trace can end to form a numbered card.
- **Every type** passes the thumb-size and non-colour tests and carries a localized accessible label. New types add to the current emblems and palette. They don't restyle them.

### Scoring display

In the playable Fool prologue, each goal pairs its artwork with the number remaining. Show Salt as a pale pile of grains with its alchemical symbol in the upper-right corner. Small cubic crystals distinguish partially and fully crystallised Salt at board scale. Use the same jester’s cap for the playable Fool in both editions.

For each suit-based objective, show its scoring suit or suits next to its name and progress in the goal tracker. Show scoring suit symbols without text at the start of the board’s status rail. Use one symbol for a single scoring suit and a horizontal row with even gaps between symbols for multiple suits. Center each suit silhouette in its tile. Give each symbol an accessible name. Mark every target with the suit that earns its progress, including on single-suit boards.

### Board obstacles

Level 002 introduces water gaps as its only obstacle. A water cell blocks an ordinary trace and any part of a rectangle outline. A rectangle can enclose it, and pieces settle past it under the usual refill rules. Teach this with a visible path around the water and a rectangle enclosing it.

**Board silhouette.** Keep a stable rectangular coordinate grid for placement and input. Draw the board surface over the playable cells, including any empty cells. Use the edge of the painted surface to define corner cutouts, side inlets and enclosed holes. Continue the board’s outer ink frame across water at the perimeter. Paint water gaps in both editions with a muted blue-green wash and two soft ripples. Join neighboring gaps into a continuous water surface and let the wash meet the playable cells directly at their shared pixel-aligned edges. Keep playable grid lines and tile highlights off the water. A moving skiff is drawn over the water at its current berth. Give that coordinate the skiff’s accessible label and label empty water cells as blocked. Use the same footprint for the live board, gestures, fall animation and any other view that depicts the board.

**Opening footprints.** Keep 001 intact for the first tracing lesson. Give 002 an interior pool the player can enclose, 003 corner cutouts, 004 a side inlet and 005 a short channel. These are four distinct numbered levels with their own fixed layouts. Keep using irregular footprints in later chapters. Vary whether a gap changes the aim lane, the route around the board or the rectangle that fits. Keep the existing stroke and refill rules through these changes.

Water is the only board obstacle before the Magician chapter. Later obstacles each use a debut slot, and so does any new way to clear a known obstacle. Give a removal a visible payoff, and give fixed and breakable stone distinct markings. [Obstacle rules](mechanics.md#water-and-obstacles) · [Schedule](campaign.md#schedule)

### One scene, one puzzle state

Show each outcome where it happens on the grid, whether a card fires, a target moves along its track or two linked targets gain progress. The illustration gives that outcome scale, expression and sound. The move resolver supplies one ordered sequence of events to both views. The illustration has no separate physics, input, timer or victory condition.

In Scenic and Minimal, paint the chapter character, terrain and goal fixtures together with a shared perspective. Set each figure’s scale and footing against the doors, steps or other landmarks in its own painting. Carry the sharp terrain from the painting behind the board to the screen edges. Keep the horizon level and scale the painting uniformly. Place the figure’s weight-bearing foot and its contact shadow on the painted walking surface, align fixture feedback to the painted object and frame both above the board. Leave a visible stretch of dry walking surface ahead of the leading boot. As progress reaches a target, its fixture lights, fills or briefly pulses in place. With reduced motion, the fixture shows the new state immediately. Moving targets and their current values are tracked on the grid.

Start an effect at the touched card, carry it through its target, and let the art continue the motion. Settle to a stable, inspectable state after the stroke. Keep optional audio muted by default. Reduced motion shows the same order with local highlights and persistent states. In the element campaign, a guided or held shape or power marks the pieces its first hit will clear, change or arm. While held, their glyphs grow slightly together and stay still until release. A legal square, rectangle or diamond gives a light haptic as the outline closes and its targets highlight together. Releasing a touch to play the shape gives a medium haptic if at least 150 ms have passed since the most recent closure. Backtracking through the closing segment restarts that interval on the next closure. Holding still gives no further pulse. Other accepted powers in the element campaign give one light haptic on release. A shape lights its targets together on release. Armed numbered cards carry a lit edge through the refill, brightest on the card due to fire. Its rays reach their targets together from its landing cell. A sound, screen shake or animation above the grid must never be the player’s only clue.

### Campaign audio

Settings → Sound has separate Music and Sound effects levels. Both start at zero and persist between launches. Adjusting a slider previews that channel. During a deal, play the current level’s 30-second instrumental loop and the short ceramic chime on accepted traces. Pause for backgrounding and audio interruptions. Resume the current loop from its held position when the app is foregrounded and the platform permits it. Music enters over 120 ms. Leaving a deal, backgrounding or a temporary focus loss releases audible voices over 180 ms while the audio device can still play. If the platform has already silenced output, hold the loop immediately. On an allowed return, fade the same loop up from silence at its held position. Interrupted trace chimes end.

| Fool levels | Music | Magician levels | Music |
|---|---|---|---|
| 001–005 | The Fool’s Step · walking whistle and concertina | 025–029 | Sleight of Hand · four-note theremin trick in waltz time |
| 006–010 | Quay at Dusk · the tune rocks in 6/8 | 030–034 | The Hidden Passage · five-beat marimba and sliding theremin |
| 011–015 | Cast Off! · fiddle, ferry bell and a quickened refrain | 035–039 | Pilot Light · shuffle and short metallic flourishes |
| 016–020 | The Counterweight · low pedal, hollow taps and a single whistle call | 040–044 | Missed Cue · pit march, false finale and a solo theremin entrance |
| 021–024 | Far Bank · the opening tune returns in three-part harmony | 045–050 | Before the Sign Is Lit · three marimba strokes against two bass pulses and an approaching bell |

Each Popess cue uses bass clarinet, viola and piano. Each Empress cue uses flute, fiddle and acoustic guitar. The Emperor uses plucked steel strings, syncopated bass and frame drum. His Order theme starts off the beat and climbs from D through F to G. Each loop follows its five places in order.

| Levels | Cue and form | Five scenes in playing order |
|---|---|---|
| 051–055 | Silver in the Margins · free-time bass clarinet miniature | High piano notes scatter like beads across the ledger. One low note answers in the niche. Two short keystrokes lift the parcel latch. Viola joins the clarinet at the wax cabinet. The ledger call descends onto the returns shelf. |
| 056–060 | Frost on the Pane · suspended piano prelude | Widely spaced piano notes hang at the window over a held clarinet and viola fifth. Two short replies open the specimen drawer. Piano and clarinet mark the surveyor’s measure. The notes descend the cold stair. Viola carries the turn from E minor to E major in the warming room. |
| 061–065 | Brass Dividers · five-beat clockwork | Short piano and viola strokes tick three plus two around the compass. The dividers open and close in alternating notes. A long bass-clarinet phrase weighs down the scales. Gaps swallow the mechanism inside its case. The ticking returns with a bright major third at the sun table. |
| 066–070 | The Facing Page · slow canon | Viola reads the first line and bass clarinet enters a page behind. A low piano chord supports the folio stand. The lines cross between the two aisles. The lower voice picks up the upper voice’s stitch in the binding loft. Both settle into A at the tea alcove. |
| 071–075 | Ink Becomes a Road · accelerating piano prelude | Two separated notes split the seal. The piano copies a clarinet phrase one octave down. Even strokes mark the margin ruler. An older viola line emerges through increasingly quick piano rolls. The rolls stop and the clarinet opens the map onto the orchard’s G-major harmony. |
| 076–080 | Through the Pear Gate · strummed 6/8 dance | A rising flute call opens the gate. Repeated fiddle triplets plant the nursery rows. The guitar spreads one quiet chord beneath the high flute in Frost Hollow. The strum returns as the tune ducks under the branches. The flute lands on G at the royal porch. |
| 081–085 | Water at the Roots · fingerstyle guitar miniature | A low D holds the nursery bed under a fiddle phrase. Flute climbs the espalier with the upper strings. Thumb and melody divide into two streams at the fork. Four even thumb strokes drive the pump. The fiddle settles against the open bass beneath the pear-bench awning. |
| 086–090 | Wind in the Grafts · fiddle reel with a stop-time break | Quick bow strokes lift over the windbreak. Two matching runs fit the graft together. The reel pauses for a guitar drop and a flute reply at the cistern. A high run shakes the net loose and brings back the reel. A longer, lower phrase sits down at the noonday table. |
| 091–095 | A Basket for the Crown · processional and harvest dance | A lone fiddle opens the audience. Low guitar answers the scion phrase. Short plucks enter at the copper arbor. Flute and fiddle climb the picking ladder over a new two-beat accent. The accents fall away as fiddle and guitar put down the baskets. |
| 096–100 | Lamp Under the Mother Tree · lullaby | Two muted guitar notes turn the press. The gate call darkens in the blighted row. Three low guitar notes mark the lamp walk. The fiddle descends to its lower strings in the root cellar. The call rises over a C-to-G cadence, and the flute holds the last light under the tree. |
| 101–105 | Iron at the Gate · D minor | A low steel string picks out the hook at the grille. Short double stops answer at the rivet bench. The hook climbs an octave at the west pier. Bass, strings and drum land together at the powder barge. The melody steps back down at the watchman’s step. |
| 106–110 | Weight on the Arch · seven-eighths ostinato | The scaffold rhythm groups seven eighths into two, two and three. The lead dips at the low arch and stretches out in the surveyor’s loft. At the flood channel the drum shifts to three, two and two. The lead settles over a sparse bass at the mason’s break. |
| 111–115 | At His Word · Under Tension theme | The Emperor gives the Order with an offbeat steel-string hook. A break in the muster yard sets up the first full-band strike. The gallery answers with a descending phrase. At the hoist the strings double the hook an octave higher. The drum thins out for tea on the terrace. |
| 116–120 | The Span Holds · six-eighths crossing | A lilting version of the hook reaches from the cantilever into the counterweight house. F-sharp brings the east abutment into D major. At cart inspection a short drum roll gives way to a rest. The first cart crosses on a low D and a high octave, then the melody steps down to rest. |
| 121–125 | Tin and Copper | Six plucked notes under a bell call and a soft reed reply. |
| 126–130 | Seven Measures | Seven plucks divide the bar as the reed line descends. |
| 131–135 | The Rite | A quieter bell repeats the three-note call across the stereo field. |
| 136–140 | The First Peal | Eight plucks carry the ascent into F major. The answering bell joins for the last four bars. |

## Teaching

- **Teach on the live board** with temporary ink paths, rings, arrows and a pointer hand. Place each hint bubble near its stroke and clear it when the player starts tracing. Repeat the same demonstration until the player performs it, without spending a move on other strokes.
- **One sentence per hint.** Explain shared rules in suit-neutral terms, and name the scoring suit when it decides the effect.
- **Reduced motion** uses still paths and markers.
- **Feedback** distinguishes an illegal gesture, a legal setup stroke, a missed opportunity and a loss at the limit.
- **After a guide ends, the player plays alone.** Check what they do next.

## Mechanic introduction cadence

This is a campaign authoring and release requirement. Each eligible level may introduce at most one mechanic. Count levels continuously across chapters. An unused slot expires.

| Stretch | Eligible levels |
|---|---|
| 001–002 | 001 establishes the core rules. In the redesign a suit trace sets up the first square. 002 teaches water, the sole exception. |
| 005–046 | The redesign uses 005 for filling blank cards in place of the ranked campaign’s 006 slot. Both continue at 011, 016, 021, 025, 031, 036, 041, 046. The Magician opens Act I at 025 in place of 026. |
| Playable archive and orchard, 051–100 | Each 25-level chapter introduces an element, obstacle, numbered rank, trump and blank variant at five-level intervals. Levels 075 and 100 are encounters. |
| Playable bridge, 101–120 | Open the chapter at 101. Count ten levels to the next eligible debut at 111. The five-level transition from the orchard establishes this cadence. |
| Playable foundry, 121–140 | Tin at 121 and Rite at 131. Seven at 126 raises the rank limit and appears as a target without a tutorial. |
| Ranked campaign, 051–311 | Every ten levels from 051 |
| After 311 | Every twenty levels: 331, 351 and onward |

Every first appearance is listed in the [schedule](campaign.md#schedule). A new trump, card type, target behaviour, obstacle or way to clear one counts, even when it appears without a tutorial. A higher rank limit, or a combination whose outcome follows from known rules, doesn't count. A combination that needs its own exception does. Every new mechanic needs explicit user approval. Levels between debuts give independent practice and combine familiar rules.

## Challenge, hints and fairness

Use Normal, Hard and Extra Hard as player-facing predictions, judged against everything the player has learned by that board.
- **Normal** asks for a readable local decision.
- **Hard** asks players to anticipate how a setup will affect a later fall or opportunity. A tempting move can cost a resource or a window two or more strokes later. Keep an identifiable way to adapt when the remaining resources allow it. For the depth target, look for at least four dependent strokes in the setup. Check that another approach to the same goal remains viable.
- **Extra Hard** overturns something the game has taught the player to believe. It often does this by asking them to coordinate two stroke countdowns, preserve a resource across a change of state, or use one stroke for two distant goals.

More colours, hidden refills, bigger boards and very low move limits do not, on their own, earn a higher rating.

**Move limits and stars.** Every board shows a move limit. In the playable campaign, use the [remaining-move thresholds](mechanics.md#playable-fool-prologue) for stars. Verify a three-star route on every board. Calibrate the limit by the tier's evidence below. Keep a verified recovery after a plausible weak move and a loss at the limit. When a board has too much slack, check the layout, supply and quotas alongside the cap so different approaches remain viable.

| Playable campaign | Move limit | First-attempt clear target |
|---|---:|---:|
| Levels 001–011 · onboarding | 24–36 | Nearly everyone, including players still learning the gestures |
| Normal from 012 | 24–36 | 80% |
| Hard from 012 | 16–24 | 50% |
| Extra Hard from 012 | 15 or fewer | 25% |

Keep 001–011 Normal. Leave at least four Normal deals between any two Hard or Extra Hard deals, including across chapter transitions.

Choose the quotas and move budget together. Allow for divided attention. Reduce each quota as more objectives compete for the same moves. On boards with four or five goals, keep every counter at ten or less and aim for seven to ten Salt. With three goals including Salt, keep each at thirteen or less. A suit sweep can collect many pips at once, so calibrate earlier suit-only deals against the sweeps players actually notice. Check how much work remains after a guide and leave room to recover from mistakes. Record the fastest verified clear separately. Measure wins against all resolved attempts, including one- and two-star wins. Track the share of wins earning three stars and the share taking four or fewer paid moves separately. Investigate both frequent shortcuts and boards with very few three-star wins. Prefer adjusting the opening, supply or quotas while preserving the target win rate.

- **First-attempt loss rate.** Record one unaided attempt per player per deal revision. Divide move-limit losses by resolved first attempts, which are wins plus move-limit losses. Record quits, facilitated attempts and retries separately. Report raw counts with the percentage and the revision, and keep experienced-player evidence separate when the cohorts differ.
- **Guided deals.** The move limit includes paid tutorial strokes. Test guided deals with newcomers.

**Where difficulty comes from.** In the element campaign, vary the shape of the board, the mix of goals, how many moves remain before Salt hardens or Sulfur burns away, and the cards available for a chain. In the archives, the rank mix, target placement, switching suit requests, moving targets and fading progress also affect difficulty.

## Level validation

Validate each new or changed level before promoting it. When a shared rule changes, replay every level that relies on it. Confirm the level uses approved rules, and that the goal, hints and feedback match the engine. Check the first playable exposure to each mechanic against the [schedule](campaign.md#schedule). In the element prologue verify that 002 teaches a dry square outline around water and 016 demonstrates all three forms of Salt on the board. At 025 verify that City Gate collects fresh Sulfur, shows it kindling and shows the blue flame without advancing the Sulfur counter. In the ranked archive 002 teaches leaping over water.

For staged refills, aim for five to fifteen pieces of each refillable target element supplied across a deal. Count the opening and the pieces that arrive in every cascade. Keep live stock small and verify that traces, outlines and card blasts give useful ways to reach the pieces. Probe repeated strokes in a narrow corridor as well as routes that work across the board. Verify that each required rank is made from a blank.

1. **Replay the level.** Use the shipped catalog, rules and turn order from a fresh attempt. Record a clear, a materially different approach, a recovery from a weak move, a losing line, and a finish on the last move where the calibration calls for one.
2. **Check the trumps.** Record a clear that fires a dealt trump and one that doesn't, with move counts and the decision it changes. On an awarding level, replay two different firings that both clear. If such a level needs its trump, write the one-line reason and test aims, shapes, diamonds and refill against it.
3. **Check the strokes.** In the element prologue check suit quotas, open suit traces, the fall into the first square, wide and tall rectangles, diamond suit sweeps, arrows into eligible blank cards, the filled card’s suit and rank, absorption by a blank during the first guided firing and by the Wands diamond on 011, suited numbered cards in openings and refills, numbered footprints, fresh Salt arrivals, mixed-stage Salt traces and corners, Salt rectangles, board-wide Salt diamonds, progressive damage and the Fool shuffle. On Magician deals verify separated wildcard landings and the traces and outlines they make available. In the ranked catalog confirm one-suit and four-suit corners at mixed ranks, trump corners, adjacent rank-up with a remainder, jumps at every rank, blocked jumps, deliveries, refusals, requests and strokes that would change nothing. Check that the rank mix stays inside its planned rates after twenty strokes as well as at the opening. The ranked rules tests also exercise target powers and pivots. [Ranked rules tests](../test/marks_test.dart)
4. **Check timing and completion.** Check that surviving elements age once per paid move and the board refills after each card in a chain. On target boards, check movement, gates and fading when enabled. Meeting all goals ends the level on that stroke.

5. **Play through the app.** For a new or changed playable level, exercise the path preview, board gestures, objective and progress feedback, and win return to the path once per level. Scenic and Minimal share gameplay, board layout and scenery. Check both editions when validating deck selection or edition-specific card artwork. For levels with water, check the live board’s silhouette and test gestures along the shoreline, attempted crossings, enclosing rectangles, and the fall near gaps. Confirm replay and retry use the level’s fixed layout. Check failure and retry when that flow changes. For a shared presentation change, verify the affected states, including each supported scoring-suit combination when suit indicators or connectors change. Run `bin/flutter analyze` and `bin/test` for app changes, and check the affected mobile platforms for native build, input, or layout changes.
6. **Record the evidence.** Keep reference routes in the replay tests and the level notes. Record each route, its paid moves and final state, whether it meets par or uses the last move, and the test or playtest that verified it. Include theme and device coverage for app checks, and identify any coverage gaps. Set the move limit from achieved clears and recovery room. In the playable campaign, the limit determines par. A successful replay establishes a route and its cost. Claims about the shortest route or first-time-player difficulty require evidence specific to those claims. [Level notes](levels/README.md) · [Campaign difficulty harness](../test/campaign_difficulty_test.dart) · [App replays](../integration_test/first_deal_test.dart)

**Winning move orders.** Keep authored teaching strokes compulsory. Once the player is free to choose, every playable level must support different winning move orders within its paid move limit. At each free decision on the reference clear, verify an alternative stroke that changes the board or goal progress and still wins. The alternative must advance an unfinished goal or improve the scoring stroke that follows it. Also replay two scoring strokes on separate cells in both orders from the same board and finish both deals with an empty starting reserve. When at least two goals remain after teaching, verify two clears that finish a pair of those goals in opposite orders. Rebalance a level if a check fails. [Move-order checks](../test/element_move_orders_test.dart)

**Difficulty calibration.** The campaign difficulty harness runs in `bin/test` for every level in the live catalog. Save a reference clear, a clear that recovers after a named free-play miss, and a losing line at the move limit. Keep a last-move win where the calibration calls for one. The report compares the saved routes with deterministic probes for immediate progress, aimed hits, area clears, ranked deliveries and Link, which the [revised rules](mechanics.md#build-status) replace with trump firings. Each starts from the same opening, follows the guide and plays through the engine. The probes check rectangle outlines and available diamonds, and sample traces of up to eight cells with at most 192 paths per start. A second search makes up to 48 deterministic attempts below the approved clear floor, with traces up to ten cells and 128 paths per start. Each known shortcut is replayed from a fresh deal and counts toward the observed minimum if it still wins. A winning probe supplies a reproducible route. An unsuccessful search leaves other routes and strategies open. A separate 16-attempt search favors reusing a scoring square or rectangle for each fixed target. It follows the guides and allows setup traces, card grouping and aimed hits at moving targets. Its wins count toward the fastest verified clear. For each marker, the report shows the largest contribution from one repeated enclosure across saved and discovered clears. It prints a replay for review when one outline scores on at least three moves and supplies at least half a marker’s quota. Markers with a recorded enclosure limit fail calibration if a verified clear exceeds that share. Review the marker’s position and refill against the replay.

For the archived campaign, review any clear faster than the level’s recorded floor, any extra room under par or the move limit, and any loss of room on the named recovery. The test requires the reference clear to earn par and includes the discovered stroke sequence when a faster route or extra room breaks calibration. Change the layout, goals, supply or budget as appropriate. Update the level’s calibration record when an intentional change alters its target, and record the reason and supporting replays with the deal. The initial records capture the observed campaign, including short teaching and practice levels. The harness checks each deal’s move limit against its tier and reports the rounded 20% target for every Normal deal. Eight existing deals record the extra slack found after fixed markers became eligible rectangle corners. Their saved clears set the reviewed bounds. [Wildcard rectangle validation](levels/00-the-fool.md#shipped-calibration-record) Authored losses and heuristic probes verify what can happen on Hard and Super Hard. Observed first attempts establish whether their playtest loss targets are met. [Calibration records](../test/campaign_calibration.dart) · [Saved routes](../test/campaign_replays.dart)

**Playable campaign calibration.** Each deterministic attempt starts with the authored board, fixed refill seed and an empty reserve. Both player profiles score the visible first effects of a move. When three or more goals remain, each free decision draws a fresh random focus from the unfinished goals. The average player weighs two goals and the learner weighs one. With one or two left, both weigh all of them. A move still earns its full incidental progress. Measure which advances were visible among sampled strokes separately from which goals influenced the choice. A learner scans fewer shapes, traces and card actions, spots fewer diamonds and takes more weak moves. The average-player profile scans more options and still overlooks shapes or chooses a weaker move. Players notice traces of up to eight cells, or seven for the learner, roughly in order of length. A random blur, wider for the learner, often hides the longest line. Seeded variation changes each player's attention, move preferences and willingness to take a weaker visible option. Both follow compulsory guides and sometimes follow optional guides. Route searches still use resolved outcomes to prove clears and alternative move orders. [Player profiles](../test/element_play_calibration.dart) · [Replay checks](../test/element_campaign_test.dart)

Run 256 attempts per profile on each of two fixed decision-seed sets. Use the first set to estimate the paid move limit within the authored tier's permitted range, then check the resulting star distribution. Report the holdout rates at the authored and candidate budgets, the observed tier at the authored limit and the spread of successful move counts. Use the average-player profile to set move allowances and difficulty from 012. Use the learner profile to set onboarding difficulty on 001–011 and to check how well new rules carry into practice through 020. From 021 onward, keep learner results in the report for context. Only average-player results affect calibration and regression checks on those boards. Recalibrate after changing the authored tier or move limit because both affect refill assistance. Review a target-band miss when both cohorts' 95% binomial intervals fall outside the band on the same side. The onboarding floor is 99%. Later tier bands span five percentage points on either side of their first-attempt targets.

Through 020, inspect each guided introduction, reserve lesson and its next two boards for a learner clear rate below 50% on Normal, 25% on Hard or 10% on Extra Hard, and for a drop of more than 25 percentage points from the preceding board. Treat these as review thresholds while collecting human first attempts. Record remaining goals and visible Salt hits after compulsory guidance and unfinished counters at the limit. For each outstanding goal, measure consecutive turns without a needed piece on the board, without a legal move with a visible effect on that goal, and without the simulated player noticing one of those moves. Count Salt grains that clear in one hit and collectible stages of Sulfur in the piece check. Softening counts as a visible advance. Report recovery after missed progress, clears without a free-play diamond, needed-suit diamond availability and runs without Aces of an unfinished suit. Keep a replay that clears each Normal board without a free-play diamond.

Run player calibration whenever a playable board is added. A new board needs a reviewed baseline entry, a saved clear and a recovery replay. Its authored move budget and goal quotas must pass the tier's clear-rate check before promotion. If both cohorts miss the band on the same side, use the unfinished goals and droughts in the report to revise quotas or supply, or adjust the move limit and rerun calibration. Adding a baseline entry cannot waive a confirmed band miss. The checker carries reviewed above-band exceptions for specific existing boards.

The [reviewed calibration baseline](../test/element_calibration_baseline.json) records both profiles' clear rates, mean quota completion at the authored limit and other review findings. The [checker](../test/element_play_calibration_test.dart) fails missing records, new findings or drops of more than five percentage points in an applicable baseline score. Review the generated candidate and update affected rows after an intentional change. Human first attempts establish the actual difficulty and inform the profiles.

**Archived simulation.** The archived catalogs use casual, steady and planning styles. Planning projects the result of known gravity and effects on visible cards. Other styles probe repeatable strokes, direct aims and clears that set up deliveries. On ranked levels with both pip and suit-request goals, the simulated players compare the fraction of each goal advanced. Lookahead uses the projected suit request and includes moving targets that become reachable on the stroke that releases them. The checker compares Normal move slack with the rounded 20% target using the fastest verified clear across saved and simulated routes, and measures stars separately against par.

The checker samples play after two non-scoring opening strokes and after one missed scoring opportunity from the fourth free-play stroke onward. Each ranked level needs a mid-deal recovery replay and a scoring alternative at the missed turn. The report summarises clear and star rates, pacing by tier, recovery, board recurrence, repeated scoring, scoring droughts and changes across sibling seeds. It also gives the share of simulated clears using each ranked mechanic in free play. Planned reprises use saved par clears to show the intended mechanics together after the guide. Treat simulated rates as calibration evidence while validating actual first-attempt rates with players. [Ranked checker](../test/ranked_difficulty_test.dart) · [Shipped checker](../test/campaign_difficulty_test.dart)

The [calibration ledger](../test/campaign_difficulty_debt.dart) records reviewed comparisons outside the target bands. Early ranked lessons deliberately offer more room and easier stars than the Normal target. Allowing every rank in legal corners also makes clears and stars easier on the ranked deals. Some imported shipped levels still concentrate score in one method or vary by seed. The checker flags new shortfalls and worsened figures and requires entries to be removed when the measure returns to its band. A saved recovery and a playable clear are required independently of these entries.

## Home, path and album

**Settings.** The Game tab contains Slow Mode, the playtest-only **Play locked levels** switch, and the progress reset. The Display tab contains card theme and language.

**Slow Mode.** All builds and card themes use fast animations by default. Turning on Slow Mode halves their speed. After the first chain reaction finishes at fast speed, a tutorial bubble explains the slower speed and asks the player to choose Fast or Slow. The next hint appears once the player answers. The game remembers the chosen speed. The device’s reduced-motion setting takes precedence.

**Card theme.** Before the first Home visit, offer Scenic and Minimal on a plain surface. Show the same card at the same size from each deck. Each theme uses its complete 78-card deck with the illustrated interface. Let players change the theme in Settings. Progress, lives and earned trumps belong to the same player across both themes.

**Home and Path.** Center the shared ivory title plaque in the open sky and place Play on the foreground trail. The map uses a lightly colored ink-and-wash landscape on warm paper. The farmhouse, field rows and riverbank recede toward a common horizon. The ochre trail narrows with distance. The numbered stops are round medallions that diminish in size and spacing toward the mountains. Level names use the board’s worn paper readouts. Group Home and How to Play on a worn paper panel at the leading edge of the header and center the lives readout beneath them. The title panel matches the height of the controls and fills the remaining width. The trail fades beneath the fixed header as the map scrolls. The visible trail curves into the center of the illustrated title plaque at the head of the route. Assign a distinct painting to every level within a campaign. Fit each landscape as a continuous painting, preserving the figure and landmark proportions through the active scene. Its launch preview uses the same background and live foreground as the board. Use one painted Fool sprite depicting a Black early adolescent with a spoon-ended shoulder cane, small brass bells, a floral ochre bindle, sandals and the original drawing’s patched indigo jacket on Home, the map, the illustrated launch previews, and the illustrated boards.

**Campaign path.** Play opens an illustrated route that starts at the bottom and winds upward past numbered markers with their puzzle names. Every chapter figure after the Fool has a separate walking pose for the path. The Magician, the Popess, the Empress, the Emperor and the Pope approach from the right at 025, 051, 076, 101 and 121. Keep visible ground between the leading foot and the bend as the map scrolls, with the shadow beneath the planted foot. Show the player's best saved rating as filled and outlined stars below each rated marker. A clear made before ratings were saved gains a rating when the player clears the level again. The house icon returns to Home. Place the puzzle's How to Play button next to Home and open the same guide with the player's revealed topics. Place a card icon beside **The Fool** and the subtitle **Prologue** below. Tapping the title panel opens the framed Fool card from the player's selected deck. Its earned pieces settle into the illustration. Keep the image visible through the translucent unearned slots. Reduced motion places the pieces directly. Unlocked trail markers open a launch dialog over the map. Its content is the level number and title, illustration, full-width story goal on one line, exact targets, move limit, difficulty, the lives display, and Play and close controls. Teach mechanics with the live board and How to Play. Use the same goal on the puzzle screen. Give each playable stop a short errand in the chapter character’s voice. The Fool finds adventure in everyday mishaps along the river. The Magician treats the winter city as her workshop. The Popess reads the archive’s contents with the traveller to uncover the road to the orchard. Show every set of target counters in a full-width strip beneath the illustration. Pair each named target with its opening scoring suit and show its quota beside it. Locked stops display a lock and have no action. The number from the Path stays visible over the title during play.

**Album.** The first clear of an awarding level earns its reward. In the element campaign, the Magician, the Popess, the Empress, the Emperor and the Pope join the journey display when earned. Save each award with its clear so replaying a level preserves the reward.

**Lives.** Show whole and broken hearts on the path, in launch previews, in the lives dialog, in exit confirmations and in failed results. While lives are recovering, show the earliest refill under the hearts in minutes and seconds. At zero lives, disable Play. Failed results show lives and the available actions without repeating suit totals.

## Chapter stories

Show the story where the puzzle resolves. The final level of each chapter has a figure or place ask for something in the chapter's rules. Across 001–010, win dialogs reveal the Fool's journey. Use 70 × 120 mm proportions for displayed tarot faces. Avoid real-time combat.

## Production

- **Levels are versioned data.** Archive or migrate rulesets deliberately, and keep old levels playable.
- **Concept ledger.** Weigh each new thing: 1 for a new rule, target, card type or power, ½ for an extension, 0 for a known thing in a new place or number. Rate each pair of concepts as inert, additive or transformative, and feature the transformative ones.
- **Limit per level.** About three target types plus one special card type on Normal, two on Hard.
- **Guest authors and an editor** come before community publishing.
- **Measure hours per accepted level** on the first two batches before promising a cadence.

## Commercial model and success criteria

Proposed launch model: a free first chapter, then a permanent campaign unlock. Later, complete story volumes. Restarts, hints and trumps are always included. Never sell moves, lives or restarts.

| Gate | Evidence needed |
|---|---|
| Can a newcomer read the board? | Of ten new players, at least eight clear 001 on their first attempt with only the built-in guide, and can say why a corner fits |
| Can players make and fire a numbered card? | At 005, watch whether they can finish a suit trace in a blank and predict which cells the resulting card will hit |
| Do players understand rank-up? | After five levels in the ranked archive, players can choose an adjacent pair and predict its destination rank and remainder |
| Are jumps understood? | By 003 in the ranked archive, players jump over cards unprompted and can say how far a Three goes |
| Are suit requests understood? | At 006 in the ranked archive, players can read the suit each pan wants after a hit |
| Do powers change plans? | On a ranked test board with target powers enabled, players choose a delivery for its effect on nearby cards |
| Are trumps understood? | After 021 in the element campaign, players can explain the Fool’s shuffle and choose when to use him on a later board |
| Is the board less easy? | Compare legal shapes per turn, moves to clear and first-attempt losses with the previous rules |
| Does it stay readable? | Inspect Threes and Fours on a narrow phone at eight columns |
| Do players see choices? | Record how players used the key card and whether they changed plans after a fall |
| Is difficulty genuine? | Log unhinted first attempts, moves used, stars, abandonment and explanations |
| Can production scale? | Hours per accepted level across the Fool and the Magician |

**First milestone.** Build the core rules on 001–006 and playtest them before rechecking the remaining shipped levels.
