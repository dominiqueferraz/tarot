# I · The Magician · 025–050

## Element campaign

These 26 authored playtest deals follow the Magician through a winter city, from its gate to the City Archive. Each location has its own board and illustration. Four debut boards have required guides. The fifth, Type Foundry, offers a two-stroke example the player can follow or skip. Layout, arrivals, goals and budgets live in the [element catalog](../../assets/puzzles/elements.json). [Debut schedule](../campaign.md#planned-magician-schedule-for-the-element-campaign) · [Level entry](README.md#entry)

| Level and title | Role | Goals | Decision and payoff |
|---|---|---|---|
| 025 · City Gate | Debut · Sulfur | Salt, Sulfur, Twos | Trace the fresh Sulfur pair, then follow three pip traces as the remaining Sulfur kindles and burns away in blue flames. Choose when to fire a Two so its cross also hits Salt. |
| 026 · Tram Depot | Practice | Salt, Sulfur, Threes | Sweep Cups with the diamond around a Three, or collect the Sulfur along the folds before it burns. |
| 027 · Apothecaries’ Arcade | Reprise | Salt, Sulfur, Fours | Fill the blank with four Wands and use the long cross, or take the two element clusters separately. |
| 028 · Public Washhouse | Combination | Salt, Sulfur, Threes | A wide Cups rectangle catches two Sulfur clusters. The Coin diamond spends a shared lane to sweep the far side. |
| 029 · Clockmakers’ Square | Reprise | Salt, Sulfur, Threes | Let Salt age while taking Sulfur, or shuffle the board with the Fool after a card clears an opening. |
| 030 · Reading Room | Rest | Salt, Sulfur, Twos | Pick the early Sulfur pair or use the Swords rectangle around the Two to collect several pieces. |
| 031 · Masons’ Yard | Debut · stone walls | Salt, Sulfur, Fours, stone | Fire a Four across two cells into the three-stud wall. Use the reopened lane to reach the remaining goals. |
| 032 · Courthouse Steps | Practice | Salt, Sulfur, Twos, stone | Either remove a two-stud wall in a single close hit or aim a Four through the long lane to the four-stud sill. |
| 033 · Engravers’ Arcade | Combination | Salt, Sulfur, Twos, Threes | Time a Coin rectangle around a Two to open the press and catch the Salt below it. |
| 034 · Canal Locks | Reprise | Salt, Sulfur, Fours, stone | Choose the short channel with a card chain or arrange a straight shot past the pool. |
| 035 · Municipal Press | Hard | Salt, Sulfur, Threes, stone | Spend the available card on the nearer stone or wait for the other lane to serve both element goals. |
| 036 · Gasworks | Debut · explosive trace | Salt, Sulfur, Threes, stone | Turn from Salt through Sulfur and back to Salt. The downward spark splits both studs on the wall below the bend. |
| 037 · Switchback Street | Practice | Salt, Sulfur, Threes | Aim a turning mixed trace past the bend or fire a Three to reach elements on the diagonals. |
| 038 · Aqueduct Vault | Reprise | Salt, Sulfur, Twos, stone | Use the line alongside the channel to reach the near stone, or fire a Three from across it. |
| 039 · Proofreading Loft | Rest | Salt, Sulfur, Twos | Collect the Sulfur before the Cups rectangle or enclose it together with Salt and the Two. |
| 040 · Sawmill Court | Twist | Salt, Sulfur, Threes, stone | Let a mixed trace break the near stone or use the Fool to find a new approach to the stone. |
| 041 · Type Foundry | Debut · Arcana reserve | Salt, Sulfur, Threes | Trace the Swords at F1–F2, then trace the elements that fall there. Their spark fires a Two and raises the chance of earning a Fool. Players can also fill the blank or collect the elements before they age. |
| 042 · Theatre Backstage | Combination | Salt, Sulfur, Twos, Threes, stone | Break the stone from the diagonal Three or use the mixed trace to prepare the Coin rectangle. |
| 043 · Tenement Courtyard | Reprise | Salt, Sulfur, Fours | Commit four Wands to a blank near the sill or spend the ready Four while both elements are in reach. |
| 044 · Hotel Vestibule | Reprise | Salt, Sulfur, Threes, stone | Use the Fool to look for a mixed trace, or leave him on the board and use the diagonal Three. |
| 045 · Paint Merchants’ Hall | Hard | Salt, Sulfur, Twos, stone | Open the nearer side of the tray with a short cross or steer the explosive trace toward the other stone. |
| 046 · The Printer’s Lamp | Debut · Transmute | Salt, Sulfur, Twos | Tap the Magician, then choose how to use the four balls. Later balls can extend an element trace or help fill a blank for the Two goal. |
| 047 · Metro Entrance | Practice | Salt, Sulfur, Twos | Enter a ball from Sulfur to collect it, or enter from a pip to extend a trace toward a blank and make a Two. |
| 048 · Two Doors | Combination | Salt, Sulfur, Fours, stone | Use one bank’s wildcard to finish the mixed trace, or remove the opposite stone with the long cross. |
| 049 · Compositors’ Gallery | Super Hard | Salt, Sulfur, Twos, Threes, both walls | The Three at B4 can break the wall at C3 immediately. Plan a second hit at E5, or catch both walls in a card chain. |
| 050 · The Sign Painter | Encounter | Salt, Sulfur, Fours, stone | Break open the tray and gather Salt and Sulfur to light the Archive sign. Fire a Four down the long lane or use a wildcard to carry a mixed trace. |

### Supply and reprises

Four suits, blank cards and Twos through Fours remain in the supply throughout. Salt and Sulfur enter fresh. Walls stay in their cells until they crumble. The Fool returns in Clockmakers’ Square, Sawmill Court and Hotel Vestibule. The Magician opens her teaching board in the printshop and returns through the later supplies. Paths and openings stay fixed for retry.

The 041 hints point out the gold gauge during the two-stroke example. How to Play illustrates the cascade, explains the chapter draw and shows how to place a saved card. The first clear of 046 explains the Magician’s share of future rewards in her chapter. A saved card can be placed and fired during the deal that awarded it. The [reserve regression tests](../../test/arcana_reserve_test.dart) exercise a winning replay with each earned trump on all 50 boards. Use the ordinary campaign calibration for an empty reserve.

The independent practice stretch begins at 042. Track whether players can choose their own mixed trace, clear a stone with a numbered card, and recognize a good time to spend the Fool before the wildcard debut. At 047, check whether players can enter a wildcard from their intended piece in free play. Record the level and what the player tried before proposing another practice board.

### Replay and balance evidence

Each row starts from a fresh deal with its fixed seed. The first two routes choose different openings after the guide. The recovery passes up available progress and reaches a later scoring stroke. The loss reaches the move limit with the listed quotas outstanding. Every deal also has a saved win on its final move. The reported two independent samples each use 512 limited-scan players. The full-board search ran 128 additional seeds per level. These simulations measure the authored boards. Unaided first attempts are still needed to decide whether the path needs extra practice levels. [Chapter routes](../../test/magician_replays.dart) · [Calibration rules](../../test/element_campaign_test.dart)

| Level | Clear / alternate / recovery, moves | Win on final move | Loss still needs | Limited-scan wins, calibration / verification |
|---|---:|---:|---|---:|
| 025 | 15 / 15 / 15 | 25 | 1 Salt, 3 Sulfur | 372 / 400 |
| 026 | 9 / 15 / 10 | 27 | 5 Sulfur | 388 / 384 |
| 027 | 12 / 12 / 14 | 25 | 1 Salt | 399 / 395 |
| 028 | 14 / 14 / 14 | 32 | 15 Sulfur | 384 / 400 |
| 029 | 19 / 20 / 21 | 35 | 9 Salt, 3 Sulfur | 397 / 406 |
| 030 | 13 / 13 / 15 | 28 | 8 Salt | 381 / 398 |
| 031 | 12 / 12 / 12 | 25 | 1 Four | 375 / 376 |
| 032 | 11 / 12 / 12 | 24 | 3 Salt | 377 / 400 |
| 033 | 12 / 13 / 13 | 33 | 1 Two | 367 / 361 |
| 034 | 12 / 15 / 17 | 31 | 1 stone | 390 / 368 |
| 035 | 8 / 9 / 10 | 18 | 5 Salt, 1 Sulfur | 244 / 243 |
| 036 | 15 / 17 / 17 | 35 | 6 Salt, 2 Sulfur | 383 / 402 |
| 037 | 12 / 13 / 14 | 27 | 4 Sulfur | 384 / 367 |
| 038 | 10 / 13 / 13 | 28 | 3 Salt, 1 stone | 409 / 377 |
| 039 | 18 / 18 / 19 | 31 | 7 Salt | 382 / 399 |
| 040 | 12 / 12 / 12 | 27 | 1 stone | 392 / 390 |
| 041 | 12 / 13 / 16 | 28 | 4 Salt | 389 / 375 |
| 042 | 11 / 14 / 13 | 26 | 7 Salt | 391 / 398 |
| 043 | 11 / 14 / 13 | 25 | 3 Salt, 8 Sulfur | 380 / 381 |
| 044 | 8 / 9 / 13 | 27 | 1 Three | 401 / 397 |
| 045 | 10 / 10 / 12 | 20 | 6 Salt, 7 Sulfur | 250 / 244 |
| 046 | 13 / 15 / 15 | 26 | 6 Salt | 370 / 383 |
| 047 | 12 / 14 / 15 | 25 | 3 Salt | 405 / 400 |
| 048 | 11 / 11 / 12 | 26 | 11 Salt | 376 / 375 |
| 049 | 7 / 7 / 9 | 12 | 1 stone | 122 / 116 |
| 050 | 9 / 10 / 11 | 19 | 1 Salt | 240 / 234 |

On 025, the final-move replay spends four turns on the Sulfur lesson and 21 on player choices, earning three stars. On 046, the final-move replay spends one turn on the Magician lesson and 25 on player choices, earning two stars. Both replays displayed and saved those ratings in Scenic and Minimal on an iPhone 18 Pro simulator (iOS 27.0).

In 049 both seven-move clears break the two walls in one move. The nine-move recovery breaks C3 on move one and E5 on move six. The saved loss meets both element quotas and fires both required ranks, leaving E5 standing after move twelve. On an iPhone 17 simulator (iOS 27.0), the opening Two split two of C3’s three studs. Firing the opening Three crumbled C3 and a Cup fell into its place. The nine-move recovery counted down from two walls to zero in Scenic and Minimal.

The free-play reprises include the diamond around a Three at the tram depot (026), a four-Wand fill and immediate tap in the apothecaries’ arcade (027), the three-segment explosive trace on Switchback Street (037), a three-Wand fill and tap in the type foundry (041), and the four-Wand fill and tap in the courtyard (043). Other recorded openings put a numbered card inside a rectangle in the washhouse (028), reading room (030) and engravers’ arcade (033).

Saved routes clear with the Fool spent or saved in 34 or 28 moves on 029, 24 or 21 on 040, and 23 or 17 on 044. In the printshop (046), firing the returning Magician at G4 on move 5 or E5 on move 9 leads to clears in 24 or 22 moves. Saving her clears in 20. The corresponding counts for using a ball from the Magician or saving her are 17 or 19 on 047, 23 or 23 on 048, 9 or 12 on 049, and 17 or 16 on 050. [Free-play reprise checks](../../test/magician_campaign_test.dart)

### App verification

The revised nine-move clear for 050 was replayed by touch on iPhone 17 (iOS 27.0) in Scenic and Minimal.

After the trump changes, the iPhone 17e simulator on iOS 27.0 cleared 001–050 by touch in Scenic and Minimal, including both power introductions and first-clear awards. All 539 host tests passed, including the campaign replay at Android phone dimensions. The earlier rank-goal audit checked 1,516 card firings across 207 saved routes. The layout matrix covers both decks, three languages and four viewports. Native Android testing remains open. [Device replays](../../integration_test/element_campaign_test.dart) · [Layout checks](../../test/board_ui_test.dart)

## Ranked campaign

Rank limit Five from 025. Every level here is a **brief**. [Entry format](README.md#entry) · [Chapter sheet](../campaign.md#i--the-magician--025050)

The Magician's power gives its neighbours the stroke's mark. Fire it with a suit to build traces, or with a rank to build corners.

| Level | Title | Role | Goals | Decision |
|---|---|---|---|---|
| 025 | The Fourth Tool | **Debut: the Magician.** Guided, award. Limit Five | Wands at the workshop lamp | Fire with a suit to join the lane, or with a rank to close a shape |
| 026 | First Impressions | Practice | Wands | Use one transmutation to open a delivery lane |
| 027 | Wet Ink | Practice | Cups, Coins | Which cluster to turn |
| 028 | Too Much Red | Reprise | A pan with switching requests and a fixed-suit lamp | Turn neighbours for the current request while keeping the lamp’s lane |
| 029 | Four on the Table | Practice | Fours of Wands | Reach Four in one chain or two |
| 030 | Small Change | Rest | Fives of Coins | Long chains make Fives quickly |
| 031 | Two Inks | **Debut: pivot traces.** Guided | Swords and Cups | Change suit on a shared rank to reach the cord |
| 032 | Blank Margin | Practice | Wands, Coins | Pivot now or keep the suit for a longer card |
| 033 | The Paperweight | Practice | Cups | Weigh cards to one rank, then pivot through them |
| 034 | Misprint | Combination | Two suits, Magician in supply | Turn neighbours to a rank to open a pivot |
| 035 | A Counterfeit | Hard | Threes and Fours of Coins | Spend the Magician on a lane or a pivot |
| 036 | The Printer's Frame | **Debut: target powers.** Guided | Wands | Raise ranks around the lamp to open longer jumps |
| 037 | Right to Left | Practice | Cups | Choose which suit to clear before the next delivery |
| 038 | The Narrow Counter | Reprise | Coins and Swords on opposite sides of a water gap | Choose between a short delivery and building enough reach to leap the gap |
| 039 | Proof Sheet | Rest | Wands | An open board with even ranks |
| 040 | Against the Grain | Reprise, twist | One fixed target and one moving target | Use a diamond to shift cards away from the current berth and build a lane into the next one |
| 041 | Loose Stones | **Debut: blank stones.** Guided | Swords | Clear stones inside shapes, or jump over them |
| 042 | Back Room | Practice | Cups, Wands | Stones split the groups but not the jumps |
| 043 | The Sill | Practice | Fives of Cups | Build high cards in a narrow lane |
| 044 | Guest at the Door | Reprise | Coins, the Fool in supply | Clear blank stones with a shape to set up a Coin-bearing cane sweep |
| 045 | The Tray | Hard | Three goals | Stones and one Magician |
| 046 | The Printer's Lamp | **Debut: directional targets.** Guided | Wands from one side | Come round to enter from behind |
| 047 | One Way In | Practice | Cups from one side | Pivot to turn the last segment |
| 048 | Two Doors | Combination | Two directional targets | One fall lines up both |
| 049 | The Printer's Error | Super Hard | Directional pan, lamp | One target's power spoils the other's lane |
| 050 | The Sign Painter | Hard, encounter | Light the roadside sign, clear its tray | The whole chapter on one board |
