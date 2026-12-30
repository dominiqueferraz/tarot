# Goal combinations · December 30 · version 112

The owner asked for a review of pip reliance and opportunities to chain elements and obstacles. This is a design experiment on `160dfaa`. No catalog, rule or balance change is approved here.

**Start with 247.** Both Silver pieces start under Ink at F3 and F4. In a trial with Bell, Ink and Silver as goals, tracing E3–E4–D4 advanced only Bell. Swap F4 with the Sword at C3, leaving the Ink in place. Now the Bell can echo the exposed Silver at C3, which strikes F3 across the row. The same stroke advances Bell, Silver and Ink in two waves on each of three draws. This is preferable to asking for Phosphorus from a slow supply with none showing at launch.

## Where suits take over

The [deal review](goal-review-112.csv) compares every numeric goal set. Companions stay separate. A deal counts once in the suit column even with several suits. The trial is deliberately aggressive to test whether changing objectives alone produces more combinations.

| Chapter | Deals | Any suit | Multiple suits | Any suit in trial |
|---|---:|---:|---:|---:|
| Fool | 24 | 16 | 4 | 16 |
| Magician | 26 | 15 | 1 | 10 |
| Popess | 25 | 22 | 5 | 17 |
| Empress | 25 | 23 | 13 | 15 |
| Emperor | 20 | 17 | 8 | 11 |
| Pope | 20 | 18 | 9 | 7 |
| Lovers | 20 | 19 | 8 | 8 |
| Chariot | 20 | 17 | 6 | 6 |
| Justice | 20 | 18 | 9 | 7 |
| Hermit | 20 | 18 | 6 | 4 |
| Wheel | 20 | 18 | 6 | 2 |
| Strength | 20 | 19 | 8 | 3 |
| All | 260 | 220 | 83 | 106 |

Every planned obstacle already has a goal. The 40 planned element appearances without their own goal include 13 Tin, seven Silver and one Antimony across 18 deals with at least one of those three reactive pieces. Some are better as tools. For example, 127 starts with two Tin and no Tin refill. A three-Tin target would be impossible with that supply.

## Which combinations to try

- **001–050** Keep the opening suit lessons. On 037 a diamond already advances Salt, Sulfur and Gilding. Compare that task without Swords.
- **051–120** Start pruning double suits around the Empress. Keep a suit when it creates a timing decision. On 105, collecting Copper competes with waiting for it to become Coins. On 112, keep one suit while testing how a Scroll release reaches Stone or Vines.
- **121–200** Try 137 and 179 first. Both already supply Tin. On 137 replace 57 Wands with Tin alongside Bell and Iron. On 179 replace 36 Wands with Tin alongside Bell, Salt and Stone. G7–H7–H6 advanced Bell, Stone and Tin on all three trial draws and Salt on two. Keep a separate eye on Iron damage before destruction, which gives no counter credit.
- **201–240** On 212 try Tin in place of Wands. B5–C5–C6 advanced Salt, Flower and Tin together. Use 222 and 237 as contrasting examples. C1–C2–D2 on 222 advances Antimony, Silver and Tin in one wave. E2–E3–E4 on 237 advances Antimony, Bell and Cogwheel across four. On 238, moving Tin out from under the Scroll at E7 to D4, D7, E6 or F3 still gave only one counter in the best sampled opening. Revisit the surrounding pieces.
- **241–260** Try the exposed Silver on 247. Preserve the payoff on 256 where C4 advances Zinc, Stone, Iron and Mercury. On 260 test the elastic route through Zinc and Salt without the extra Wands quota.

## What the experiment establishes

The trial changed 152 goal sets in memory. It kept the existing quantities for retained goals, tried three units for each new element and preserved companions, budgets, layouts and supplies. The CSV shows this first trial, including Phosphorus on 247. The Silver swap and the four 238 swaps were separate follow-ups. Gold means the nugget counter. The trial retains at least two counters from 011 and fits six slots including companions.

For each live and trial deal, use standard pace and refill seeds 1, 2 and 3. From a fresh ElementDeal enumerate options with trace depth four and optional guide following disabled. Replay each path through prepareMove and playPrepared on a fresh matching deal. Rank by the number of distinct non-suit counters increased from settlement, then favour cascades and more resolution waves. The CSV counts draws with at least two such counters advancing in one opening action and shows the first draw's trial example. Zero waves can occur on an ordinary trace. No credit here for partial damage, companion movement or setup. This search sees the result and does not model player choice.

**The same 70 deals showed joint progress on all three draws in both versions.** Only six had a top example with multiple waves and joint progress on all three draws in both versions (137, 179, 223, 237, 243 and 260). Dropping a quota can focus attention, but cannot expose a covered piece. Test placement and reachable follow-up hits alongside goal changes. These counts describe sampled openings only.

Across ten pace and retry settings and the same three draws, the trial passed the minimum of three and refillable opening stock plus credit checks. Replaying the authored guide paths left every counter unfinished after each step. This does not establish independent work, later supply, alternative wins or difficulty. Changing suit goals can change adaptive recovery, pace adjustments and Bell targeting. Recheck those effects through full runs before adopting any set.
