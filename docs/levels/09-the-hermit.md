# IX · The Hermit · 201–220

The traveller follows the lighthouse keeper up the cliff to relight the beacon for a boat caught offshore. [Schedule](../campaign.md#playable-hermit-schedule) · [Phosphorus, Fragile Wings and Solitude](../mechanics.md#playable-lighthouse)

## Authored deals

Each [deal](../../assets/puzzles/elements.json) draws all four suits. The [mechanic plan](mechanic-plan.csv) records the opening and refill families. Numbered deals use ranks through Ten. The two opening demonstrations are optional. All four moth journeys are unguided.

| Level and errand | Role | Goals | Opening trump | Decision and payoff |
|---|---|---|---|---|
| 201 · The Empty Quay. Find a spark in the dark. | Phosphorus debut | Phosphorus, Sulfur, Cups | — | Trace C4–F4 to change each form and collect the black crystal. The Cups diamond from F1 collects three crystals in a cascade. |
| 202 · Fragile Wings. Guide the moth to the lamp. | Fragile Wings debut | Moth, Lead, Phosphorus, Wands | Chariot | Lead the moth from B3 through A3 and A2 for a Wand or advance the pair of crystals on row four before moving the ingots. |
| 203 · The Night Watch. Wake the watch. | Practice | Sulfur, Swords | Chariot | The rectangle at F3–G3–G5–F5 clears eleven Swords. Advance gives the kindling powder priority. |
| 204 · The Signal. Send a flash across the bay. | Combination | Phosphorus, Tin, Cups | Empress | Close C1–F1–F3–C3 for two Tin and one Phosphorus, or use the Wands beside the Cup stamp to open the row. |
| 205 · No Answer. Search the horizon. | Hard | Fives, Wands | Emperor, Magician | The rectangle at A1–C1–C4–A4 fires two Fives and clears thirteen Wands. Order fires the same ranks but leaves one more Wand to find. |
| 206 · The Cliff Path. Clear the fallen stones. | Reprise | Lead, Coins | Fool, Popess | The tall Cups rectangle C2–E2–E7–C7 delivers three ingots. Sweep G4 first to change the middle lane and keep the Fool for a stalled turn. |
| 207 · Sea Spray. Wipe the salt from the lens. | Practice | Salt, Copper, Phosphorus | Magician | Use the Magician at G4 for wildcard corners or work from the left under the Iron while the Copper can still be collected. |
| 208 · The Turn. Light the bend in the path. | Moth | Moth, Phosphorus, Coins | Popess | Sweep the crystals at G4 or start from B4 and thread through B5–C5–C6–D6 to clear a Coin and bring the moth down the path. |
| 209 · The Cave. Look for a dry passage. | Combination | Phosphorus, Sulfur, Coins | Popess | The Popess at B3 collects a Coin and a Sulfur. Clearing B4–B5 first turns the book towards the column. |
| 210 · The Silver Thread. Follow the gleam uphill. | Hard | Lead, Silver, Swords | Magician | The Ten at E3 collects two Silver and delivers one ingot. Spend the Magician first for a choice of sweeps. |
| 211 · The Hermit. Meet the lighthouse keeper. | Solitude debut | Phosphorus, Sulfur, Swords | Hermit | Tap E4 for seven isolated Swords or take the adjacent pair at E3–E2 and keep the lantern for the next fall. |
| 212 · The Spare Key. Open the iron gate. | Practice | Copper, Wands | Hermit | Use C4 for six Wands or start with D3–C3 and look for an outline that fires a number across the Iron. |
| 213 · The Oil Store. Fill the oil cans. | Reprise | Sulfur, Salt, Coins | Chariot | Work from F5 to F7 to change the cards beside Mercury or use Advance to collect the powder before it burns. |
| 214 · The Sea Chart. Find the missing boat’s route. | Moth | Moth, Phosphorus, Copper, Cups | — | Follow B3–B4–C4–D4 for a Cup and a black crystal. Flying to B1 avoids the Ink but leaves the crystal behind. |
| 215 · The Lamp Room. Pack a spare wick. | Combination | Salt, Copper, Phosphorus | — | Use D5–E5 to work under the crystals, or trace D6–D7 to collect both grains before they harden. |
| 216 · A Hundred Steps. Polish the reflectors. | Extra Hard | Salt, Copper, Sixes | Justice | Start with E2–D2 to prepare the stamped blank. Firing the Six at D3 instead scores two Sixes and one Salt, leaving the final rank to build. |
| 217 · The Clockwork. Wind the turning gear. | Combination | Lead, Sulfur, Coins | Pope, Magician | The Ten at C4 brings in four Coins and three Sulfur. Transmute first to prepare a second sweep across the delivery lanes. |
| 218 · A Narrow Window. Let the moth in. | Moth | Moth, Cups, Swords | Fool, Justice | The Ten at D4 brings in twelve Cups and fifteen Swords. A short flight to B2 collects a Cup while keeping the two powers available. |
| 219 · One Last Door. Free the rusty latch. | Twist | Fours, Swords | Magician, Empress | Clear E2–E3 to change the fall or use the Magician at B2 to make a route into the blank at G4. |
| 220 · The Lighthouse. Guide the boat home. | Encounter | Salt, Phosphorus, Wands | Magician, Hermit | Spend Solitude at E4 for seven Wands and several crystal hits or take E3–E2 first and wait for new isolated pips. |

## Replay checks

The [saved strokes](../../test/hermit_replays.dart) include distinct clears, alternatives, recoveries and losses on the base deals. Each reference earns three stars. A recovery chooses a lower immediate gain while a better one is available and still wins. The losing routes spend the budget on low-yield strokes while leaving at least one quota open. The [campaign tests](../../test/element_campaign_test.dart) replay these deals with companions disabled. The [companion checks](../../test/companion_test.dart) replay the live moth wins in file order, including an escape. The first earns three stars. Both versions use the same limits and quotas.

On 206 the [Coins-first route](../../test/hermit_replays.dart) waits to open the last Lead lane and wins in 28 moves. The shorter route drops all three ingots on the first stroke. Level 216 has a separate eight-move reference for the scoring-order swap.

The [trump checks](../../test/hermit_replays_test.dart) verify clears with each opening power used and saved on the live deal. The table gives one winning move count in each order. It also checks that each requested rank can be built from a blank. [Move-order checks](../../test/element_move_orders_test.dart) examine alternative scoring strokes separately.

| Deal | Limit | Par | Clear | Alternate | Recovery | Loss | Moth wins in moves | Power used / saved |
|---|---:|---:|---:|---:|---:|---:|---|---|
| 201 | 25 | 16 | 15 | 13 | 12 | 25 | — | — |
| 202 | 24 | 16 | 10 | 10 | 11 | 24 | 10 / 11 / 19 / 12 / 13 / 15 | Chariot 13 / 15 |
| 203 | 25 | 16 | 16 | 18 | 17 | 25 | — | Chariot 17 / 23 |
| 204 | 24 | 16 | 10 | 17 | 17 | 24 | — | Empress 17 / 10 |
| 205 | 16 | 10 | 6 | 7 | 6 | 16 | — | Emperor 6 / 6, Magician 7 / 6 |
| 206 | 30 | 20 | 16 | 20 | 23 | 30 | — | Fool 24 / 23, Popess 24 / 20 |
| 207 | 30 | 20 | 13 | 17 | 20 | 30 | — | Magician 17 / 20 |
| 208 | 25 | 16 | 11 | 12 | 13 | 25 | 16 / 16 / 19 / 19 | Popess 19 / 19 |
| 209 | 25 | 16 | 16 | 18 | 21 | 25 | — | Popess 21 / 17 |
| 210 | 16 | 10 | 8 | 11 | 10 | 16 | — | Magician 8 / 10 |
| 211 | 25 | 16 | 15 | 23 | 23 | 25 | — | Hermit 18 / 23 |
| 212 | 24 | 16 | 7 | 11 | 11 | 24 | — | Hermit 11 / 11 |
| 213 | 26 | 17 | 13 | 13 | 14 | 26 | — | Chariot 14 / 15 |
| 214 | 25 | 16 | 12 | 12 | 12 | 25 | 12 / 17 / 17 / 21 | — |
| 215 | 24 | 16 | 14 | 16 | 16 | 24 | — | — |
| 216 | 11 | 7 | 6 | 8 | 11 | 11 | — | Justice 11 / 6 |
| 217 | 24 | 16 | 10 | 13 | 13 | 24 | — | Pope 13 / 12, Magician 10 / 12 |
| 218 | 30 | 20 | 12 | 13 | 13 | 30 | 14 / 14 / 24 / 20 / 17 | Fool 17 / 20, Justice 17 / 20 |
| 219 | 24 | 16 | 9 | 11 | 13 | 24 | — | Magician 13 / 9, Empress 13 / 9 |
| 220 | 26 | 17 | 8 | 18 | 18 | 26 | — | Magician 22 / 25, Hermit 22 / 25 |

The [device replay](../../integration_test/hermit_campaign_test.dart) cleared all twenty deals in English with reduced motion on the iPad test simulator and Android phone emulator. It covered the launch previews, the four moth journeys, the Hermit award and the return to the path. The [widget tests](../../test/hermit_widget_test.dart) replayed the chapter at 393 × 852 and checked opening gestures on 201, 202 and 211 at 360 × 740 in English, Spanish and Portuguese.

## Winning choices

All 236 free turns on the reference clears have a winning alternative that scores or improves the next scoring stroke. The two strokes shown also work in either order from the indicated turn, with play allowed to diverge after the swap. The [audit](../../test/element_move_orders_test.dart) also checks for different orders of goal completion.

| Level | Free reference turns with a winning alternative | Paid turn of swap | Stroke A | Stroke B | Paid moves to clear, AB / BA |
|---|---:|---:|---|---|---:|
| 201 | 15 | 1 | F2 | C3 | 16 / 12 |
| 202 | 10 | 1 | B3 B4 C4 C5 D5 E5 F5 F6 | G4 H4 | 14 / 13 |
| 203 | 16 | 1 | F5 F4 F3 G3 | C3 D3 D4 | 25 / 17 |
| 204 | 10 | 2 | D6 | G2 | 16 / 18 |
| 205 | 6 | 1 | E6 | B3 | 11 / 12 |
| 206 | 16 | 1 | B4 C4 C5 B5 B4 | G6 G7 | 14 / 18 |
| 207 | 13 | 3 | F2 F3 F4 | G3 H3 | 12 / 12 |
| 208 | 16 | 1 | G3 G2 G1 | B4 A4 A5 A6 | 17 / 15 |
| 209 | 16 | 1 | C1 C2 | G5 H5 | 17 / 16 |
| 210 | 8 | 1 | D5 | G3 H3 | 15 / 15 |
| 211 | 15 | 1 | E4 | C7 D7 | 20 / 20 |
| 212 | 7 | 1 | D2 | A3 A4 | 14 / 15 |
| 213 | 13 | 1 | D4 | B5 B6 | 14 / 10 |
| 214 | 12 | 1 | B5 B4 | H5 H4 | 17 / 21 |
| 215 | 14 | 1 | D6 D7 | E4 F4 | 23 / 14 |
| 216 | 8 | 3 | A3 B3 | C5 | 11 / 9 |
| 217 | 10 | 1 | C4 | G5 H5 | 10 / 17 |
| 218 | 14 | 1 | D2 | B3 B4 A4 A5 | 20 / 30 |
| 219 | 9 | 1 | B3 H3 H4 B4 B3 | E4 | 11 / 14 |
| 220 | 8 | 1 | B3 B4 | C5 C6 | 11 / 12 |

The [pace tests](../../test/campaign_pace_test.dart) use seeded expert play to verify three-star wins on Skilled, Blazing and Master. On 211 the Blazing test replays a specific 16-move clear beginning with Solitude. The expert simulation found no three-star Blazing win in 10,000 seeds on that deal. Master uses a seeded expert win.

## First attempts

Each group of 256 [simulated average players](README.md#playable-campaign-calibration) carried its practice and pace through Justice before entering the chapter. The moth was active. The two groups use different decision seeds. The [full campaign audit](../../test/element_play_calibration_test.dart) recorded 7,661 simulated wins in 10,240 chapter attempts. Each board met its own difficulty band. These rates measure simulation, and human difficulty remains unverified.

| Deal | First wins | Holdout wins | Combined |
|---|---:|---:|---:|
| 201 | 204 | 205 | 79.88% |
| 202 | 211 | 214 | 83.01% |
| 203 | 208 | 198 | 79.30% |
| 204 | 203 | 200 | 78.71% |
| 205 | 138 | 127 | 51.76% |
| 206 | 211 | 204 | 81.05% |
| 207 | 210 | 191 | 78.32% |
| 208 | 202 | 207 | 79.88% |
| 209 | 214 | 211 | 83.01% |
| 210 | 120 | 128 | 48.44% |
| 211 | 194 | 204 | 77.73% |
| 212 | 218 | 210 | 83.59% |
| 213 | 197 | 216 | 80.66% |
| 214 | 195 | 205 | 78.13% |
| 215 | 199 | 211 | 80.08% |
| 216 | 78 | 71 | 29.10% |
| 217 | 200 | 203 | 78.71% |
| 218 | 207 | 209 | 81.25% |
| 219 | 203 | 222 | 83.01% |
| 220 | 211 | 202 | 80.66% |

The hardest goals to finish on 205, 210 and 216 were Wands (233 of 247 losses), Lead (212 of 264) and Sixes (287 of 363). On 215, Phosphorus and Salt were nearly tied at 50 and 49 unfinished quotas across 102 losses. On 220, all 99 failed attempts ran short of Salt. The moth was still away from the lamp in two losses on 208 and three on 218. A loss may leave more than one goal unfinished.

A recovery check followed 32 simulated average players through the campaign with decision seeds 0–15 and 10000–10015. On 510 of the 640 Hermit attempts, players considered a legal scoring move and chose a move with no visible goal progress at least once. They still won 382 of those 510 attempts (74.90%). Each attempt counts once, regardless of how many opportunities the player missed.
