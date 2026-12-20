# The Fool · 001–024

For current routes and difficulty, see [campaign validation](README.md#playable-campaign-calibration). The replay and power tables below use the current board-wide sweeps. Earlier studies describe the boards tested at the time.

The playable prologue runs from The Fool’s Step to Far Bank. The archived ranked campaign is documented below.

## Fool redesign

All 24 levels are authored. They have fixed openings, deterministic refills and move limits. The early boards ask for marked suits. At The Crossing the player starts collecting Salt and firing specific numbered ranks. On 021, the guided Fool is followed by a second authored arrival. The later Fool deals have saved routes that clear with or without his shuffle. [Playable boards and budgets](../../assets/puzzles/elements.json) · [Rules](../mechanics.md#playable-fool-prologue) · [Debuts](../campaign.md#playable-fool-schedule)

| Level and title | Role | Goal | Decision |
|---|---|---|---|
| 001 · The Fool’s Step | Debut | Cups and Wands | Trace A4–B4 to drop a Cup into A4. Close the Cups square, then the wide Swords rectangle. Compare their board-wide matches. |
| 002 · Lamplighter | Debut | Swords and Coins | Trace the Swords square around the hatched obstacle. Notice the distant Swords that clear and the Coins that remain. |
| 003 · High Water | Practice | Cups and Coins | Choose the corner suit whose sweep helps the less complete counter. |
| 004 · Quay Cord | Combination | Wands and Swords | Save a shared corner to finish the scarcer suit. |
| 005 · The Ferryman’s Fare | Debut | Coins and Cups | Make and fire the Two at B4. Watch a blast fill a blank and a chain fire after a fall. Build the Cups Two and close the Cups square, then the Swords rectangle. |
| 006 · A Fair Fare | Practice | Cups and Wands | Choose the small Wands square or the larger Cups square. The Three of Coins remains available for a separate tap. |
| 007 · Quay at Dusk | Practice | Swords and Wands | Choose which blank receives the traced pips to place the footprint beside the other scoring suit. |
| 008 · The Broken Jetty | Combination | Swords, Coins and Cups | Use the cross at the bend or the diagonals across the banks to reach the suit furthest from its quota. |
| 009 · Night Fishing | Reprise | Cups and Coins | Keep a Three for a refill or tap now to complete the nearer quota. |
| 010 · Market Day | Combination | All four suits | Choose the order of the four suits. Look for new matching corners after each sweep. |
| 011 · The Crossing | Debut | Salt, Twos | Trace fresh, partly crystallised and fully crystallised grains. Use Twos to soften or collect groups. Close the Salt square to hit all remaining grains. |
| 012 · The Ferry Bell | Practice | Salt, Twos | Clear the Salt at C2–D2 or A3–A4 before it hardens. Keep the Two at B4 for the lower pair. |
| 013 · The Upper Basin | Reprise | Salt, Threes | Choose between the top pair at B1–C1 and the lower pair at E4–E5. Save a blank for a Three. |
| 014 · The Night Cord | Twist | Salt, Twos | Decide which vertical pair to clear first and which to soften with a Two. |
| 015 · The Bank Path | Rest | Salt, Threes | Work from F1–F2 or A4–B4, then build a Three near the remaining grains. |
| 016 · The Drawbridge | Debut | Salt, Twos | Close the Cups diamond. Purification reaches C2 and the distant grains at A1 and G1. Build Twos independently. |
| 017 · The Broken Road | Practice | Salt, Twos | Work the Salt pairs on opposite banks. Trace into blanks to make Twos. |
| 018 · Across the Channel | Combination | Salt, Threes | Fill the blank at D1. Use the diamond for Salt and fire the card separately. |
| 019 · Lamp and Line | Reprise | Salt, Twos, Threes | Choose which rank to fire first. A Two reaches an adjacent grain and a Three can catch grains on opposite diagonals. |
| 020 · The Mooring | Rest | Salt, Threes | Catch a wave of fresh grains in a square, then use a Three on a later wave. |
| 021 · The Landing Light | Debut | Salt, Twos | Tap the Fool at A2. Choose the Swords square A1 E1 E5 A5 or the Salt diamond E2 G4 E6 C4. Decide when to use the returning Fool. The first clear earns the Fool and opens the [Arcana reserve](../mechanics.md#arcana-reserve). |
| 022 · Slack Water | Reserve practice | Salt, Threes | Trace C3–D3 and close A2–E2–E4–A4–A2. The Wands rectangle fires a matching card to charge the reserve. |
| 023 · The Landing Table | Rank increase | Salt, Fours | Make a Four where a Two would fall one cell short. Use the long cross to hit Salt two cells away. |
| 024 · Far Bank | Encounter | Salt, Twos, Fours | Choose whether to keep a Salt cluster or use the Fool to rearrange both banks. Keep a Two for the near bank or use a Four to reach deeper into it. |


### Supply and recovery

Levels 001–004 refill with the four Aces. From 005, openings and drops include blanks and suited numbered cards. From 011, build more cards of the marked ranks on the board. From 011, opening Salt is fresh. The staged supply on 017 also deals older grains. At 021 the Fool is visible in the opening. Later Fool arrivals are specified in the supply for 022 and 024. Other levels draw from the pieces already introduced.

### Replay evidence

[Saved strokes](../../test/element_replays.dart) start with an empty reserve. Counts include paid guide moves. Stars use that same total. † marks a win on the last move. Each loss spends the full limit. The recovery passes up a larger immediate gain, then scores on the indicated stroke. Paired goal routes finish two counters in opposite orders. A dash means the replay file has no separate entry.

| Level | Clear | Alternate | Recovery | Miss → next score | Last move | Short on loss | No free diamond | Goal orders |
|---|---:|---:|---:|---|---:|---|---:|---|
| 001 | 9★★★ | 8★★★ | 10★★★ | A2 B2 → C1 D1 D5 C5 C1 | — | 11 Cups | — | 7 / 9 |
| 002 | 14★★★ | 11★★★ | 12★★★ | B4 B5 → A5 C5 C6 A6 A5 | — | 14 Swords | — | 7 / 14 |
| 003 | 6★★★ | 8★★★ | 15★★★ | B5 B6 → D3 D2 D1 C1 | — | 9 Coins | — | 8 / 6 |
| 004 | 10★★★ | 9★★★ | 12★★★ | C4 C5 → C1 E1 E5 C5 C1 | — | 2 Swords | — | 10 / 10 |
| 005 | 10★★★ | 10★★★ | 11★★★ | A7 B7 → F1 G1 G2 F2 F1 | — | 1 Coin, 2 Cups | 10★★★ | 17 / 10 |
| 006 | 6★★★ | 6★★★ | 3★★★ | H4 H3 → G2 H2 H6 G6 G2 | — | 3 Wands | — | 6 / 6 |
| 007 | 11★★★ | 14★★★ | 9★★★ | C3 C2 → C1 D1 D2 C2 C1 | — | 8 Swords | — | 9 / 11 |
| 008 | 10★★★ | 11★★★ | 12★★★ | C5 C6 → F2 F3 F4 E4 | 24★† | 6 Swords | 11★★★ | 13 / 10 |
| 009 | 10★★★ | 5★★★ | 8★★★ | A5 B5 B6 → D1 H1 H2 D2 D1 | — | 20 Cups | — | 5 / 10 |
| 010 | 5★★★ | 5★★★ | 5★★★ | H6 H7 → D7 E7 E8 D8 D7 | 24★† | 4 Wands, 5 Swords | 5★★★ | 24 / 5 |
| 011 | 14★★★ | 20★★★ | 25★★ | A3 A2 → F1 F2 | 34★† | 5 Salt, 2 Twos | 17★★★ | 14 / 20 |
| 012 | 9★★★ | 21★★ | 13★★★ | F3 F2 E2 → B1 C1 C2 B2 B1 | 30★† | 5 Salt, 3 Twos | 11★★★ | 30 / 21 |
| 013 | 7★★★ | 8★★★ | 23★★★ | B4 B3 → E4 E5 | 35★† | 4 Salt, 3 Threes | 7★★★ | 23 / 7 |
| 014 | 4★★★ | 7★★★ | 8★★★ | F5 E5 → E5 | 35★† | 5 Salt, 3 Twos | 10★★★ | 7 / 4 |
| 015 | 5★★★ | 7★★★ | 10★★★ | C5 C4 → A4 B4 | 31★† | 8 Salt, 3 Threes | 10★★★ | 7 / 5 |
| 016 | 16★★★ | 12★★★ | 16★★★ | B5 B6 → D1 E1 | 36★† | 12 Salt, 4 Twos | 14★★★ | 15 / 16 |
| 017 | 18★★★ | 23★★ | 15★★★ | A2 G2 G4 A4 A2 → B3 F3 F4 B4 B3 | 31★† | 10 Salt, 5 Twos | 27★ | 23 / 18 |
| 018 | 9★★★ | 13★★★ | 14★★★ | H4 → B2 | 34★† | 11 Salt, 3 Threes | 20★★★ | 13 / 9 |
| 019 | 14★★★ | 19★★★ | 11★★★ | A4 B4 B3 → C5 | 35★† | 8 Salt, 4 Twos, 3 Threes | 12★★★ | 19 / 14 |
| 020 | 4★★★ | 13★★★ | 9★★★ | A3 A2 → C3 | 33★† | 7 Salt, 3 Threes | 13★★★ | 13 / 4 |
| 021 | 10★★★ | 13★★★ | 14★★★ | A4 B4 B5 A5 A4 → D5 | 36★† | 9 Salt, 3 Twos | 13★★★ | 13 / 10 |
| 022 | 7★★★ | 21★★ | 19★★★ | A2 D2 D3 A3 A2 → G4 F4 F3 | 30★† | 1 Salt, 3 Threes | 9★★★ | 21 / 7 |
| 023 | 8★★★ | 7★★★ | 10★★★ | E3 E4 E5 → F3 E3 | 31★† | 3 Salt, 2 Fours | 13★★★ | 31 / 8 |
| 024 | 10★★★ | 11★★★ | 9★★★ | A2 D2 D5 A5 A2 → F6 G6 G8 F8 F6 | 23★† | 6 Salt, 3 Twos, 3 Fours | 11★★★ | 11 / 10 |

The `fourRemaining` route at 016 earns one star with four moves left. The opening diamond is the only compulsory stroke.

### Power choices

| Level | Trump | Used | Saved | First free firing or repeated card |
|---|---|---:|---:|---|
| 021 | Fool | 12★★★ or 11★★★ | 8★★★ | A2 on move 8 or D2 on move 5 |
| 022 | Fool | 14★★★ | 10★★★ | E2 on move 4 |
| 024 | Fool | 13★★★ | 11★★★ | E6 on move 5 |

At 021, compare the second Fool with saving it after the compulsory opening shuffle. The Salt diamond hits every grain. The Swords square arms matching cards.

### Earlier balance evidence

The results below predate the swap of Salt and diamonds at 011 and 016.

The blast-absorption revision cleared levels 001–120 by touch in Scenic on an iPhone 18 Pro simulator (iOS 27.0). The first firing replay on 005 checks that the hint leaves C4 visible and that a Sword pip occupies it after the refill. The cascade regression follows a blank that becomes a Two, falls, takes a second card’s hit and fires into another blank. [Tutorial replay](../../test/element_touch_replay.dart) · [Blast regression](../../test/element_card_blast_test.dart)

The calibration samples vary both what a player notices and what they choose. On 012–015 the refill can complete a diamond of an unfinished suit on every third turn. The [campaign calibration](README.md#playable-campaign-calibration) measures how often one is available. The limited-scan player looks for a diamond on one turn in four. The checker also records wins achieved entirely with orthogonal strokes and card actions after the guide.

On 011, the seven-move clear uses a free-play diamond. The eight-move alternative uses orthogonal strokes and a tap after the guide. The ten-move recovery starts by tapping the Two at D7. All three routes earn three stars. The last-move clear takes 26 paid moves and earns one star. [Saved routes](../../test/element_replays.dart)

Salt appears more often in refills on its first three boards. At the Drawbridge, an ordinary suit trace just after the lesson deals a fresh pair at F1–F2. Six ordinary suit traces produced four fresh grains in two traceable pairs. The same choice policy produced zero fresh Salt across six traces with the previous supply. The guide still clears ten Salt and fires two Twos. [Supply regression](../../test/element_campaign_test.dart)

The average-player holdout clears 194 of 256 attempts at the Drawbridge, 195 on The Broken Road and 205 on Across the Channel. The previous deals cleared 59, 47 and 42 times respectively. The holdout 90th percentile for the longest Salt drought fell from three to two turns on 016, two to one on 017, and three to two on 018. The learner holdout cleared 114, 89 and 79 times. [Campaign calibration](README.md#playable-campaign-calibration)

The reference, alternate and recovery take 14, 15 and 15 moves on 016, 10, 11 and 11 on 017, and 10 each on 018. Each board has a saved loss, a last-move win and wins that complete the Salt and rank counters in opposite orders. [Saved routes](../../test/element_replays.dart)

With staged refills, The Broken Road's reference, alternate and recovery take five, eight and six moves. The saved wins see eight or nine grains in the whole deal and at most four on the board together. Average-player simulations cleared 190 and 202 of 256 attempts. Learner simulations cleared 140 and 138. [Current replays](../../test/element_replays.dart)


All three revised boards cleared by touch in Scenic on the background iPhone 18 Pro simulator running iOS 27.0. [Touch replay](../../integration_test/element_campaign_test.dart)

Saved routes replay a three-star clear, an alternate clear, a recovery after a missed scoring opportunity and a loss at the move limit for each level. Onboarding runs through The Crossing. From 012, Far Bank uses the Hard target and the other boards use Normal. The [calibration report](README.md#playable-campaign-calibration) compares those authored tiers to simulated play. Human first-attempt difficulty requires playtests. [Replay fixtures](../../test/element_replays.dart) · [Touch replays](../../integration_test/element_campaign_test.dart)

## Ranked archive

### Levels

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
- **016.** Clears 001–010 award the ten journey fragments. The Drawbridge guide fires the Fool, sweeps through a second cane and delivers three Cups along E6–E5–D5. Its first clear adds the Fool to the album.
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
| 024 | — | 13 | 15 | 22 | 22 · 11/40 · 30/30 |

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
| Shipped 024 | 10 | 11 at D4, 10 after opening with A4 B4 B5 A5 A4 | 20 | 28 Coin pips |
| Shipped 025 | 16 with Link | 17 without Link, 17 after a mid-deal miss | 22 | 16 Coin, 41 Wand and 48 Sword pips |

In the marker archive, moving the canal up one row keeps both banks accessible. The 20-move limit restores Hard pacing and leaves 10 moves to spare on the recovery route. The two main clears finish at D5 and D4. The losing line spends all moves without scoring. Ranked Far Bank keeps the cord prerequisite. The reference uses the Fool and canes, the alternate leaves the Fool on board, and the recovery clears on the final move after opening with A1 C1 C3 A3 A1. The shorter layout uses a fresh ranked supply and gives one more move for par. The simulated clear rate was 65% in each archive. [Shipped routes](../../test/campaign_replays.dart) · [Ranked routes](../../test/marks_replays.dart) · [Difficulty ledger](../../test/campaign_difficulty_debt.dart)

### Cane sweeps

In 016, the guided row-five sweep feeds two Cup pips to the landing basin at D5 and launches a perpendicular sweep in column E. Both inlets need 30 pips. A sweep also feeds the roaming skiff in 024 when it crosses the skiff’s current berth. [Sweep rule](../mechanics.md#the-fool-and-canes)

The references for 016–023 replayed through touch input on an iPhone 18 Pro simulator with iOS 27.0 in Scenic, Minimal and Abstract. The replay checked preview gains, marker progress, the Fool award and return to the path.

### Debut refills

A fixed free-play stroke after each guide was replayed across 128 refill seeds on each debut board. The test verifies that 001 forms a new square and 011 forms a new diamond on roughly half of eligible refills. The sample counts shapes completed by a newly dealt card. [Shape practice rules](../mechanics.md#gravity-and-supply) · [Refill checks](../../test/marks_test.dart)

## Marker archive calibration record

The Drawbridge now asks for three Cups at the inlet. The revised guide and supply preserve the second basin after the three-Cup delivery. The [archive replay](../../test/campaign_replays.dart) and [difficulty check](../../test/campaign_difficulty_test.dart) cover the change.

The revised Market Day moves the Cup inlet to H4 and the Coin pan to E7. A player can trace C7 D7 twice to make and deliver a Two. The revised supply gives the pan approaches from both sides. The [saved routes](../../test/campaign_replays.dart) clear in 19 and 21 moves and recover in 20 after opening with C6 C7. The last-move win and loss both take 27 moves. The loss ends with 4 Wand points, all Cups and no payments. The [difficulty check](../../test/campaign_difficulty_test.dart) found the 19-move delivery route. The revised par and limit keep the previous margin of two moves to par and eight to the limit. Simulated players cleared 80% of attempts.

Under the previous rules, these verified clears leave more spare moves than the Normal target. Level numbers refer to the [marker catalog](../../assets/puzzles/fool.json).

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
