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
| 225 · High Tide. Reach the tower steps. | Hard | Tin, Sulfur, Fives | — | Fire E4 through the back of A4 to score three Sulfur, two Tin and a Five. E3 then adds one Sulfur. |
| 226 · The Brass Guard. Open the workshop shutters. | Practice | Salt, Antimony, Swords | — | Fire E7 under the press to collect five Swords, a grain and three crystals. Clear C4–B4 to change the fall first. |
| 227 · Rivets. Unbolt the old plates. | Combination | Phosphorus, Antimony, Coins | — | Trace E2–D2–D1 for three Coins or fire G4 first. A shot from D5 breaks the cogwheel at D4 while its gap faces down. |
| 228 · The Rafters. Find the squirrel’s way in. | Squirrel | Squirrel, Copper, Sulfur, Salt | — | D5–D4 collects Copper and Salt beside the animal’s route. Move the squirrel to C5 first to shift the next fall. |
| 229 · The Bellows. Stoke the little forge. | Combination | Copper, Wands, Bell | — | Fire the Eight at E4 into D4 or save it for Echo. The Nine below takes a different diagonal through the forge. |
| 230 · The Counterweight. Balance the weights. | Hard | Lead, Sulfur, Swords | — | E5 delivers an ingot with four Swords and one Sulfur. The pair at A3–A4 instead leaves the Six in place for a later drop. |
| 231 · The Clockmaker. Turn the mechanism. | Revolution debut | Salt, Antimony, Wands | Wheel of Fortune | Turn clockwise at B2. Fire Antimony at D5 into the Mirror at D4, then break the glass with F4–E4–D4. Open at E4 to save the turn. |
| 232 · The Winding Key. Free the winding key. | Practice | Tin, Silver, Wands | Wheel of Fortune | Fire F5 for Tin and two Wands or turn the board at D4 to move the Silver and the stamp into different lanes. |
| 233 · Pendulum. Set the pendulum swinging. | Combination | Sulfur, Salt, Coins | — | C3 takes a grain and a Coin. B3–B4 takes two Coins and keeps the Nine available. |
| 234 · The Hollow Shaft. Guide the squirrel past the gears. | Squirrel | Squirrel, Lead, Copper, Swords | — | Lead the squirrel along B3–C3–D3, lift and trace down towards the nest. Start at F6–F5 instead to change the board before crossing the delivery lanes. |
| 235 · The Escapement. Release the spring. | Extra Hard | Sulfur, Coins | — | B4–B3–C3 fires the cracked blank for five Coins and one Sulfur. Enter from B2 for the same immediate return with a different fall. A longer line can cost the remaining powder. |
| 236 · The Missing Tooth. Align the first gear. | Rank practice | Salt, Antimony, Sixes | — | The B2–G2–G5–B5 rectangle collects four Salt and four Antimony. Tap G6 and F5 to finish, or fire G2 and B7 before tracing into G5. |
| 237 · The Moon Disc. Set the phase of the moon. | Combination | Sulfur, Antimony, Coins, Bell | — | Trace F2–F3–F4 into E4 to trigger Echo or use B2–B3 first. Leave an Antimony crystal for the upward shot. |
| 238 · The Zodiac. Follow the squirrel across the stars. | Squirrel | Squirrel, Copper, Salt, Cups | — | Escort the squirrel from B3 to C3 or fire F3 to collect four Cups and a grain before starting the crossing. |
| 239 · The Sun Hand. Align the golden pointer. | Twist | Phosphorus, Cups | Wheel of Fortune | Collect three Cups from G6 via G5 to H5. Turn at B4 instead to move the cogwheel and change its opening before attacking. |
| 240 · The First Chime. Restart the harbour clock. | Encounter | Lead, Sulfur, Coins | Wheel of Fortune | Turn at D4 to bring the ingots into one lane. The C4–E4–E6–C6 rectangle collects seven Coins and one Sulfur while keeping the three lanes separate. |

## Replay checks

