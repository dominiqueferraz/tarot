# VII · The Chariot · 161–180

The Charioteer loads the ingots, brings the foals together and carries the map to the ship. [Schedule](../campaign.md#playable-chariot-schedule) · [Mechanics](../mechanics.md#playable-harbour-road) · [Advance](../trumps.md#the-chariot-in-the-element-campaign)

## Authored deals

Every deal asks for Lead, Salt, Sulfur and the goal below. The [catalog](../../assets/puzzles/elements.json) sets the supply and limits. The [schedule](../campaign.md#playable-chariot-schedule) identifies the compulsory opening and optional lessons. All other deals open in free play.

| Level and errand | Role | Other goals | Opening trump | Decision and payoff |
|---|---|---|---|---|
| 161 · The First Ingot. Bring the first ingot ashore. | Lead debut | Cups | — | Use the compulsory Five to open the middle, then choose between the Sulfur column and the Eight under the outside ingot. |
| 162 · A Pair of Reins. Harness both foals for the trip. | Foal debut | Swords and both foals | — | Lead the black foal down the right or open the left lane for its partner. Leave the short approach to each harness intact. |
| 163 · Salt Wharf. Load the salt sacks. | Practice | Threes | — | A wide clear under the ingots also gathers Salt. Clearing G4 slides the Coin from H3 to the left. Save a four-card run for building a Three. |
| 164 · The Iron Grille. Open the yard gate. | Combination | Wands | — | Break the grille to open Wands routes or collect Wands while the Iron holds the other pieces in place. |
| 165 · Lamp Oil. Light the loading bay. | Practice | Coins | — | Light the Sulfur early or use the Coins to reach the bottom of a loaded column first. |
| 166 · Nine Lanterns. Signal across the yard. | Nine debut | Fives | — | Try the long diagonal or work the lower rectangle. Keep the longer runs for the requested Fives. |
| 167 · Stone Steps. Clear the steps to the stable. | Combination | Fours | — | Fire a Four through the steps to open a lane. Using up the short runs early makes the next Four harder to build. |
| 168 · The Stable Yard. Bring the foals out together. | Reprise | Cups and both foals | — | Take the Cups rectangle before moving the foals or guide them first to keep both approaches open. |
| 169 · Wheelwright’s Bench. Gather metal for the wheels. | Practice | Twos | — | Spend the small shots below Lead or hold them for Salt. Short fills can replace a spent Two. |
| 170 · The Waybill. Check the cargo before departure. | Hard | Swords | Popess | Sweep a row below the cargo or take the Swords first. A late sweep can gather Salt left along the row. |
| 171 · The Charioteer. Help the driver set off. | Advance debut | Wands | Chariot | Spend the Chariot while all three ingots can move or wait until more Salt is in play. |
| 172 · Two Gates. Open both gates. | Combination | Sixes | Chariot | Use Advance to lower the load or build Sixes while useful runs are still aligned. |
| 173 · Bronze Fittings. Repair the wheel rims. | Practice | Threes | — | Fill for Threes before a fall splits the run. The slide at H6 feeds G6 from H5. Aim those shots beneath the cargo. |
| 174 · The Signal Mirror. Guide the team to the lookout. | Reprise | Coins and both foals | — | Make room for the team or use a reflection to reach the opposite side. Save the Coins that form a route to a harness. |
| 175 · The Customs House. Get the cargo through customs. | Hard | Fives | Emperor | Use Order to fire the available cards or build more Fives first. A poorly timed volley can leave a rank short. |
| 176 · Coastal Road. Catch the lighthouse beam. | Reprise | Fours | Lovers | Move a Four to the heart to reach across the lanes or fire it in place and save Attraction. |
| 177 · The Last Hill. Clear the descent to the sea. | Combination | Swords | Chariot | Drop the cargo with Advance or clear the Swords on the left first. A delayed hit can catch fresh Salt. |
| 178 · Side by Side. Hitch the team for the last mile. | Combination | Cups and both foals | Chariot | Take the Chariot before guiding the foals or clear the lower lane and keep the power. Avoid cutting the final approach to the harness. |
| 179 · The Shipyard. Supply the shipwrights. | Reprise | Threes | Pope | Reach the Pope with a shot to repeat it after the fall or spend the run on another Three. |
| 180 · The Map Case. Deliver the map to the captain. | Finale | Sixes | Chariot | Move the load first or open the lower rows before Advance. Keep a long fill for the last Six. |

## Replay checks

The [saved strokes](../../test/chariot_replays.dart) include a clear, a different opening, a recovery after missing progress and a loss on the last move. On companion deals the table uses the live team. The [order audit](../../test/element_move_orders_test.dart) replays the indicated pair in either order from the same position. The shortest clear is the fastest observed by that audit. The final column counts wins in two groups of 256 [simulated first attempts](README.md#playable-campaign-calibration).

| Level | Turn and interchangeable strokes | Losing opening | Recovery opening | Trump used / saved in moves | Shortest clear | Wins |
|---|---|---|---|---|---|---|
| 161 | 2 · F4 F5 or G4 | A3 A4 → D4 D3 | C6 → B4 E4 E6 B6 B4 | — | 5 | 256 + 256 (100.00%) |
| 162 | 1 · B4 or G6 | G2 F2 E2 E1 D1 → D1 E1 | G2 F2 E2 E1 D1 → B4 | — | 7 | 214 + 201 (81.05%) |
| 163 | 2 · F4 F3 or B4 | F3 G3 → G5 G4 | C5 → C5 | — | 8 | 209 + 190 (77.93%) |
| 164 | 1 · B4 or E3 | G4 F4 → H2 G2 | F4 F3 → B4 | — | 7 | 217 + 204 (82.23%) |
| 165 | 1 · G4 or C5 | H5 H4 → E4 E3 | E5 E4 → C5 | — | 6 | 196 + 206 (78.52%) |
| 166 | 1 · C6 G6 G7 C7 C6 or H4 H5 | G3 G4 → D5 D6 | G7 G6 → A4 A5 | — | 8 | 218 + 208 (83.20%) |
| 167 | 3 · A2 B2 or F4 | E4 E3 → E5 E4 | E4 E3 → C6 | — | 9 | 209 + 200 (79.88%) |
| 168 | 1 · A4 E4 E5 A5 A4 or B3 B2 | F2 F1 → A4 E4 E5 A5 A4 | F2 F1 → A4 E4 E5 A5 A4 | — | 9 | 196 + 200 (77.34%) |
| 169 | 1 · B3 or F6 | D1 C1 → G2 G3 | G2 G3 → B3 | — | 9 | 213 + 219 (84.38%) |
| 170 | 1 · D5 or G3 | C4 → C6 | A6 B6 → B4 | 8 / 8 | 7 | 141 + 135 (53.91%) |
| 171 | 1 · B5 or F5 | D4 → B6 | D2 D3 → G1 G2 | 9 / 11 | 9 | 204 + 222 (83.20%) |
| 172 | 1 · B4 B5 or E4 E5 | D5 → E5 | G2 F2 E2 → B2 | 10 / 15 | 7 | 213 + 214 (83.40%) |
| 173 | 1 · A7 B7 B6 or G5 F5 | C5 C6 C7 → B6 B7 A7 | D4 D3 C3 C2 → D5 | — | 11 | 202 + 202 (78.91%) |
| 174 | 1 · F5 or B6 | E6 H6 H7 E7 E6 → H2 G2 F2 E2 | H2 H1 → E6 H6 H7 E7 E6 | — | 9 | 202 + 208 (80.08%) |
| 175 | 2 · G6 or A2 B2 | B1 F1 F2 B2 B1 → F1 | F1 F2 → E5 | 8 / 12 | 8 | 129 + 121 (48.83%) |
| 176 | 2 · F2 G2 or E1 | A3 E6 → F7 | G5 G6 G7 → E5 | 9 / 6 | 6 | 216 + 210 (83.20%) |
| 177 | 1 · D4 or B6 B7 A7 | E5 E4 → E2 E1 | B4 B3 → D4 | 7 / 6 | 5 | 206 + 205 (80.27%) |
| 178 | 1 · D3 or B6 | B4 A4 A3 → F5 | B4 A4 A3 → D3 | 11 / 9 | 8 | 216 + 218 (84.77%) |
| 179 | 3 · C7 or E5 H5 H7 E7 E5 | G6 → F5 F4 F3 | E7 E6 → G5 | 5 / 12 | 5 | 209 + 208 (81.45%) |
| 180 | 1 · D4 or B4 | C5 → F7 E7 | D7 E7 E6 → D5 | 11 / 17 | 8 | 212 + 214 (83.20%) |

The [touch replay](../../integration_test/chariot_campaign_test.dart) cleared 161–180 on the iPad simulator and the Android emulator. Android used reduced motion after the live frame check missed a cascade and a slower run timed out. The [widget replay](../../test/element_board_ui_test.dart) checked the animation frames separately at 393 × 852 logical pixels.
