# I · The Magician · 025–050

The replay evidence below uses the [current campaign calibration](README.md#playable-campaign-calibration). Tables under earlier revisions describe those deals only.

## Element campaign

These 26 authored playtest deals follow the Magician through a winter city, from its gate to the City Archive. Each location has its own board. The [chapter paintings](../../lib/fool/chapter_painting.dart) change at 025, 030, 035, 040, 045 and 050. Four debut boards have required guides. Type Foundry offers an optional trace. Layout, arrivals, goals and budgets live in the [element catalog](../../assets/puzzles/elements.json). [Debut schedule](../campaign.md#playable-magician-schedule) · [Level entry](README.md#entry)

| Level and title | Role | Goals | Decision and payoff |
|---|---|---|---|
| 025 · City Gate | Debut · Sulfur | Salt, Sulfur, Twos | Trace the fresh Sulfur pair, then follow three pip traces as the remaining Sulfur kindles and burns away in blue flames. Choose when to fire a Two so its cross also hits Salt. |
| 026 · Tram Depot | Practice | Salt, Sulfur, Threes | Clear the area inside the diamond around a Three, or collect the Sulfur along the folds before it burns. |
| 027 · Apothecaries’ Arcade | Reprise | Salt, Sulfur, Fours | Fill the blank with four Wands and use the long cross, or take the two element clusters separately. |
| 028 · Public Washhouse | Combination | Salt, Sulfur, Threes | A wide Cups rectangle catches two Sulfur clusters. The Coin diamond spends a shared lane to clear its enclosed area. |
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
| 041 · Type Foundry | Debut · Suit-stamped blank | Salt, Sulfur, Threes | Trace A4–A3–A2–B2 to make a Three of Wands on the stamp. Alternatively, use two Wands for a shorter fill or build a Three in the ordinary blank at E5. |
| 042 · Theatre Backstage | Combination | Salt, Sulfur, Twos, Threes, stone | Hit the walls with the diagonal Three or use the mixed trace to prepare the Coin rectangle. |
| 043 · Tenement Courtyard | Reprise | Salt, Sulfur, Fours | Commit four Wands to a blank near the sill or spend the ready Four while both elements are in reach. |
| 044 · Hotel Vestibule | Reprise | Salt, Sulfur, Threes, stone | Use the Fool to look for a mixed trace, or leave him on the board and use the diagonal Three. |
| 045 · Paint Merchants’ Hall | Combination | Salt, Sulfur, Twos, stone | Open the nearer side of the tray with a short cross or steer the explosive trace toward the other stone. |
| 046 · The Printer’s Lamp | Debut · Transmute | Salt, Sulfur, Twos | Tap the Magician, then choose how to use the four balls. Later balls can extend an element trace or help fill a blank for the Two goal. |
| 047 · Metro Entrance | Practice | Salt, Sulfur, Twos | Enter a ball from Sulfur to collect it, or enter from a pip to extend a trace toward a blank and make a Two. |
| 048 · Two Doors | Combination | Salt, Sulfur, Fours, stone | Use one bank’s wildcard to finish the mixed trace, or remove the opposite stone with the long cross. |
| 049 · Compositors’ Gallery | Extra Hard | Salt, Sulfur, Twos, Threes, three walls | The Three at B4 can break the wall at C3 immediately. Plan hits on E5 and C6 or catch several walls in a card chain. |
| 050 · The Sign Painter | Encounter | Salt, Sulfur, Fours, stone | Break open the tray and gather Salt and Sulfur to light the Archive sign. Fire a Four down the long lane or use a wildcard to carry a mixed trace. |

### Supply and reprises

The supply includes all four suits, ordinary blanks and ranks from Two through Four outside each deal’s goals. Salt and Sulfur enter fresh. Walls stay in their cells until they crumble. The Fool returns in Clockmakers’ Square, Sawmill Court and Hotel Vestibule. The Magician opens her teaching board in the printshop and returns through the later supplies. Paths and openings stay fixed for retry.

How to Play illustrates the cascade, explains the chapter draw and shows how to place a saved card. The first clear of 046 explains the Magician’s share of future rewards in her chapter. A saved card can be placed and fired during the deal that awarded it. The [reserve regression tests](../../test/arcana_reserve_test.dart) exercise a winning replay with each earned trump across the playable campaign. Use the ordinary campaign calibration for an empty reserve.

The independent practice stretch begins at 042. Track whether players can choose their own mixed trace, clear a stone with a numbered card, and recognize a good time to spend the Fool before the wildcard debut. At 047, check whether players can enter a wildcard from their intended piece in free play. Record the level and what the player tried before proposing another practice board.

### Replay evidence

[Saved strokes](../../test/magician_replays.dart) start with an empty reserve. Counts include paid guide moves. Stars use that same total. † marks a win on the last move. Each loss spends the full limit. The recovery passes up a larger immediate gain, then scores on the indicated stroke. Paired goal routes finish two counters in opposite orders. A dash means the replay file has no separate entry.

| Level | Clear | Alternate | Recovery | Miss → next score | Last move | Short on loss | No free diamond | Goal orders |
|---|---:|---:|---:|---|---:|---|---:|---|
| 025 | 11★★★ | 13★★★ | 11★★★ | B1 D1 D6 B6 B1 → B6 | 27★† | 9 Salt, 8 Sulfur, 3 Twos | 11★★★ | 13★★★ / 12★★★ |
| 026 | 8★★★ | 12★★★ | 15★★★ | D6 E6 → C2 D2 D4 C4 C2 | 27★† | 10 Salt, 9 Sulfur, 3 Threes | 8★★★ | 27★ / 20★★ |
| 027 | 11★★★ | 12★★★ | 12★★★ | A3 B3 C3 D3 E3 → E3 | 33★† | 13 Salt, 12 Sulfur, 3 Fours | 11★★★ | 20★★★ / 23★★ |
| 028 | 8★★★ | 9★★★ | 8★★★ | H1 H2 G2 F2 → F2 | 26★† | 12 Salt, 10 Sulfur, 3 Threes | 8★★★ | 10★★★ / 11★★★ |
| 029 | 10★★★ | 12★★★ | 16★★★ | B1 → A3 E3 E6 A6 A3 | 27★† | 1 Three | 10★★★ | 20★★ / 27★† |
| 030 | 4★★★ | 9★★★ | 10★★★ | C3 C2 → E3 E4 | 24★† | 9 Salt, 3 Sulfur, 3 Twos | 4★★★ | 14★★★ / 7★★★ |
| 031 | 9★★★ | 11★★★ | 9★★★ | C5 D5 E5 E4 F4 → F4 | 31★† | 3 Salt, 2 Fours | 9★★★ | 11★★★ / 9★★★ |
| 032 | 7★★★ | 11★★★ | 7★★★ | F5 F6 → A5 F5 F7 A7 A5 | 30★† | 8 Salt, 7 Sulfur, 3 Twos, 3 walls | 11★★★ | 11★★★ / 13★★★ |
| 033 | 9★★★ | 15★★★ | 9★★★ | B7 A7 A6 → E4 D4 | 27★† | 4 Salt, 7 Sulfur, 2 Twos, 3 Threes | 9★★★ | 10★★★ / 10★★★ |
| 034 | 7★★★ | 8★★★ | 7★★★ | H1 G1 F1 F2 G2 → E1 H1 H3 E3 E1 | 26★† | 1 Four | 7★★★ | 14★★★ / 24★ |
| 035 | 8★★★ | 8★★★ | 8★★★ | E6 E5 F5 F4 → C4 | 21★† | 8 Salt, 7 Sulfur, 3 Threes, 3 walls | 8★★★ | 9★★★ / 10★★★ |
| 036 | 6★★★ | 11★★★ | 6★★★ | B4 E4 E7 B7 B4 → A4 E4 E5 A5 A4 | 33★† | 6 Salt, 6 Sulfur, 3 Threes, 2 walls | 6★★★ | 16★★★ / 14★★★ |
| 037 | 8★★★ | 13★★★ | 8★★★ | A4 A5 B5 B6 → A1 B1 B2 | 28★† | 1 Sulfur, 2 Threes | 8★★★ | 10★★★ / 10★★★ |
| 038 | 8★★★ | 8★★★ | 8★★★ | G1 H1 → G1 H1 H7 G7 G1 | 29★† | 1 Sulfur | 8★★★ | 7★★★ / 8★★★ |
| 039 | 8★★★ | 12★★★ | 8★★★ | C4 → D1 E1 E6 D6 D1 | 27★† | 1 Two | 8★★★ | 11★★★ / 9★★★ |
| 040 | 6★★★ | 11★★★ | 6★★★ | A4 A3 A2 B2 → A2 D2 D6 A6 A2 | 32★† | 4 Salt, 7 Sulfur | 6★★★ | 11★★★ / 6★★★ |
| 041 | 8★★★ | 9★★★ | 8★★★ | A4 A3 A2 B2 → A2 D2 D5 A5 A2 | 29★† | 9 Salt, 8 Sulfur | 8★★★ | 9★★★ / 24★ |
| 042 | 11★★★ | 13★★★ | 13★★★ | E3 E2 D2 → B4 | 26★† | 1 Three | 11★★★ | 20★★ / 14★★★ |
| 043 | 10★★★ | 12★★★ | 13★★★ | D6 E6 F6 G6 H6 → H6 | 32★† | 1 Four | 10★★★ | 29★ / 21★★★ |
| 044 | 11★★★ | 13★★★ | 11★★★ | D5 D4 D3 E3 → E3 | 32★† | 10 Salt, 4 Sulfur, 3 Threes, 1 wall | 11★★★ | 16★★★ / 14★★★ |
| 045 | 6★★★ | 7★★★ | 13★★★ | E4 → A4 E4 E7 A7 A4 | 28★† | 1 wall | 6★★★ | 13★★★ / 6★★★ |
| 046 | 7★★★ | 19★★ | 7★★★ | E2 → G4 A4 A2 G2 G4 | 24★† | 13 Salt, 10 Sulfur, 3 Twos | 7★★★ | 10★★★ / 24★ |
| 047 | 8★★★ | 10★★★ | 10★★★ | A3 B3 B4 → B4 | 27★† | 5 Salt | 8★★★ | 10★★★ / 8★★★ |
| 048 | 8★★★ | 10★★★ | 8★★★ | D2 D1 C1 C2 B2 → C2 | 32★† | 1 Four | 8★★★ | 29★ / 25★★ |
| 049 | 6★★★ | 7★★★ | 7★★★ | A4 A5 A6 A7 → A7 | 15★† | 1 wall | 6★★★ | 7★★★ / 6★★★ |
| 050 | 10★★★ | 8★★★ | 8★★★ | E5 → C4 E6 C8 A6 C4 | 34★† | 1 Four | 8★★★ | 8★★★ / 7★★★ |

On 025, Salt remained unfinished in 134 of 256 learner holdout attempts, compared with 32 for Sulfur and six for Twos. Reducing Salt from ten to nine kept the four guided turns and 23 free turns. Across two sets of 256 simulated attempts per profile, average clears rose from 388 to 402 and learner clears from 213 to 244. The revised last-move route collects the ninth Salt with the A4–D5 rectangle. All seven free reference turns have winning alternatives. Swapping F1 G1 and the B1–D6 rectangle gives 15- and 16-move clears. A focused Scenic replay on an iPhone 17e simulator (iOS 27.0) verified the preview, Sulfur guide, counters, 11-move win and return to the path. The compact Duo layout allows the subtitle to wrap and failed the single-line check before play. [Calibration baseline](../../test/element_calibration_baseline.json) · [Replay checks](../../test/element_campaign_test.dart)

### Power choices

| Level | Trump | Used | Saved | First free firing or repeated card |
|---|---|---:|---:|---|
| 029 | Fool | 11★★★ | 10★★★ | B7 on move 8 |
| 040 | Fool | 11★★★ | 6★★★ | F2 on move 7 |
| 044 | Fool | 18★★★ | 11★★★ | D7 on move 15 |
| 046 | Magician | 7★★★ or 19★★ | 8★★★ | E2 on move 3 or E5 on move 12 |
| 047 | Magician | 8★★★ | 8★★★ | D1 on move 4 |
| 048 | Magician | 9★★★ | 8★★★ | G5 on move 6 |
| 049 | Magician | 11★★ | 6★★★ | C2 on move 3 |
| 050 | Magician | 8★★★ | 9★★★ | D1 on move 3 |

On 046 the comparison starts after the required Transmute. On 049 the recorded loss clears all other goals and leaves both studs on E5 intact.

With the stamp at B2, average players cleared 367 of 512 simulated deals at 28 moves (71.7%). At 29 moves they cleared 198 of 256 and 196 of 256 (77.0% combined), closer to the Normal target. Learners cleared 131 and 134 of 256 at the revised limit. The [reviewed baseline](../../test/element_calibration_baseline.json) uses that limit. The alternate openings, two goal orders and recovery still clear with an empty reserve.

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

On 025, the final-move replay spends four turns on the Sulfur lesson and 24 on player choices, earning three stars. On 046, the final-move replay spends one turn on the Magician lesson and 27 on player choices, earning two stars. The touch replay checks the ratings on the result screen and after returning to the path.

In 049 both seven-move clears break the two walls in one move. The nine-move recovery breaks C3 on move one and E5 on move six. The saved loss meets both element quotas and fires both required ranks, leaving E5 standing after move fourteen. On an iPhone 17 simulator (iOS 27.0), the opening Two split two of C3’s three studs. Firing the opening Three crumbled C3 and a Cup fell into its place. The nine-move recovery counted down from two walls to zero in Scenic and Minimal.

The free-play reprises include the diamond around a Three at the tram depot (026), a four-Wand fill and immediate tap in the apothecaries’ arcade (027), the three-segment explosive trace on Switchback Street (037), a three-Wand fill and tap in the type foundry (041), and the four-Wand fill and tap in the courtyard (043). Other recorded openings put a numbered card inside a rectangle in the washhouse (028), reading room (030) and engravers’ arcade (033).

Saved routes clear with the Fool spent or saved in 28 or 20 moves on 029, 24 or 21 on 040, and 23 or 17 on 044. In the printshop (046), firing the returning Magician at E6 on move 11 or E4 on move 4 leads to clears in 24 or 22 moves. Saving her clears in 20. The corresponding counts for using a ball from the Magician or saving her are 17 or 19 on 047, 23 or 23 on 048, 9 or 12 on 049, and 17 or 16 on 050. [Free-play reprise checks](../../test/magician_campaign_test.dart)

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
