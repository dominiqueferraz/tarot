# I · The Magician · 025–050

For current routes and difficulty, see [campaign validation](README.md#playable-campaign-calibration). The replay and power tables below use the current board-wide sweeps. Earlier studies describe the boards tested at the time.

**Kitten · [winning routes](README.md#companion-playtests).** 026 (17 / 22 / 28 moves) — Choose whether to fill the blank before leading the kitten across the tram depot. 033 (18 / 22 / 25 moves) — Lead the kitten past the Three or fire it to open the route to the hat. 040 (15 / 27 / 17 moves) — Follow the Swords down column A or form a card to draw the kitten closer. 047 (13 / 13 / 22 moves) — Sweep the lower rectangle before leading the kitten across the top.

## Element campaign

These 26 authored playtest deals follow the Magician through a winter city, from its gate to the City Archive. Each location has its own board. The [chapter paintings](../../lib/fool/chapter_painting.dart) change at 025, 030, 035, 040, 045 and 050. Three debut boards have required guides. Type Foundry offers an optional trace. Layout, arrivals, goals and budgets live in the [element catalog](../../assets/puzzles/elements.json). [Debut schedule](../campaign.md#playable-magician-schedule) · [Level entry](README.md#entry)

| Level and title | Role | Goals | Decision and payoff |
|---|---|---|---|
| 025 · City Gate | Debut · Sulfur | Salt, Sulfur, Twos | Trace A2–B2, then join Salt at C4 to Sulfur at D4. The fire reaches C5 and E4, leaving F5 to age. Watch the remaining powder kindle and burn away on two pip traces. Choose when to fire a Two so its cross also hits Salt. |
| 026 · Tram Depot | Practice | Kitten, Salt, Sulfur, Threes | Use the diamond to collect Salt, or build a Three for a diagonal shot. |
| 027 · Apothecaries’ Arcade | Reprise | Salt, Sulfur, Fours | Fill the blank with four Wands and use the long cross, or take the two element clusters separately. |
| 028 · Public Washhouse | Combination | Salt, Sulfur, Threes | Choose between a wide Cups sweep, a diamond for Salt and the two Sulfur clusters. |
| 029 · Clockmakers’ Square | Reprise | Salt, Sulfur, Swords | Clear Swords before the Salt hardens or take the Sulfur before it burns away. |
| 030 · Reading Room | Rest | Salt, Sulfur, Twos | Collect the early Sulfur pair or sweep Swords. Tap the Two when its neighbours are useful. |
| 031 · Masons’ Yard | Debut · stone walls | Salt, Sulfur, Fours, stone | Fire the Four at E3. D3 opens and C3 keeps two studs. Hit C3 twice more to open the lane. |
| 032 · Courthouse Steps | Practice | Salt, Sulfur, Twos, stone | Hit the nearer wall twice or aim a Four through the long lane to chip the four-stud sill. |
| 033 · Engravers’ Arcade | Combination | Salt, Sulfur, Threes | Choose when to sweep Coins and when to build and fire a Three. |
| 034 · Canal Locks | Reprise | Salt, Sulfur, Fours, stone | Choose the short channel with a card chain or arrange a straight shot past the pool. |
| 035 · Municipal Press | Hard | Salt, Sulfur, Threes, stone | Spend the available card on the nearer stone or wait for the other lane to serve both element goals. |
| 036 · Gasworks | Debut · triangular hatches | Salt, Sulfur, Threes, stone | Trace B3–C3–C4 and watch the Sword slide from A2 into B3. The opposite slope at G3 feeds F3. |
| 037 · Switchback Street | Practice | Salt, Sulfur, Fours | Aim a turning mixed trace past the bend or fire a Three to reach elements on the diagonals. |
| 038 · Aqueduct Vault | Reprise | Salt, Sulfur, Twos, stone | Collect the connected powder beside the channel, or fire the Three from F5 to trigger the Two at G4. |
| 039 · Proofreading Loft | Rest | Salt, Sulfur, Cups | Collect Sulfur before it burns out, or use the Cups rectangle to change the board first. |
| 040 · Sawmill Court | Twist | Kitten, Salt, Sulfur, Fours, stone | Fire the Two at E4 to chip the adjacent wall, or collect the connected powder first. |
| 041 · Type Foundry | Debut · Suit-stamped blank | Salt, Sulfur, Threes | Trace A4–A3–A2–B2 to make a Three of Wands on the stamp. Alternatively, use two Wands for a shorter fill or build a Three in the ordinary blank at E5. |
| 042 · Theatre Backstage | Combination | Salt, Sulfur, Threes, stone | Hit the walls with the diagonal Three or use the mixed trace to prepare the Coin rectangle. |
| 043 · Tenement Courtyard | Hard · reprise | Salt, Sulfur, Fours | Fill H6 and fire the Four immediately, or open the rectangle from B2 to F6 and keep the Wand stamp at G4 for a later fill. Watch the Sword at H2 slide into G3 as the Wands clear. |
| 044 · Hotel Vestibule | Reprise | Salt, Sulfur, Threes, stone | Use the Fool to look for a mixed trace, or leave him on the board and use the diagonal Three. |
| 045 · Paint Merchants’ Hall | Combination | Salt, Sulfur, Fours, stone | Open the nearer side of the tray with a short cross or steer the explosive trace toward the other stone. |
| 046 · The Printer’s Lamp | Debut · Transmute | Salt, Sulfur, Twos | Tap the Magician, then choose how to use the four balls. Later balls can extend an element trace or help fill a blank for the Two goal. |
| 047 · Metro Entrance | Practice | Salt, Sulfur, Coins | Enter a ball from Sulfur to collect it, or enter from a Coin to extend the scoring trace. |
| 048 · Two Doors | Combination | Salt, Sulfur, Fours, stone | Use one bank’s wildcard to finish the mixed trace, or remove the opposite stone with the long cross. |
| 049 · Compositors’ Gallery | Extra Hard | Salt, Sulfur, Threes, three walls | The Three at B4 cracks the first stud at C3. Plan hits on E5 and C6 or catch several walls in a card chain. |
| 050 · The Sign Painter | Encounter | Salt, Sulfur, Fours, stone | Break open the tray and gather Salt and Sulfur to light the Archive sign. Fire a Four down the long lane or use a wildcard to carry a mixed trace. |

### Supply and reprises

The supply includes all four suits, ordinary blanks and ranks from Two through Four outside each deal’s goals. Salt and Sulfur enter fresh. Walls stay in their cells until they crumble. The Magician opens her teaching board in the printshop. See [trump supply](../trumps.md) for later placements. Paths and openings stay fixed for retry.

How to Play illustrates the cascade, explains the chapter draw and shows how to place a saved card. The first clear of 046 explains the Magician’s share of future rewards in her chapter. A saved card can be placed and fired during the deal that awarded it. The [reserve regression tests](../../test/arcana_reserve_test.dart) exercise a winning replay with each earned trump across the playable campaign. Use the ordinary campaign calibration for an empty reserve.

The independent practice stretch begins at 042. Track whether players can choose their own mixed trace, clear a stone with a numbered card, and recognize a good time to spend the Fool before the wildcard debut. At 047, check whether players can enter a wildcard from their intended piece in free play. Record the level and what the player tried before proposing another practice board.

### Replay evidence

Before the one-stud change, 036 cleared 403 of 512 blind attempts at 26 moves. On 043 the original Sulfur goal produced 227 clears in 512 attempts. Reducing the goal by one brought that to 261 of 512 at the Hard move limit. Both reference routes cleared by touch on the Tarot Duo iOS simulator in English with engraved cards and returned to the path.

[Saved strokes](../../test/magician_replays.dart) start with an empty reserve. Counts include paid guide moves. Stars use that same total. † marks a win on the last move. Each loss spends the full limit. The recovery passes up a larger immediate gain, then scores on the indicated stroke. Paired goal routes finish two counters in opposite orders. A dash means the replay file has no separate entry.

| Level | Clear | Alternate | Recovery | Miss → next score | Last move | Short on loss | No free diamond | Goal orders |
|---|---:|---:|---:|---|---:|---|---:|---|
| 025 | 15★★★ | 12★★★ | 12★★★ | E3 D3 C3 → C2 C1 | 36★† | 2 Salt, 2 Sulfur, 3 Twos | 12★★★ | 12 / 15 |
| 026 | 11★★★ | 33★ | 33★ | E1 E2 D2 → E1 F1 F3 E3 E1 | 36★† | 8 Salt, 6 Sulfur, 3 Threes | 33★ | 33 / 19 |
| 027 | 10★★★ | 10★★★ | 10★★★ | A3 B3 C3 D3 E3 → E3 | 35★† | 3 Salt, 8 Sulfur, 3 Fours | 10★★★ | 10 / 18 |
| 028 | 15★★★ | 28★† | 28★† | A2 B2 B6 A6 A2 → F2 | 28★† | 13 Salt, 11 Sulfur, 3 Threes | 28★† | 28 / 15 |
| 029 | 19★★★ | 21★★★ | 21★★★ | F3 F4 F5 E5 → B6 C6 C5 D5 D4 E4 | 35★† | 5 Salt, 9 Sulfur | 26★★ | 21 / 19 |
| 030 | 19★★★ | 25★ | 29★† | F5 E5 E4 → E5 | 29★† | 13 Salt, 7 Sulfur, 6 Twos | 29★† | 29 / 21 |
| 031 | 16★★★ | 9★★★ | 16★★★ | G5 F5 → A1 E1 E2 A2 A1 | 36★† | 7 Salt, 4 Sulfur, 2 Fours, 2 Walls | 32★ | 9 / 16 |
| 032 | 16★★★ | 19★★★ | 19★★★ | B2 B3 → A5 F5 F7 A7 A5 | 36★† | 8 Salt, 9 Sulfur, 5 Twos, 3 Walls | 36★† | 29 / 20 |
| 033 | 13★★★ | 28★ | 19★★★ | F3 F2 F1 → B2 D2 D5 B5 B2 | 29★† | 10 Salt, 6 Sulfur, 3 Threes | 19★★★ | 28 / 13 |
| 034 | 16★★★ | 18★★★ | 29★ | D1 D2 D3 C3 B3 → B3 | 31★† | 5 Salt, 9 Sulfur, 3 Fours, 2 Walls | — | 28 / 19 |
| 035 | 13★★★ | 14★★★ | 13★★★ | E5 F5 F6 E6 E5 → G2 F2 F1 | 21★† | 2 Sulfur, 3 Threes, 2 Walls | 13★★★ | 14 / 15 |
| 036 | 13★★★ | 20★★ | 14★★★ | E4 → G4 G5 | 29★† | 10 Salt, 9 Sulfur, 5 Threes, 3 Walls | 26★ | 20 / 14 |
| 037 | 20★★★ | 18★★★ | 20★★★ | F3 → B1 C1 | 32★† | 11 Salt, 11 Sulfur, 4 Fours | 32★† | 18 / 20 |
| 038 | 16★★★ | 25★★ | 32★ | D1 E1 F1 → A2 E2 E3 A3 A2 | 33★† | 4 Salt, 7 Sulfur, 3 Twos, 2 Walls | 18★★★ | 32 / 14 |
| 039 | 15★★★ | 21★ | 15★★★ | F1 F2 E2 → B2 C2 C3 | 24★† | 8 Salt, 9 Sulfur | 15★★★ | 21 / 15 |
| 040 | 17★★★ | 19★★★ | 26★★ | A4 A3 A2 B2 → C4 C3 D3 E3 | 35★† | 10 Salt, 9 Sulfur, 4 Fours, 3 Walls | 35★† | 19 / 17 |
| 041 | 20★★★ | 20★★★ | 23★★ | B3 A3 A2 B2 → A4 D4 D5 A5 A4 | 32★† | 12 Salt, 11 Sulfur, 6 Threes | 20★★★ | 25 / 21 |
| 042 | 19★★★ | 20★★★ | 19★★★ | D5 D6 E6 E5 → E3 | 31★† | 10 Salt, 10 Sulfur, 3 Walls, 6 Threes | — | 23 / 20 |
| 043 | 14★★★ | 13★★★ | 15★★★ | C4 C3 B3 → G5 F5 F4 E4 | 24★† | 8 Salt, 12 Sulfur, 4 Fours | 13★★★ | 13 / 22 |
| 044 | 18★★★ | 28★† | 18★★★ | E2 D2 D3 E3 → D1 E1 | 28★† | 6 Salt, 6 Sulfur, 3 Threes, 1 Wall | 28★† | 28 / 18 |
| 045 | 16★★★ | 18★★★ | 16★★★ | E4 → B4 | 34★† | 10 Salt, 10 Sulfur, 4 Fours, 3 Walls | 34★† | 18 / 16 |
| 046 | 10★★★ | 15★★★ | 10★★★ | A6 A5 B5 → B5 | 36★† | 13 Salt, 10 Sulfur, 3 Twos | 15★★★ | 15 / 12 |
| 047 | 16★★★ | 18★★★ | 16★★★ | E7 E6 E5 → C4 B4 B3 | 34★† | 11 Salt, 10 Sulfur | 16★★★ | 28 / 16 |
| 048 | 14★★★ | 17★★★ | 14★★★ | C6 C5 → A2 | 29★† | 5 Salt, 7 Sulfur, 4 Fours, 2 Walls | 17★★★ | 14 / 14 |
| 049 | 10★★★ | 14★ | 14★ | D2 D3 E3 → B5 | 15★† | 1 Wall | — | 14 / 14 |
| 050 | 18★★★ | 17★★★ | 17★★★ | C3 B3 → B6 | 36★† | 4 Salt, 4 Sulfur, 5 Fours, 2 Walls | 35★ | 17 / 25 |

The revised Sulfur lesson retains the four compulsory moves. The paired routes finish Sulfur and Twos in opposite orders.

The printshop opens with the Magician and the guided Transmute. A saved route uses one of her wildcards to clear the deal. The recorded loss on 049 leaves one wall. [Campaign replays](../../test/magician_campaign_test.dart)

### Earlier replay and balance evidence

Each row starts from a fresh deal with its fixed seed. The first two routes choose different openings after the guide. The recovery passes up available progress and reaches a later scoring stroke. The loss reaches the move limit with the listed quotas outstanding. Every deal also has a saved win on its final move. The reported two independent samples each use 512 limited-scan players. The full-board search ran 128 additional seeds per level. These simulations measure the authored boards. Unaided first attempts are still needed to decide whether the path needs extra practice levels. [Chapter routes](../../test/magician_replays.dart) · [Calibration rules](../../test/element_campaign_test.dart)

| Level | Clear / alternate / recovery, moves | Win on final move | Loss still needs | Limited-scan wins, calibration / verification |
|---|---:|---:|---|---:|
| 025 | 13 / 16 / 15 | 24 | 8 Salt, 7 Sulfur | 398 / 391 |
| 026 | 8 / 15 / 10 | 32 | 7 Sulfur | 404 / 399 |
| 027 | 13 / 14 / 14 | 27 | 2 Salt | 371 / 373 |
| 028 | 10 / 14 / 14 | 36 | 13 Sulfur | 359 / 374 |
| 029 | 16 / 20 / 21 | 33 | 3 Sulfur | 371 / 379 |
| 030 | 14 / 14 / 15 | 31 | 7 Salt, 1 Sulfur | 401 / 384 |
| 031 | 11 / 12 / 13 | 28 | 1 Salt | 394 / 398 |
| 032 | 10 / 12 / 12 | 27 | 12 Salt | 401 / 396 |
| 033 | 8 / 13 / 13 | 36 | 1 Sulfur | 386 / 360 |
| 034 | 13 / 15 / 17 | 33 | 4 Salt | 386 / 381 |
| 035 | 7 / 9 / 10 | 21 | 1 stone | 268 / 274 |
| 036 | 14 / 16 / 15 | 34 | 3 Salt | 380 / 359 |
| 037 | 13 / 14 / 14 | 31 | 2 Sulfur | 403 / 395 |
| 038 | 13 / 13 / 13 | 35 | 3 Salt | 389 / 399 |
| 039 | 17 / 18 / 19 | 35 | 3 Salt | 401 / 371 |
| 040 | 12 / 13 / 12 | 29 | 2 Salt | 401 / 402 |
| 041 | 12 / 12 / 16 | 30 | 2 Three | 397 / 383 |
| 042 | 14 / 14 / 14 | 30 | 2 Salt, 1 stone | 382 / 380 |
| 043 | 12 / 14 / 13 | 28 | 2 Salt | 403 / 397 |
| 044 | 9 / 9 / 13 | 29 | 1 stone | 371 / 400 |
| 045 | 10 / 11 / 12 | 23 | 1 Salt, 1 Sulfur | 248 / 235 |
| 046 | 13 / 15 / 15 | 26 | 5 Salt | 386 / 393 |
| 047 | 13 / 14 / 15 | 26 | 2 Salt | 370 / 373 |
| 048 | 10 / 11 / 12 | 30 | 4 Salt | 391 / 375 |
| 049 | 7 / 7 / 9 | 13 | 1 stone | 116 / 104 |
| 050 | 9 / 10 / 11 | 22 | 17 Salt, 3 Sulfur | 242 / 241 |

On 025, the final-move replay spends four turns on the Sulfur lesson and 24 on player choices, earning three stars. On 046, the final-move replay starts with the guided Transmute. The touch replay checks the ratings on the result screen and after returning to the path.

Under the earlier rank-based damage rule, both seven-move clears on 049 break the two walls in one move. The nine-move recovery breaks C3 on move one and E5 on move six. The saved loss meets both element quotas and fires both required ranks, leaving E5 standing after move fourteen. On an iPhone 17 simulator (iOS 27.0), the opening Two split two of C3’s three studs. Firing the opening Three crumbled C3 and a Cup fell into its place. The nine-move recovery counted down from two walls to zero in Scenic and Minimal.

The free-play reprises include the diamond around a Three at the tram depot (026), a four-Wand fill and immediate tap in the apothecaries’ arcade (027), the three-segment explosive trace on Switchback Street (037), a three-Wand fill and tap in the type foundry (041), and the four-Wand fill and tap in the courtyard (043). Other recorded openings put a numbered card inside a rectangle in the washhouse (028), reading room (030) and engravers’ arcade (033).


### Earlier app verification

The revised nine-move clear for 050 was replayed by touch on iPhone 17 (iOS 27.0) in Scenic and Minimal.

After the trump changes, the iPhone 17e simulator on iOS 27.0 cleared 001–050 by touch in Scenic and Minimal, including both power introductions and first-clear awards. All 539 host tests passed, including the campaign replay at Android phone dimensions. The earlier rank-goal audit checked 1,516 card firings across 207 saved routes. The layout matrix at the time covered both decks, three languages and four viewports. Native Android testing remains open. [Device replays](../../integration_test/element_campaign_test.dart) · [Layout checks](../../test/board_ui_test.dart)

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
| 049 | The Printer's Error | Extra Hard | Directional pan, lamp | One target's power spoils the other's lane |
| 050 | The Sign Painter | Hard, encounter | Light the roadside sign, clear its tray | The whole chapter on one board |
