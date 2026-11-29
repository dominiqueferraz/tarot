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
| 006 | A Fair Fare | Alternate Twos and Threes for two Coin pans. Aim through the printed card each pan shows. |
| 007 | Quay at Dusk | Work on the cord and the lamp from different sides of the same irregular board. |
| 008 | The Broken Jetty | Keep two scoring suits moving around a cutout. Choose which lane to open first. |
| 009 | Night Fishing | Use the wide board to build a long aim into either of two separated goals. |
| 010 | Market Day | Serve three goals in different suits. Set up a Coin delivery that [jumps the Wand lamp](../mechanics.md#trace). |
| 011 | The Crossing | Draw a Cup diamond to clear every Cup. Then deliver Wands and Coins. |
| 012 | The Ferry Bell | Keep finding printed Twos for one bell. Choose between the upper and lower corners for a setup. |
| 013 | The Upper Basin | Alternate between two Cup basins on opposite sides of the board. |
| 014 | The Night Cord | Use different lanes for the lamp and cord. A shape can help one suit while shifting the other. |
| 015 | The Bank Path | Set up alternating Threes and Fours for one pan using both approach axes. |
| 016 | The Drawbridge | Clear the Fool to get four canes. One row sweep triggers a column sweep and feeds both inlets. Earn the Fool after the clear. |
| 017 | The Broken Road | Use the split road and the Fool to feed a pip bell while reserving the requested Coin cards for the other bell. |
| 018 | Across the Channel | Leap gaps on a wide board. Use Cup diamonds selectively so each basin keeps an approach. |
| 019 | Lamp and Line | Use the Fool to open space between a Wand lamp and Sword cord. Choose which suit benefits from a sweep. |
| 020 | The Mooring | Preserve printed Swords for one cord and deliver the rest as pips to the other. |
| 021 | The Landing Light | Follow a lantern between two berths. The guide aims once into each berth. |
| 022 | Slack Water | Follow a barrel around a four-cell loop. Use water jumps and local clears to prepare the next berth. |
| 023 | The Landing Table | Keep an exact Coin pan supplied on one side of the water while a Cup barrel changes berths on the other. |
| 024 | Far Bank · Hard | Cut the mooring cord to release the skiff. Prepare Coin lanes around its four berths and use the Fool to change which routes are open. |

## Tutorial and progression

- **001–002.** The first board guides a merge, an aim, a leap, a one-suit square and a four-suit rectangle. The second board teaches a leap across water and an outline around it.
- **006.** A request shows the next printed card. The guide sends a Two of Coins, then a Three of Coins. The chain still sets how far the last card can leap.
- **011.** Four Cups of mixed ranks close the diamond. All Cups clear across the board.
- **016.** Clears 001–010 award the ten journey fragments. The Drawbridge guide fires the Fool, then sweeps through a second cane. Its first clear adds the Fool to the album.
- **021.** An aimed delivery fills the lantern at its current berth. The next stroke targets its new berth. The movement and displaced card settle after the refill.
- **025.** [The Magician](01-the-magician.md) begins the next chapter.

## Validation

Every ranked level has [two clear routes, a recovery after a missed opening move, and a move-limit loss](../../test/marks_replays.dart). The [ranked difficulty checker](../../test/ranked_difficulty_test.dart) also verifies a mid-deal recovery and measures repeated moves, droughts and alternative approaches. The [iPhone replay](../../integration_test/first_deal_test.dart) follows the reference routes through the actual touch input, including the Fool award and moving markers. Simulated clear rates are tracked in the report. Human first-attempt rates are still open.

### Target jump replays

The [saved routes](../../test/marks_replays.dart) for 009, 010 and 023 were updated after the new jumps changed their refills. Every clear in the table meets par. Each loss runs to the 30-move limit with all objectives at zero.

| Level | Reference clear | Alternate clear | Recovery | Winning progress |
|---|---:|---:|---:|---|
| 009 | 8 moves | 8 moves | 9 moves | 25 pips at each target |
| 010 | 14 moves | 20 moves | 12 moves | 25 pips at each target |
| 023 | 10 moves | 12 moves | 14 moves | All four Coin requests and 30 Cup pips |

The 010 reference opens with a rectangle from A2 to E6. The next trace runs from C2 through C4 to C5, jumping the Wand lamp at C3 and delivering four pips to the Coin pan. The [difficulty ledger](../../test/campaign_difficulty_debt.dart) records the resulting campaign shifts. In the 010 probes, three-star clears rose from 68.3% to 91.7% and the typical clear dropped from 20 to 16 moves.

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
