# VIII · Justice · 181–200

A light coin leads Justice from the toll bridge to the mint and the tribunal. [Schedule](../campaign.md#playable-justice-schedule) · [Ink](../mechanics.md#playable-river-crossing) · [Ten, Equalize and the magpie](../mechanics.md#playable-justice)

## Authored deals

The [catalog](../../assets/puzzles/elements.json) defines the quotas and supply. Only the first tap at 181 is compulsory. The opening demonstrations at 186 and 191 are optional.

| Level and errand | Role | Goals | Opening trump | Decision and payoff |
|---|---|---|---|---|
| 181 · The Toll Bridge. Collect the toll in gold nuggets. | Gold debut | Nuggets, Sulfur, Cups | Magician | Tap the Five at D4. Trace E3–E4–F4 after the fall or clear Cups first. |
| 182 · A Shiny Find. Bring the witness home. | Magpie debut | Magpie, Salt, Nuggets, Coins | — | Fly B3–C2–D3–E4–F5–G4 or fire F4 at the ingot on D4 before moving the bird. |
| 183 · The Ledger. Check the keeper’s figures. | Practice | Silver, Coins | Empress, Fool | G2–H2–H5–G5–G2 scores 1 Silver, 10 Coins. A6–A5 opens a lane. Cracked blank A2, Wand stamp B6. |
| 184 · Light Change. Find the lighter coins. | Practice | Sulfur, Coins | Fool, Magician | D4–G4–G6–D6–D4 scores 13 Coins. C2–C3 opens a lane. Slide H4 → G5. |
| 185 · The Last Ferry. Trace the suspect cargo. | Hard | Salt, Coins | Chariot | E2–F3–E4–D3–E2 scores 2 Salt, 12 Coins. C6–C5 opens a lane. |
| 186 · The Assay Office. Test a sample from each bag. | Ten debut | Salt, Sulfur, Nuggets | — | Fire F4 to break two ingots and arm the Five at B4. Its blast collects three nuggets. E5 offers a diagonal opening. |
| 187 · Touchstone. Compare the streaks of gold. | Practice | Fives, Coins | Empress | C2–D2–E2–F2–G2–G3 builds a card. F1–G1–G2–F2–F1 scores 1 Five, 4 Coins. Slide E4 → D5, Wand stamp A6. |
| 188 · A Glint of Brass. Follow the glimmer of brass. | Reprise | Magpie, Threes, Cups | Magician | Fly G3–G4–F3–E3 for an early arrival or clear Cups first to delay the escape. |
| 189 · False Bottom. Open the hidden compartment. | Practice | Copper, Cups | Lovers, Pope | A4–B4 opens a lane. G6–B6 scores 1 Copper, 2 Cups. Press G2, cracked blank G4, slide H4 → G5. |
| 190 · The Report. Send the results to the mint. | Hard | Copper, Cups | Popess, Chariot | B2 scores 2 Copper. F3–E3 scores 1 Cup. |
| 191 · The Royal Mint. Set the scales in balance. | Equalize debut | Salt, Sulfur, Cups | Justice | E4 uses Equalize. F2–G2–G5–F5–F2 scores 8 Salt, 5 Sulfur, 7 Cups. |
| 192 · The Crucible. Separate the precious metal. | Equalize reprise | Twos, Swords | Justice, Pope | B3–F3–F5–B5–B3 scores 14 Swords. G7–H7–H6 scores 2 Swords. Cup stamp B4. |
| 193 · The Rolling Mill. Roll the gold into sheets. | Practice | Salt, Coins | Chariot | B4 scores 2 Salt. G1–H1 scores 2 Coins. Slide F4 → E5. |
| 194 · The Missing Die. Find the missing die. | Reprise | Magpie, Lead, Copper, Wands | Magician, Chariot | Fly from B3 to E4 over Coins. Use Advance to drop Lead or clear the lanes by tracing. |
| 195 · The First Strike. Stamp an honest coin. | Practice | Sulfur, Swords | Magician, Popess | F3 scores 2 Swords. G5–H5–H4 scores 3 Swords. Slide D3 → C4. |
| 196 · The Tribunal. Call the keeper to the stand. | Reprise | Copper, Salt, Swords | Fool | F3 renews the board. F4–F5 scores 1 Copper, 1 Salt. |
| 197 · Two Accounts. Compare the testimonies. | Practice | Threes, Sulfur, Nuggets | Justice | Tap Justice at F2 to raise G1 from Seven to Eight. Its hit on G2 yields four nuggets. Saving Justice keeps the Three at B4. |
| 198 · The Last Witness. Bring back our little witness. | Reprise | Magpie, Sixes, Cups | Popess, Justice | Open with G3–H2–H3–G4–F4–E4–E5–D5. Reach D5 from G3 while working on the counters. |
| 199 · Restitution. Return the missing gold. | Hard | Fours, Cups | Emperor, Magician | C4–E4–E6–C6–C4 scores 2 Fours, 5 Cups. E1–E2 opens a lane. |
| 200 · The Seal. Restore the keeper’s seal. | Finale | Copper, Salt, Coins | Popess | B2–C2–C3–B3–B2 clears a rectangle. A5 sweeps a line. Slide H5 → G6. |

## Replay checks

The [saved strokes](../../test/justice_replays.dart) give the complete paths. The [campaign tests](../../test/element_campaign_test.dart) check paid moves on the base deal with companions disabled. The reference clear earns three stars. Alternate and recovery routes win, and the loss exhausts the budget. A recovery passes up available progress and can also serve as the reference clear. The [magpie replays](../../test/companion_test.dart) list winning costs in file order with the companion active. The magpie limit is 36 moves (par 24) on 182 and 198, 33 moves (par 22) on 188 and 29 moves (par 19) on 194. The [move-order tests](../../test/element_move_orders_test.dart) check alternatives separately.

Winning moves with the opening trump spent / saved are 181 (5 / 5), 185 (18 / 16), 187 (3 / 14), 191 (11 / 7), 192 (18 / 21), 193 (3 / 3), 195 (20 / 19), 196 (10 / 10), 197 (12 / 10), 200 (11 / 20).

The last column gives first and holdout wins from two cohorts of 256 simulated players with companions enabled. These rates describe the [blind simulation](README.md#playable-campaign-calibration).

| Deal | Limit | Par | Clear | Alternate | Recovery | Loss | Magpie wins in moves | Simulated wins |
|---|---:|---:|---:|---:|---:|---:|---|---|
| 181 | 28 | 18 | 5 | 5 | 5 | 28 | — | 256 + 256 (100.00%) |
| 182 | 34 | 22 | 5 | 5 | 5 | 34 | 6 / 8 / 34 | 212 + 210 (82.42%) |
| 183 | 29 | 19 | 11 | 11 | 11 | 29 | — | 200 + 206 (79.30%) |
| 184 | 24 | 16 | 14 | 16 | 14 | 24 | — | 215 + 219 (84.77%) |
| 185 | 24 | 16 | 7 | 7 | 7 | 24 | — | 116 + 123 (46.68%) |
| 186 | 24 | 16 | 5 | 6 | 5 | 24 | — | 189 + 215 (78.91%) |
| 187 | 36 | 24 | 11 | 33 | 11 | 36 | — | 201 + 194 (77.15%) |
| 188 | 34 | 22 | 9 | 10 | 9 | 34 | 15 / 16 / 16 | 211 + 212 (82.62%) |
| 189 | 24 | 16 | 16 | 19 | 20 | 24 | — | 205 + 207 (80.47%) |
| 190 | 22 | 14 | 14 | 21 | 21 | 22 | — | 122 + 129 (49.02%) |
| 191 | 24 | 16 | 14 | 10 | 10 | 24 | — | 222 + 209 (84.18%) |
| 192 | 24 | 16 | 15 | 14 | 17 | 24 | — | 189 + 208 (77.54%) |
| 193 | 29 | 19 | 10 | 19 | 19 | 29 | — | 205 + 210 (81.05%) |
| 194 | 34 | 22 | 18 | 13 | 18 | 34 | 18 / 17 / 12 | 197 + 202 (77.93%) |
| 195 | 24 | 16 | 13 | 18 | 13 | 24 | — | 210 + 212 (82.42%) |
| 196 | 28 | 18 | 13 | 14 | 13 | 28 | — | 213 + 200 (80.66%) |
| 197 | 24 | 16 | 10 | 12 | 10 | 24 | — | 203 + 215 (81.64%) |
| 198 | 34 | 22 | 22 | 29 | 22 | 34 | 15 / 14 / 27 / 13 | 203 + 189 (76.56%) |
| 199 | 16 | 10 | 10 | 14 | 14 | 16 | — | 124 + 108 (45.31%) |
| 200 | 28 | 18 | 15 | 21 | 21 | 28 | — | 215 + 206 (82.23%) |

## App checks

With Gold enabled, the English engraved deck passed the [touch replay](../../test/element_touch_replay.dart) for 181–200 on the Tarot Duo Tests simulator running iOS 27.1 and [146–200](../../integration_test/justice_campaign_test.dart) on the shared Android API 37 tablet emulator. Both runs checked the launch, held preview, gestures, counters and win return for each deal. The 393 × 852 widget replay checked cascade frames on 181–182. The [Gold rules tests](../../test/justice_test.dart) cover rank thresholds, simultaneous breaks, delayed collection, Equalize and earlier saves. No physical device was used for this pass.

Before the rotation changes the [touch replay](../../integration_test/justice_campaign_test.dart) cleared 146–200 on the iPad simulator and Android emulator with the engraved deck and reduced motion. It exercised the launch previews, board gestures, progress and path returns. With the updated rotation the iPad replay cleared 146–200, then retested 146–148 and 178–183 after the Salt and foal adjustments. The [widget replay](../../test/justice_widget_test.dart) checked cascade frames at 393 × 852 logical pixels. These checks used English. The other localizations and card editions were not replayed on devices.
