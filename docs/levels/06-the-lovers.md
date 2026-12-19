# VI · The Lovers · 141–160

The boatbuilder and ferryman restore the crossing between the two banks. [Campaign schedule](../campaign.md#playable-lovers-schedule) · [Mechanics](../mechanics.md) · [Trumps](../trumps.md)

## Authored deals

Each deal asks for Salt, Sulfur, Silver and three firings of the listed rank, in any suit. Extra targets appear beside the rank. The [catalog](../../assets/puzzles/elements.json) specifies all counts, opening cards and measured supplies. All four suits, blanks and unlocked ranks outside the goals can fall. The rank ceiling rises from Seven to Eight at 146. Only the first shot of 141 is compulsory. The 151 guide is optional and its refill offers a second copy of the Lovers. The encounter uses ordinary goals.

| Place and errand | Role | Rank and extra goals | Dealt trumps | Decision and payoff |
|---|---|---|---|---|
| 141 · The Looking Pool. Catch the light in our mirror. | Silver debut | 2 | — | Fire C3 to reflect B3 onto the Sulfur at G3. The C3–F6 rectangle gathers five Salt. Tracing C2–C3 instead keeps the lower Coins together. |
| 142 · The Far Bank. Flash a hello across the river. | Practice | 3 | — | The B5–F6 rectangle starts a chain that fires a Three. A shallow rectangle at A1–D2 takes two more Salt. Extend it to D3 to finish Salt and Silver together. |
| 143 · The Garden Path. Part the roses. We’ve a boat to catch. | Reversal | 4 | — | Send a spark up or down the left bank. A5–A4 opens the A2–G3 rectangle across both roots and brings both Fours into the chain. |
| 144 · The Slipway. Make room. Our ferry comes in sideways. | Hard | 5, Iron | — | C3 bends E3 through the Silver at D3. F3 can break it after the fall. E5 first leaves the top of the barrier intact but opens a long enclosure on the right. |
| 145 · Still Water. Look under that cloud for our tools. | Rest | 2 | — | E3 starts a chain worth two Twos. A5 first keeps them available and opens A2–F5 around four Silver. |
| 146 · Eight Oars. Fire an Eight. All oars together! | Rank rise | 8 | — | D4 shows the Eight’s reach. Firing the Five at C3 instead reflects C2 into the other Eight at F2 and fires both Eights before the next move. |
| 147 · The Long Landing. Lay the last plank. I’ll meet you there. | Practice | 6 | — | The tall A1–D7 rectangle reaches Sulfur across the channel through B4. Clear B1–B2 first to change the fall and save two Salt for later. |
| 148 · The Winch. Mend the winch. I’ll do the groaning. | Combination | 4, Copper | — | G3 reflects into the Four at B4 and collects Copper through Tin. Shift D6–D7 first to leave a taller rectangle around the winch. |
| 149 · The Mooring. Tie the boat. I’ll hold your hand. | Extra Hard | 8 | Grow | Feed three or four Wands into E2. Grow at C3 raises D3 to an Eight. Saving Grow gives the long Wand trace room to make an Eight instead. |
| 150 · Two Shores. Ready both docks for a first date. | Reprise | 5, Iron | Book | Sweep D3 to arm cards across the bank and break two Iron, or fire C3 first to bend F2 by reflection before the book turns. |
| 151 · The Invitation. Draw the cards close for a dance. | Attraction debut | 5 | Attraction | Drag the Five at B2 to the heart at E4 to score the rank and hit Silver. The Three at F6 also reaches D3 and leaves a different rectangle below. |
| 152 · A Silver Thread. Tie the line. A silver bow, please. | Practice | 3 | Attraction | Bring the Six at G4 to D4 for diagonal reach across both inlets, or send a spark down the right edge before spending the trump. |
| 153 · The Ferry Bell. Call the boat home. | Combination | 5 | Attraction | Fire C5 locally before drawing H3 to F3. Drawing C5 first changes what G2 reflects onto and saves the other Five. |
| 154 · The Beacon. Light our way. The stars are late. | Hard | 4 | Attraction | E3–C2 catches Sulfur at A3 through G3. Bringing the Five at F3 to C5 instead rescues the burning piece beside it and fires two Fours. |
| 155 · Loose Knots. Undo the knots. Leave our fingers laced. | Twist | 2 | Attraction | Start with B7–B4 to feed the cracked blank at C5. Bringing the Four to E3 first leaves both the press and the cracked blank available. |
| 156 · Against the Current. Pull together. The river disagrees. | Combination | 6 | Attraction | D4–C2 fires both Sixes while Silver is on both diagonals. Taking the Coins at A1–B1 first changes the fall before the next Mercury spread. |
| 157 · A Promise. Take my word across the water. | Reprise | 7 | Attraction, Rite | Draw either Seven to C4. C7 brings a second Seven into the chain, while B3 leaves F4 ready for a follow-up. |
| 158 · The Last Bend. Steer clear. Those reeds tickle. | Combination | 6 | Grow, Attraction | Send G3–F3 through Salt and Sulfur to fire one Six, or draw A4 to C4 immediately and keep the Empress for the next fall. |
| 159 · Nearing Home. Guide us in by the kitchen light. | Hard | 4, Iron | Order, Attraction | Start with G2–H2 and fire G3 to collect the opposite Silver. The longer H4–G2 spark leaves a Four to draw against the Iron before using Order. |
| 160 · The River Dance. Take my hand. Let the river lead. | Encounter | 8 | Attraction, Rite | F5 reaches the Five at C6 by reflection. Drawing F5 to D4 instead fires both Eights and opens a long Cup trace into C3. |

## Replay evidence

[Saved routes](../../test/lovers_replays.dart) start from a fresh deal with an empty reserve. Counts include compulsory moves. Stars use moves remaining. Each last-move win earns one star. The loss uses the same budget and leaves the listed deficits. The recovery passes up a higher immediate gain and then scores on the indicated stroke. The [touch test](../../integration_test/lovers_campaign_test.dart) plays the alternate at 143 and the clear at the other openings. The [chapter tests](../../test/lovers_deals_test.dart) also replay a winning line that makes the requested rank from a blank on each deal.

| Level | Clear | Alternate | Recovery | Miss → next score | Last move | Missing at loss | No free diamond |
|---|---:|---:|---:|---|---:|---|---:|
| 141 | 8★★★ | 9★★★ | 8★★★ | G2 G3 → B2 G2 G6 B6 B2 | 28★ | 6 Salt, 7 Sulfur, 2 Twos, 3 Silver | 8★★★ |
| 142 | 9★★★ | 8★★★ | 8★★★ | B2 C2 C1 B1 → B2 | 36★ | 7 Salt, 3 Sulfur, 3 Threes | 8★★★ |
| 143 | 5★★★ | 6★★★ | 5★★★ | A4 A5 → A2 G2 G3 A3 A2 | 34★ | 8 Salt, 2 Fours, 3 Silver | 5★★★ |
| 144 | 8★★★ | 8★★★ | 8★★★ | C3 → F3 | 24★ | 6 Salt, 6 Sulfur, 3 Fives, 4 Silver, 2 Iron | 8★★★ |
| 145 | 6★★★ | 11★★★ | 8★★★ | C3 B3 B2 A2 → A1 B1 B3 A3 A1 | 28★ | 6 Salt, 6 Sulfur, 2 Twos | 6★★★ |
| 146 | 5★★★ | 5★★★ | 5★★★ | C2 D2 D6 C6 C2 → A3 H3 H6 A6 A3 | 36★ | 1 Eight | 5★★★ |
| 147 | 5★★★ | 6★★★ | 5★★★ | B1 B2 → A1 D1 D7 A7 A1 | 36★ | 8 Salt, 3 Sixes, 3 Silver | 5★★★ |
| 148 | 7★★★ | 7★★★ | 7★★★ | G3 → F7 F6 | 36★ | 6 Salt, 1 Four | 7★★★ |
| 149 | 5★★★ | 12★★ | 5★★★ | G4 G3 F3 E3 E2 → D2 G2 G5 D5 D2 | 15★ | 1 Eight | 5★★★ |
| 150 | 3★★★ | 6★★★ | 3★★★ | E3 D3 C3 B3 → B1 G1 G5 B5 B1 | 36★ | 7 Salt, 2 Fives, 2 Silver, 3 Iron | 3★★★ |
| 151 | 7★★★ | 7★★★ | 7★★★ | F1 E1 D1 D2 C2 C1 → C2 | 36★ | 2 Fives, 1 Silver | 7★★★ |
| 152 | 8★★★ | 8★★★ | 8★★★ | C3 C4 B4 B3 → A5 | 35★ | 5 Salt, 6 Sulfur, 3 Threes, 3 Silver | 8★★★ |
| 153 | 5★★★ | 6★★★ | 5★★★ | C5 → F3 H3 | 35★ | 2 Sulfur, 4 Silver, 3 Fives | 5★★★ |
| 154 | 4★★★ | 4★★★ | 4★★★ | C5 F3 → B7 B6 A6 | 20★ | 7 Salt, 4 Sulfur, 2 Fours, 3 Silver | 4★★★ |
| 155 | 6★★★ | 7★★★ | 6★★★ | B7 B6 B5 B4 → A5 A4 B4 C4 C5 | 34★ | 5 Salt, 5 Sulfur, 1 Two, 5 Silver | 6★★★ |
| 156 | 5★★★ | 6★★★ | 5★★★ | A2 G2 G3 A3 A2 → B2 D2 D5 B5 B2 | 28★ | 8 Salt, 7 Sulfur, 3 Sixes, 5 Silver | 5★★★ |
| 157 | 4★★★ | 6★★★ | 4★★★ | C4 C7 → F6 | 36★ | 1 Salt, 1 Sulfur, 1 Seven, 2 Silver | 4★★★ |
| 158 | 7★★★ | 7★★★ | 7★★★ | G3 F3 → C4 A4 | 35★ | 2 Salt, 2 Sulfur, 5 Silver, 2 Sixes | 7★★★ |
| 159 | 5★★★ | 5★★★ | 5★★★ | G2 H2 → G3 | 22★ | 6 Salt, 6 Sulfur, 2 Fours, 1 Silver, 3 Iron | 5★★★ |
| 160 | 5★★★ | 6★★★ | 5★★★ | F5 → D6 C1 | 35★ | 1 Eight | 5★★★ |

## Free choices

[Move-order tests](../../test/element_move_orders_test.dart) seek a winning alternative at every free step of the clear. The swap column gives the paid turn, two scoring strokes and the lengths of the two wins when their order changes. The goal column identifies counters completed in opposite orders by the two saved routes. Trump columns give winning lengths using and saving each power separately. On 151 the two opening aims are B2–E4 and E4–F6.

| Level | Turn · strokes · lengths | Goal pair · lengths | Trump · used / saved |
|---|---|---|---|
| 141 | 2 · A2 B2 / E2 · 13 / 27 | Salt / Silver · 12 / 10 | — |
| 142 | 4 · C2 / G4 · 11 / 11 | Sulfur / Salt · 19 / 9 | — |
| 143 | 1 · D4 / F2 · 9 / 9 | Sulfur / Salt · 9 / 10 | — |
| 144 | 1 · B4 C4 C7 B7 B4 / F3 · 5 / 8 | Iron / Five · 22 / 12 | — |
| 145 | 1 · E3 / B4 A4 · 10 / 15 | Sulfur / Two · 13 / 6 | — |
| 146 | 1 · F2 / B6 · 15 / 11 | Sulfur / Salt · 8 / 8 | — |
| 147 | 1 · F2 F3 / B1 E1 E2 B2 B1 · 8 / 9 | Six / Salt · 16 / 6 | — |
| 148 | 1 · G3 / H4 H5 · 11 / 14 | Sulfur / Four · 8 / 13 | — |
| 149 | 1 · D3 / F2 G2 · 12 / 15 | Salt / Silver · 12 / 14 | Grow · 5 / 9 |
| 150 | 1 · G6 / C3 · 18 / 13 | Salt / Silver · 10 / 3 | Book · 3 / 6 |
| 151 | 1 · B5 G5 G6 B6 B5 / A4 B4 · 14 / 14 | Five / Sulfur · 11 / 9 | Attraction · 7 / 12 |
| 152 | 1 · D4 G4 / F7 · 16 / 11 | Silver / Salt · 10 / 9 | Attraction · 8 / 10 |
| 153 | 1 · F3 H3 / A2 · 14 / 14 | Sulfur / Salt · 7 / 6 | Attraction · 5 / 7 |
| 154 | 1 · C5 C2 / F3 · 12 / 9 | Salt / Sulfur · 4 / 5 | Attraction · 4 / 5 |
| 155 | 1 · E3 C6 / B6 B7 · 33 / 13 | Silver / Salt · 6 / 10 | Attraction · 6 / 7 |
| 156 | 1 · D4 E5 / G4 · 13 / 12 | Sulfur / Six · 15 / 8 | Attraction · 5 / 8 |
| 157 | 1 · C4 B3 / F4 · 12 / 17 | Seven / Salt · 4 / 10 | Attraction · 4 / 14, Rite · 4 / 6 |
| 158 | 1 · G3 F3 / A1 A2 · 18 / 14 | Sulfur / Silver · 7 / 7 | Grow · 9 / 7, Attraction · 7 / 9 |
| 159 | 1 · C4 D2 / H2 H3 H4 · 8 / 15 | Iron / Salt · 8 / 7 | Order · 6 / 5, Attraction · 5 / 6 |
| 160 | 1 · B2 / G5 G6 · 7 / 12 | Eight / Sulfur · 12 / 8 | Attraction · 5 / 6, Rite · 5 / 17 |

## Calibration

[Calibration](../../test/element_play_calibration_test.dart) uses two cohorts of 256 simulated attempts per profile. The average and learner columns count wins out of 512. Fastest is the shortest saved winning replay, with no claim of optimality. The last two columns show shares of average-player holdout wins. These figures measure simulations only.

| Level | Tier | Average | Learner | Fastest | Three stars | ≤4 paid moves |
|---|---:|---:|---:|---:|---:|---:|
| 141 | Normal | 415 | 275 | 8 | 44.4% | 0.0% |
| 142 | Normal | 414 | 289 | 8 | 49.3% | 0.0% |
| 143 | Normal | 418 | 286 | 5 | 55.6% | 0.0% |
| 144 | Hard | 314 | 153 | 5 | 42.9% | 0.0% |
| 145 | Normal | 382 | 237 | 6 | 38.7% | 0.0% |
| 146 | Normal | 408 | 360 | 5 | 72.6% | 0.5% |
| 147 | Normal | 408 | 322 | 5 | 64.3% | 0.0% |
| 148 | Normal | 419 | 282 | 7 | 62.5% | 0.0% |
| 149 | Extra Hard | 119 | 48 | 5 | 44.4% | 1.6% |
| 150 | Normal | 434 | 236 | 3 | 53.8% | 0.5% |
| 151 | Normal | 422 | 345 | 7 | 65.9% | 0.0% |
| 152 | Normal | 417 | 269 | 8 | 53.6% | 0.0% |
| 153 | Normal | 419 | 293 | 5 | 64.7% | 0.0% |
| 154 | Hard | 285 | 126 | 4 | 49.3% | 1.3% |
| 155 | Normal | 430 | 309 | 6 | 58.8% | 0.0% |
| 156 | Normal | 418 | 249 | 5 | 44.8% | 0.0% |
| 157 | Normal | 407 | 312 | 4 | 70.6% | 0.0% |
| 158 | Normal | 421 | 280 | 7 | 57.6% | 0.0% |
| 159 | Hard | 263 | 158 | 5 | 32.1% | 0.0% |
| 160 | Normal | 406 | 324 | 4 | 72.1% | 0.0% |

The shortest saved win at 150 opens with the horizontal book, then encloses B1–G5 and fires E4. At 154, 157 and 160 a relocated card can lead into a four-move win. These routes depend on the landing cells of armed cards. The holdout column above tracks how often such short wins occur.

## App verification

The English [touch replay](../../integration_test/lovers_campaign_test.dart) cleared 141–160 with the engraved deck on the Tarot iPad Tests simulator. It opened each preview, played through the board and returned to the path. At 143 the alternate route exercises a diamond cascade. Earlier runs with the Scenic deck cleared the chapter on the Tarot Duo Tests iPhone simulator and the API 37 Medium Phone Android emulator. The Android test uses Slow Mode because the emulator intermittently skipped the intermediate evaporation frame at default speed.

The [interface tests](../../test/board_ui_test.dart) checked English, Spanish and Portuguese layouts. The album and award use the engraved Marseille VI. The iPad simulator passed the [campaign audio checks](../../integration_test/campaign_audio_test.dart).
