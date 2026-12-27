# VIII · Justice · 181–200

A light coin leads Justice from the toll bridge to the mint and the tribunal. [Schedule](../campaign.md#playable-justice-schedule) · [Ink](../mechanics.md#playable-river-crossing) · [Ten, Equalize and the magpie](../mechanics.md#playable-justice)

## Authored deals

The [catalog](../../assets/puzzles/elements.json) defines the quotas and supply. Only the first tap at 182 is compulsory. The opening demonstrations at 186 and 191 are optional.

| Level and errand | Role | Goals | Opening trump | Decision and payoff |
|---|---|---|---|---|
| 181 · A Shiny Find. Bring the witness home. | Magpie debut | Magpie, Salt, Coins | — | Take the diagonal Coin route from B3 towards G4 or contain the Ink before setting out. |
| 182 · The Toll Bridge. Collect the toll in gold nuggets. | Gold debut | Nuggets, Sulfur, Cups | — | Tap the Five at D4. Trace E3–E4–F4 after the fall or clear Cups first. |
| 183 · The Ledger. Check the keeper’s figures. | Practice | Silver, Coins | Empress, Fool | The Gold at C1 can split into nuggets beside the Silver. Decide whether to grow a card before firing. |
| 184 · Light Change. Find the lighter coins. | Practice | Sulfur, Coins | Fool, Magician | D4–G4–G6–D6–D4 scores 13 Coins. C2–C3 opens a lane. Slide H4 → G5. |
| 185 · The Last Ferry. Trace the suspect cargo. | Hard | Salt, Coins | Chariot | E2–F3–E4–D3–E2 scores 2 Salt, 12 Coins. C6–C5 opens a lane. |
| 186 · The Assay Office. Test a sample from each bag. | Ten debut | Salt, Sulfur, Nuggets | — | Fire F4 to break two ingots and arm the Five at B4. Its blast collects three nuggets. E5 offers a diagonal opening. |
| 187 · Touchstone. Compare the streaks of gold. | Practice | Fives, Coins | Empress | C2–D2–E2–F2–G2–G3 builds a card. Tap F3 next to break the Shield at F5 from above. F1–G1–G2–F2–F1 scores 1 Five, 4 Coins. Slide E4 → D5, Wand stamp A6. |
| 188 · A Glint of Brass. Follow the glimmer of brass. | Reprise | Magpie, Threes, Cups | Magician | Fly G3–G4–F3–E3 for an early arrival or clear Cups first to delay the escape. |
| 189 · False Bottom. Open the hidden compartment. | Practice | Copper, Cups | Lovers, Pope | A4–B4 opens a lane. G6–B6 scores 1 Copper, 2 Cups. Press G2, cracked blank G4, slide H4 → G5. |
| 190 · The Report. Send the results to the mint. | Hard | Copper, Cups | Popess, Chariot | B2 scores 2 Copper. F3–E3 scores 1 Cup. |
| 191 · The Royal Mint. Set the scales in balance. | Equalize debut | Salt, Sulfur, Cups | Justice | E4 uses Equalize. F2–G2–G5–F5–F2 scores 8 Salt, 5 Sulfur, 7 Cups. |
| 192 · The Crucible. Separate the precious metal. | Equalize reprise | Twos, Swords | Justice, Pope | B3–F3–F5–B5–B3 scores 14 Swords. G7–H7–H6 scores 2 Swords. Leave room below the Shield at F2 for a shot from F3. Cup stamp B4. |
| 193 · The Rolling Mill. Roll the gold into sheets. | Practice | Salt, Coins | Chariot | B4 scores 2 Salt. G1–H1 scores 2 Coins. Slide F4 → E5. |
| 194 · The Missing Die. Find the missing die. | Reprise | Magpie, Lead, Copper, Wands | Magician, Chariot | Fly from B3 to E4 over Coins. Use Advance to drop Lead or clear the lanes by tracing. |
| 195 · The First Strike. Stamp an honest coin. | Practice | Sulfur, Swords | Magician, Popess | F3 scores 2 Swords. G5–H5–H4 scores 3 Swords. Slide D3 → C4. |
| 196 · The Tribunal. Call the keeper to the stand. | Reprise | Copper, Salt, Swords | Fool | F3 renews the board. F4–F5 scores 1 Copper, 1 Salt. |
| 197 · Two Accounts. Compare the testimonies. | Practice | Threes, Sulfur, Nuggets | Justice | Tap Justice at F2 to raise G1 from Seven to Eight. Its hit on G2 yields four nuggets. Follow with C6–C5–B5 and tap G2 to break the Shield at G3. Saving Justice keeps the Three at B4. |
| 198 · The Last Witness. Bring back our little witness. | Reprise | Magpie, Sixes, Cups | Popess, Justice | Open with G3–H2–H3–G4–F4–E4–E5–D5. Reach D5 from G3 while working on the counters. |
| 199 · Restitution. Return the missing gold. | Hard | Fours, Cups | Emperor, Magician | Close the Wands diamond from C2 to reach both metals, or open with the Wands rectangle from C4. Reach the Shield at H2 from below. |
| 200 · The Seal. Restore the keeper’s seal. | Finale | Copper, Salt, Coins | Popess | B2–C2–C3–B3–B2 clears a rectangle. A5 sweeps a line. Slide H5 → G6. |

## Replay checks

[Saved routes](../../test/element_replays.dart) give paid moves on the base board. The reference clear meets par. The loss column shows what remains at the limit. Companion routes use the [live deal](../../test/companion_replays.dart). The [order check](../../test/element_move_orders_test.dart) counts free turns with a winning alternative and gives one pair of strokes playable in either order. [First and holdout wins](README.md#playable-campaign-calibration) use 256 simulated players each on the live deal.

| Level | Base limit / par | Clear / alternate / recovery | Last turn | No free diamond | Short on loss | Live limit | Companion wins in moves | Free turns · swap turn and strokes | First / holdout wins |
|---|---|---|---|---|---|---|---|---|---|
| 181 | 34 / 22 | 2 / 34 / 33 | 34 | 19 | 3 Salt | 36 | 4 / 22 / 36 | 4 · 1 · F4 ↔ B3 C3 | 215 / 199 |
| 182 | 28 / 18 | 7 / 5 / 7 | — | 6 | 3 Nuggets, 5 Sulfur | 28 | — | 6 · 2 · B5 D5 D6 B6 B5 ↔ G4 | 256 / 256 |
| 183 | 27 / 18 | 12 / 20 / 24 | 27 | 20 | 3 Coins | 27 | — | 12 · 1 · G1 G2 H2 ↔ C7 C6 | 213 / 210 |
| 184 | 24 / 16 | 13 / 16 / 13 | — | 15 | 7 Sulfur, 14 Coins | 24 | — | 13 · 1 · D4 E4 E5 ↔ G6 F6 | 201 / 195 |
| 185 | 24 / 16 | 7 / 7 / 7 | — | 17 | 3 Salt | 24 | — | 7 · 1 · E5 E4 ↔ F3 G3 | 124 / 115 |
| 186 | 26 / 17 | 4 / 13 / 12 | — | 4 | 7 Salt, 4 Sulfur, 4 nuggets | 26 | — | 4 · 2 · B6 A6 ↔ F1 G1 | 201 / 191 |
| 187 | 36 / 24 | 14 / 14 / 9 | — | 14 | 3 Fives | 36 | — | 14 · 1 · H6 ↔ F3 | 197 / 193 |
| 188 | 34 / 22 | 9 / 10 / 9 | — | 9 | 5 Threes | 33 | 15 / 16 / 16 | 15 · 1 · C5 C4 ↔ H2 H3 | 206 / 215 |
| 189 | 24 / 16 | 16 / 19 / 18 | 24 | 24 | 4 Copper, 13 Cups | 24 | — | 18 · 1 · E2 F2 F4 E4 E2 ↔ A7 | 204 / 206 |
| 190 | 22 / 14 | 14 / 21 / 21 | 22 | 14 | 4 Copper, 15 Cups | 22 | — | 21 · 3 · B4 ↔ G5 G6 | 134 / 137 |
| 191 | 26 / 17 | 7 / 6 / 7 | — | 8 | 8 Salt, 9 Sulfur, 7 Cups | 26 | — | 7 · 1 · E5 ↔ B7 B6 B5 | 200 / 189 |
| 192 | 24 / 16 | 15 / 17 / 19 | — | 17 | 5 Twos, 6 Swords | 24 | — | 15 · 1 · C3 ↔ F4 F5 G5 | 199 / 201 |
| 193 | 29 / 19 | 10 / 12 / 17 | — | 20 | 4 Salt, 23 Coins | 29 | — | 10 · 1 · G1 H1 ↔ B4 | 206 / 194 |
| 194 | 34 / 22 | 17 / 13 / 17 | — | 13 | 3 Lead, 4 Copper | 28 | 18 / 17 / 12 | 18 · 1 · F7 G7 ↔ H3 | 208 / 221 |
| 195 | 24 / 16 | 11 / 18 / 11 | — | 18 | 6 Sulfur, 11 Swords | 24 | — | 11 · 1 · G5 H5 H4 ↔ B3 A3 | 210 / 216 |
| 196 | 35 / 23 | 16 / 16 / 16 | — | 18 | 5 Copper, 5 Salt, 5 Swords | 35 | — | 16 · 1 · F5 F4 ↔ A2 B2 | 203 / 200 |
| 197 | 24 / 16 | 13 / 12 / 13 | — | 13 | 4 Threes, 6 Sulfur, 4 nuggets | 24 | — | 13 · 2 · B6 B5 B4 A4 ↔ E5 G5 G7 E7 E5 | 212 / 206 |
| 198 | 34 / 22 | 22 / 29 / 22 | 34 | 28 | 2 Sixes | 36 | 15 / 14 / 27 / 13 | 15 · 1 · A3 B3 B4 ↔ D3 | 202 / 190 |
| 199 | 17 / 11 | 11 / 12 / 14 | 17 | 14 | 5 Fours, 16 Cups | 17 | — | 11 · 2 · F1 E1 D1 C1 ↔ F4 G4 | 124 / 125 |
| 200 | 36 / 24 | 14 / 20 / 22 | — | 14 | 4 Copper, 3 Salt | 36 | — | 14 · 2 · B4 A4 A3 ↔ G5 G6 | 204 / 203 |

The [Shield routes](../../test/chariot_replays.dart) break the Shield on the first move and win in 10 moves at 176 and 29 at 177. On 177 saving the Popess wins in 8 moves. Spending or saving the Magician wins in 6 or 29 moves.

| Deal | Stroke | Break / win |
|---|---|---|
| 187 | F3 | 2 / 14 |
| 192 | F3 | 9 / 21 |
| 197 | G2 | 3 / 12 |
| 199 | B2–F2–F4–B4–B2 | 10 / 16 |

Spending / saving the Fool at 183 wins in 20 / 24 moves and the Empress in 24 / 20. At 187 both Empress routes take 14 moves. At 192 using both Justice and the Pope takes 17 moves and saving both takes 19. At 197 both Justice routes take 13. At 199 the Emperor routes take 12 / 17 and the Magician routes 16 / 12.

## Previous replay evidence

The following checks and device results describe earlier versions of the deals.

The [saved strokes](../../test/justice_replays.dart) give the complete paths. The [campaign tests](../../test/element_campaign_test.dart) check paid moves on the base deal with companions disabled. The reference clear earns three stars. Alternate and recovery routes win, and the loss exhausts the budget. A recovery passes up available progress and can also serve as the reference clear. The [magpie replays](../../test/companion_test.dart) list winning costs in file order with the companion active. The magpie limit is 36 moves (par 24) on 182 and 198, 33 moves (par 22) on 188 and 29 moves (par 19) on 194. The [move-order tests](../../test/element_move_orders_test.dart) check alternatives separately.

Winning moves with the opening trump spent / saved are 181 (5 / 5), 185 (18 / 16), 187 (3 / 14), 191 (11 / 7), 192 (18 / 21), 193 (3 / 3), 195 (20 / 19), 196 (10 / 10), 197 (12 / 10), 200 (11 / 20).

The last column gives first and holdout wins from two cohorts of 256 simulated players with companions enabled. These rates describe the [blind simulation](README.md#playable-campaign-calibration).

| Deal | Limit | Par | Clear | Alternate | Recovery | Loss | Magpie wins in moves | Simulated wins |
|---|---:|---:|---:|---:|---:|---:|---|---|
| 181 | 28 | 18 | 5 | 5 | 5 | 28 | — | 256 + 256 (100.00%) |
| 182 | 34 | 22 | 6 | 6 | 6 | 34 | 4 / 6 / 7 / 8 | 205 + 212 (81.45%) |
| 183 | 29 | 19 | 11 | 11 | 11 | 29 | — | 202 + 208 (80.08%) |
| 184 | 24 | 16 | 13 | 16 | 13 | 24 | — | 210 + 205 (81.05%) |
| 185 | 24 | 16 | 7 | 7 | 7 | 24 | — | 110 + 122 (45.31%) |
| 186 | 24 | 16 | 4 | 7 | 7 | 24 | — | 215 + 212 (83.40%) |
| 187 | 36 | 24 | 11 | 33 | 11 | 36 | — | 198 + 199 (77.54%) |
| 188 | 34 | 22 | 9 | 10 | 9 | 34 | 15 / 16 / 16 | 212 + 213 (83.01%) |
| 189 | 24 | 16 | 16 | 19 | 20 | 24 | — | 204 + 207 (80.27%) |
| 190 | 22 | 14 | 14 | 21 | 21 | 22 | — | 128 + 138 (51.95%) |
| 191 | 24 | 16 | 9 | 10 | 7 | 24 | — | 203 + 200 (78.71%) |
| 192 | 24 | 16 | 15 | 14 | 17 | 24 | — | 189 + 210 (77.93%) |
| 193 | 29 | 19 | 10 | 19 | 19 | 29 | — | 202 + 204 (79.30%) |
| 194 | 34 | 22 | 18 | 13 | 18 | 34 | 18 / 17 / 12 | 197 + 203 (78.13%) |
| 195 | 24 | 16 | 13 | 18 | 13 | 24 | — | 210 + 213 (82.62%) |
| 196 | 28 | 18 | 13 | 14 | 13 | 28 | — | 215 + 200 (81.05%) |
| 197 | 24 | 16 | 10 | 12 | 10 | 24 | — | 203 + 212 (81.05%) |
| 198 | 34 | 22 | 22 | 29 | 22 | 34 | 15 / 14 / 27 / 13 | 204 + 191 (77.15%) |
| 199 | 16 | 10 | 10 | 14 | 14 | 16 | — | 125 + 114 (46.68%) |
| 200 | 28 | 18 | 15 | 21 | 21 | 28 | — | 214 + 206 (82.03%) |

## App checks

These results predate the [shared hit rule](README.md#playable-campaign-calibration).

With Gold enabled, the English engraved deck passed the [touch replay](../../test/element_touch_replay.dart) for 181–200 on the Tarot Duo Tests simulator running iOS 27.1 and [146–200](../../integration_test/justice_campaign_test.dart) on the shared Android API 37 tablet emulator. Both runs checked the launch, held preview, gestures, counters and win return for each deal. The 393 × 852 widget replay checked cascade frames on 181–182. The [Gold rules tests](../../test/justice_test.dart) cover rank thresholds, simultaneous breaks, delayed collection, Equalize and earlier saves. No physical device was used for this pass.

Before the rotation changes the [touch replay](../../integration_test/justice_campaign_test.dart) cleared 146–200 on the iPad simulator and Android emulator with the engraved deck and reduced motion. It exercised the launch previews, board gestures, progress and path returns. With the updated rotation the iPad replay cleared 146–200, then retested 146–148 and 178–183 after the Salt and foal adjustments. The [widget replay](../../test/justice_widget_test.dart) checked cascade frames at 393 × 852 logical pixels. These checks used English. The other localizations and card editions were not replayed on devices.