The [chapter replay](../../integration_test/wheel_campaign_test.dart) covers 221–240. See [current device coverage](README.md#shields-and-mirrors). The [phone widget checks](../../test/wheel_widget_test.dart) also cover English, Brazilian Portuguese and Spanish, dismissal of the direction chooser and both turns.

The [saved routes](../../test/wheel_replays.dart) use the authored supply. Each base clear earns three stars. Alternate clears, recoveries after a lower-scoring choice and losses at the limit use the same opening. The [base tests](../../test/element_campaign_test.dart) include a clear without a free diamond on each Normal deal. The [squirrel checks](../../test/companion_test.dart) exercise the live objectives, resume, failed escorts and a win after an escape. The first squirrel clear on each board earns three stars.

The [move-order audit](../../test/element_move_orders_test.dart) found a winning alternative at each free decision, a pair of scoring strokes playable in either order and two clears reversing the completion order of two goals. It uses the first squirrel win for 221 and 234, the second for 228 and 238 and the recovery for 236. On 225 it uses the eight-move route starting with D2–D3 and the Ten at E4. Other rows use the base clear. The swap column lists the paid turn and strokes.

| Deal | Base clear / alternate / recovery | Short on loss | Live squirrel clears | Free turns | Swap |
|---|---|---|---|---:|---|
| 221 | 7★ / 17★ / 8★ | 6 Sulfur, 8 Coins | 12★ / 14★ / 18 / 23 | 12 | 1 · C3 ↔ G4 |
| 222 | 10★ / 10★ / 12★ | 2 Cups | — | 10 | 1 · B6 ↔ F4 |
| 223 | 15★ / 14★ / 18★ | 5 Salt, 9 Sulfur, 5 Antimony | — | 15 | 1 · F5 G5 ↔ B2 |
| 224 | 14★ / 18 / 16★ | 2 Lead, 13 Wands | — | 14 | 1 · B5 B6 ↔ F5 G5 |
| 225 | 6★ / 10★ / 10★ | 8 Tin, 15 Sulfur, 4 Fives | — | 8 | 3 · E4 ↔ B2 A2 |
| 226 | 7★ / 10★ / 12★ | 7 Salt, 1 Antimony | — | 7 | 1 · E7 ↔ B5 B6 |
| 227 | 16★ / 17★ / 20 | 3 Phosphorus, 1 Antimony, 9 Coins | — | 16 | 1 · D1 D2 E2 ↔ B4 |
| 228 | 7★ / 15★ / 13★ | 5 Copper, 8 Sulfur, 6 Salt | 14★ / 14★ / 14★ | 14 | 9 · C1 D1 ↔ E2 F2 |
| 229 | 10★ / 21 / 18 | 7 Wands | — | 10 | 2 · E3 ↔ A2 B2 |
| 230 | 8★ / 16 / 15 | 3 Lead, 9 Sulfur, 18 Swords | — | 8 | 1 · B3 ↔ F1 F2 F3 |
| 231 | 20★ / 15★ / 20★ | 2 Wands | — | 20 | 1 · E4 ↔ C6 |
| 232 | 8★ / 12★ / 15★ | 20 Wands | — | 8 | 2 · D3 ↔ G6 |
| 233 | 9★ / 9★ / 11★ | 10 Sulfur, 5 Salt, 3 Coins | — | 9 | 1 · G4 ↔ B3 B4 |
| 234 | 13★ / 22 / 22 | 3 Lead, 3 Swords | 16★ / 22★ / 28 / 21★ | 16 | 2 · C6 C5 C4 ↔ D3 E3 |
| 235 | 8★ / 15† / 6★ | 7 Sulfur, 13 Coins | — | 8 | 1 · D3 ↔ C6 C7 |
| 236 | 3★ / 4★ / 6★ | 9 Salt, 3 Antimony, 3 Sixes | — | 6 | 3 · H4 ↔ C7 |
| 237 | 4★ / 23 / 21 | 2 Antimony | — | 4 | 1 · F2 F3 F4 E4 ↔ B2 B3 |
| 238 | 10★ / 15★ / 5★ | 4 Copper, 2 Salt | 16★ / 22★ / 18★ / 23★ | 22 | 1 · F3 ↔ E5 E6 |
| 239 | 12★ / 12★ / 17★ | 4 Phosphorus, 8 Cups | — | 12 | 6 · E1 ↔ F6 G6 |
| 240 | 6★ / 8★ / 4★ | 3 Lead, 9 Sulfur, 16 Coins | — | 6 | 1 · B5 ↔ G4 G5 |

★ marks a three-star clear. † marks a win on the last paid move. The recorded shortcuts include a three-move clear on 236, a four-move clear on 237 and a four-move recovery on 240. These are observed routes, with no claim of optimality.

The [directional routes](../../test/mechanic_rotation_test.dart) break the obstacle on move 2 at 223, move 14 at 227, move 3 at 231 and move 12 at 239. These routes win in 15, 16, 20 and 16 moves respectively.

### Opening power

The [Wheel checks](../../test/wheel_replays_test.dart) replay both turns and a clear that saves the trump. On 231 the suggested clockwise turn brings the crystal beneath the Mirror. The reverse turn puts the crystal at D3. The saved route begins at E4. Later turns change which cards share columns with the metals, walls and cargo.

| Level | Clockwise | Counterclockwise | Saved |
|---|---:|---:|---:|
| 231 | 20 | 26 | 15 |
| 232 | 14 | 17 | 8 |
| 239 | 16 | 13 | 12 |
| 240 | 6 | 9 | 9 |

## First attempts

The [campaign audit](README.md#playable-campaign-calibration) uses two groups of 256 simulated average players. The groups retain practice and pace from the first 220 deals. The opening count uses the 128-player choice sample. These are simulated outcomes on the live deals. Human first-attempt rates remain unknown.

| Deal | First / holdout wins | Clear rate | Median paid moves on wins | Wins by stars · 1 / 2 / 3 | Wins in ≤4 moves | Winning openings |
|---|---|---:|---:|---|---:|---:|
| 221 | 196 / 199 | 77.15% | 23 | 303 / 67 / 25 | 0 | 10 |
| 222 | 190 / 207 | 77.54% | 18 | 149 / 84 / 164 | 1 | 9 |
| 223 | 224 / 206 | 83.98% | 19 | 46 / 50 / 334 | 0 | 9 |
| 224 | 222 / 206 | 83.59% | 20 | 197 / 145 / 86 | 0 | 9 |
| 225 | 107 / 132 | 46.68% | 13 | 115 / 37 / 87 | 2 | 9 |
| 226 | 194 / 201 | 77.15% | 16 | 70 / 51 / 274 | 0 | 12 |
| 227 | 196 / 212 | 79.69% | 22 | 276 / 84 / 48 | 0 | 13 |
| 228 | 208 / 215 | 82.62% | 25 | 177 / 137 / 109 | 0 | 10 |
| 229 | 204 / 197 | 78.32% | 20 | 219 / 109 / 73 | 0 | 13 |
| 230 | 119 / 134 | 49.41% | 16 | 174 / 59 / 20 | 0 | 12 |
| 231 | 212 / 201 | 80.66% | 24 | 188 / 153 / 72 | 0 | 7 |
| 232 | 212 / 212 | 82.81% | 17 | 149 / 88 / 187 | 1 | 11 |
| 233 | 217 / 207 | 82.81% | 19 | 126 / 103 / 195 | 0 | 15 |
| 234 | 201 / 203 | 78.91% | 26 | 197 / 133 / 74 | 0 | 10 |
| 235 | 58 / 64 | 23.83% | 14 | 96 / 22 / 4 | 0 | 5 |
| 236 | 203 / 203 | 79.30% | 17 | 111 / 62 / 233 | 9 | 15 |
| 237 | 213 / 193 | 79.30% | 20 | 217 / 100 / 89 | 0 | 23 |
| 238 | 207 / 186 | 76.76% | 28 | 144 / 128 / 121 | 0 | 9 |
| 239 | 199 / 205 | 78.91% | 21 | 252 / 103 / 49 | 0 | 11 |
| 240 | 210 / 220 | 83.98% | 19 | 168 / 109 / 153 | 0 | 13 |

Across the chapter, 7,595 of 10,240 attempts succeeded. Of those wins, 13 took four or fewer moves (0.17%). All eight Antimony boards saw the crystal activate in every attempt in the 128-player choice sample.

On 235, Coins were the most common remaining goal. Four simulated players achieved three stars. Both a six-move recovery and a last-move alternate clear are recorded. On 222 and 236, the fastest saved routes use large cascades. Their simulated median costs show that those particular clears do not represent most wins.
