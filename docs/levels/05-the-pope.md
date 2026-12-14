# V · The Pope · 121–140

The traveller brings Tin and Copper to the casting floor. After the pour, the Pope tests the sound in the chapel and leads the crew up the tower. A single deal rings the bells. The last painting shows them in motion. [Schedule](../campaign.md#playable-pope-schedule) · [Mechanics](../mechanics.md#playable-bell-foundry) · [Rite](../trumps.md#the-pope-in-the-element-campaign)

## Authored playtest deals

Each board asks for Salt, Sulfur, Tin and the rank shown below. Copper appears in the supply on the boards that request it. Iron stays fixed until broken. All four suits, blanks and unlocked ranks use the measured supply in the [catalog](../../assets/puzzles/elements.json). The ceiling rises from Six to Seven at 126. Only 121 requires the opening shot. The suggestion at 131 can be ignored. The trump column lists the dealt powers, including the second cross on the award board. All unmarked deals use familiar rules.

| Place and errand | Role | Rank and extra goals | Trump | Decision and payoff |
|---|---|---|---|---|
| 121 · The Tin Merchant. Gather Tin for our bells. | Tin debut | 2, Copper | — | Fire C3 to gather the metal across row 3. Use the pair at F6 to open that column or keep the lower Wands together for a longer trace. |
| 122 · Weighing Scales. Balance the two pans. | Practice | 2, Copper | — | The Two at B3 hits Tin beside Copper. The Four at E5 reaches up the right column and starts the fall on the other side. |
| 123 · The Copper Store. Bring me the last of the Copper. | Combination | 5, Copper | — | Fire the Five at D3 while the metals still line up, or soften the powder at B3–C3. Waiting can turn an ingot into a Coin. |
| 124 · Furnace Mouth. Feed the fire before it dies. | Hard | 4 | — | Fire E4 before the hot Sulfur burns out, or close the lower rectangle from A5 to F7 to set off the Five and save the Four. |
| 125 · The Pewter Cup. Mend my old cup. | Rest | 2 | — | Trace the Salt from D5 towards B4, or start at C4 and take the lower grains first. Each fall leaves a different approach to the Twos. |
| 126 · Seven Measures. Fire a Seven to test the mould. | Rank rise | 7, Copper | — | D4 shows the Seven requested by the tray. Fire it across the Tin lines, or take the Cups at B2–A2 and see which metals fall into reach. |
| 127 · The Clay Mould. Shape the lip of the bell. | Practice | 7 | — | Feed seven Wands into F2 or E4. The higher shot reaches the top row. E4 reaches the lower Tin. The ready Five trades that setup for an immediate ring. |
| 128 · The Bronze Pour. Fill the mould with bronze. | Grow reprise | 7, Copper | Grow | Use C4 to turn D4 into a Seven before the pour, or close the lower rectangle from C5 to H7 and look for a later Seven. |
| 129 · The Cooling Pit. Cool the bronze in the trough. | Extra Hard | 4, Copper | — | B2 reaches the Tin on row 2 before the ingot changes. The Six at D4 reaches the lower metal and arms the Four, which then fires from its landing cell. |
| 130 · The Founder’s Lunch. Share a loaf with the crew. | Rest | 3 | — | The Two at C3 opens the left side. Collecting A5–C5 first can drop the Three closer to the remaining Tin. |
| 131 · The Rite. Let one bell answer another. | Rite debut | 2 | Rite ×2 | Fire the Two at C4 for rank credit and a close repeat, or the Four at E4 for a wider reach. A later cross gives another chance. |
| 132 · The Side Chapel. Test the echo in the chapel. | Practice | 5 | Rite | E4 repeats a Five around the cross. The Two at C3 reaches it from the other side but leaves the Five to collect its own rank later. |
| 133 · The Iron Grille. Open the way to the tower. | Combination | 5, Iron | Rite | D2 repeats over the Iron and breaks the centre of the grille. B4 bends a side bar first, keeping the Five available above it. |
| 134 · The Painted Ceiling. Send a note up to the stars. | Combination | 7 | Rite | D4 can repeat the Seven as the ceiling fills again. Taking B1–C1 first changes the left side and keeps that blast available. |
| 135 · The Cloister. Call the crew in from the garden. | Book reprise | 4, Copper | Book | Sweep row 4 from D4 while Copper is still present, or close A1–D3 first to fire the Five and turn the book towards the stairs. |
| 136 · The Spiral Stair. Carry the ropes up the stairs. | Twist | 6 | Rite | B4 reaches the cross across the landing. The Six at E5 can reach diagonally past the gap, but starting there changes the target of the repeat. |
| 137 · The Bell Frame. Fasten the oak beams. | Press reprise | 4 | Rite | Build a Four in D4 from the Wands beside the press. It will stay aligned with the cross. The ready Four at B5 can clear space sooner. |
| 138 · The Great Hoist. Raise the heavier bell. | Hard | 4, Copper | Order and Rite | Order at C5 queues the whole hoist. Firing the Seven at G5 first leaves control over when the other cards reach the cross. |
| 139 · The Silent Tower. Free the clapper before dawn. | Reprise | 7, Copper | Rite | The Seven at E4 can sound twice while Copper is still present. The Four at B6 collects metal first but moves the pieces above. |
| 140 · The First Peal. Ring the bells at dawn. | Encounter | 7, Copper | Rite | Put the Seven and cross on the top edge of the A4–G7 rectangle, or start with the Five at F6 to change the fall before the bells ring. |

## Replay evidence

[Saved strokes](../../test/foundry_replays.dart) start with an empty reserve. Counts are paid moves. A star marks a win at or below par. A dagger marks a win on the last move. The miss column pairs a weaker choice in the recovery route with the next scoring stroke. The loss column gives the unfinished counters at the limit. The two order routes complete a pair of targets in opposite orders. [Route checks](../../test/foundry_deals_test.dart) · [Free choices and independent strokes](../../test/element_move_orders_test.dart)

| Deal | Clear | Alternate | Recovery | Miss → response | Last move | Loss | No diamond | Goal orders |
|---|---:|---:|---:|---|---:|---|---:|---|
| 121 | 16★ | 24† | 22 | F2 G2 G3 F3 → B2 C2 C3 D3 | 24† | 24, short 1 Tin | 16★ | 19★ / 23 |
| 122 | 16★ | 21★ | 21★ | E5 → C1 C2 D2 | 26† | 26, short 1 Tin | 17★ | 24 / 21★ |
| 123 | 11★ | 14★ | 14★ | D3 → C1 C2 | 24† | 24, short 1 Salt | 12★ | 12★ / 16★ |
| 124 | 8★ | 11★ | 9★ | B2 F2 F5 B5 B2 → B1 F1 F4 B4 B1 | 16† | 16, short 1 Salt | 8★ | 15 / 15 |
| 125 | 13★ | 23 | 23 | C4 D4 D5 D6 → E2 D2 C2 | 24† | 24, short 1 Tin | 13★ | 19★ / 24† |
| 126 | 14★ | 22 | 22 | C2 D2 D5 C5 C2 → C1 F1 F4 C4 C1 | 24† | 24, short 1 Salt | 14★ | 24† / 22 |
| 127 | 11★ | 17★ | 17★ | C1 C2 D2 D3 E3 F3 F4 E4 → E4 | 24† | 24, short 1 Tin | 11★ | 16★ / 15★ |
| 128 | 12★ | 16★ | 16★ | C4 → C3 | 24† | 24, short 1 Salt | 12★ | 15★ / 14★ |
| 129 | 8★ | 10 | 10 | C3 B3 B4 C4 → C2 B2 B3 C3 | 11† | 11, short 1 Salt | 10 | 10 / 11† |
| 130 | 16★ | 23 | 21★ | B5 B4 B3 C3 → C3 B3 B4 B5 | 24† | 24, short 1 Tin | 16★ | 23 / 24† |
| 131 | 11★ | 18★ | 18★ | A3 B3 → A6 A7 | 24† | 24, short 1 Salt | 11★ | 14★ / 24† |
| 132 | 11★ | 24† | 11★ | D1 C1 B1 B2 → A1 G1 G5 A5 A1 | 24† | 24, short 1 Salt | 11★ | 18★ / 23 |
| 133 | 16★ | 23 | 21 | C3 B3 B4 B5 → C1 B1 B2 C2 | 24† | 24, short 1 Tin | 16★ | 24† / 18★ |
| 134 | 11★ | 14★ | 17★ | C1 C2 B2 B3 → C6 C5 B5 B6 | 24† | 24, short 1 Salt | 11★ | 21★ / 15★ |
| 135 | 15★ | 22 | 17★ | D4 → C3 | 24† | 24, short 1 Tin | 15★ | 23 / 22 |
| 136 | 11★ | 20 | 20 | A8 A7 A6 → B5 A5 A4 A3 | 24† | 24, short 1 Tin | 15★ | 14★ / 24† |
| 137 | 15★ | 24† | 19★ | A1 B1 C1 D1 → C1 G1 G3 C3 C1 | 24† | 24, short 1 Tin | 15★ | 19★ / 24† |
| 138 | 10★ | 15★ | 12★ | B4 B3 B2 C2 → B2 G2 G6 B6 B2 | 17† | 17, short 1 Tin | 10★ | 17† / 11★ |
| 139 | 13★ | 17★ | 17★ | B6 → E4 | 24† | 24, short 1 Tin | 13★ | 16★ / 13★ |
| 140 | 11★ | 24† | 21 | F6 → C4 F4 F5 C5 C4 | 24† | 24, short 1 Tin | 11★ | 24† / 24† |

## Power choices

| Deal | Power | Used | Left unused |
|---|---|---:|---:|
| 128 | Grow | 13★ | 12★ |
| 131 | Rite | 11★ | 18★ |
| 132 | Rite | 11★ | 23 |
| 133 | Rite | 16★ | 24† |
| 134 | Rite | 11★ | 21★ |
| 135 | Book | 15★ | 15★ |
| 136 | Rite | 11★ | 15★ |
| 137 | Rite | 15★ | 17★ |
| 138 | Rite | 10★ | 17† |
| 138 | Order | 10★ | 11★ |
| 139 | Rite | 13★ | 15★ |
| 140 | Rite | 11★ | 19★ |

On 127 the seven-pip fill route clears in 11. On 131 the first shot from C4 clears in 15 and the first shot from E4 in 22. The route with two repeats clears in 11. On 138 the combined Order and Rite route clears in 10. These are achieved routes. The [difficulty report](README.md#playable-campaign-calibration) uses simulated attempts. Human first attempts remain unmeasured.

## Playtest checks

The calibration covers the rule that a shape hits each element on its edge or inside it once. Tin on an edge also gathers aligned metals. Rebalancing changed the quotas and par while keeping all twenty layouts, deal seeds, move limits and difficulty tiers. The [move-order checks](../../test/element_move_orders_test.dart) require a winning alternative at every free decision on the reference route and independent scoring strokes in both orders.

Each profile played two cohorts of 256 attempts per deal. With the same opening and supply, the profiles differ in the strokes they notice and how often they choose weaker moves.

| Tier | Deals | Average-player clears | Learner clears |
|---|---:|---:|---:|
| Normal | 17 | 81.7% | 52.6% |
| Hard | 2 | 49.0% | 20.1% |
| Extra Hard | 1 | 26.8% | 6.2% |

On 129 the average-player profile cleared 137 of 512 attempts (26.8%). Only 4 of 72 holdout wins earned three stars (5.6%). Par stays at nine to preserve all three ratings within eleven moves. The reference route takes eight moves, the recovery takes ten and the last-move win takes eleven. Check the three-star rate in playtests.

On 133 the average-player profile cleared 422 of 512 attempts (82.4%) and the learner cleared 264 (51.6%). On 140 the average-player profile cleared 404 of 512 attempts (78.9%) and the learner cleared 223 (43.6%). Watch how often first-time players connect the cross to the incoming metal on the final deal.

The [foundry device replay](../../integration_test/foundry_campaign_test.dart) passed on an iPhone 18 Pro simulator running iOS 27.0, in English with the Scenic deck. It checks the preview, gestures, targets, first-clear award, win and return to the path. The chapter shares its scenery and gameplay with Minimal. The [Android-sized widget replay](../../test/element_board_ui_test.dart) also cleared all 140 boards at 393 × 852. Physical devices and the Android runtime remain unchecked.
