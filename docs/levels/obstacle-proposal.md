# Six obstacles for the opening campaign

**Historical study for ec3c286.** This proposal was superseded. All comparisons here use the [archived plan and goal sets](../../test/fixtures/obstacle-study.json) and the [proposed changes](obstacle-proposal.csv). See the [campaign checklist](campaign-checklist.md) for the playable version.

## Which decision does each obstacle add?

These examples use the [deck inventory](../deck-reference.md) for visible objects and the [design notes](../design-notes.md#lessons-from-comparable-games) for the principle that a player should be able to predict a result before committing. All four new obstacles use familiar strokes. Any suit works. Keep each obstacle in a fixed position until it opens, count each release once, and show the affected pieces in the stroke preview.

### Knots · route a trace

The [Fool’s bundle](../deck-reference.md#marseille--major-arcana) supplies the cord. The [Two of Swords](../deck-reference.md#marseille--swords) suggests cutting a boundary. A knot spans the shared edge of two playable cells. It blocks an outline across that edge. Cross it with an open matching trace to untie it. A turn into a blank counts only if the trace crossed the knot between matching pieces first. Blasting either side leaves the cord intact.

On 006, place a knot on the edge of an otherwise ready rectangle. Put the cord between two interior positions along the edge. A short trace across it preserves both corners. Extending the trace through a corner earns more pips but delays the rectangle. On 007, put the sliding landing beside the released edge. Check that cancelling or backtracking across the knot leaves it tied.

### Wax seals · surround an obstruction

The [covered Ace of Cups](../deck-reference.md#marseille--cups) suggests a lid. Adapt the enclosure idea from [blank stones](../mechanics.md#later-board-rules) to a fixed wax plug. It occupies a cell and blocks paths and outline edges. Close a square or rectangle with the seal strictly inside. The wax breaks and the opened cell joins the fall. A board-wide suit sweep with the seal outside the shape leaves it intact. A diamond or blast cannot substitute for enclosing it.

On 014, compare a small rectangle enclosing one seal with a wider rectangle of the same suit enclosing two. Both sweep the same pips, but only the wider choice opens both lanes. Reject a layout if a seal sits on the outer edge or no playable frame can enclose it.

### Sluices · choose where cards fall

The [paired vessels and channels of Cups](../deck-reference.md#marseille--cups) suggest a water gate. A fixed gate blocks one cell. Its handle marks a neighbouring playable cell in a different column. The gate opens after an existing card falls into the marked cell from above. A freshly dealt card, a stationary card or clearing the handle alone does nothing. Resolve all handles after each fall, then settle the newly opened lanes before the next wave. Each gate opens once.

On 018, show one handle with a card above it and another below a longer column. Clearing beneath the first drops the card into the handle. Clearing too much drops it past the handle. Use the existing triangular slide to route a card onto a handle on 019. Test that a refill cannot open a gate by chance and that every handle has a reachable source.

### Paired clasps · coordinate a single move

The [Two of Coins](../deck-reference.md#marseille--coins) links two discs by a ribbon. Combine that relationship with the [simultaneous fills proposal](../mechanics.md#later-board-rules). Two marked playable cells hold down one visible bar across a third cell. Clear a piece from each marked cell during the same paid move to lift the bar. The first clasp glows through the cascade. If the other never opens, the first closes again at the end of the move. Count one released bar, even if both cells clear repeatedly. The ribbon never blocks input.

On 028, one matching sweep can release a pair. On 029, give the two cells different suits and let a chain reach the second. Keep the ribbon short and unambiguous. Three bars require six marked cells and three blocked cells. Reject the placement if the marks obscure the cards or the third release depends on a lucky refill.

### Returning obstacles

Move [Stone](../mechanics.md#water-and-obstacles) forward to teach **where to aim**. Each wall counts once when its last stud breaks. Move [Shields](../mechanics.md#directional-obstacles) forward to teach **which side to aim from**. The opening Four on 023 can reach a shield from behind while a Two falls short. Preserve the existing long-range Salt demonstration when laying out the new targets. Both use their existing rules.

## Trial schedule

| Family | Debut and independent practice | First 25 boards | Whole campaign | Boards with a counter |
|---|---|---:|---:|---:|
| Knots | 006–007 | 7 | 33 | 13 |
| Stone | 010–011, moved from 031 | 8 | 52 | 30 |
| Wax seals | 014–015 | 8 | 32 | 15 |
| Sluices | 018–019 | 8 | 31 | 9 |
| Shields | 023–024, moved from 056 | 8 | 50 | 31 |
| Paired clasps | 028–029 | 8 | 27 | 9 |

The candidate reserves 031 and 056 for combinations with familiar obstacles. It requires changes to the [current debut slots](../product-requirements.md#mechanic-introduction-cadence) and the early [water restriction](../product-requirements.md#board-obstacles). On 011 Stone practice competes with the Salt lesson. On 023 the Shield shares attention with the first Four. Check both lessons for overload before adopting this sequence. Keep the separate ranked campaign unchanged.

## What the deterministic checks establish

Run `python3 -m unittest discover -s test -p obstacle_proposal_test.py`. For the playable catalog use `bin/test test/mechanic_rotation_test.dart`. The proposal counts planned opportunities. The live test detects the opening and scheduled supply.

- **Five mechanics.** The live test finds 196 of 260 boards at five or more. This proposal reaches 241, including every level from 021 through 260. Levels 001–016 and 018–020 still fall short. The test names those 19 exceptions explicitly so that the proposal cannot silently shift the shortfall elsewhere. No exception has been granted to the live requirement.
- **Why the estimate changed.** On 011–030, count each unlocked core family once and keep authored trumps and companions fixed. The sum of the deficits below five is 48. Six families at eight appearances would supply exactly 48 only if all six reached that ceiling in this window. Staggering the lessons gives 5 + 5 + 7 + 6 + 5 + 2 = 30 appearances here. The eight-per-20 ceiling is a design choice for this study. The existing practice rule separately targets six to eight appearances in the first 25.
- **Variety.** No tested 20-level window contains more than eight appearances of any of the six. Each returns in the middle and final thirds of its initial practice period. Every element and Iron still returns within 20 levels. Through 101–180 each chapter has 18 five-mechanic boards and two denser boards.
- **Goals.** All 113 rank deals receive an obstacle or element in place of the rank. Suit sets and the number of counters stay unchanged on every level. Salt falls from 132 to 108 goals, Sulfur from 122 to 101 and their pairing from 71 to 32. The only adjacent repeat of an entire quota set is the existing 072–073 pair. Some layouts need a larger obstacle supply for the minimum quota of three. A family on a board does not guarantee enough pieces.
- **Scope.** The table touches 176 boards including 63 without rank goals. It changes several optional trumps and removes numbered supply on 128. These changes need replay and teaching checks. No quota sizes, exact placements, difficulty, sound, device behaviour or winning routes have been validated for this proposal.

**Decision for the opening.** I recommend testing 001–020 as a teaching sequence with the five-family minimum beginning at 021. Keeping the minimum from 001 would require five families on the first board, where the current plan counts zero. A tighter debut schedule after 001 cannot resolve that conflict.
