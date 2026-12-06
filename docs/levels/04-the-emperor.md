# IV · The Emperor · 101–120

The road from the orchard reaches a broken bridge. The Emperor takes the traveller through the gatehouse, out to the piers and along the scaffold. At the eastern abutment the two crews bring the span together, then the first orchard cart crosses. [Campaign schedule](../campaign.md)

## Authored playtest deals

Every deal asks for Salt, Sulfur, Iron sections and the listed numbered rank. Powder Barge and Counterweight House also ask for Copper. The opening locations and supply are fixed. Only 101 has compulsory strokes. The Emperor’s opening at 111 is an optional guide, and its first clear awards the trump. [Playable catalog](../../assets/puzzles/elements.json) · [Mechanics](../mechanics.md) · [Trumps](../trumps.md)

| Place and errand | Role | Rank | Opening decision and payoff |
|---|---|---|---|
| 101 · Gatehouse Grille. Open the grille at the bridge gate. | Iron and barriers | 2 | After the two guided shots, close the Wand rectangle from B4 to F6 across the new gap at D4, or feed the two Coins into A2 and leave the rectangle on the board. |
| 102 · Rivet Bench. Clear the bent bars from the rivet bench. | Practice | 3 | The mixed trace through D3–E4 gathers both powders. The Three at D4 instead bends C3, collects Salt and advances the Three quota. |
| 103 · West Pier. Clear the western pier. | Combination | 4 | Turn the spark through C4–D4–D5–C5 to collect both powders and bend E4. The Four at G4 also bends E4 and earns rank credit, leaving the powder for another stroke. |
| 104 · Powder Barge. Unload the powder barge. | Combination | 3 | Send a spark from B2 to bend C4 on the barge. The Four at E5 instead bends C5 and collects both pieces of Copper before they cool. |
| 105 · Watchman’s Step. Open the steps to the watch post. | Rest | 2 | Fire the Two at C3 directly, or close the Cups rectangle from B2 to E5 around it. Both open C4 and bend D4. Their different refills leave different approaches to the remaining powder. |
| 106 · Scaffolder’s Walk. Free the scaffold braces. | Press reprise | 4 | Put four Cups into the press at D4 before firing, or spend the ready Four at D5 for two Salt and a bent brace at D3. |
| 107 · Low Arch. Cut a passage beneath the low arch. | Combination | 6 | The wide Cups rectangle crosses the arch and sets off a Six, bending D3. The mixed trace below it collects both powders and keeps the Six in position. |
| 108 · Surveyor’s Loft. Sight the far bank from the loft. | Popess reprise | 4 | Gather the Salt at B3–C3 and let the book turn, or fire the Four at D6 up the sightline to bend D4. A later book can reach along the loft from a new position. |
| 109 · Flood Channel. Clear the flood channel. | Extra Hard | 4 | The Four at D5 starts a chain that breaks F5 on the far bank and bends B5 on the near bank. Taking the Sulfur pair across row 3 first keeps the Four but changes the fall before it fires. |
| 110 · Mason’s Break. Sort the mason’s tools. | Rest | 2 | Trace the four Wands from A4 into C2 to leave a Four on the bench, or gather the lower Salt pair while the ready Two is still at E3. |
| 111 · The Emperor’s Order. Call the bridge crew to work. | Order | 2 | Call the Emperor at D4 to fire all four suits and open E4 immediately. Firing the Three at F3 alone bends E4 and preserves Order. Both routes clear, and the Emperor can also be saved throughout. |
| 112 · Muster Yard. Open the muster yard. | Practice | 2 | Fill C3 with four Cups before calling Order, or gather Salt at E5–D5 and give the two ready Twos time to settle. |
| 113 · Cable Gallery. Free the cable drum. | Press reprise | 4 | Four Cups can reach the press at C6 before the crew fires. Calling Order from C2 straight away opens D4 and bends E5, with no filled press in that volley. |
| 114 · Hoist Tower. Raise the hoist. | Combination | 6 | Take both powders with the mixed trace from B5 and save the book, or use its row from F5 first. The two clears call Order with the book in different positions. |
| 115 · Tea on the Terrace. Set out tea for the crew. | Rest | 3 | Gather the terrace Salt pair at D5–C5. The Three at E2 offers an immediate shot that bends D3 and earns its rank instead. |
| 116 · Cantilever. Release the cantilever braces. | Combination | 4 | The four-piece mixed trace under the cantilever harvests both powders. Sending four Cups into F4 leaves a Four for a later Order while the supports hold. |
| 117 · Counterweight House. Uncover the counterweight. | Extra Hard | 5 | The Four at E5 starts a chain that fires a Five and opens F5. It leaves the cooling Copper to collect. Taking the Sulfur at C5–B5 first preserves both ready cards and lets the counterweight settle. |
| 118 · East Abutment. Seat the stones at the eastern end. | Hard | 4 | Calling Order at D6 bends the left anchor B4. The Four at D4 on its own bends three sections across the two abutments before another card falls. |
| 119 · Cart Inspection. Inspect the orchard cart’s wheels. | Rest | 2 | Pack three Wands into C4 before calling Order, or collect both powders along row 5 while the two Twos wait above the grille. |
| 120 · The First Crossing. Open the bridge for the first orchard cart. | Encounter | 4 | Fill the press at D6 with two Wands and include it in the next Order. Calling from D4 immediately instead breaks both eastern sections and bends both western sections. The Iron quota requires an opening on each bank. |

