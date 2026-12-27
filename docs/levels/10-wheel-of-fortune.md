# X · Wheel of Fortune · 221–240

The sun comes up over a busy harbour. The hands of its astronomical clock have stopped. The traveller follows a palm squirrel to the tower and helps the clockmaker set the harbour back on time.

## Authored deals

The [mechanic plan](mechanic-plan.csv) includes both opening pieces and scheduled supplies. See the [catalog](../../assets/puzzles/elements.json) for layouts and quotas. Four journeys use the [straight-line escort rule](../mechanics.md#wheel-of-fortune-design). All guided openings are optional.

| Level and errand | Role | Goals | Opening trump | Decision and payoff |
|---|---|---|---|---|
| 221 · The Nest. Follow the squirrel up the quay. | Squirrel debut | Squirrel, Sulfur, Coins | — | Step east from B5 to C5 towards the nest or go down to B6 and work around the cracked blank. |
| 222 · White Sparks. Clear the signal mast. | Antimony debut | Antimony, Cups | — | Fire D6 through the Five for five Cups. The E3–F3–F6–E6 rectangle takes eleven Cups first and leaves both crystals in play. |
| 223 · Rigging. Free the tangled ropes. | Practice | Salt, Sulfur, Antimony | — | F5–G5 collects Salt and Sulfur. Firing E6 immediately hits a tooth. After the pair, the gap at E3 faces down and the shot breaks the cogwheel. |
| 224 · The Ferryman. Bring the tools ashore. | Combination | Lead, Wands | — | The Nine at C4 scores five Wands under the cargo. Clear the pair at F2–E2 to change the right side before firing. |
| 225 · High Tide. Reach the tower steps. | Hard | Tin, Sulfur, Fives | — | The Six at F3 starts a chain for four Sulfur and five Tin. After C3–D3 and B5, trace across row four to the blank at D6. The Ten at E4 opens a different fill. |
| 226 · The Brass Guard. Open the workshop shutters. | Practice | Salt, Antimony, Swords | — | Fire E7 under the press to collect five Swords, a grain and three crystals. Clear C4–B4 to change the fall first. |
| 227 · Rivets. Unbolt the old plates. | Combination | Phosphorus, Antimony, Coins | — | Trace E2–D2–D1 for three Coins or fire G4 first. A shot from D5 breaks the cogwheel at D4 while its gap faces down. |
| 228 · The Rafters. Find the squirrel’s way in. | Squirrel | Squirrel, Copper, Sulfur, Salt | — | D5–D4 collects Copper and Salt beside the animal’s route. Move the squirrel to C5 first to shift the next fall. |
| 229 · The Bellows. Stoke the little forge. | Combination | Copper, Wands | — | Either the Nine at D6 or the Eight at E4 takes two Wands and one Copper. They leave different lanes open beside the Iron. |
| 230 · The Counterweight. Balance the weights. | Hard | Lead, Sulfur, Swords | — | E5 delivers an ingot with four Swords and one Sulfur. The pair at A3–A4 instead leaves the Six in place for a later drop. |
| 231 · The Clockmaker. Turn the mechanism. | Revolution debut | Salt, Antimony, Wands | Wheel of Fortune | Turn clockwise at B2. Antimony drops into D5 directly below the exposed back of the shield at D4. Tap it to break the shield. Trace C5–C4 to save the turn. |
| 232 · The Winding Key. Free the winding key. | Practice | Tin, Silver, Wands | Wheel of Fortune | Fire F5 for Tin and two Wands or turn the board at D4 to move the Silver and the stamp into different lanes. |
| 233 · Pendulum. Set the pendulum swinging. | Combination | Sulfur, Salt, Coins | — | C3 takes a grain and a Coin. B3–B4 takes two Coins and keeps the Nine available. |
| 234 · The Hollow Shaft. Guide the squirrel past the gears. | Squirrel | Squirrel, Lead, Copper, Swords | — | Lead the squirrel along B3–C3–D3, lift and trace down towards the nest. Start at F6–F5 instead to change the board before crossing the delivery lanes. |
| 235 · The Escapement. Release the spring. | Extra Hard | Sulfur, Coins | — | B4–B3–C3 fires the cracked blank for five Coins and one Sulfur. Enter from B2 for the same immediate return with a different fall. A longer line can cost the remaining powder. |
| 236 · The Missing Tooth. Align the first gear. | Rank practice | Salt, Antimony, Sixes | — | The B2–G2–G5–B5 rectangle collects the opening quotas of Salt and Antimony in a cascade. D2–E2 instead sets up C6 and C3 before the long fill to C2. |
| 237 · The Moon Disc. Set the phase of the moon. | Combination | Sulfur, Antimony, Coins | — | Fire D7 for a Coin, Sulfur and Antimony. F2–F1 keeps the shot available and changes the fall beside the stamp. |
| 238 · The Zodiac. Follow the squirrel across the stars. | Squirrel | Squirrel, Copper, Salt, Cups | — | Escort the squirrel from B3 to C3 or fire F3 to collect four Cups and a grain before starting the crossing. |
| 239 · The Sun Hand. Align the golden pointer. | Twist | Phosphorus, Cups | Wheel of Fortune | Collect three Cups from G6 via G5 to H5. Turn at B4 instead to move the cogwheel and change its opening before attacking. |
| 240 · The First Chime. Restart the harbour clock. | Encounter | Lead, Sulfur, Coins | Wheel of Fortune | Turn at D4 to bring the ingots into one lane. The C4–E4–E6–C6 rectangle collects seven Coins and one Sulfur while keeping the three lanes separate. |

## Replay checks

The [chapter replay](../../integration_test/wheel_campaign_test.dart) covers 221–240. The [directional replay](../../integration_test/directional_obstacles_test.dart) cleared the revised deals on an iPhone simulator and an Android tablet emulator. The [phone widget checks](../../test/wheel_widget_test.dart) also cover English, Brazilian Portuguese and Spanish, dismissal of the direction chooser and both turns.

The [saved routes](../../test/wheel_replays.dart) use the authored supply. Each base clear earns three stars. Alternate clears, recoveries after a lower-scoring choice and losses at the limit use the same opening. The [base tests](../../test/element_campaign_test.dart) include a clear without a free diamond on each Normal deal. The [squirrel checks](../../test/companion_test.dart) exercise the live objectives, resume, failed escorts and a win after an escape. The first squirrel clear on each board earns three stars.

The [move-order audit](../../test/element_move_orders_test.dart) found a winning alternative at each free decision, a pair of scoring strokes playable in either order and two clears reversing the completion order of two goals. It uses the first squirrel win for 221 and 234, the second for 228 and 238 and the recovery for 236. Other rows use the base clear. The swap column lists the paid turn and strokes.

| Deal | Base clear / alternate / recovery | Short on loss | Live squirrel clears | Free turns | Swap |
|---|---|---|---|---:|---|
| 221 | 7★ / 17★ / 8★ | 6 Sulfur, 8 Coins | 12★ / 14★ / 18 / 23 | 12 | 1 · C3 ↔ G4 |
| 222 | 4★ / 11★ / 4★ | 7 Antimony, 20 Cups | — | 4 | 1 · B6 ↔ F4 |
| 223 | 15★ / 14★ / 18★ | 5 Salt, 9 Sulfur, 5 Antimony | — | 15 | 1 · F5 G5 ↔ B2 |
| 224 | 14★ / 18 / 16★ | 2 Lead, 13 Wands | — | 14 | 1 · B5 B6 ↔ F5 G5 |
| 225 | 7★ / 14 / 14 | 3 Fives | — | 7 | 2 · C3 D3 ↔ A4 B4 |
| 226 | 7★ / 10★ / 12★ | 7 Salt, 1 Antimony | — | 7 | 1 · E7 ↔ B5 B6 |
| 227 | 16★ / 17★ / 20 | 3 Phosphorus, 1 Antimony, 9 Coins | — | 16 | 1 · D1 D2 E2 ↔ B4 |
| 228 | 10★ / 16★ / 13★ | 5 Copper, 8 Sulfur, 6 Salt | 18★ / 22 / 20★ / 19★ | 22 | 9 · B4 B3 ↔ C1 D1 |
| 229 | 9★ / 20 / 20 | 5 Copper, 12 Wands | — | 9 | 2 · D7 C7 ↔ E6 |
| 230 | 8★ / 16 / 15 | 3 Lead, 9 Sulfur, 18 Swords | — | 8 | 1 · B3 ↔ F1 F2 F3 |
| 231 | 17★ / 16★ / 27 | 2 Antimony | — | 17 | 1 · E4 ↔ C6 |
| 232 | 8★ / 12★ / 15★ | 20 Wands | — | 8 | 2 · D3 ↔ G6 |
| 233 | 12★ / 28 / 31 | 2 Salt | — | 12 | 1 · G4 ↔ B3 B4 |
| 234 | 13★ / 22 / 22 | 3 Lead, 3 Swords | 16★ / 22★ / 28 / 21★ | 16 | 2 · C6 C5 C4 ↔ D3 E3 |
| 235 | 8★ / 15† / 6★ | 7 Sulfur, 13 Coins | — | 8 | 1 · D3 ↔ C6 C7 |
| 236 | 3★ / 15★ / 5★ | 8 Salt, 1 Antimony, 3 Sixes | — | 5 | 3 · C3 ↔ H4 |
| 237 | 7★ / 17 / 11★ | 9 Sulfur, 8 Coins | — | 7 | 1 · D7 ↔ G5 |
| 238 | 10★ / 15★ / 5★ | 4 Copper, 2 Salt | 16★ / 22★ / 18★ / 23★ | 22 | 1 · F3 ↔ E5 E6 |
| 239 | 12★ / 12★ / 17★ | 4 Phosphorus, 8 Cups | — | 12 | 6 · E1 ↔ F6 G6 |
| 240 | 6★ / 8★ / 4★ | 3 Lead, 9 Sulfur, 16 Coins | — | 6 | 1 · B5 ↔ G4 G5 |

★ marks a three-star clear. † marks a win on the last paid move. The recorded shortcuts include a five-move clear on 225, a three-move clear on 236 and a four-move recovery on 240. These are observed routes, with no claim of optimality.

The [directional routes](../../test/mechanic_rotation_test.dart) break the obstacle on move 2 at 223, move 14 at 227, move 2 at 231 and move 12 at 239. These routes win in 15, 16, 22 and 16 moves respectively.

### Opening power

The [Wheel checks](../../test/wheel_replays_test.dart) replay both turns and a clear that saves the trump. On 231 the guided clockwise turn brings the crystal beneath the shield. The reverse turn leaves its back facing upwards. The saved route begins with C5–C4. Later turns change which cards share columns with the metals, walls and cargo.

| Level | Clockwise | Counterclockwise | Saved |
|---|---:|---:|---:|
| 231 | 17 | 22 | 16 |
| 232 | 14 | 17 | 8 |
| 239 | 16 | 13 | 12 |
| 240 | 6 | 9 | 9 |

## First attempts

The [campaign audit](README.md#playable-campaign-calibration) uses two groups of 256 simulated average players. The groups retain practice and pace from the first 220 deals. The opening count uses the 128-player choice sample. These are simulated outcomes on the live deals. Human first-attempt rates remain unknown.

| Deal | First / holdout wins | Clear rate | Median paid moves on wins | Wins by stars · 1 / 2 / 3 | Wins in ≤4 moves | Winning openings |
|---|---|---:|---:|---|---:|---:|
| 221 | 197 / 199 | 77.34% | 23 | 304 / 68 / 24 | 0 | 10 |
| 222 | 210 / 207 | 81.45% | 17 | 144 / 93 / 180 | 4 | 11 |
| 223 | 201 / 208 | 79.88% | 19 | 45 / 49 / 315 | 0 | 8 |
| 224 | 220 / 206 | 83.20% | 20 | 196 / 145 / 85 | 0 | 9 |
| 225 | 133 / 145 | 54.30% | 13 | 134 / 59 / 85 | 0 | 10 |
| 226 | 188 / 202 | 76.17% | 16 | 66 / 64 / 260 | 0 | 11 |
| 227 | 194 / 204 | 77.73% | 22 | 282 / 78 / 38 | 0 | 13 |
| 228 | 199 / 208 | 79.49% | 25 | 188 / 121 / 98 | 0 | 10 |
| 229 | 201 / 218 | 81.84% | 21 | 221 / 147 / 51 | 0 | 8 |
| 230 | 115 / 127 | 47.27% | 16 | 159 / 63 / 20 | 0 | 10 |
| 231 | 196 / 207 | 78.71% | 26 | 256 / 109 / 38 | 0 | 7 |
| 232 | 214 / 212 | 83.20% | 17 | 152 / 91 / 183 | 1 | 11 |
| 233 | 202 / 210 | 80.47% | 21 | 55 / 89 / 268 | 0 | 14 |
| 234 | 200 / 203 | 78.71% | 26 | 196 / 133 / 74 | 0 | 10 |
| 235 | 58 / 64 | 23.83% | 14 | 96 / 22 / 4 | 0 | 5 |
| 236 | 205 / 205 | 80.08% | 17 | 114 / 65 / 231 | 4 | 15 |
| 237 | 202 / 217 | 81.84% | 20 | 208 / 146 / 65 | 0 | 16 |
| 238 | 207 / 186 | 76.76% | 28 | 144 / 128 / 121 | 0 | 9 |
| 239 | 198 / 205 | 78.71% | 21 | 251 / 103 / 49 | 0 | 11 |
| 240 | 211 / 220 | 84.18% | 19 | 167 / 110 / 154 | 0 | 13 |

Across the chapter, 7,604 of 10,240 attempts succeeded. Of those wins, 9 took four or fewer moves (0.12%). All eight Antimony boards saw the crystal activate in every attempt in the 128-player choice sample.

On 235, Coins were the most common remaining goal. Four simulated players achieved three stars. Both a six-move recovery and a last-move alternate clear are recorded. On 222 and 236, the fastest saved routes use large cascades. Their simulated median costs show that those particular clears do not represent most wins.
