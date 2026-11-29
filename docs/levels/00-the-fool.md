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
| 016 | The Drawbridge | Clear the Fool to get four canes. One row sweep triggers a column sweep and feeds both inlets. Earn the Fool after the clear. |
| 017 | The Broken Road | Use the split road and the Fool to feed a Coin pip bell while alternating Coins and Cups at the other bell. |
| 018 | Across the Channel | Leap gaps on a wide board. Choose when to spend a diamond clear while setting up deliveries to the two basins. |
| 019 | Lamp and Line | Use the Fool to open space between a Wand lamp and Sword cord. Choose which suit benefits from a sweep. |
| 020 | The Mooring | Alternate Swords and Coins at the bow cord while delivering Sword pips to the stern cord. |
| 021 | The Landing Light | Follow a lantern between two berths. The guide aims once into each berth. |
| 022 | Slack Water | Follow a barrel around a four-cell loop. Use water jumps and local clears to prepare the next berth. A diamond offers another way to rearrange the approach. |
| 023 | The Landing Table | Alternate Coins and Cups at the pan while filling a Cup barrel that changes berths. |
| 024 | Far Bank · Hard | Cut the mooring cord to release the skiff. Prepare Coin lanes around its four berths and use the Fool to change which routes are open. |

## Tutorial and progression

- **001–002.** The first board guides a merge, an aim, a leap, a one-suit square and a four-suit rectangle. The second board teaches a leap across water and an outline around it.
- **006.** The guide aims a Coin into the west pan, then aims a Cup into that same pan after its suit symbol changes.
- **011.** Four Cups of mixed ranks close the diamond. All Cups clear across the board.
- **016.** Clears 001–010 award the ten journey fragments. The Drawbridge guide fires the Fool, then sweeps through a second cane. Its first clear adds the Fool to the album.
- **021.** An aimed delivery fills the lantern at its current berth. The next stroke targets its new berth. The movement and displaced card settle after the refill.
- **025.** [The Magician](01-the-magician.md) begins the next chapter.

## Validation

Every ranked level has [two clear routes, a recovery after a missed opening move, and a move-limit loss](../../test/marks_replays.dart). The [ranked difficulty checker](../../test/ranked_difficulty_test.dart) also verifies a mid-deal recovery and measures repeated moves, droughts and alternative approaches. The [iPhone replay](../../integration_test/first_deal_test.dart) follows the reference routes through the actual touch input, including the Fool award and moving markers. Simulated clear rates are tracked in the report. Human first-attempt rates are still open.

All 24 ranked boards have a verified mid-deal recovery after skipping an available scoring move. The fastest verified clears for the 22 Normal boards leave 10–19 more moves than the rounded 20% spare target. The [difficulty ledger](../../test/campaign_difficulty_debt.dart) records the gaps against the existing move limits.

The ranked checker verifies these combinations in saved par clears after the guide. Eight-move alternatives pair a diamond with water leaps on 018 and with deliveries to a displaced barrel on 022.

| Levels | Free-play reprise |
|---|---|
| 002, 004, 006 | Water leaps, then water with rectangles and switching requests |
| 010, 012, 014 | Jumping another target, returning to suit requests, then combining a diamond with a water leap |
| 017–019 | Suit requests with the Fool and canes, then water with a diamond, then a diamond with the Fool and canes |
| 022–024 | Track a moving target while using a diamond, serving switching requests or firing the Fool and canes |

### Target jump replays

The [saved routes](../../test/marks_replays.dart) for 009 and 010 were updated after the new jumps changed their refills. Every clear in the table meets par. Each loss runs to the 30-move limit with all objectives at zero.

| Level | Reference clear | Alternate clear | Recovery | Winning progress |
|---|---:|---:|---:|---|
| 009 | 8 moves | 8 moves | 9 moves | 25 pips at each target |
| 010 | 14 moves | 20 moves | 12 moves | 25 pips at each target |

The 010 reference opens with a rectangle from A2 to E6. The next trace runs from C2 through C4 to C5, jumping the Wand lamp at C3 and delivering four pips to the Coin pan. The [difficulty ledger](../../test/campaign_difficulty_debt.dart) records the resulting campaign shifts. In the 010 probes, three-star clears rose from 68.3% to 91.7% and the typical clear dropped from 20 to 16 moves.

### Suit request replays

The ranked [saved routes](../../test/marks_replays.dart) cover the six levels with switching requests. Each recovery opens free play with a non-scoring stroke. Each loss reaches the move limit without scoring in free play. Level 006 makes two guided deliveries before free play.

| Level | Reference clear | Alternate clear | Recovery | Loss limit | Winning progress |
|---|---:|---:|---:|---:|---|
| 006 | 10 | 10 | 11 | 30 | Five deliveries at each pan |
| 012 | 6 | 6 | 6 | 24 | Five deliveries at the bell |
| 015 | 6 | 6 | 7 | 26 | Five deliveries at the pan |
| 017 | 6 | 8 | 6 | 30 | Three deliveries at the far bell and 25 Coin pips at the near bell |
| 020 | 7 | 8 | 8 | 30 | Four deliveries at the bow cord and 30 Sword pips at the stern cord |
| 023 | 9 | 10 | 8 | 30 | Four deliveries at the pan and 30 Cup pips at the barrel |

The 017 reference fires the Fool and uses a cane sweep. The alternate clears with direct deliveries while leaving the Fool on the board. The iPhone 17e simulator on iOS 27.0 replayed all six references in Scenic, Minimal and Abstract. Widget tests checked the 006 suit switch in English, Brazilian Portuguese and Spanish across all three themes. Android coverage remains open.

The ranked probes found a mid-deal recovery on each changed level. Median clears for steady and planning play used 7–12 moves, and 98.3–100% of simulated attempts earned three stars. Level 006’s median fell from 14 to 11 moves, and the pacing gap from 006 to 007 returned to the target band. [Difficulty ledger](../../test/campaign_difficulty_debt.dart)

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
