# Mechanics

This is the master reference for the rules of Tarot Squared. Record every new or changed rule here, with its conditions, scoring, turn order and interactions. [Trump powers](trumps.md) · [When each rule arrives](campaign.md#schedule) · [Product requirements](product-requirements.md)

| Status | Meaning |
|---|---|
| **Adopted** | Decided. New levels use it. [What the app still plays differently](#build-status) |
| **Proposed** | Drafted here. Needs explicit approval before its debut. |

Unmarked rules are Adopted.

## The core in one page

1. **Cards have a suit and a rank.** Wands, Cups, Swords and Coins, from Ace upward.
2. **Every stroke has a mark.** The mark is what its cards share: a suit or a rank.
3. **A trace adds up.** Join cards of one suit. A target at the end of the path takes the total. With no target there, the total stays on the board.
4. **A shape clears an area.** Close a square, rectangle or diamond whose corners share a mark.
5. **Trumps are wild and fire when cleared.**

These five rules hold from the level that teaches them to the end of the game. Later rules add to the board around them.

## Cards

- **Suit.** Wands, Cups, Swords and Coins.
- **Rank.** An Ace is worth one. A card shows as many emblems as its rank.
- **Rank limit.** A card holds at most the chapter's limit.

| Chapters | Limit | Status |
|---|---|---|
| The Fool · 001–025 | Three | Adopted |
| I · The Magician onward · from 026 | Five | Adopted |
| Later raises, up to Ten | Each raise opens an act. Seven from 171 and Ten from 311 are the draft. | Proposed, subject to a thumb-size reading test |

Raising the limit changes a number in a known rule, so it uses no debut slot. Ranks above the limit are never dealt, requested or made.

- **Rank mix.** Each level's supply states the ranks it deals as well as its suits. The mix is the main difficulty dial. [Choosing a rank mix](#choosing-a-rank-mix)

## Strokes

A stroke is a trace or a shape. Each committed stroke spends one move.

### Trace

- **Path.** Join two or more cards of one suit along rows and columns. The path can turn and visits each cell once. Its mark is the suit.
- **Drawing.** Slide back to shorten the path, or return to its start to choose again. Release commits. On the keyboard, use the arrow keys to move, Space to mark, Enter to commit and Escape to cancel.
- **Aim.** The last segment points at the next cell. If a target there accepts the trace, the trace is aimed. Otherwise it is unaimed.
- **Total.** Add the ranks of the ordinary cards. Trumps add nothing.

| Where the trace points | Result |
|---|---|
| A target that takes its suit | The target gains the whole total. Every traced card clears. |
| A target that requests one card | Pack the total (below). The target takes the card at the end of the path if it matches the request. Any remainder stays. |
| Anywhere else | Pack the total. The cards stay on the board. |

**Packing.** Split the total into as few cards as possible. Fill the last cell of the path to the rank limit, then the cell before it, and so on back along the path. Put the remainder last. The other traced cells empty. Nothing is lost.

| Trace, limit Three | Total | Left on the board |
|---|---:|---|
| Ace → Ace | 2 | Two |
| Ace → Two | 3 | Three |
| Two → Two | 4 | Three at the end, Ace before it |
| Ace → Ace → Ace → Two | 5 | Three at the end, Two before it, two cells empty |
| Three → Two | 5 | Three at the end, Two before it. The cards trade places. |
| Two → Three, or Three → Three | 5 or 6 | The same cards in the same cells, so it isn't a stroke |

A trace that would leave every cell unchanged isn't a stroke and spends nothing. While drawing, show the card or cards the trace would make.

**Requests.** A request for Threes takes Ace → Two, or three Aces in one chain. A request for Twos takes Ace → Ace. Two → Two makes a Three and an Ace, so a request for Twos refuses it.

### Squares and rectangles

A square is a rectangle with equal sides. Both follow the same rules.

- **Outline.** Close four straight sides along rows and columns. Start at a corner or along a side, in either direction.
- **Corners.** The ordinary corners all share a suit, or all share a rank. At least two corners hold ordinary cards. If they share both, the mark is the suit.
- **Wild corners.** Fixed targets and trumps match anything at a corner. A target can be wild whatever it scores or requests. Moving targets cannot be corners.
- **Sides** can pass over any card, target or trump. Water and walls must stay off the outline and may lie inside it.
- **Clear.** Every card inside and along the outline clears.
- **Score.** Each covered target gains the total of the cleared cards of its own suit, however the corners matched. A request gains one for each cleared card that matches it. Directional and moving targets score only from aimed traces.

### Diamonds

- **Outline.** Four equal diagonal sides with tips the same distance from one centre. The smallest spans two cell steps. The sides stay on playable cells and can enclose water.
- **Tips** follow the corner rule: they share a suit or a rank, at least two are ordinary cards, and fixed targets and trumps are wild.
- **Clear.** Every card on the board with the diamond's mark clears: every Cup, or every Three.
- **Score.** Covered targets score from the cleared cards inside or along the diamond, under the shape rules.

### Invalid strokes

A gesture that forms no legal stroke spends nothing and changes nothing.

## Targets

- **Fixed targets** are board objects with a name, an artwork, a scoring suit and a quota. Wands light lamps and markers, Cups fill inlets and basins, Swords cut cords, Coins load pans and ring bells.
- **Requests.** A target can ask for copies of one card, such as seven Twos of Coins.
- **Progress** stays between moves and stops at the quota. A filled target accepts nothing more, so a trace pointed at it is unaimed. The level clears when every goal is met.
- **Display.** Each target shows its suit or requested card and its progress over its quota. The row above the board shows each distinct goal.

### Moving targets

A moving target takes aimed traces at its current cell. After refill it steps along its authored route, trading places with the card there. Setup strokes and misses advance it too. Markers step in authored order and wait while their next cell is blocked. Completing the deal holds each marker where it is.

## Trumps

A trump is a Major Arcana card on the board. It has no suit and no rank.

- **Earning.** Each trump is earned on a set level. That level puts it on the opening board, and the first clear adds it to the album permanently.
- **Dropping.** On later levels an owned trump can arrive in the supply like any card. Each level states which trumps it deals and how often. A trump never arrives before the level that awards it.
- **Wild.** A trump joins a trace of any suit, at any point on the path, and matches any corner or tip. A trace needs at least one ordinary card, which sets its suit.
- **Firing.** A trump fires whenever a stroke clears it: on the path, at a corner, or anywhere inside or along a shape. Inside or along a diamond counts as cleared.
- **No aim and no second input.** A power reads the trump's cell, the stroke's mark and the board, so it works the same from a trace or a shape.
- **What it sees.** A power acts on the cards still on the board after the stroke's clear and packing, before they fall. A trump covered by a large shape may find its neighbours already gone, so where it fires matters.
- **Chains.** A trump cleared by another trump's power fires next.
- **Order.** Fire along the path for a trace, and from the top-left cell row by row for a shape.
- **Lasting powers** count paid strokes after the one that fired them. Show the count.
- **Falling.** Trumps fall and are displaced like any card.

[All 22 powers](trumps.md)

## Turn order

1. Score the stroke's targets.
2. Clear its cards and pack a trace's total.
3. Fire trumps in order.
4. Cap progress. If every goal is met, the level clears.
5. Fade missed targets and resolve spills, on boards that use them.
6. Settle and refill.
7. Step moving targets.
8. Shorten lasting powers. Check the move limit.

A level can clear on its last move.

## Gravity and supply

- **Fall.** Each column settles downward. Cards keep their order and pass fixed targets and water. New cards enter at the top.
- **Authored arrivals** supply exact cards for guided strokes.
- **Measured ribbons** give each column its own repeating sequence.
- **Guided supply** draws several candidate refills from seeded suit and rank weights and keeps the best-scoring one. Its scoring favours playable pairs, shapes and aimed hits. Author those weights per level, and keep them low enough that clusters stay close to the rates below.
- **Always playable.** If a refill would leave no legal stroke, adjust an arrival within the level's supply.
- **Deterministic.** The same opening and choices reproduce the same refill.
- **Fixed levels.** Entry, replay and retry use the same board and supply. A different layout is a different level.

### Choosing a rank mix

Calculated chances for independently drawn cards, four equal suits and an open 6 × 6 board with 225 rectangle outlines. Trumps and target corners add to these counts. Grouped cards change them during play.

| Ranks dealt, in % | Limit | Legal shapes, average | Pairs that free a cell | Pairs that change nothing or only swap |
|---|---|---:|---:|---:|
| Ace 70 · Two 20 · Three 10 | Three | 57 | 77% | 19% |
| Ace 60 · Two 25 · Three 15 | Three | 33 | 66% | 28% |
| Ace 50 · Two 30 · Three 20 | Three | 20 | 55% | 36% |
| Equal Ace to Three | Three | 12 | 33% | 56% |
| 35 · 25 · 20 · 10 · 10 | Five | 8 | 67% | 19% |
| Equal Ace to Five | Five | 5 | 40% | 36% |

Start the prologue near 60/25/15. A board of Aces alone makes every outline legal, so no level deals only Aces. Keep suits close to even: opening boards before this revision matched 34% of neighbours, against 25% for four even suits.

## Water and obstacles

Water is on boards from 002. A water cell blocks traces and outlines. A shape can enclose it, and cards fall past it. It is the only obstacle before the Magician. [Board silhouette](product-requirements.md#board-obstacles)

## Later board rules

Each uses its own debut slot. [Schedule](campaign.md#schedule)

| Rule | What it does | Status |
|---|---|---|
| **Blank stones** | Cards with no suit or rank. They fall, block traces and can't be a corner. A shape's outline can pass over one. They clear only inside or along a square or rectangle. | Adopted |
| **Directional targets** | Accept only traces whose last segment follows the printed arrow. Shapes clear around them without scoring them. | Adopted |
| **Stone walls** | Fixed cells that block traces and outlines, like water. | Adopted |
| **Fading targets** | Lose the printed amount after a paid stroke that gives them nothing, down to zero. | Adopted |
| **Simultaneous fills** | Two targets must reach quota on one stroke. One that fills alone spills back by one. | Adopted |
| **Tree trunks · broken flooring** | Blocked cells with their own silhouettes. | Proposed |
| **Stone shelves** | Stop cards falling across a horizontal edge. | Proposed |
| **Iron railings** | Block the edge between two playable cells. Both cells still hold cards. | Proposed |
| **Thorns** | Block a cell until a Sword trace aimed at them cuts through. | Proposed |
| **Gates** | Hold a moving target until a named target is filled or cut. | Adopted |
| **Competing berths** | Several moving targets share route cells. | Adopted |
| **Elemental dignities** | An unaimed trace whose last segment points at a card of another suit changes that card's rank. Friendly suits raise it by one: Wands with Swords, Cups with Coins. Contrary suits lower it by one, and an Ace becomes a blank stone: Wands with Cups, Swords with Coins. Other pairs do nothing. | Adopted |
| **Court cards** | Page, Knight, Queen and King of each suit. Four of one court rank share a rank for corners. Each rank has one behaviour. | Adopted in outline, details below |

**Court cards.** The Page can't be traced. It falls and gives its suit's nearest adjacent target one progress where it lands. The Knight steps one cell along its facing after each paid stroke, trading places with a card. The Queen stays when a stroke clears her. The King makes a trace that includes him aim in his facing. Settle each rank's value in a total before its debut.

**Reserve ideas** without a slot: sealed chambers, spreading water or rubble, rising and falling runs, loose relics, and the chapter rules listed in the [chapter sheets](campaign.md#chapter-sheets). Each needs approval and a slot.

## Moves, lives and progress

- **Attempt.** Every level has a move limit and a par. A committed stroke is final. There is no Undo.
- **Stars.** One for a clear, two within par plus half the slack rounded up, three at or under par. A clear under par earns a distinct mark. One star is enough to advance.
- **Lives.** The campaign shares five. Failing a level, or confirming departure from an unfinished one, spends one. Each returns after 20 minutes on its own timer, with the app closed too. Playing and retrying need a life.
- **Retry** appears after a failure and restores the opening board, supply and progress.
- **Campaign.** Clear a level to open the next. Cleared levels stay replayable. Clears 001–010 award the Fool's journey fragments. Reset Levels resets campaign and help progress.

## Build status

The app ships levels 001–025 under the previous rules, recorded in full in this file at commit b77073e. Build the Adopted rules together, then recheck every shipped level.

| Rule | App today | To build |
|---|---|---|
| Ranks dealt | Arrivals are Aces; two ranked cards on one opening board | Rank weights and ranked ribbons from 001 |
| Trace total | One progress per card | Sum of ranks |
| Unaimed trace | Clears before 006 and on boards without requests; groups up to Five on boards with them, and clears above Five | Pack with remainder everywhere, limit Three |
| Requests | The last card counts | The packed card counts |
| Corners | Squares accept any suits from 006; rectangles need one suit; markers are wild | One suit-or-rank rule for both from 001, with two ordinary corners |
| Area score | Suit corners only, plus four for covered targets | Own suit's total, no bonus |
| Diamonds | Suit only | Suit or rank |
| Fool | Link from the Power Deck at 016 | Excuse trump at 011. Remove the Power Deck. |
| Order | Diamonds at 011, Link at 016 | Swap those two blocks of levels. [Level map](levels/00-the-fool.md) |
| Help and guides | Previous rules | Guides, help cards and localized strings |
