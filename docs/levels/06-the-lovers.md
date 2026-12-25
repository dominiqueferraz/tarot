# VI · The Lovers · 141–160

The boatbuilder and ferryman restore the crossing between the two banks. [Campaign schedule](../campaign.md#playable-lovers-schedule) · [Mechanics](../mechanics.md) · [Trumps](../trumps.md)

**Serpents · [winning routes](README.md#companion-playtests).** 142 (16 / 19 / 19 moves) — Meet across the row of Swords. If the heart splits, trace from either serpent to reunite them. 148 (16 / 19 / 24 moves) — Use the lower serpent to approach the upper one through the middle. 155 (15 / 17 / 24 moves) — Start at A3 or F3. Clear the middle of the row to reunite the pair. 158 (10 / 17 / 11 moves) — Move both serpents toward the middle or keep one still while collecting Silver.

## Authored deals

Each deal asks for Salt, Sulfur, Silver and the listed rank or suit. Extra targets appear beside the card goal. The [catalog](../../assets/puzzles/elements.json) specifies all counts, opening cards and measured supplies. All four suits, blanks and unlocked ranks outside the goals can fall. The rank ceiling rises from Seven to Eight at 146. Only the first shot of 141 is compulsory. The 151 guide is optional. The encounter uses ordinary goals.

| Place and errand | Role | Card and extra goals | Dealt trumps | Decision and payoff |
|---|---|---|---|---|
| 141 · The Looking Pool. Catch the light in our mirror. | Silver debut | 2 | — | Fire C3 to reflect B3 onto the Sulfur at G3. A Salt rectangle can gather distant grains. Tracing C2–C3 instead keeps the lower Coins together. |
| 142 · The Far Bank. Flash a hello across the river. | Practice | Serpents, 3 | Fool | Build from B5 or start farther across the bank at A6. Save the Fool at D7 to reshuffle after the first Silver reflections, or keep the existing crossings. |
| 143 · The Garden Path. Part the roses. We’ve a boat to catch. | Reversal | Wands | — | Join the elements at A5–A4 to clear the group along the left bank. |
| 144 · The Slipway. Make room. Our ferry comes in sideways. | Hard | 5, Iron | — | C3 bends E3 through the Silver at D3. F3 can break it after the fall. E5 first leaves the top of the barrier intact but opens a long enclosure on the right. |
| 145 · Still Water. Look under that cloud for our tools. | Rest | 6 | Transmute | Use F3 to prepare wildcards, fire E3 to reach the Sixes above and below, or start with A5 to open A2–F5 around four Silver. |
| 146 · Eight Oars. Try the new oars. | Rank rise | 4 | — | D4 shows the Eight’s reach. Firing the Five at C3 instead reflects C2 into the other Eight at F2 and fires both Eights before the next move. |
| 147 · The Long Landing. Lay the last plank. I’ll meet you there. | Practice | 6 | — | The stone at A7 closes the lower left corner. Take the rectangle from D4 to F7 across the other bank or fire A5 before the first fall. The lower slope sends C5 into D6, beside the straight fall through C3. |
| 148 · The Winch. Mend the winch. I’ll do the groaning. | Combination | 4, Copper | — | Fire G3 to reflect into the Four at B4 or take the rectangle from E1 to G5. A fill on the cracked card at H3 fires along the shorter bank. |
| 149 · The Mooring. Tie the boat. I’ll hold your hand. | Extra Hard | 2 | Grow | Feed three or four Wands into E2. Grow at C3 raises D3 to an Eight. Saving Grow gives the long Wand trace room to make an Eight instead. |
| 150 · Two Shores. Ready both docks for a first date. | Reprise | 5, Iron | Book | Sweep D3 to arm cards across the bank and break two Iron, or fire C3 first to bend F2 by reflection before the book turns. |
| 151 · The Invitation. Draw the cards close for a dance. | Attraction debut | 5 | Attraction | Drag the Five at B2 to the heart at E4 to score the rank and hit Silver. The Three at F6 also reaches D3 and leaves a different rectangle below. |
| 152 · A Silver Thread. Tie the line. A silver bow, please. | Practice | 3 | Attraction | Draw the Eight at F7 or the Six at G4 to D4. Keep Coins on the right for the stamp at G5 after the first reflection. |
| 153 · The Ferry Bell. Call the boat home. | Combination | 5 | Attraction | Fire C5 before drawing H3 to F3, or draw H3 first. The Tin at B2 gives the upper bank a metal target alongside Silver. Attraction can open both inner landings at C6 and F6 in a single move. |
| 154 · The Beacon. Light our way. The stars are late. | Hard | 4 | Attraction | E3–C2 catches Sulfur at A3 through G3. Bringing the Five at F3 to C5 instead rescues the burning piece beside it and fires two Fours. |
| 155 · Loose Knots. Undo the knots. Leave our fingers laced. | Twist | Serpents, Coins | Attraction | Start with B7–B4 to feed the cracked blank at C5. Bringing the Four to E3 first leaves both the press and the cracked blank available. |
| 156 · Against the Current. Pull together. The river disagrees. | Combination | 6 | Attraction | D4–C2 fires both Sixes while Silver is on both diagonals. Taking the Coins at A1–B1 first changes the fall before the next Mercury spread. |
| 157 · A Promise. Take my word across the water. | Reprise | 2 | Attraction, Rite | Draw either Seven to C4. C7 brings a second Seven into the chain, while B3 leaves F4 ready for a follow-up. |
| 158 · The Last Bend. Steer clear. Those reeds tickle. | Combination | 6 | Grow, Attraction | Join Salt and Sulfur at G3–F3 to collect both, or draw A4 to C4 immediately and keep the Empress for the next fall. |
| 159 · Nearing Home. Guide us in by the kitchen light. | Hard | 5, Iron | Order, Attraction | Start with G2–H2 and fire G3 to collect the opposite Silver. Save a Four to draw against the Iron before using Order. |
| 160 · The River Dance. Take my hand. Let the river lead. | Encounter | 4 | Attraction, Rite | F5 reaches the Five at C6 by reflection. Drawing F5 to D4 instead fires both Eights and opens a long Cup trace into C3. |

## Replay evidence

[Saved routes](../../test/lovers_replays.dart) start from a fresh deal with an empty reserve. Counts include compulsory moves. Stars use moves remaining. Each last-move win earns one star. The loss uses the same budget and leaves the listed deficits. The recovery passes up a higher immediate gain and then scores on the indicated stroke. The [touch test](../../integration_test/lovers_campaign_test.dart) plays the alternate at 143 and the clear at the other openings. The [chapter tests](../../test/lovers_deals_test.dart) also replay a winning line that makes the requested rank from a blank on each deal.

| Level | Clear | Alternate | Recovery | Miss → next score | Last move | Missing at loss | No free diamond |
|---|---:|---:|---:|---|---:|---|---:|
| 141 | 13★★★ | 9★★★ | 13★★★ | B6 B5 → D2 F4 D6 B4 D2 | 36★† | 6 Salt, 3 Sulfur, 2 Twos, 2 Silver | 36★† |
| 142 | 21★★★ | 36★† | 36★† | B5 B6 C6 C7 → F4 | 36★† | 6 Salt, 9 Sulfur, 2 Threes, 3 Silver | 36★† |
| 143 | 16★★★ | 15★★★ | 16★★★ | F6 → D3 | 36★† | 3 Salt, 3 Sulfur | 16★★★ |
| 144 | 12★★★ | 19★ | 18★★ | C3 → F3 | 23★† | 7 Salt, 6 Sulfur, 4 Fives, 4 Silver, 3 Iron | 15★★★ |
| 145 | 11★★★ | 17★★★ | 11★★★ | A5 → F3 | 29★† | 1 Salt, 2 Sixes, 1 Silver | 11★★★ |
| 146 | 11★★★ | 15★★★ | 15★★★ | A2 A3 B3 B4 C4 → C3 | 36★† | 2 Salt, 4 Sulfur, 5 Fours, 4 Silver | 15★★★ |
| 147 | 9★★★ | 14★★★ | 9★★★ | A1 → B1 A1 | 36★† | 1 Sulfur, 1 Six, 1 Silver | 9★★★ |
| 148 | 17★★★ | 24★★ | 17★★★ | E1 G1 G5 E5 E1 → G4 | 31★† | 2 Salt, 6 Sulfur, 3 Fours, 5 Silver, 2 Copper | 17★★★ |
| 149 | 8★★★ | 6★★★ | 8★★★ | B2 A2 A3 → B3 | 14★† | 6 Salt, 4 Sulfur, 3 Twos, 3 Silver | 8★★★ |
| 150 | 14★★★ | 17★★★ | 14★★★ | G6 → E3 | 36★† | 7 Salt, 5 Sulfur, 4 Fives, 1 Silver, 3 Iron | 14★★★ |
| 151 | 15★★★ | 17★★★ | 18★★★ | E6 E5 E4 E3 → A4 B4 C4 | 36★† | 5 Salt, 6 Sulfur, 3 Fives, 3 Silver | 16★★★ |
| 152 | 16★★★ | 32★ | 16★★★ | A3 B3 B2 C2 → C2 | 35★† | 1 Salt, 5 Sulfur, 6 Threes | 16★★★ |
| 153 | 9★★★ | 11★★★ | 11★★★ | H5 G5 → A2 | 35★† | 3 Salt, 4 Sulfur, 3 Fives | 11★★★ |
| 154 | 9★★★ | 13★ | 9★★★ | C6 G5 → C2 | 16★† | 6 Salt, 6 Sulfur, 4 Fours, 2 Silver | 9★★★ |
| 155 | 22★★★ | 25★★ | 27★ | B7 B6 B5 B4 → B5 B6 | 33★† | 6 Salt, 1 Sulfur, 6 Silver | 27★ |
| 156 | 6★★★ | 6★★★ | 6★★★ | B3 F3 F4 B4 B3 → F6 F5 | 26★† | 6 Salt, 7 Sulfur, 3 Sixes, 5 Silver | 24★ |
| 157 | 14★★★ | 19★★★ | 14★★★ | D2 D1 C1 → C1 | 30★† | 3 Salt, 5 Sulfur, 5 Twos | 14★★★ |
| 158 | 15★★★ | 26★★ | 36★† | F5 G5 → E3 | 36★† | 3 Salt, 4 Sulfur, 5 Silver, 3 Sixes | 22★★★ |
| 159 | 9★★★ | 17★ | 13★★★ | B4 → C2 | 21★† | 3 Salt, 3 Sulfur, 2 Fives, 2 Iron | 15★★ |
| 160 | 15★★★ | 20★★ | 15★★★ | E3 → D2 | 28★† | 7 Salt, 9 Sulfur, 3 Fours, 6 Silver | 13★★★ |

## Earlier free choices before board-wide sweeps

[Move-order tests](../../test/element_move_orders_test.dart) seek a winning alternative at every free step of the clear. The swap column gives the paid turn, two scoring strokes and the lengths of the two wins when their order changes. The goal column identifies counters completed in opposite orders by the two saved routes. Trump columns give winning lengths using and saving each power separately. On 151 the two opening aims are B2–E4 and E4–F6.

| Level | Turn · strokes · lengths | Goal pair · lengths | Trump · used / saved |
|---|---|---|---|
| 141 | 2 · B2 A2 / E2 · 10 / 7 | Silver / Sulfur · 7 / 15 | — |
| 142 | 2 · F4 / C7 · 14 / 12 | Three / Sulfur · 14 / 18 | Fool · 18 / 26 |
| 143 | 1 · D4 / F2 · 22 / 10 | Silver / Salt · 14 / 10 | — |
| 144 | 1 · B4 C4 C7 B7 B4 / F3 · 13 / 12 | Iron / Sulfur · 13 / 11 | — |
| 145 | 1 · E3 / A5 · 19 / 18 | Sulfur / Two · 28 / 16 | Transmute · 16 / 15 |
| 146 | 1 · F2 / B6 · 15 / 14 | Sulfur / Salt · 30 / 9 | — |
| 147 | 1 · F3 F2 / B1 E1 E2 B2 B1 · 8 / 17 | Sulfur / Salt · 17 / 13 | — |
| 148 | 1 · G3 / H4 H5 · 12 / 12 | Sulfur / Silver · 28 / 13 | — |
| 149 | 1 · B3 / F2 G2 · 13 / 10 | Sulfur / Salt · 10 / 7 | Grow · 9 / 5 |
| 150 | 1 · G6 / C3 · 16 / 14 | Sulfur / Iron · 18 / 34 | Sweep · 34 / 12 |
| 151 | 1 · E2 G2 G6 E6 E2 / A4 B4 · 19 / 23 | Silver / Salt · 11 / 14 | Attraction · 17 / 16 |
| 152 | 1 · D4 G4 / F7 · 19 / 18 | Sulfur / Silver · 27 / 13 | Attraction · 21 / 15 |
| 153 | 1 · F3 H3 / A2 · 13 / 14 | Salt / Sulfur · 17 / 10 | Attraction · 11 / 27 |
| 154 | 1 · C5 C2 / F3 · 13 / 15 | Salt / Sulfur · 9 / 8 | Attraction · 10 / 9 |
| 155 | 1 · E3 C6 / B6 B7 · 16 / 17 | Two / Sulfur · 11 / 20 | Attraction · 20 / 8 |
| 156 | 1 · D4 E5 / G4 · 11 / 12 | Salt / Six · 6 / 6 | Attraction · 6 / 8 |
| 157 | 1 · C4 B3 / F4 · 16 / 21 | Salt / Sulfur · 17 / 8 | Attraction · 8 / 11, Rite · 8 / 27 |
| 158 | 1 · G3 F3 / A1 A2 · 15 / 17 | Salt / Sulfur · 14 / 13 | Grow · 14 / 13, Attraction · 15 / 12 |
| 159 | 1 · C4 D2 / H2 H3 H4 · 11 / 12 | Sulfur / Four · 8 / 5 | Order · 13 / 5, Attraction · 19 / 16 |
| 160 | 1 · B7 B6 B5 / G5 G6 · 10 / 13 | Four / Sulfur · 10 / 7 | Attraction · 23 / 13, Rite · 10 / 19 |

## Earlier calibration before board-wide sweeps

The [campaign audit](../../test/blind_difficulty.dart) counts first attempts by 512 blind average players carrying lesson memory. Fastest gives the shortest saved win. The final column counts three-star wins as a share of all wins.

| Level | Group | Wins | Fastest | Three stars |
|---|---:|---:|---:|---:|
| 141 | Tutorial | 510 | 7 | 97.5% |
| 142 | Normal | 407 | 12 | 32.9% |
| 143 | Normal | 425 | 9 | 34.8% |
| 144 | Hard | 263 | 11 | 11.0% |
| 145 | Normal | 408 | 10 | 18.4% |
| 146 | Normal | 427 | 9 | 23.7% |
| 147 | Normal | 428 | 8 | 73.6% |
| 148 | Normal | 425 | 12 | 38.4% |
| 149 | Extra Hard | 147 | 5 | 6.1% |
| 150 | Normal | 434 | 10 | 25.3% |
| 151 | Normal | 412 | 11 | 28.2% |
| 152 | Normal | 428 | 13 | 23.8% |
| 153 | Normal | 405 | 8 | 30.1% |
| 154 | Hard | 272 | 8 | 13.2% |
| 155 | Normal | 425 | 8 | 34.6% |
| 156 | Normal | 410 | 6 | 35.4% |
| 157 | Normal | 418 | 8 | 29.9% |
| 158 | Normal | 409 | 12 | 33.5% |
| 159 | Hard | 260 | 5 | 13.5% |
| 160 | Normal | 407 | 7 | 26.0% |

## Earlier app verification

The English [touch replay](../../integration_test/lovers_campaign_test.dart) cleared 141–160 with the engraved deck on the Tarot iPad Tests simulator. It opened each preview, played through the board and returned to the path. At 143 the alternate route exercises a diamond cascade. Earlier runs with the Scenic deck cleared the chapter on the Tarot Duo Tests iPhone simulator and the API 37 Medium Phone Android emulator. The Android test uses Slow Mode because the emulator intermittently skipped the intermediate evaporation frame at default speed.

The [interface tests](../../test/board_ui_test.dart) checked English, Spanish and Portuguese layouts. The album and award use the engraved Marseille VI. The iPad simulator passed the [campaign audio checks](../../integration_test/campaign_audio_test.dart).
