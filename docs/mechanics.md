# Tarot Squared mechanics

This is the master reference for gameplay rules. Update it whenever a rule is added or changed, including conditions, scoring, turn order, and interactions with existing rules. Board layouts, example routes, and campaign teaching plans live in the companion documents. [Opening deals](opening-deals.md) · [Product requirements](product-requirements.md) · [Campaign atlas](campaign-001-220.md)

## Campaign progression

Clear each level to open the next. Cleared levels stay available for replay. One star is enough to advance. [Campaign atlas](campaign-001-220.md)

### Mechanic introduction cadence

Level 001 establishes the opening rules. Allow at most one new mechanic at each eligible slot. Space the slots five levels apart through 050 and ten levels apart from 051. Widen to twenty levels and beyond when familiar rules can sustain the longer interval, with each transition scheduled in the atlas. Level 002 is the sole exception and teaches water gaps as its only obstacle. Water gaps are available from 002 onward. Each other obstacle type needs its own slot from the Magician chapter onward, as does any new way to clear a known obstacle. Chapters and volumes keep the same campaign count. Between debuts, vary suits, board size, quotas, terrain layouts and combinations of familiar rules. A combination that needs its own rule exception needs its own debut slot. [Board obstacles](product-requirements.md#board-obstacles)

The Fool introduces ranked requests at 006, diamonds at 011, Link at 016 and moving targets at 021. The Magician’s palette stamps and Transmute are scheduled for 026 and 031. The playable prologue follows that sequence. Earlier board-specific replays are marked as historical. [PRD cadence rule](product-requirements.md#mechanic-introduction-cadence) · [Required opening sequence](campaign-001-220.md#required-opening-sequence)

## Board and strokes

- **Board.** Each numbered deal sets its own rectangular grid. Fresh entry, replay and retry use that deal’s footprint. Ordinary pieces are Wands, Cups, Swords, and Coins. Fixed targets occupy their own cells. Walls and water gaps block strokes.
- **Water footprints.** From 002 onward, the board’s drawn edge follows the playable cells around water. Water cells remain at stable blocked coordinates and do not accept input, pieces or targets. Gap arrangements vary across numbered levels. [Board obstacles](product-requirements.md#board-obstacles)
- **Trace.** Join at least two pieces of one suit along rows and columns. The path can turn and can visit each piece once. While drawing, backtrack to shorten the path or return to its origin to start again. Release to clear the selected pieces. On the keyboard, use the arrow keys to move, Space to mark cells, Enter to commit, and Escape to cancel.
- **Aim.** The last segment points at the next cell in that direction. If that cell holds a target that accepts the trace's suit and approach, each traced piece gives it one progress. An unaimed or mismatched trace still clears its pieces and spends a move.
- **Squares and rectangles.** Close an axis-aligned outline in either direction. The stroke can start at a corner or along a side. A rectangle uses matching suit pieces at every corner. A square can use existing fixed fixtures as wild corners with at least one ordinary piece. A change to the card a fixture accepts preserves this behavior. From 006 its ordinary corners can use different suits. The sides can cross pieces and targets of any suit. Water and walls must stay off the outline and may remain inside it. A square has equal sides.
- **Diamond.** From 011, draw a square rotated 45 degrees. Its four tips sit equally far from one center, with the top and bottom sharing a column and the left and right sharing a row. The smallest spans two cell steps tip to tip in both directions. The equal diagonal sides can pass over pieces of any suit and must stay on playable cells. A diamond can enclose water. It can start at a corner or along a side and close in either direction.
- **Diamond clear.** Four ordinary pieces of one suit set the diamond’s suit. On release, remove every ordinary piece of that suit on the board and refill once. Covered markers score from qualifying pieces within the diamond.
- **Area scoring.** Rectangles clear every ordinary piece inside or on their outline. On a board without grouping, a covered target gains progress when its suit matches all ordinary corners. Each matching Ace within the shape adds one progress. A target in the interior or along a side between corners gains four extra. Directional targets score from aimed traces.
- **Invalid strokes.** A gesture that yields neither a legal trace nor a legal shape spends zero moves and leaves the board and its effects in place.

## Targets and links

- **Quotas.** Each target has a scoring suit and a progress limit. Wands light with sparks, Cups pour water or fuel, Swords cut cords, and Coins pay into pans or ring bells. The target defines the suit, so Cups can fuel a lamp. Progress normally stays between moves and caps at the quota. A deal clears when all its goals are satisfied.
- **Directional targets.** The final segment must point in the direction marked by the target's arrow. A hit from the wrong side still clears the matching pieces. From Behind accepts eastbound Wand hits.
- **Fading.** On a paid stroke that gives a fading target no progress, subtract its fade amount down to zero. A miss at zero has no loss to show. Lamplighter loses one light on each miss.
- **Simultaneous fills.** In The Fair Split, both floats must reach quota on the same paid stroke. If a single float reaches its quota, it spills to one below the mark. Both keep partial progress between moves.
- **Shape scoring.** Each covered target scores independently under the area rules. Creating a link requires the Fool’s armed card.

### Ranked requests

A fixed fixture can request several copies of one specific card, such as two copies of the Two of Coins at a pan. The fixture keeps its position and object artwork. A single pip is an Ace. A marker with only a suit specified asks for its Ace. A Fair Fare introduces grouping and requests for higher ranks at 006. A board can place separate markers for different suits and ranks. [Opening sequence](campaign-001-220.md#required-opening-sequence)

- **Group the pips.** On a board with a ranked marker, an open same-suit trace that doesn't score gathers its pips in the last cell. Add the ranks, count each Ace as one, and keep one card of that rank and suit in the last cell. Clear the other cells and settle the column. A total above Five resolves as an ordinary clear. Successful aimed deliveries resolve before grouping.
- **Deliver the card.** Aim an open trace at the marker. On boards with grouping, the last card counts once toward the quota when it matches the marker’s suit and rank, including Ace. The other pieces establish the path and direction. On boards without grouping, each Ace in an aimed trace adds one progress.
- **Score area clears.** A square or rectangle delivers each matching card cleared inside or along the shape that covers its marker. A diamond credits each matching card of its clear suit inside or along the diamond. Cards of that suit also clear elsewhere on the board. On boards with grouping, each matching card counts once, including Ace. Progress stops at the marker’s quota.
- **Share aimed deliveries.** An armed square can link fixed markers with different requests. On boards with grouping, an aimed card adds one to each linked marker still asking for its suit and rank. The square’s own area scores each covered marker independently.
- **Preview the outcome.** Draw ranked pieces as groups of suit emblems within one cell. Fit each fixture’s object art to its cell. Paint its suit or requested card directly over the artwork in the upper-right corner. The row above the board shows each distinct request, with one pip for an Ace. Preview the new group at the end of the trace and highlight the request when delivery is ready. Every fixture counter shows current progress and its quota, such as 1/3. The fixture shows its completed state and the pips fade after the quota is met. Include the card name and count in the localized cell label.

## Gravity and supply

After a paid stroke, settle each column downward. Pieces keep their column and relative vertical order. They pass fixed targets and blocked cells and fill vacancies below them. New pieces enter at the top of their column.

- **Authored arrivals** supply exact pieces for tutorial strokes.
- **Measured ribbons** supply each column from its own repeating sequence.
- **Starting board.** Each campaign level has its own authored opening, including the footprint, terrain and starting pieces. A different layout is a separate numbered level. Entry, replay and retry use the level’s authored board, guide and supply.
- **Guided refill** uses the deal's seed and suit weights. It scores candidate arrivals for available and buildable shapes, useful pairs, and aimed hits. If a refill would leave no legal stroke, it tries to restore a match or shape with the available supply.
- **Determinism.** The same opening and choices reproduce the same refill. Tracing, cancellation, and rejected strokes leave the supply untouched.

## The Fool’s Link

- **Create a link.** Arm the Fool from the Power Deck. Close a valid square with two or three fixed targets at its corners and at least one ordinary corner. The shape clears and scores under its usual rules and spends the one Link charge for that attempt. Arming, cancellation and strokes that do not create a link preserve the charge.
- **Use the link.** Aim a trace that satisfies a member’s scoring suit and direction. On boards without grouping, each linked target receives the aimed trace’s progress capped at its quota. On boards with grouping, each linked marker still requesting the card’s suit and rank receives it. Members can have different requests. Area clears score independently.
- **Duration.** The link lasts one subsequent paid stroke per linked target. Each paid stroke, including a miss or a diamond, uses one turn of that duration. Show the active link and its remaining moves. Moving targets cannot join.
- **Teaching.** The Drawbridge lends Link at 016 and awards the Fool on a clear. The guide closes a square through two fixed corners before the aimed follow-up. Give each linked deal a reachable square and a useful aimed follow-up. Verify any required-card claim against ordinary area scoring, aim and refill. [The Fool’s Link in the PRD](product-requirements.md#the-fools-link)

The earlier catalog linked automatically and granted Leap. Its rules and replays remain documented with the [playable drawbridge](opening-deals.md#fool-012--one-impossible-step) and [Mooring](opening-deals.md#level-004--the-mooring) layouts.

## Moves, lives, and progress

- **Turn order.** Commit a valid stroke, apply gains and missed-target fading, resolve any spill, and settle the board. The same stroke can create a link or spend a move of an active link. Evaluate the completed stroke for victory, including on the last move.
- **Attempt.** Each deal has a move limit and par. Every committed stroke spends one move. A committed move is final, and the board waits between moves. A clear earns three stars at or under par, two through the rounded-up midpoint between par and the move limit, and one thereafter.
- **Lives.** The campaign shares five lives. Running out of moves without clearing or confirming departure from an unfinished deal spends one life. Each missing life returns after 20 minutes on its own timer, which continues while the app is closed. Play and retry require a life. The loss dialog shows progress for unfinished targets. Retry is offered after a failure and restores the opening board, refill, progress, effects, and move count.
- **Campaign.** Clear the furthest unlocked deal to open the next one. The first ten clears each grant one fragment of the Fool artwork. Returning to the path brings the next unlocked marker into view. Earlier deals can be replayed. Reset Levels resets campaign and help progress.
- **Teaching.** The Fool's Step demonstrates the pair, square, rectangle, area scoring, aimed hit, and wild corner. The Mooring demonstrates a diamond with a temporary path and pointer. The Drawbridge teaches Link. During a guided lesson, only a stroke that matches the demonstrated move advances the deal. Reveal Link in Help when the Power Deck becomes available. Revealed help carries through retries and replays.

## Moving targets

The Landing Light introduces route-based objectives at 021. A moving target receives progress from a direct aimed trace. Wildcard corners and links are reserved for fixed targets. A shape may pass over the moving marker along a side or enclose it. On a board with moving and fixed targets, the Fool can link eligible fixed targets.

The moving marker occupies one cell. After refill, each active marker attempts one step along its authored route, including after a setup stroke or a miss. When several markers share a route cell, they step in authored order and wait if the destination is still occupied. On a successful step it swaps with the piece in its destination. Once the deal clears, the marker holds its final position. Terrain, fixed targets, and gates can block the step. Aim uses the position the marker occupies at release. A valid stroke can open a gate before the marker moves.

The following examples describe the earlier playable catalog.

- **Drift.** The Landing Light alternates between an exposed and a sheltered berth, with a seeded detour through a nearby eddy. A Leap can reach the sheltered lantern, and repeated ordinary hits can fill it during exposed visits. Reaching the light quota completes the deal at the lantern’s current position.
- **Circuit.** Across the Weir holds its barrel behind a grate that also shields it from pours. Cutting the cord on a paid stroke releases the barrel into a repeating circuit on that stroke. Leap can cut the cord across the gap. Ordinary setup can open the same gate. Reaching the barrel’s water quota completes the deal at its current position.

- **Lamp-gated fare.** In Far Bank, the unlit landing lamp holds the skiff at its first berth and prevents fare progress. The stroke that fills the lamp starts the skiff’s circuit after refill. Subsequent aimed Coin traces earn fare at the skiff’s current berth. Leap can reach the sheltered berth across the pier gap. Completing the fare holds the skiff at the berth where it was paid.

- **Shared berth.** In One Berth Between Them, both boats drift and accept fares from the opening. The quay cord is a separate objective. A boat can wait for the other to move out of F1. The outer boat takes an ordinary fare at E1. Leap reaches the inner boat at F2 across the pier gap. Both boats continue to move until the deal clears.

The authored deals record the exact routes, gates, and Leap examples. [The Landing Light](opening-deals.md#fool-013--the-landing-light) · [Across the Weir](opening-deals.md#fool-014--across-the-weir) · [Far Bank](opening-deals.md#fool-015--far-bank) · [One Berth Between Them](opening-deals.md#fool-016--one-berth-between-them)

Earlier lozenges, blessings, powers, and actor experiments are recorded with the archived web playtests. [Archived prototypes](opening-deals.md#replaying-the-archived-prototypes)