## Replay and calibration evidence

Each saved route starts from a fresh deal. The four move counts are paid strokes and include the guide. The clear, alternate and recovery each meet every goal. The fourth win and the loss use the entire move allowance. The miss column compares an actual stroke on the winning recovery route to a higher-scoring option available on that turn. The final column counts wins by the limited-scan player for seeds 0–511 and 10000–10511. [Saved strokes](../../test/bridge_replays.dart) · [Replay and calibration checks](../../test/element_campaign_test.dart)

| Level | Tier | Base par | Clear / alternate / recovery / last-move | Recoverable miss → higher-scoring option | Outstanding at limit | Clears per 512, calibration / verification |
|---|---|---:|---|---|---|---|
| 101 | Normal | 22 | 12 / 12 / 14 / 25 | C2 B2 A2 → E1 F1 | 4 salt | 378 / 373 |
| 102 | Normal | 21 | 8 / 14 / 14 / 26 | E4 E3 D3 D2 → D2 D3 E3 E4 | 5 salt, 1 iron | 382 / 377 |
| 103 | Normal | 19 | 8 / 10 / 11 / 25 | C5 C4 D4 → C4 D4 D5 C5 | 1 iron | 403 / 363 |
| 104 | Hard | 14 | 7 / 9 / 13 / 18 | B3 → B2 C2 C3 | 1 iron | 256 / 245 |
| 105 | Normal | 21 | 11 / 12 / 13 / 25 | D3 → B2 E2 E5 B5 B2 | 7 salt | 372 / 371 |
| 106 | Normal | 24 | 11 / 12 / 14 / 28 | C5 B5 → D5 | 2 salt, 2 sulfur, 1 iron | 378 / 378 |
| 107 | Hard | 14 | 8 / 9 / 11 / 17 | D5 C5 C6 D6 → A2 F2 F5 A5 A2 | 1 salt | 240 / 252 |
| 108 | Normal | 20 | 8 / 11 / 10 / 24 | C3 B3 → E4 E5 F5 | 3 salt | 395 / 384 |
| 109 | Extra Hard | 8 | 7 / 7 / 9 / 10 | D4 E4 E5 D5 D6 → F1 F2 | 3 salt, 1 sulfur | 113 / 106 |
| 110 | Normal | 22 | 10 / 11 / 12 / 29 | A4 B4 B3 B2 C2 → D2 D3 | 1 iron | 386 / 388 |
| 111 | Normal | 22 | 12 / 12 / 14 / 25 | A2 D2 D5 A5 A2 → F1 F2 | 4 salt | 370 / 387 |
| 112 | Normal | 22 | 10 / 10 / 15 / 28 | D2 → F2 F3 | 3 salt | 385 / 370 |
| 113 | Hard | 16 | 8 / 9 / 10 / 19 | F4 → C2 | 1 salt | 263 / 277 |
| 114 | Hard | 14 | 7 / 7 / 9 / 17 | C5 D5 E5 → B5 C5 D5 | 1 salt | 274 / 265 |
| 115 | Normal | 23 | 9 / 13 / 13 / 28 | E2 → E4 F4 | 1 salt | 399 / 381 |
| 116 | Hard | 16 | 7 / 10 / 10 / 19 | C5 C6 D6 → C5 D5 D6 C6 | 1 sulfur | 249 / 252 |
| 117 | Extra Hard | 13 | 6 / 10 / 11 / 15 | B3 → E5 | 2 salt | 137 / 115 |
| 118 | Hard | 17 | 9 / 10 / 11 / 20 | D4 → D6 | 6 salt, 1 iron | 246 / 242 |
| 119 | Normal | 22 | 9 / 10 / 12 / 30 | B5 C5 D5 → B5 C5 D5 E5 | 2 salt | 388 / 380 |
| 120 | Hard | 16 | 8 / 8 / 11 / 20 | A6 B6 C6 D6 → F2 | 5 salt | 254 / 262 |

The saved power routes compare firing a dealt trump with holding it through the clear. On 111 Order can fire on the opening move, fire after the Three has shifted the board, or stay unused. The Extra Hard checks replay the highest immediately scoring move in board order, then repeat with 128 shuffled tie breaks. [Bridge deal tests](../../test/bridge_deals_test.dart)

| Level | Dealt trump | Moves using / saving |
|---|---|---|
| 108 | Popess | 8 / 12 |
| 111 | Emperor | 12 / 13 |
| 112 | Emperor | 10 / 13 |
| 113 | Emperor | 8 / 13 |
| 114 | Emperor | 7 / 8 |
| 114 | Popess | 7 / 7 |
| 115 | Emperor | 9 / 10 |
| 116 | Emperor | 8 / 7 |
| 117 | Emperor | 8 / 6 |
| 117 | Empress | 8 / 6 |
| 118 | Emperor | 9 / 10 |
| 119 | Emperor | 9 / 10 |
| 120 | Emperor | 8 / 11 |
