# The Fool · 001–024

The Fool’s prologue ends at Far Bank. The Magician opens the next chapter at 025. The rank cap is Four. The first three boards open with Aces, and free-play refills can deal mixed ranks from 002. [Campaign schedule](../campaign.md#schedule) · [Ranked catalog](../../assets/puzzles/marks.json)

## Levels

| Level | Puzzle | Goal and decision |
|---|---|---|
| 001 | The Fool’s Step | Learn to aim at the trail marker, leap with a built rank, and close both suit patterns for shapes. |
| 002 | Lamplighter | Jump the water to reach the quay lamp. Compare that lane with a square around the pool. |
| 003 | High Water | Feed the inlet from two sides of the mill and use a shape to reset a crowded approach. |
| 004 | Quay Cord · Hard | Reach the cord across a side inlet or work along the shore. |
| 005 | The Ferryman’s Fare | Choose among three approaches to one Coin pan. |
| 006 | A Fair Fare | Alternate Coins and Cups at two pans. Use the suit each pan displays. |
| 007 | Quay at Dusk | Work on the cord and the lamp from different sides of the same irregular board. |
| 008 | The Broken Jetty | Keep two scoring suits moving around a cutout. Choose which lane to open first. |
| 009 | Night Fishing | Use the wide board to build a long aim into either of two separated goals. |
| 010 | Market Day | Serve three goals in different suits. Set up a Coin delivery that [jumps the Wand lamp](../mechanics.md#trace). |
| 011 | The Crossing | Draw a Cup diamond to clear every Cup. Then deliver Wands and Coins. |
| 012 | The Ferry Bell | Ring the bell with alternating Coins and Cups. Choose between the upper and lower corners for a setup. |
| 013 | The Upper Basin | Alternate between two Cup basins on opposite sides of the board. |
| 014 | The Night Cord | Use different lanes for the lamp and cord. A shape can help one suit while shifting the other. |
| 015 | The Bank Path | Set up alternating Coin and Cup deliveries to one pan using both approach axes. |
| 016 | The Drawbridge | Clear the Fool to get four canes. The guided row sweep feeds the landing basin and triggers a perpendicular sweep. Earn the Fool after the clear. |
| 017 | The Broken Road | Use the split road and the Fool to feed a Coin pip bell while alternating Coins and Cups at the other bell. |
| 018 | Across the Channel | Leap gaps on a wide board. Choose when to spend a diamond clear while setting up deliveries to the two basins. |
| 019 | Lamp and Line | Use the Fool to open space between a Wand lamp and Sword cord. Choose which suit benefits from a sweep. |
| 020 | The Mooring | Alternate Swords and Coins at the bow cord while delivering Sword pips to the stern cord. |
| 021 | The Landing Light | Follow a lantern as it wanders. The guide aims into its first two berths. |
| 022 | Slack Water | Follow a wandering barrel. Use water jumps and local clears to prepare the next berth. A diamond offers another way to rearrange the approach. |
| 023 | The Landing Table | Alternate Coins and Cups at the pan while filling a Cup barrel that changes berths. |
| 024 | Far Bank · Hard | Cut the mooring cord to release the skiff. Prepare Coin lanes on both banks of its winding canal and use the Fool to change which routes are open. |

## Tutorial and progression

- **001–002.** The first board guides an adjacent rank-up, an aim, a leap, a one-suit square and a four-suit rectangle. The second board teaches a leap across water and an outline around it.
- **006.** The guide aims a Coin into the west pan, then aims a Cup into that same pan after its suit symbol changes.
- **011.** Four Cups of mixed ranks close the diamond. All Cups clear across the board.
- **016.** Clears 001–010 award the ten journey fragments. The Drawbridge guide fires the Fool, then sweeps through a second cane. Its first clear adds the Fool to the album.
- **021.** An aimed delivery fills the lantern at its current berth. The next stroke targets its new berth. The movement and displaced card settle after the refill.
- **025.** [The Magician](01-the-magician.md) begins the next chapter.

## Validation

The ranked campaign saves two par clears, a recovery after a missed opening move and a loss at the move limit for each deal. The checker also verifies that a player can recover after skipping an available scoring move later in the deal. The app replay follows the reference clears through touch input, including the Fool award and moving targets. First-attempt difficulty still needs player evidence. [Saved routes](../../test/marks_replays.dart) · [Ranked checker](../../test/ranked_difficulty_test.dart) · [App replay](../../integration_test/first_deal_test.dart)

Before the cane scoring revision, all 24 reference clears replayed through touch in Scenic, Minimal and Abstract on the iPhone Duo simulator with iOS 27.1. Android device coverage remains open.

### Ranked balance and replays

The Normal boards use the rebalanced pip goals, suit requests, move limits, par and supply. The rank-up and trace changes keep the revised move limits. Adjusted goals on 007, 010, 012, 016 and 017 recover some of the lost delivery progress. The Mooring uses one more move for par. Extra moves are measured against the rounded 20% spare target on each Normal board. Both saved clears meet par, the recovery wins after a non-scoring first free-play move, and the loss reaches the move limit. Target progress is listed in catalog order. [Ranked catalog](../../assets/puzzles/marks.json) · [Difficulty ledger](../../test/campaign_difficulty_debt.dart)

| Level | Extra moves beyond spare target | Reference | Alternate | Recovery | Loss moves and progress |
|---|---:|---:|---:|---:|---|
| 001 | 5 | 15 | 15 | 15 | 24 · 4/50 |
| 002 | 7 | 12 | 15 | 19 | 24 · 2/50 |
| 003 | 7 | 20 | 18 | 21 | 24 · 0/45 |
| 004 | — | 12 | 9 | 14 | 24 · 0/45 |
| 005 | 7 | 12 | 12 | 13 | 24 · 0/50 |
| 006 | 1 | 20 | 20 | 24 | 24 · 2/9 · 0/9 |
| 007 | 6 | 15 | 16 | 24 | 25 · 0/45 · 0/50 |
| 008 | 6 | 17 | 20 | 19 | 25 · 0/50 · 0/50 |
| 009 | 3 | 17 | 18 | 20 | 25 · 0/50 · 0/50 |
| 010 | 6 | 16 | 20 | 18 | 27 · 0/40 · 0/40 · 0/35 |
| 011 | 5 | 15 | 17 | 20 | 25 · 0/50 · 0/50 |
| 012 | 6 | 16 | 16 | 21 | 24 · 0/11 |
| 013 | 6 | 16 | 17 | 23 | 26 · 0/45 · 0/45 |
| 014 | 7 | 19 | 16 | 17 | 25 · 0/50 · 0/50 |
| 015 | 3 | 18 | 19 | 22 | 26 · 0/15 |
| 016 | 6 | 13 | 19 | 15 | 24 · 4/30 · 2/30 |
| 017 | 6 | 15 | 14 | 21 | 25 · 0/35 · 0/9 |
| 018 | 5 | 16 | 16 | 26 | 26 · 0/45 · 0/45 |
| 019 | 5 | 17 | 18 | 16 | 24 · 0/45 · 0/45 |
| 020 | 1 | 22 | 20 | 23 | 26 · 0/12 · 0/45 |
| 021 | 7 | 15 | 16 | 18 | 27 · 9/50 |
| 022 | 10 | 17 | 18 | 21 | 26 · 0/50 |
| 023 | 3 | 20 | 20 | 19 | 24 · 0/10 · 0/40 |
| 024 | — | 12 | 15 | 22 | 22 · 0/40 · 21/30 |

### Free-play reprises

The checker verifies these combinations in saved par clears after the guide. The alternate clears leave the Fool on the board in 017, 019 and 024. Level 016’s guide fires him to teach the cane sweep and its first clear awards him. [Saved routes](../../test/marks_replays.dart)

| Levels | Free-play reprise |
|---|---|
| 002, 004, 006 | Water leaps, then water with rectangles and switching requests |
| 010, 012, 014 | Jumping another target, returning to suit requests, then combining a diamond with a water leap |
| 017–019 | Suit requests with the Fool and canes, then water with a diamond, then a diamond with the Fool and canes |
| 022–024 | Track a moving target while using a diamond, serving switching requests or firing the Fool and canes |

### Skiff canal replays

Far Bank has six berths on a canal that bends from the upper right to the lower left. The Traveller uses four berths in a smaller canal. The banks give the player different Coin approaches as the skiff moves.

| Catalog and level | Reference clear | Alternate and recovery | Final-move clear and loss | Winning progress |
|---|---:|---|---:|---|
| Shipped 024 | 11 | 11 after an opening setup | 22 | 28 Coin pips |
| Shipped 025 | 16 with Link | 17 without Link, 17 after a mid-deal miss | 22 | 16 Coin, 41 Wand and 48 Sword pips |

The saved runs cover aiming into a moving berth and preparing a later one. The iPhone 17e simulator on iOS 27.0 replayed the reference clears and returned to the path in Scenic, Minimal and Abstract. Ranked Far Bank keeps the cord prerequisite. Its reference uses the Fool and canes, its alternate leaves the Fool on board, and its recovery clears on the final move. It has a 40-pip fare and a 22-move limit. Simulated clear rates are 52–57% in the shipped deals and 60% in ranked Far Bank. [Shipped routes](../../test/campaign_replays.dart) · [Ranked routes](../../test/marks_replays.dart) · [Difficulty ledger](../../test/campaign_difficulty_debt.dart)

### Cane sweeps

In 016, the guided row-five sweep feeds two Cup pips to the landing basin at D5 and launches a perpendicular sweep in column E. Both inlets need 30 pips. A sweep also feeds the roaming skiff in 024 when it crosses the skiff’s current berth. [Sweep rule](../mechanics.md#the-fool-and-canes)

The references for 016–023 replayed through touch input on an iPhone 18 Pro simulator with iOS 27.0 in Scenic, Minimal and Abstract. The replay checked preview gains, marker progress, the Fool award and return to the path.

### Debut refills

A fixed free-play stroke after each guide was replayed across 128 refill seeds on each debut board. The test verifies that 001 forms a new square and 011 forms a new diamond on roughly half of eligible refills. The sample counts shapes completed by a newly dealt card. [Shape practice rules](../mechanics.md#gravity-and-supply) · [Refill checks](../../test/marks_test.dart)

## Shipped calibration record

Under the previous rules, these verified clears leave more spare moves than the Normal target. They predate this revision and will be replaced. Level numbers are the shipped ones.

| Level | Fastest verified clear | Par | Limit |
|---|---:|---:|---:|
| 001 | 18 | 19 | 24 |
| 003 | 17 | 19 | 24 |
| 013 | 24 | 25 | 31 |
| 015 | 19 | 22 | 28 |
| 017 | 19 | 21 | 26 |
| 018 | 12 | 26 | 32 |
| 019 | 22 | 24 | 29 |
| 020 | 17 | 22 | 24 |
