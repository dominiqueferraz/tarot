# Mechanics

This is the master reference for the rules of Tarot Squared. Record every new or changed rule here, with its conditions, effects, turn order and interactions. [Trump powers](trumps.md) · [When each rule arrives](campaign.md#schedule) · [Product requirements](product-requirements.md)

| Status | Meaning |
|---|---|
| **Adopted** | Decided for the indicated ruleset. [Build status](#build-status) |
| **Proposed** | Drafted here. Needs explicit approval before its debut. |

Unmarked rules are Adopted. Adoption records the design decision. See the [campaign checklist](levels/campaign-checklist.md) for current discrepancies and the [December 28 review](levels/campaign-checklist.md#december-28-review) for the earlier comparison with board version 90.

## Object classification

On December 30 the owner requested shared behavior for all existing objects, preserving the current rules. The [object registry](levels/objects.csv) supplies the policies used by the engine. The [mechanic schedule](levels/mechanics.csv) groups objects for authoring. Family alone cannot distinguish a barrier from a cover, or a fixed piece from one that falls.

| Registry fields | Shared behavior | Implementation |
|---|---|---|
| `family`, `removal`, `target` | Determine trace and effect eligibility. A material can be a pip target. A surface intercepts hits before the underlying tile. Ordinary targets use their own removal policy. | [Tile predicates](../lib/fool/element_level.dart), [stroke inspection](../lib/fool/element_deal.dart) |
| `supply` | Choose ordinary draws, collectible quotas, later batches or [opening-only stock](#opening-only-stock). | [Object registry](levels/objects.csv), [delivery](../lib/fool/element_batches.dart) |
| `occupancy`, `mobility` | Distinguish pieces, covers, floors, terrain, escorts and edges. Hold fixed pieces, move attached covers and their progress with a host, clamp a card or deliver it. A removed surface that occupies the whole cell leaves a hole. | [Layer state](../lib/fool/element_layers.dart), [gravity](../lib/fool/element_gravity.dart) |
| `role`, `footprint`, `companion` | Check compatibility across openings, goals and supplies. | [Object mix](../lib/fool/element_level.dart), [catalog checks](../test/object_types_test.dart) |
| `propagation`, `reaction` | Choose growth by conversion, branching, pooling, contact or an ordered route independently of compatibility. Select which hit effects chain and which trigger a special action. | [Turn order](../lib/fool/element_deal.dart), [waves](../lib/fool/element_cascade.dart) |
| `scoring` | Identify eligible goals, credit on collection, breakage, hit, pairing or delivery, count remaining obstacles and track release, area or route progress. Escort arrival uses the companion rules. | [Settlement](../lib/fool/element_gravity.dart), [marks](../lib/fool/element_marks.dart), [escort](../lib/fool/element_escort.dart) |

**Compatibility.** On December 30 the owner confirmed one contaminant and one spreader may coexist, including as goals. The owner subsequently classified Canals as spreaders alongside Gilding. Multiple Canal routes count as one mechanic. Never combine two of either role. This supersedes the December 29 grouping. An aid uses neither slot. Board size and companion eligibility are independent constraints.

| Object | Role and action | How to resolve it | Implementation |
|---|---|---|---|
| Ink | Contaminant that covers pieces in pools | Hit the stain to release its host. Count remaining stains. | [Growth and takeover](../lib/fool/element_deal.dart), [wave resolution](../lib/fool/element_cascade.dart) |
| Vines | Contaminant that traps pieces | Cut the cover with a hit. Count remaining branches. | [Growth](../lib/fool/element_vine.dart), [release](../lib/fool/element_gravity.dart) |
| Mercury | Contaminant that converts pips | Collect the bead by trace, matching outline or hit. Newly converted beads do not undo credit. | [Settlement](../lib/fool/element_gravity.dart) |
| Gilding | Spreader that extends a floor marking through contact | Cover the playable area. Pieces can still fall and clear above it. | [Contact and progress](../lib/fool/element_marks.dart) |
| Canals | Spreader that fills an ordered floor route | Hit the next gate on each route. Count newly filled squares. | [Route and progress](../lib/fool/element_marks.dart) |
| Flowers | Falling piece, hit surface and aid | One hit removes the Flower and sends three seeds. No host is uncovered. | [Seed targets](../lib/fool/element_cascade.dart), [refill](../lib/fool/element_gravity.dart) |

A Scroll also intercepts a hit. It covers a host, falls with it and needs consecutive hits. A Shutter stays fixed and keeps partial progress across misses. Neither needs a separate obstacle family.

### Removal strategies

| Objects | Resolution | Implementation |
|---|---|---|
| Pips, wildcards, numbered cards | Trace, inherit a match or fire. A numbered blast can arm another card. | [Stroke](../lib/fool/element_deal.dart), [waves](../lib/fool/element_cascade.dart) |
| Ordinary, stamped, cracked and press blanks | Fill, respecting a stamp. A cracked blank fires on filling. A press holds the filled card. | [Card eligibility](../lib/fool/element_level.dart), [fall](../lib/fool/element_gravity.dart) |
| Salt, Sulfur, Copper, nuggets, Phosphorus | Trace or hit. Salt loses hardness and Phosphorus advances through colours before collection. Aging is separate. | [Stages](../lib/fool/element_level.dart), [settlement](../lib/fool/element_gravity.dart) |
| Tin, Silver, Antimony, Zinc, Gold, Lead | The first three react to a hit. Zinc also arcs on alignment. Gold splits into nuggets. Lead scores at delivery. | [Reactions and splitting](../lib/fool/element_cascade.dart), [delivery](../lib/fool/element_gravity.dart) |
| Stone, Iron, Bell | Remove studs, bend then break, or ring three times. Only the Bell awards a unit per hit. | [Damage](../lib/fool/element_gravity.dart), [Echo](../lib/fool/element_bell.dart) |
| Shield, Cogwheel, Mirror, elastic ends | Enter the vulnerable side, end a pip trace on glass, or join the two ends. Reflection does not break glass. | [Entry and reflection](../lib/fool/element_cascade.dart), [contraction](../lib/fool/element_strength.dart) |
| Scroll, Shutter, Canal | Hit on consecutive moves, hit on separate moves, or fill the ordered route. | [Mark progress](../lib/fool/element_marks.dart) |
| Trumps, companions and destinations | Resolve the individual power or complete arrival. | [Powers](trumps.md), [escort](../lib/fool/element_escort.dart) |
| Water, fixed gaps and slides, historical fences | Terrain persists. Masks and outlets determine the fall. Fence edges belong to historical replay. | [Layout](../lib/fool/element_level.dart), [edges](../lib/fool/element_fence.dart) |

**What still needs code.** The registry selects a handler. Rank footprints, ray paths, seed and Echo selection, nugget placement, Scroll inscriptions, growth destinations, Canal order, Gilding connectivity, elastic contraction, trump powers and companion moves each have their own algorithms. Board parsing, supply schedules, special state storage, replay compatibility, presentation and the independent blind player also need explicit support.

### Shape, direction and stage classification

The December 30 owner request separates border eligibility, enclosure effects, directional defenses and stage changes for every playable object. This records the [shape rules](#interior-hits) for squares, rectangles and diamonds. The ranked proposal below has its own rules.

| Registry field | Meaning in play | Where to check |
|---|---|---|
| `border` | `match` can establish a corner family. `inherit` follows a matching corner and cannot start the stroke. `pass` allows a side to cross without turning. `block` stops the perimeter, including between corners. | [Surface and corner checks](../lib/fool/element_deal.dart) |
| `interior` | `hit` strikes the exposed object. `arm` queues an existing numbered card. `fill` applies the blank’s suit check. `ignore` gives no direct enclosure effect. `floor` tracks the resolved move under the piece. | [Initial wave](../lib/fool/element_cascade.dart) and [floor effects](../lib/fool/element_marks.dart) |
| `defense` | `fixedFace` and `turningFace` need a hit from the open side. `reflect` redirects eligible rays and requires a trace endpoint to break. `none` has no incoming direction check. | [Directional obstacles](#directional-obstacles) and [ray traversal](../lib/fool/element_cascade.dart) |
| `stages` | `damage` steps through Iron or Phosphorus. `harden` combines aging and damage for Salt. `age` advances Sulfur and Copper. `alternate` turns the Popess’s book. `studs` and `rings` use counts on the cell. `consecutive` loses progress on a miss. `separate` keeps it. `none` needs no stage tracking. | [Piece transitions](levels/object-stages.csv), [settlement](../lib/fool/element_gravity.dart) and [cover progression](../lib/fool/element_layers.dart) |

Evaluate the exposed object first. An Ink stain over a numbered card blocks a side and takes the interior hit itself. A canal or gilded floor leaves the card’s border and interior behavior intact. Apply board-wide matches and diamond Purification independently of enclosure, then combine their targets for the wave. A directional obstacle inside the shape can still receive a later directed blast. Check [shape responses](../test/shape_response_test.dart) for each placement and facing.

**Adding an approved object.** Give it a row in the registry. For aging or damage, enter each state, base, goal, durability and successor in the [stage table](levels/object-stages.csv). Run `python3 bin/object_types.py`. Assign the generated type to every stage in [ElementTile](../lib/fool/element_level.dart). Bind each intercepting surface to its opening cells in `ElementLevel.layers`. Register any other separate storage in `ElementLevel.objects`. Reuse an existing strategy where its conditions match. A new strategy requires an explicit effect response in `Removal.acceptsEffect`. Implement any unique targeting, transitions, scoring and feedback in the linked handlers. Check the [registry and blind player](../test/object_types_test.dart) and [family interactions](../test/mechanic_families_test.dart) alongside the mechanic’s own tests.

## Playable Fool prologue

The campaign opens with four one-pip suits. Players trace matching pips to clear space and form squares. The proposed ranked rules begin at [The core in one page](#the-core-in-one-page).

| Board piece | Role in the redesign |
|---|---|
| Suit pip | A wand, cup, sword or coin is the Ace of that suit, shown as a single pip. The pip itself is the ordinary piece players trace or use at the corners of shapes. |
| Blank card | Falls on numbered boards starting at 005. Trace at least two orthogonally adjacent pips of one suit, then enter a neighbouring blank. The destination becomes a card of the traced suit. Its rank equals the number of pips and must fit the unlocked rank limit. An arrow points into each eligible blank and then into the chosen destination. |
| Suit-stamped blank | A faint pip marks the required suit. The blank falls with its stamp and counts toward the blank limit. Only a trace of that suit can end there. A wildcard in the trace takes the traced suit as usual. A shape or blast can fill a stamped blank only if its suit matches the stamp. A mismatch leaves the blank empty. Once filled, the card plays normally. |
| Numbered card | A suited Two or Three can start on the board or fall in from 005. A Four joins that supply at 034. Tap it to fire its footprint from its current cell. The guided tap highlights the opening footprint. Each firing draws its full footprint across playable cells on the settled board, including blanks. An ordinary blank absorbs a suited blast before the pieces fall. It takes the firing suit one rank lower. A Two leaves a single suit pip. The new piece survives that blast and can be hit by a later firing in the same move. Forming it earns no goal credit. The firing card flares and lifts. A blast arms any numbered card it reaches. After each firing, pieces fall and the supply fills the gaps. The next armed card fires from its landing cell, even if that cell is unchanged. Each physical card fires once in the move. Reduced motion resolves the same sequence immediately. Two uses the four adjacent orthogonal cells, Three the four adjacent diagonals and Four the first two cells in each orthogonal direction. |
| Salt | The first alchemical element. Fresh Salt crystallises as moves pass. Its stage determines how many hits it takes to clear. |
| The Fool | Tap the cap to spend the Fool. After the ordinary refill replaces the cap, the Fool rearranges the movable pieces in play. Fixed obstacles, standing walls, Iron and unfilled presses stay put. [New Beginnings and supply](trumps.md#the-fool-in-the-redesign) |

**Move limits and stars.** Every paid stroke uses one move and advances the board, including compulsory tutorial strokes. Use the remaining moves shown on the board, with no adjustment for guided strokes. A win with at least one third of the starting moves left earns three stars. With less than one third but at least one fifth left, a win earns two stars. Any other win earns one. Compare the fractions exactly. A loss earns none. Keep the best rating on replay. Keep both cutoffs internal. Show the earned rating after the win. [Difficulty targets](product-requirements.md#challenge-hints-and-fairness)

<a id="goal-explanations"></a>
**Goal explanations.** On December 29 the owner approved extending tap-to-explain to every goal. In preview and play, tap the icon or remaining count to see a temporary localized explanation of what advances that goal. Tap a companion portrait for its delivery instructions. Expose the same explanation as an accessibility hint. Checking a goal costs no move and leaves play active.

<a id="companion-goals"></a>
**Companion goals.** Per the December 30 owner clarification, Mercury, Ink and Vines are contaminants. Gilding and Canals are spreaders. Filling the board is the aim of Gilding. A deal can offer one contaminant and one spreader together. Never combine two of either kind. Both can be goals. Flowers are obstacles and mechanical aids outside these groups. Keep Ink, Vines and Gilding off companion boards. Mercury and Flowers may appear with animals. Mercury converts pips and [Flowers](#flowers) send seeds to other squares. Keep the puppy on 022 and practise Gilding on 023. Follow the [companion schedule](campaign.md#companion-goals). On chapter openers after the Fool, keep the next lesson’s mechanic out of opening pieces, counters and refills. Use unguided boards at least 6 × 7 in either orientation with at least 36 squares excluding gaps, stone and Iron. The remaining squares must form a single side-connected region after placing both pieces. Show each animal’s tip whenever the player starts, retries or resumes its debut level while the animal is still away from home. Hide it when tracing begins. Omit it on practice levels. On a companion board, the Trace page in How to Play explains the shared movement and destination rules. The live tip describes the animal’s special behaviour. On the [scheduled deals](campaign.md#companion-goals), complete the animal objective and all regular quotas in either order. Start on the animal. Each move costs one turn. The [lion](#strength-design) must jump, including into its den. Other companions can step onto one adjacent suit card or trace several matching suit cards side to side. Release to move to the last card. Enter the destination directly from an adjacent square or extend a trace onto it. Stepping directly home clears no card along the way. An ordinary card trace leaves the animal alone. The animal and its destination each occupy a square. Neither counts as a card or accepts a reserve placement. Outlines can surround them. They block the perimeter. A vacated cell joins the fall, while the destination stays occupied after arrival. A golden halo appears only when falling cards cross that particular square. The goal shows the resting pose and dims on arrival. On the board, two moving poses alternate in time with footfalls, wingbeats or slithering. Each traced suit or element disappears just behind the animal. The final symbol disappears on landing. Gaps and walls crossed in flight stay visible. Each animal gives a short call when it reaches home. Reduced motion skips travel and its sounds but keeps the arrival call. The effects slider controls both.

**Escapes.** The [foals](#playable-harbour-road) stay harnessed. For other companions, if an animal is already home when the sum of outstanding quotas drops from above half to half or less, it may escape once. For the Lovers, one serpent leaves the heart and the other stays on the meeting square. Bring them back together from either end. A winning stroke or fewer than six moves remaining keeps it home. Choose a suit card four to six steps away. Avoid gaps, walls and Iron on the way out. Prefer non-Cups and then distance. Require an opening trace towards home and exclude every landing with a one-stroke return, including turns, wildcards, owlet flights, eaglet element traces and either direction for the serpents. Stay home if none qualifies. Travel along the route, displacing one card without credit or move cost, and reactivate the goal. This departure does not trigger a charge, a trumpet or a kitten chase.

- **Puppy.** Guide it back to the kennel.
- **Kitten.** Lead it to the top hat. After every paid move that did not escort it, a kitten still outside takes one safe step toward the highest exposed numbered card on the settled board. Prefer the nearest among equal ranks, then reading order. Swap with an adjacent exposed pip only if that brings the kitten closer. Skip the escape turn. After this automatic step it must still have a two-card trace available.
- **Owlet.** Lead it to the perch. Cross at most one fixed gap or wall per trace. Leave that square intact and land beyond it.
- **Eaglet.** Lead it to the nest. Choose a matching suit trace or an element trace, including the usual mixed-element ignition. Keep the two kinds separate. The eaglet must land on a cleared piece. Hardened Salt survives the hit and cannot be its landing.
- **Ram.** Lead it to the pen. A straight run breaks Iron or cracks one stud on the wall immediately ahead of the last card.
- **Elephant.** Lead it to the stable. Trumpet fires all numbered cards sharing a side with its landing, including arrival. Reserve that square before the first fall. Resolve the shots, refills and chains in the same paid move.
- **Serpents.** Start with either serpent. The other stays put until selected. Finish on the other serpent’s square to form a heart. The vacated square refills normally.

<a id="campaign-goals"></a>
**December 29 audit decisions.** The owner extended the kitten’s attention beyond newly formed cards, replaced the Vines safeguard and Ink deadlock with takeover, made growth vary across attempts, retained element supply after completion and limited rescue to effective changes. The final book ruling preserves every other trump, superseding the proposed repeat. Advance shares Purification’s exposed targets. These changes apply throughout the campaign from board version 107.

**Campaign goals.** Every numeric target starts at three or more, including Mercury and every obstacle, at every pace and on retries. On December 30 the owner required at least two different starting quantities on every deal with multiple numeric goals, including onboarding, at every pace and on retries. Individual counters may match if another differs. The remaining count can drop below three during play. Companion arrivals are separate. Count units that actually earn credit. A two-hit Scroll counts once, each Bell hit counts once and a released [elastic pair](#elastic-bands) counts once. At every pace, keep each refillable quota above the settled opening stock plus any opening credit. Count all stages of the same collectible together. For removable obstacles count the visible and pending scoring units together. Never inflate a counter beyond the available work. Levels 001–010 ask for Aces of one to three suits. Each marked suit has its own quota. Each pip cleared advances its matching counter by one, including pips caught in an area effect. From 011 on, use at least two counters. Preserve the ramp through 024 and follow the [introduction and ordinary goal counts](product-requirements.md#practice-and-rotation) from 025, counting the companion as one objective. Per the December 30 owner correction, rotate goal combinations from the unlocked elements and obstacles with roughly equal representation as the pool grows. Count each family once per deal. Exhaust eligible combinations before adding a suit quota. Numbered cards and trumps are mechanical aids and never require a counter. Flowers count toward the mix when targeted and can also appear as an aid. Keep the [board plan](levels/mechanic-plan.csv) separate from goal selection. From 013 combine an element and an obstacle, even when the goals also include a suit. Salt and Sulfur are optional after their lessons. The planned numbered family supplies openings and blank construction. See [numbered supply](#refill-variety) for independent drops and the [rank schedule](levels/ranks.csv) for unlocks. A rank increase gets a second numbered deal immediately.

On January 1 the owner restricted [which mechanics can accompany a debut](product-requirements.md#practice-and-rotation). Apply that restriction even to pieces without a goal and pieces that arrive later.

**Quantity variety.** On December 31 the owner requested wide variation in all targets, including obstacles, with enforcement during planning and recalibration. The authoring checks apply these limits to the whole campaign at each pace, including retries. Count starting numbers after adjustments and before any moves. Leave companions out of the numeric comparisons.

- Use a quantity at most twice on a board. With four or more numeric goals use at least three distinct quantities.
- Compare the sorted numbers, including duplicates, with both preceding boards. Neither may match. A number may appear on at most three consecutive boards, even when the families change.
- Across every ten consecutive boards, at most six may contain a three and at most a quarter of all numeric counters may be threes.
- Check each family across its own appearances. Never repeat the same quantity four times in a row. Any one quantity may account for at most two thirds of its appearances, rounded up. Keep counting through chapter boundaries.

**Obstacle quantities.** By the December 30 owner decision, draw quantities during level design and save the placements and goals together. The totals vary across levels. Preview, fresh attempts, retries and resumed deals use the same authored totals. Count all Scrolls together, regardless of inscription. Use the playable area for Gilding, the unfilled cells after the first two squares of each Canal, whole pairs for elastic bands and three hits per Bell. Keep every obstacle family varied across its appearances, including practice levels. Growth can still change a live counter.

**Card and fixed-obstacle variants.** Stamped, cracked and press blanks require a numbered supply. Their effects work with any objective. Players can use them to clear suits, collect elements or hit obstacles without a rank counter. A triangular hatch changes the fall at a fixed gap and has no card prerequisite. Apply the [variant selection rules](product-requirements.md#practice-and-rotation) to future variations of cards and fixed obstacles.

**Growing obstacle goals.** When [Vines](#playable-orchard) or [Ink](#playable-river-crossing) appear in the goals, free every trapped card or clear every stained square. The preview counts the opening pieces. The board counts what remains, including growth after the last wave. Each trapped card counts once. Each stained square counts once, regardless of pool size. The counter can rise above its opening value. A cleared board cannot regrow that obstacle. Other objectives may finish first or last. All removable obstacles have goals. Hatching and triangular slides stay fixed and have no counters.

**Numbered cards.** Use numbered cards as tools for hitting targets and triggering chains. On December 29 the owner retired Frozen and Rooted cards and rank-only objectives, including their legacy rules and tests. Every numbered card carries a suit. Firing advances counters through the pieces hit. The rank itself earns no credit.

**Direct hits.** Finish a trace of at least two matching pips directly on Stone to remove one stud. Enter a Shield through its handle side and a Cogwheel through its missing tooth. The final segment determines the entry side. An adjacent trace, a trace starting with an element or a wrong-side approach cannot remove the obstacle.

**Covered squares.** Ink, Vines, Scrolls and Shutters block every underlying piece, including elements. By the December 31 owner correction, every piece is inert until its last cover is gone. It cannot match, supply a suit, start or extend a trace, activate, age, spread or score. Matching a hidden piece elsewhere on the board cannot hit its cover. It stays in place unless its only cover is a Scroll. Two or more matching pips can finish directly on the visible blocker without matching anything underneath. Direct effects also hit the cover. Ink absorbs the hit and leaves the underlying piece intact. Only a square free of all blocking layers releases its piece for play. Center each blocker over the square. Show the piece behind half-open Scrolls, Vines and open Shutters at 40% opacity in play and in the guide. Gilding marks a square and never blocks it.

At setup and on growth, prefer eligible elements that still count toward a goal, then other elements, then pips, then any remaining eligible cards. Keep required teaching strokes playable. On 092 the vine at B4 must release the Cup used in the next rectangle. Growth never previews a destination.

<a id="scroll-deadline"></a>
**Scrolls.** From 013, each Scroll carries one inscription and every collected Scroll counts once toward the same goal. These rules follow the December 29 owner decisions for version 109. The original Scroll revealed a fixed piece and left it in place on removal. Its first reveal now selects a piece, and its release casts a spell.

At setup keep trumps out of Scrolls. Prioritize goal elements among eligible pieces, then other eligible elements, then pips. Use replaceable stock so the first reveal cannot erase a required piece with no refill. Closed and half-open Scrolls fall with their pieces. Following the owner’s corrected sequence, keep the parchment centred in the cell at every stage, including halfway open. Start fully rolled, hiding both inscription and piece. At half extension, print the spell on the paper and keep the piece centred behind it at the shared covered opacity. End a legal matching pip trace on the sheet or hit it with an effect. When the first hit settles, unroll halfway to reveal the spell and choose a random matching pip or fresh traceable element from the nearest eligible exposed neighbours, including diagonals. A reveal may keep its own material but cannot add a piece beyond its board capacity. Look farther out only if adjacent squares offer no match. If no exposed piece anywhere is traceable, use a random pip. Use the deal seed independently of the refill draw. Keep the revealed piece and inscription through falls, reclosure, reopening and resume.

Hit the same Scroll on the next paid move to unroll fully, free the piece and then cast from the Scroll’s current square before the fall. The finishing suit is immaterial. The spell strikes in both directions along the indicated line. Fire strikes the column (↕), Water the row (↔), Air the rising diagonal (↙↗) and Earth the falling diagonal (↖↘). Follow the usual directional hit and reflection rules. A spell can open a fresh Scroll or release another half-open Scroll. Each Scroll takes at most one hit per paid move, including all later waves. The spell leaves its own revealed piece intact.

**Scroll charges.** By the January 1 owner request and clarifications, count squares along each spell from the casting Scroll through the exposed blank, including both ends. Each step counts once, even diagonally, across a gap or around a Mirror. An adjacent blank makes a Two. If the rank is still locked, leave the blank empty. Otherwise give each ordinary blank an independent random suit and each stamped blank its printed suit. Use the deal seed independently of refill draws. Resolve before gravity, with no immediate goal credit. The first eligible spell in the wave supplies the card even if the initiating blast also crosses that square. A later wave can arm it unless it fires immediately as described below.

By the January 1 owner correction, suited numbered blasts and Scroll spells both charge cracked and press blanks. Apply the source’s usual rank and suit rules. A numbered result in a cracked blank fires from that square before any fall or refill, including when another cracked blank fires into it. A Two’s blast leaves one pip with no shot. A press holds either result until it fires or is cleared. Shape enclosure alone still skips these variants.

A miss rolls the Scroll shut over the same piece and plays the blocking sound. At 013 warn about the deadline on the second suggestion and explain the first missed follow-up once. See [recovery for a missing follow-up pair](#stranded-targets) and the [Fool lesson](levels/00-the-fool.md#013--the-upper-basin).

**Shutters.** The first hit parts the shutters slightly. The piece becomes faintly visible behind the panels, just as it does behind Vines, and stays blocked. The opening persists through intervening moves. A second hit on any later move removes the Shutter and advances its goal. Each paid move counts once even when several waves hit.

**Canals.** Build a canal by filling an ordered route with water. The first two squares start filled. A gate marks the next square to fill. The gate controls only the flow of water. Suit cards and elements on every square, including the gate, follow their usual play and refill rules. The canal stays with the squares when pieces change.

Hit the gated square to fill it and unlock the next square as the new gate. Hitting another square does not advance the canal. Water stays beneath every filled square, including after completion. The flow itself never collects, moves or activates a piece. Filling the last square removes that canal’s gate. Each canal advances independently. Allow at most three on a board, with fewer on smaller boards.

All canals share one goal. Count only the initially dry squares. Each route contributes its length minus two. A six-square route and an eight-square route give a target of ten. Each newly filled square counts once, including the last. The initial water never earns credit. A single move can fill one gate on each canal, even if multiple waves hit the route. Use one canal below 49 grid squares, up to two below 64, and up to three on an 8 × 8 board. Routes join orthogonally and never overlap. Prefer longer routes when spacing and the move budget allow. Leave visible space around each piece and between parallel routes.

**[Flowers](#flowers).** Hit each opening Flower once.

**Gilding.** By the January 1 owner correction, every Gilding level starts with one fixed playable square from the catalog. Count it immediately. Preview, entry, retry and resume use the same starting square independently of refill draws. The [021 introduction](levels/00-the-fool.md) also fixes the optional short trace.

Check every source and actual hit for contact with Gilding on the same square or across a shared side. Any such contact gilds the entire trace or effect, including the firing square. Apply this to either trace direction, every traversed outline square, mixed groups, card blasts, spells, direct powers and each subsequent wave. Diagonal contact or enclosure alone does not connect a trace. Disconnected moves remain legal.

By the owner’s follow-up, square and rectangular sweeps and diamond Purification also spread Gilding from every gilded square through the pieces and covers they remove. Follow side connections as far as they go. When that path reaches the outline, include the entire outline and continue from its edges. A surviving layer, a newly filled blank, a gap or an incidental expiry cannot bridge removals. Distant matches need a connected path. Gilding is a floor marking. The Gold element and its nuggets are not sources.

A Scroll casts from its own square and follows the same side and hit rules as a card. Check each wave against Gilding already visible. Carry the connection with triggered cards through falls and repeats. A later connection leaves earlier waves unchanged. Count actual hits, excluding masked cells, incidental expiry and newly placed nuggets. The [power interactions](trumps.md#gilding) apply to all deals.

Versions 98–107 require a trace to cross gold or a blast to fire from gold or inherit a connection. An incoming hit alone cannot connect them.

In historical deals, an escort needs the same connection. Entering the gilded home connects the route. An animal moving on its own from gold carries it to its landing, including an escape from home. Keep the old square gilded and leave intermediate escape squares unchanged. Count each square once. Gold stays on the square through refills and rotates with the board. The counter shows playable squares still ungilded, excluding water and hatches. Historical versions 93–96 start empty and require no connection. Versions through 90 retain their earlier coverage rules. [Visual feedback](product-requirements.md#one-scene-one-puzzle-state)

**December 31 supply correction.** Following the owner's review of 087, distribute the four suits as evenly as possible on each opening. Preserve required strokes and player setups. Count actual playable outlines, including optional suggestions. Compulsory strokes do not count. On December 31 the owner explicitly kept the original 001–010 boards as exceptions to opening balance and ready-shape limits. Preserve their lessons and gestures. Continue to check their targets, randomized refills and difficulty. Apply the [independent shape rolls](#refill-variety) across all sources including assistance and recovery. Keep ready shapes rare at the start. The roll alone does not verify the outcome.

### Opening-only stock

On December 31 the owner put Iron in the same opening-only supply class as Canals, hatches and sliders. All Iron segments start in place. None enter later. The same classification records existing placement rules for fixed gaps, Gilding, Ink and Vines. It controls supply only. It leaves movement, growth, conversion, splitting and scoring unchanged. Ink and Vines can still spread. On December 31 the owner also required later batches of Lead, Gold ingots and Mercury. These are elements with finite authored stock. Release more through incoming spaces when the previous batch clears or moves run short. Keep the original delivery, splitting and conversion effects. Count delivered Lead once, collected nuggets rather than ingots, and collected beads including conversions. Growth and splitting can create more than the target. A slide is the directional outlet of a triangular hatch.

Keep Stone and Shutters fixed when they arrive. Per the January 1 owner clarification on 030, a new wall may arrive on the same move only outside the row, column and eight neighbouring cells of every wall broken in that move. Include all waves and urgent refills. Keep walls queued when no eligible space is available. Partial damage does not restrict placement. Flowers, Cogwheels, Shields, Bells and Mirrors fall with their current state. Scrolls travel with hosts and Elastic ends fall separately. Gilding is a floor goal and Canals are floor layouts. Neither arrives, and growth never draws Vines, Ink or spreaders. Hatching and sliders count as obstacles without counters.

On January 1 the owner applied parcelling to **every goal**. At each refill aim to keep about a quarter to a third of each goal available. Target 30% of its starting amount, rounded to whole playable pieces. Count surviving work before admitting another parcel. An uncleared goal normally waits while a different goal can refill. The random draw may supply fewer pieces. Keep the scoring unit, opening layout, compulsory gestures, supply lanes and staged budgets. Goals earned by actions, movement, growth or floor coverage keep their own ways of progressing. They do not acquire a draw.

Count the hits left to clear each goal. Count actual studs for Stone, remaining marks for Bells and one or two hits for Shutters and Scrolls. A Bell quota already counts hits. Fit whole pieces in queue order, preferring the closest total and allowing at least one when empty. One Elastic connection takes two ends. Count Gold ingots before splitting. Prefer separated positions lower on the board for incoming obstacles. When travel time or the work left in the queue would make arrivals too late, allow one parcel per refill, still subject to safe placement. Never empty the whole queue just because the deadline is near.

For ordinary draws count only exposed, unoccupied stock. Keep a minimum target of four pips for an outline, two pieces for a trace and one for a single-piece action. Count a separated pip as half a connected pip. Phosphorus contributes its remaining hits out of four. Salt hardens while it waits, so estimate the collection available per hit. Count fresh, semi-crystallised and fully crystallised grains as one, one half and one third respectively. Add the fractions before rounding down. Two fully hardened grains need six hits and supply less than one ready collection between them. Give priority to arrivals next to matching stock. Level capacities must allow at least the shared target. Keep these estimates separate from the player’s actual score.

<a id="shared-refill"></a>
**Shared refill demand.** On January 1 the owner asked to weigh all unfinished objectives together, including Gilding, while retaining both [independent rolls](#independent-shape-rolls). On each random refill, aim for a connected pip count equal to 30% of the combined work left, rounded to the nearest whole pip with a minimum of four. Count each remaining goal unit at its starting hit cost, with actual remaining and queued studs for Stone, partial hits for Scrolls and Shutters, and one unit per unpainted Gilding square. Count a usable pip once if it has an unobstructed same-suit neighbour. While Gilding remains, require at least one such pip on an ungilded square beside gold to consider the supply sufficient.

If either measure falls short, prefer placing queued pieces away from connected pips. For a material at or above average goal completion count its occupied playable spaces toward its parcel. A material trailing the average retains its hit-based allowance. Restore ordinary parcel estimates once connectivity is sufficient. Do not move settled pieces, guarantee a shape, add a roll or override a required arrival or recovery.

<a id="last-eligible-arrival"></a>
**Last eligible arrival.** On January 1 the owner put the last independent play first and a due objective second when Mercury or optional assistance competes for the last legal placement. Use the usual visible-stock and timing checks. Check the actual placement, including paired arrivals, lane and entry restrictions, covers and deferred stock. If delivery can leave an independent play and preserve an existing sole stroke, reserve the necessary arrival against conversion and optional assistance. Apply the normal batch and stock checks at settlement. A unit that cannot arrive safely stays queued. Do not create a slot, move a settled piece or change ordinary supply outside this boundary. The goal rail continues to show the full objectives.

**Completed goals.** On January 1 the owner extended the requested reduction to every goal and set the drop chance to zero, except for aids. From board version 139 stop supplying a goal as soon as its quota is met, including the completing fall, later waves, deferred arrivals, recovery and queued batches. Match all stages to the same objective, including ingots to nuggets. Per the owner’s clarification, pips are exempt. All four suits stay eligible after their counters are complete. Numbered cards remain aids. Flowers retain their usual supply as registered aids. Do not create extra stock. Existing pieces still play normally. Conversions, growth, movement and opening stock are unchanged.

**Refill pace.** Aim to need three substantial refills to supply a collectible quota. Count a cycle with at least three arrivals and track availability separately from collection. On a free move that misses an unfinished goal, its regular supply can skip that refill when enough accessible stock remains. Reassess each goal independently every move. Preserve staged supplies, recovery, scarce stock and the final moves.

On ordinary free turns with at least eight moves left, keep one unit of each refillable quota in reserve until the third substantial refill when possible. Count incoming pieces across waves. Trim only eligible arrivals, even when a small quota leaves fewer than three matching pips. A missed goal can pause when the shared availability target is met and the goal is on pace or fully stocked. Release this reserve when behind pace or receiving support. In the last six moves, or eight with support, replace eligible incoming non-goal pips to cover a share of each shortage. Respect Salt lanes, stock limits, occupied cells and covers. Respect the minimum [tutorial requirements](#refill-variety) and the stock available in staged supplies.

**Adaptive play.** A half-open scroll or an open shutter contributes half a hit pair toward the pace estimate. Only removal advances the displayed counter. Recovery can use incoming pips to complete a pair leading to a remaining obstacle or an ungilded cell. In a tutorial, after two scoreless moves with fourteen or fewer moves left, a new pip can become a buildable blank beside a remaining target. On the introductory Flower deals and the pre-diamond Salt lesson, offer this help from 26 moves left. Prioritize half-open Scrolls, Flowers, full Scrolls and Shutters in that order.

**Win score.** Start with 1,750 points plus 100 per unused move. Add each of these bonuses once, up to 300 points apiece. A single stroke can earn both a shape or trace bonus and a cascade bonus.

- The largest square, rectangle or diamond earns 25 points per grid cell strictly inside the outline. Count enclosed positions even when blocked.
- The longest open trace earns 50 points per piece beyond three. Count only traced pieces. Exclude the destination blank.
- The longest player-triggered cascade earns 75 points per resolution wave after the first. The automatic closing cascade contributes nothing.

After bonuses, award 100% of the total for three stars, 60% for two and 30% for one. Round once to the nearest point, with halves rounded up. Count accepted moves, including guided moves. A failed attempt earns zero. A retry starts fresh. Points are shown for the current win only and have no effect on the deal, stars, rewards or progression.

**Strokes.** A short horizontal or vertical swipe can enter the adjacent cell off centre. The first segment sets the directions for the stroke. Horizontal and vertical segments may turn into each other. A diagonal stroke may turn onto another diagonal. Per the January 1 owner request, a disallowed direction leaves the trace in place. Once the pointer moves more than 0.18 cell beyond the endpoint’s edge, an × follows the current pointer position in place of the hit preview, leaving the last valid cell visible. Lift there to cancel without spending a move or triggering release feedback. Return to the endpoint or continue legally to resume. This applies to touch and mouse traces from 001. Attraction retains its own targeting rules. Slide back along the stroke to erase one segment at a time, including the closing segment of a square, rectangle or diamond. Backtrack to the starting cell to choose a new direction or release there to cancel. Each cell appears once in the finished path, except the repeated start of a closed shape. From 001, tracing two or more orthogonally adjacent pips of one suit clears those pips. The pieces above fall into the spaces they leave. End an open trace of at least two matching suit pips on a side-adjacent element to hit it once in the same wave. This works even on elements that cannot start a trace, including Iron and Gold ingots. The trace stops at the first element. Only suit pips can make a terminal hit. Element traces keep their own reactions, including mixed fire. Clearing a neighbour alone deals no damage. Connected pieces receive no direct hit. Its normal reaction applies without mixed ignition. Close a square or rectangle along rows and columns with four corners of one suit or one traceable element (Salt, Sulfur, Mercury, Copper, Gold nuggets or Phosphorus). Its width and height can differ. Sides may pass over pips of any suit. From 016, join four matching tips along diagonals and close the diamond to invoke Purification.

**Fixed obstacles.** Square and triangular hatches block traces and outlines. Their shapes determine the refill direction described under Supply and turn order. You can surround them. They stay fixed through falls, refills and Purification.

**Squares, rectangles and diamonds.** The four corners select one suit or one traceable element across the entire board. A suited outline clears every exposed pip of that suit and arms all exposed numbered cards of that suit in board order, from top left across each row. A wildcard used as a corner counts as its inherited piece. With element corners, hit every exposed piece of the matching element once, including disconnected pieces at different stages. Each Salt grain loses one layer. Sulfur, Mercury, Copper and nuggets collect on a single hit. Phosphorus advances one colour or collects if black. Only the final hit counts toward collection. Size and position do not affect the reach of these matches.

<a id="interior-hits"></a>

**Border and interior hits.** By the January 1 owner decision, from version 142 each square, rectangle and diamond hits every hittable cell on its outline and inside it once in the first wave. Border eligibility and the strictly interior score bonus stay unchanged. Clear other pips, arm perimeter and interior numbered cards of any suit in the same board order, blossom Flowers, hit the top cover, advance gates and apply one normal hit to elements and layered obstacles. A covered piece stays protected. Merge enclosure, matches and Purification before resolving the wave so an overlap never adds damage. Resolve spells, seeds, reactions and later blasts normally. Blanks retain their fill rules. Trumps, elastic ends, companions and terrain keep their ordinary responses to hits. By the owner’s correction, enclosure has no direction. It cannot break a Shield, Cogwheel or Mirror. Effects it triggers still obey [directional defenses](#directional-obstacles).

**Chains and blanks.** Before the first fall, exposed ordinary blanks on or inside a square, rectangle or diamond become Twos of the outline’s suit. Element outlines use the nearest exposed pip to each exposed blank before clearing, searching successive square rings clockwise from above. Without a pip the blank stays empty. A stamped blank needs a matching suit. Presses and cracked blanks stay unchanged. The outline arms only pre-existing cards. Clear the matching pips, settle the board and refill before the first armed card fires. Repeat the fall and refill after each firing. Blasts can hit other suits, arm additional cards at the end of the queue, hit surviving elements again and fill eligible blanks by the usual blast rule. Count each cleared pip once.

<a id="pointer-tracking"></a>

**Pointer tracking.** Follow the cells the stroke crosses in order, including between touch or mouse updates and at release. Per the January 1 player report, a directed swipe near either border of a row or column must register even at a short release, a turn, a reversal or the closing edge of an outline. A corner skim alone does not choose its direction. Following the January 1 report of missed swipes and unintended shapes, judge the first direction from the whole drag since touch-down or return to the starting cell. A brief sideways movement while crossing a corner must not turn a diagonal into a row or column, or interrupt a swipe along a seam. By the January 1 owner follow-up, preview a legal short swipe as soon as it reaches the adjacent cell’s central region or crosses at least 8% of the way in with more movement along that axis than across it. Keep this tentative first step open to a continuing diagonal. Lifting in place plays the preview, with no extra cell selected on release. Apply the same test to the last pointer sample even on a fast swipe. Before a drag begins, a thumb that settles across an edge onto a different suit can start there if the swipe stays on that side. Allow slight drift along the boundary between rows or columns before treating it as a turn. A shallow touch across the last edge of a playable suit trace keeps its endpoint if the extra card would invalidate the move. Moving farther into that card continues the stroke, including when drawing an outline. If two fingers touch the board before a drag starts, the first to move beyond tap tolerance controls the trace. Other touches cannot interrupt an active drag. A canceled pointer, loss of app focus or a change to the board’s screen geometry discards the held stroke without spending a turn.

**Purification.** A diamond spends one move and applies the square’s matching clear, card arming and blank fills. Its extra hit reaches only exposed elements. Hit each Salt, Sulfur, Mercury, Copper, Tin, Silver, Lead, Gold, Phosphorus, Antimony and Zinc piece once, even when the diamond matches that element. A Salt diamond removes a single layer from every exposed grain. Purification itself skips obstacles, including Iron, and cannot reach through Vines or Ink. The separate shape hit still strikes eligible targets on the border and inside, including enclosed obstacles and covers. Enclosing a Bell still rings it. Card blasts and elemental reactions can hit obstacles under their usual rules.

**Element rotation.** Apply the [rolling 20-level rule](product-requirements.md#practice-and-rotation) to all elements, including Iron. A return can give the player a useful reaction without adding a collection goal.

**One hit per wave.** The action selects the cells. Each piece responds to a hit the same way regardless of its source. Read the board before the fall. Follow every Tin cross and Silver reflection, including ones triggered by each other. Mark each target once, even when lines cross or reflect back. Resolve hits and arm numbered cards before anything falls. After the fall each card blast or Rite starts a fresh wave. A surviving piece may then take another hit.

| Element | One hit |
|---|---|
| Salt | Remove one layer or collect fresh Salt. |
| Sulfur, Mercury, Copper, Gold nugget | Collect the piece at its current stage. |
| Iron | Bend a straight segment or break a bent one. |
| Tin | Collect it and hit its row and column. |
| Silver | Collect it and hit its mirror cell. |
| Lead | Move it one space down where possible before gravity. |
| Gold ingot | Split into at least two nuggets if there is room. |
| Phosphorus | Advance one colour or collect black. |
| Antimony | Collect the crystal and fire upwards. |
| Zinc | Collect the piece. Alignment triggers arcs separately. |

Ageing and Mercury spread still happen once per paid move. Historical replays through board version 50 use their earlier interactions and layouts.

**Salt.** Opening grains start fresh unless the deal specifies a crystallised opening, as requested on December 31 for 019. A fresh grain takes one hit. Every two consecutive paid moves without a hit raise it one stage, first to semi-crystallised (two hits), then to fully crystallised (three hits). Each ordinary hit lowers it one stage or collects it if fresh. A surviving grain starts counting again on the next move. Trace two or more orthogonally adjacent Salt grains in any mix of stages. An open Salt trace hits only the traced grains. Gold rings follow the trace while held. Reduced motion shows all rings immediately. Each blast hits only the grains in its footprint. Count each grain once per wave. Only mixed fire spreads through neighbouring elements. Deals saved before version 49 keep connected Salt hits and their original boards until the next deal. Mercury conversion is not a hit. A Salt trace can turn like a suit trace. Only suit pips can fill a blank by tracing. Four Salt corners match at any mix of stages. A Salt rectangle and Purification each hit every exposed grain once. Each subsequent card blast uses the settled board. On a hit, a brief puff of Salt rises as the grain reveals its next form. On its final hit the whole grain evaporates before the refill and reduces the remaining Salt count by one. Reduced motion shows the result immediately.

**The Fool’s shuffle.** On 019 require the opening tap on the Fool. By the December 31 owner decision, preview the Salt diamond on the settled board and mark its first hits. Per the same day’s clarification, the bubble only names the diamond created by the Fool. The first playable touch dismisses this optional suggestion and starts the chosen gesture. Only the tap is compulsory. This replaces the December 28 independent discovery instruction for 019 alone. The [practice refill](trumps.md#the-fool-in-the-redesign) lets the player choose when to shuffle again. Following the January 1 owner request, in free play test up to 64 seeded arrangements, seeking compact squares and diamonds in the first 48. Keep the existing opportunity floors and never increase isolation against the same stock after replacing the Fool. Prefer the best immediate spread onto ungilded cells from one outline, then score compact shapes, fewer isolated pieces, opportunities and goal progress. Resume reproduces the recorded shuffle.

The Fool swaps existing pieces with their suits, ranks and stages intact. He skips the usual pip replacements for goal and card assistance. The comparison uses the same turn without rearrangement, including normal ageing, refills and any Mercury spread. A shuffle must preserve or improve the count of each shape (squares and diamonds overall and the small ones separately), the greatest immediate goal progress from an outline and the combined score for outlines and short traces. If full shuffles would lose opportunities, the Fool tries smaller swaps. When no safe change is found, the pieces stay where they are.

**End of the deal.** Once the last stroke settles, record the win or loss, moves and stars. On a loss, show the result with the settled board unchanged and skip the closing reserve roll. On a win, arm every remaining numbered card in row order before showing the result. Fire them using the usual blast and gravity rules. Any numbered cards created or dealt during the cascade join the queue. The first three falls draw from the ordinary supply. If the chain continues, the fourth and later falls leave vacancies empty. The cascade earns no goal credit and spends no moves.

<a id="one-move-at-a-time"></a>
**One move at a time.** On December 29 the owner clarified that the next trace starts only after the whole move resolves. Apply this from 001, including waves, refills, reactions, cover changes and companion travel. A cell that has stopped falling does not unlock input early. Ignore gestures begun during resolution, even when they end afterward. The same boundary applies to touch, keyboard, accessibility actions and reserve placement in every motion setting.

**Supply and turn order.** Resolve the stroke and its card chain, credit the marked goals, then age surviving unhit Salt. Settle columns past fixed obstacles and refill from the deal’s supply seed. Square hatches keep the fall vertical. On the [scheduled introduction](campaign.md#playable-fool-schedule), clearing the landing completes a rectangle corner. A triangular hatch needs a playable cell directly above it in the opening. It redirects the lane above it diagonally into the neighboring cell on its row, then down that column. The neighboring lane above the landing ends there. Spaces below the triangle refill independently from its lower edge. Both hatch shapes block the whole cell for traces. A numbered card forms at the trace endpoint, then falls with its column into spaces opened below it. Openings and refills allow one blank per fourteen playable cells, rounded up, to a maximum of four. Use the shared seeded draw below for cards and blanks. Respect the [second Fool](trumps.md#the-fool-in-the-redesign) on his teaching deal. Salt in the opening starts fresh. Only pieces present at the start of a paid move can age, and each can age at most once. A fall or refill never advances an element’s stage, even between blasts or after a burnout. New pieces keep their dealt stage until the next paid move unless hit or converted. When two successive clears use the same square, the refill breaks a third immediate repeat if a fresh corner permits it. Standard refills use the deal’s Salt and Sulfur intervals. Every supplied element remains eligible after its quota is met, subject to the same stock, lane, streak and total supply limits. Pieces already on the board stay in play. New Salt needs room under the deal’s live grain limit, including when a rescue or a scoring pair is offered. The standard limit is six grains unless the deal sets another value. A guide can leave more grains in play, in which case further arrivals wait until there is room. When checking refill support, count ordinary suit pairs without optional element hits so that these hits do not suppress assistance. Under the owner’s December 29 clarification, next-move assistance checks the settled board for a short trace or card action that could advance any unfinished refillable element, wall or Iron goal. Suit goals keep their existing stock, pacing and trace recovery without this extra assistance. When those moves will fall short, it can use newly dealt pips to place a needed element or an adjacent group. For an unfinished wall or Iron goal it seeks a buildable blank beside the target. Existing pieces keep their places.

<a id="refill-variety"></a>
**Numbered supply.** On December 29 the owner asked for most ranks to be made in play and for larger cards to arrive less often. Keep the opening fixed. Aim for at most 10% of numbered boards with a ready-made card, rounded to the nearest deal. Include essential demonstrations in the count, including those teaching another mechanic. Use a single ready-made card where possible. The reserve gauge on 020 and two hits on Iron on 102 each demonstrate two cards. Never require a particular rank to be used to meet a level design target.

On December 30 the owner clarified that numbered cards can drop on every deal from their introduction at 005. Keep them rare and never increase their presence to satisfy a test route. A zero `maxRank` omits authored numbers and blank supply. The [rank schedule](levels/ranks.csv) still applies to drops. After higher priority arrivals, use one seeded draw. A ready-made card takes about 1% of eligible draws. Among unlocked ranks, weight Two through Ten by 55, 34, 21, 13, 8, 5, 3, 2 and 1 respectively, dividing by the sum of eligible weights. With all ranks unlocked the Ten has one chance in 142 among ready-made cards. On January 1 the owner extended weighted variation through the highest unlocked rank to numbered recoveries, including emergency taps and growth responses. Draw from the same weights using the attempt seed and turn. Where the card must reach a specific effect, try the remaining ranks by weight without replacement until one works. This order does not consume an ordinary draw or change the independent shape rolls. Preserve the Two needed by the demonstration on 005. Ranks made by traces, blasts, shapes and powers keep their normal effects.

Where the plan includes blank construction and both capacity and the Salt lane allow, the same draw gives 10% ordinary blanks, 2% stamped blanks from 039, 1% cracked blanks from 062 and 0.5% presses from 082. The remaining 85.5% are suit pips before assistance. Before a variant unlocks, its share goes to ordinary blanks. When the blank limit or lane prevents a blank, leave a pip. Use the rolled suit for a stamp. Count every kind of blank toward the limit, including earlier arrivals in the same fall. A press anchors on landing. The opening selection never restricts this refill pool. These percentages describe eligible draws. Measure landed pieces separately across all waves.

**Refill variety.** Keep the authored opening. Draw a fresh seed from the full range for every new attempt, including retries. Randomize from the first refill inclusive, including falls during compulsory moves and cascades. Evaluate adaptive support from that first refill against actual progress. For each regular element goal, the seed shifts its position within each supply interval by up to two draws, leaving room for the complete arrival window. The usual thresholds, supply limits and recovery rules still apply. Change incoming pieces only. Do not restrict play to a calibrated seed list, prescribe a sequence of suits by column or keep preparing the lesson’s solution in free play.

The December 28, 2026 playtest correction applies to all 260 levels, including the opening falls on 016 and 019. It replaces the restricted seed pools and whole-lesson fixed streams used through version 90.

Preserve only the incoming pieces indispensable to a remaining compulsory gesture or its demonstrated effect. Release each constraint as soon as that need ends. Optional suggestions follow the live board and never constrain the draw. Preserve the attempt’s seed, rules, pace and action history through save and resume. Use fixed seeds for reproducible checks of the current catalog. The catalog’s optional `randomIntervals` sets the regular arrival periods for individual elements in new attempts. An omitted period uses the existing element interval. These values control frequency only. Apply the same supply windows, limits, pacing and recovery at every draw.

In the current compulsory lessons, 001 needs the Swords for the rectangle, 005 needs the matching pips, blank and Two for its card demonstrations, and 026 needs the Coin for the next gesture. The December 29, 2026 playtest removed the second guided shape from 005. If a chain on move five refills C1, that incoming corner must still be a Cup. The Cups square ends teaching on move seven. Leave F1 and F2 to the normal refill on move four. The next Swords rectangle is neither required nor guaranteed. The shuffle on 019 still seeks a Salt diamond. On 016 the opening fall leaves a second diamond available. Use the same random rolls and recovery checks as on other levels.

**Element pair cooldown.** From the first refill, if a refill puts an element beside another of its kind, the next paid move cannot refill into any matching element pair. Count side neighbours, including surviving pieces, and treat all stages of an element alike. One cooldown covers all elements and all falls in that move, including cascades and burnouts. Ordinary draws and assistance follow the same rule. Keep isolated arrivals, replacing a piece that would complete a pair with a seeded Ace and returning any staged piece to its supply. Existing pairs, player moves and conversions are unaffected. The following move can supply pairs again.

**Refill streaks.** From the first refill, count new pieces in each column in the order they arrive, including falls between blasts. A column can deal at most four consecutive Aces of the same suit or four of the same element. Different stages of Salt, Sulfur or Copper count together. A different piece breaks the run. A column that receives nothing keeps its count.

If two consecutive moves refill entirely with the same suit of Ace or the same element, vary the next refill before it can repeat that pattern. Count all waves in a move together. A mixed move or a move with no arrivals breaks the sequence. If the same cell receives new Salt on two consecutive moves, it cannot receive Salt on the third, even when other cells receive different pieces. Count each cell once per move across all falls. A move without new Salt in that cell resets its count. On standard deals, before goal assistance, swap a blocked third grain with a randomly selected incoming Ace from the same fall. Only gaps that received no Salt on the previous move qualify. Use the current supply seed and blocked cell so the same strokes reproduce the choice without advancing the draw sequence. Staged supplies keep their alternating banks. For any streak still present after assistance, deal a different Ace from the fixed seed. Keep blanks and numbered cards in their scheduled slots. Return any replaced staged element to its supply.

Check the incoming pieces after goal assistance. During a chain, check each intermediate fall before the next firing. When Mercury would convert a new piece, settle that column’s arrivals before the spread and leave those columns out of subsequent assistance for that fall. Count the Fool’s replacement before his shuffle and any new arrivals after burnout separately. Existing pieces moving through the board do not count as arrivals.

Boards with staged refills give the player a small stock of elements to work with after the guide. Each deal supplies up to fifteen pieces each of Salt, Sulfur and Copper, including the opening and all cascade refills. Salt can arrive fresh, semi-crystallised, or fully crystallised. Sulfur can arrive fresh, kindling, or kindled. Copper can arrive as ore, molten Copper, or an ingot. Salt refills in batches of two and alternates between both halves of the board. Cancelling a trace leaves the refill sequence in place. These deals offer blanks when a card goal is open. Required ranks come from fills, including blanks filled by outlines and overlapping card blasts.

**Ready shapes.** Ordinary free-play refills reduce ready shapes before the independent rolls. After the fall and card assistance, check unblocked outlines with four matching suit pips. Change the first newly dealt corner to a different seeded suit. Check diamonds on every turn. Check squares and rectangles after any shape and on the first two turns of each three-move cycle after other strokes. This is a single pass. Other matches can form, and shapes made entirely from settled pieces survive. Protect the opening, required lesson pieces, Shuffle, Transmute and recovery refills. The normal repeat limits still apply.

<a id="onboarding-follow-ups"></a>
**After a square or rectangle on 001–010.** On January 1 the owner retired the onboarding follow-up rate target. Preserve the lessons, compulsory gestures, random refills and settled pieces. In free play, check after falls, recovery and repeat limits. A seeded exception leaves the result alone. The exception can only preserve a match that formed naturally. Use eight chances in twenty on 003, six on 009, four on 005 and 008, and five on the other six opening levels. From 011 use the independent rolls below instead of this pass. On resume use the original refill settings from the current compatible save. When the seeded exception does not apply, for each available square or rectangle, try changing one incoming pip whose value differs from the same cell before the move. A settled pip that fell into that cell stays unchanged. Try the other suits in order and accept the first that makes no outline at that corner. Keep all four corners of a prepared square if their values survived the move. Leave elements, wildcards and numbered cards intact. When no substitute works, keep the match. Check short traces again before restoring a dead board.

<a id="independent-shape-rolls"></a>
**Independent shape rolls.** On January 1 the owner approved adaptive shape rolls, first tested in version 140 and combined with border hits and completed-goal supply in version 143. Squares and rectangles share a roll from 011. Diamonds roll independently from 016. Each eligible roll starts at 7.5% (3/40), rises to 12.5% (5/40) when behind pace, 20% (8/40) on the second consecutive move with a stranded target and 30% (12/40) from the fourth. Use the highest applicable rate and return to the current pace rate as soon as access returns. The previous fixed rate was 7.5%. Roll once for the board the player receives after a paid move, including the last compulsory move. Skip unfinished compulsory guidance and final results. The December 31 correction covers all supply, including Shuffle and Transmute when they supply pieces. Use the deal seed and move number to reproduce both rolls without advancing the ordinary supply. From 011 these rolls govern new outlines made by incoming supply, including rescue and recovery.

After the last fall, assistance, repeat checks and spread, look for a new unblocked shape whose corners can match by changing only incoming suit pips. Keep settled pieces, covered pieces, numbered cards, elements, obstacles and refill streak limits intact. Squares and rectangles share one roll. Reject oversized clears. On December 31 the owner allowed a random successful shape roll to join nearby pips of the same suit. Keep its matching corners during spacing checks. Preserve outlines made by the player. A diamond needs four diagonal tips. Prefer a compatible pair if both rolls succeed. If only one fits, use it. Prefer legal placements that hit stranded targets, clear neighbouring blockers, activate numbered cards and advance outstanding goals. Break ties randomly. An impossible shape earns no replacement roll. On December 31 the owner approved adaptive numbered cards when a successful shape roll cannot fit. For each missing shape, use an exposed incoming pip outside any offered shape if one is available. Keep its suit and draw from the unlocked rank weights. Prefer a position where firing clears more space and advances unfinished goals. Count these cards separately from the ordinary random drops. Never change a settled setup to make room. The owner also approved a numbered card as a last resort when no legal suit or rearrangement of incoming pieces can prevent a denied outline. Keep this case separate from successful rolls with no legal placement. A successful roll offers a move. It never makes the stroke. Gravity and preserved player setups can also leave shapes available, so the proportion of turns with a shape can exceed the roll rate.

**Refill spacing.** By the January 1 owner correction, the engine draws each ordinary refill suit with equal probability, independent of previous suit counts. When a repair needs a different suit, try the alternatives in seeded random order. From 011 allow straight and bent traces alike, regardless of other matching pips in the same row or column. Try to break side-connected groups of six or more by changing incoming pieces, including during recovery. Keep the shape protections and independent rolls above, the arrival streak limits and the authored openings. Reset incompatible runs because the changed supply breaks saved move sequences.

**Short traces.** After that pass, if no shape is ready and fewer than four adjacent matching pairs remain, look for an isolated incoming suit pip. Match it to a neighbouring pip to make a pair or extend a trace. Keep the first change that leaves the board without a shape. This step leaves settled pieces, cards and elements alone. The usual repeat limits and dead-board recovery still apply.

**Falling behind.** From the first refill, compare the average completed share of the goals with the fraction of the actual move budget spent. A growing obstacle above its opening count contributes zero. A deficit greater than five percentage points on Normal, 15 on Hard or 25 on Extra Hard qualifies for rescue. Two consecutive free moves without progress also qualify on Normal, three on Hard or Extra Hard. Apply the [Supported adjustments](#campaign-pace) where applicable.

**Rescue timing.** An effective rescue starts a cooldown of one free move on Normal, two on Hard or three on Extra Hard. An attempt that changes nothing does not start it. An advance on an unfinished counter, a qualifying partial hit, making a card or creating a new playable outline entirely from settled pieces restarts the wait for a numbered rescue if the player is still behind. Catching up ends the wait. Keep the [independent rolls](#independent-shape-rolls) and [last eligible arrival](#last-eligible-arrival) protections. Shuffle and Transmute keep their own placements.

**Ordinary rescue.** Use incoming pips to support a reachable target or an unfinished goal. For a scoring outline use the suit or Salt of existing corners, or an unfinished suit or Salt when all corners are new. Prefer the outline that reaches the most needed pieces. Require two such pieces on Normal and three on Hard and Extra Hard, subject to Supported adjustments. Keep the December 29 blank-first decision. Where a useful card is missing and the blank limit allows, an incoming pip beside two connected matching pips can become a blank. The player must make and fire the card. On Gilding boards the assisted trace or outline must touch gold.

**Delayed numbered rescue.** Under the December 31 clarification, from 011 allow this attempt only after two further free moves behind pace without qualifying progress. Require both shape rolls to fail, no matching outline and an eligible exposed incoming pip. Try the numbered rescue before repeating ordinary support once the delay is met. It is available when the board has no number or a staged target remains stranded under the January 1 rule below. Choose the rank and position as for a missing shape. Restart the wait after a successful numbered rescue. Keep this separate from a successful roll with no legal outline, repair of a denied outline, a growth response and an emergency tap.

**Other assistance.** When behind and no rescue applies, look for a scoring shape using a newly dealt pip. On Normal the second turn of each three-turn cycle can also offer this after one miss on a suit-quota board. If no outline can clear an unfinished suit or enclose a needed piece, try an adjacent pair of a needed suit. Assistance shares the shape rolls. Falling pieces can independently leave playable outlines.

<a id="stranded-targets"></a>
**Local recovery.** On January 1 the owner approved stronger assistance for inaccessible targets, even when another counter advances. From 011, track each exposed hit or collection target with work left, including covers and the current Canal gate. Follow the piece through falls. Check access on the board offered to the player and again after the next move settles, before choosing the [roll rate](#independent-shape-rolls). A hit, restored access or completion ends that streak. Check short traces, shapes, taps and chains without optional powers. A distant card or unrelated shape does not count. Suit quotas, floor coverage and delivery remain part of overall pace. No change to element behaviour, including Salt aging after its quota is met.

On the second and subsequent blocked moves, check again after shape placement and Scroll follow-up support. With an eligible incoming pip, try a pair ending on the target, then a blank that can be built and fired into it, then an unlocked numbered card whose tap reaches it directly or through a chain. Keep existing outlines, the sole independent play and due arrivals. Leave Shuffle and Transmute placements to those powers. Skip the intervention when there is no legal placement. The player still makes each move. This check is independent of the ordinary rescue cooldown.

**Stranded targets.** The owner’s corner recovery decision and January 1 clarification apply to Salt, Phosphorus, Stone, Iron, Bells, Scrolls and Shutters. Check each outstanding exposed target separately. The engine checks independent short traces, outline effects, taps and later waves, tracking each target through gravity. A covered number cannot help. For an exposed number, inspect the actual shot and its chain. A number that cannot reach the stranded target leaves that target eligible for a buildable blank and, after the usual wait, a numbered rescue. Check where a built card lands and whether firing it reaches the target. Keep the [Scroll deadline](#scroll-deadline) separate. After the final shape checks, a missing follow-up pair can use one eligible incoming pip even when another move exists. For damage that persists, use ordinary rescue timing until local recovery applies or the follow-up is the only viable play. A low move count alone does not qualify.

<a id="recovery-before-sulfur"></a>
**Recovery before Sulfur.** On boards with a Salt goal and no Sulfur goal, a long stall means four consecutive free moves without counter progress on Normal or Supported Hard, six on other Hard or Extra Hard deals. The next counter advance resets the count. Deals saved before this adjustment keep the previous refill behaviour until retry.

- On a board without compulsory strokes, check for an unfinished Salt goal, live stock at or above its limit and at least one fully crystallised grain without a side-adjacent grain. During a long stall before diamonds unlock, rescue first looks for a numbered card whose footprint reaches any such grain. If none reaches one, try offering a buildable blank beside the isolated grain. After diamonds unlock the independent diamond roll applies even during a long stall. The player still has to make the stroke. Neither adjustment changes the grain or credits a hit.

**Playing ahead of pace.** After four or more free moves, check whether the last move advanced an unfinished goal, every goal is on pace and average goal completion leads the share of moves used by more than 25 percentage points. On deals marked `reduceSetup`, skip automatic setup of scoring moves on every turn meeting all three conditions. Other deals skip only scoring setup on every fourth free move meeting the same conditions, counted from the end of guidance. A move without progress or a lagging goal restores normal support immediately. Ordinary supply, rescue refills and dead-board recovery continue. Only incoming pieces change. Protect required lesson pieces and respect staged supply limits. Saved deals retain their original settings until retry.

<a id="campaign-pace"></a>
**Campaign pace.** On January 1 the owner asked for cross-board assistance to work through the engine. The preview, live deal and audit use [CampaignLaunch](../lib/fool/campaign_pace.dart) to apply the pace, adjusted targets, move budget and shape practice selected from campaign history. The live game and audit use the same completed-deal calculation, including moves spent, win or loss, outstanding units and combinations. The engine settles each move and applies its supply and recovery checks. The [first-attempt audit](product-requirements.md#level-validation) measures retry and control outcomes separately, leaving the next level’s history unchanged by those comparisons.

Completed attempts on an uncleared element level update the installation’s pace, including attempts made with Play locked levels. Replays use Standard and leave the history alone. Leaving an unfinished deal has no effect. Keep the pace, up to six recent results, the last failed deal and the longer effort history across launches. Reset levels clears all of them. A resumed deal retains its original pace and rules. A retry uses the new pace. Use the deal’s actual limit and par when assessing the result. The preview shows the adjusted goals and move limit. Fix them at launch and compute stars from that limit. Preserve compulsory gestures and their teaching effects under the [refill rules](#refill-variety). The player spends the remaining budget on the remaining goals after the lesson.

Standard and Confident retain the authored targets. Skilled and Blazing use the following adjustments. Never increase the move budget to reach a floor. Round quota increases up. Leave numbered ranks and companion objectives unchanged.

| Deal | Skilled | Blazing | Limits |
| --- | --- | --- | --- |
| Onboarding through 011 and compulsory lessons | −2 moves, +10% on the first suit | −3 moves, +15% on the first suit | At least 24 moves. Adjust a suit only with one or two counters. |
| Other Normal deals | −3 moves, +15% on the first suit | −5 moves, +25% on the first suit | At least 24 moves. Adjust a suit only with up to three counters. |
| Hard | −3 moves | −5 moves | Cut one fewer move with a companion. Keep at least 18 moves on deals starting at 20 or more, otherwise 16. Keep quotas. |
| Extra Hard | −2 moves, floor 12 | −3 moves, floor 11 | Keep quotas. |

On Normal with one or two counters and no suit quota, keep the existing increase of one Salt, or one Sulfur if Salt is absent or already at 15. Neither quota can exceed 15.

A comfortable win uses at most 60% of the moves on Normal, or meets three-star par on Hard and Extra Hard. A fast win leaves more than half the moves unused. An exceptional win uses at most one third. Both count as comfortable. Start at Standard. Three consecutive comfortable wins raise Standard to Confident. Five comfortable wins among the last six qualify for Skilled, as do four including at least two exceptional wins. Among qualifying results, three fast wins set Blazing. Count an exceptional win twice toward those three.

One loss with a single counter unit or companion still outstanding preserves pace after three consecutive comfortable wins. Count each missing unit and an unfinished escort separately. Other losses lower pace one step, or two on consecutive losses, stopping at Standard. Clear previous results when easing and retain the latest loss. Two consecutive one-star wins or three consecutive results outside the comfortable range ending in a win also ease pace one step and clear recent results.

Two fast wins among the recent six, each with at least three freely played shapes or cascades, activate stricter checks for ready rectangles on non-tutorial deals. Count a shape that cascades once. Check even the third turn of the normal cycle when checking incoming corners. Preserve rescue turns and existing Salt recovery. This practice also lowers the Confident lead threshold to ten percentage points outside tutorials.

**Longer-term adaptation.** Use the same mastery calculation for all players. The [validation targets](product-requirements.md#level-validation) apply to the average profile. Estimate mastery from up to 32 resolved Normal first attempts, including 001–011 and excluding later compulsory lessons. A repeated attempt on the last failed deal only affects short-term pace. Hard and Extra Hard outcomes affect short-term pace too. Neither a single difficult board nor repeated retries can erase a long record of efficient play.

For each eligible result, take the percentage of the actual budget spent. Add 15 points for a loss. Subtract 50 times the number of free shapes or cascades divided by paid moves, capped at 20 points. Count a shape with a cascade once. Add 16 points on 001–011 to account for onboarding, or subtract 20 on Master to account for reduced assistance. Round each result to the nearest point. After 16 results, enter Master at a mean of 59 or lower and leave above 71. The gap keeps a few close wins from repeatedly switching settings.

Master overrides short-term pace outside tutorials. Use Blazing refill pressure. On Normal remove two moves down to 24 and increase the first suit quota by 10% with up to three counters. Keep the same Salt and Sulfur limits. Hard and Extra Hard retain their quotas and use [individual move limits](../lib/fool/campaign_pace.dart) validated against three-star routes. Choose the settings before launch and retain them through resume. Normal Master retries use Standard.

**Hard and Extra Hard retries at Master.** Remember the consecutive losses on the last failed deal and whether the latest loss left exactly one counter unit or one escort unfinished. That is a near miss. Count the unfinished escort separately from missing counter units. Exit and resume preserve the current step. A win or a completed attempt on another deal ends this sequence. Long-term mastery remains independent. A failed save from before loss counts were recorded retains Standard on retries of that deal.

Count the following moves from the first freely chosen stroke. On the listed turns, restore Standard refill assistance. Other turns keep Blazing pressure. Usual rescue, Salt recovery and final two moves keep their protections. Add moves to the Master limit, capped at the authored limit. Leave quotas unchanged.

| Previous result | Hard | Extra Hard |
| --- | --- | --- |
| First loss, near miss | Keep budget. Restore every fifth turn. | Same as Hard. |
| First loss, larger shortfall | Add one move. Restore even turns. | Add one move. Restore odd turns. |
| Second loss, near miss | Add one move. Restore even turns and every fifth turn. | Add one move. Restore the first two turns of every three. |
| Second loss, larger shortfall | Add one move. Restore the last two turns of every three. | Add two moves. Restore the first three turns of every four. |
| Third or later loss | Standard budget and refills. | Standard budget and refills. |

On Hard, Supported becomes available after 15 results except on 035. The minimum mean effort is 73 on 017, 68 on 024 and 78 elsewhere. Offer recovery after two scoreless turns or a deficit over five percentage points (ten on 017). Rescue can follow each free move and requires two needed pieces. On 017 and 024 reduce Salt by one. Keep all other quotas. Add up to two moves with a ceiling of 24, except on 054 where the increase is one. The Hard exceptions for 075, 124 and 138 preserve the authored limit when that tier applies. The existing level settings add one move on 088 and 129 when mean effort reaches 82 over 32 results. See the [current tier and cap review](levels/campaign-checklist.md#shared-campaign-pace--january-1--version-123). Keep the usual refill thresholds. See the [version 95 tier differences](#pace-review-95) below.

<a id="pace-review-95"></a>
**Version 95 observations · pending review.** The December 29 documentation check compared the [pace calculation](../lib/fool/campaign_pace.dart) with the [current tiers](levels/refills-95-changes.csv). These observations describe what players receive. The check did not approve changes to the rules above.

| Setting | Observed in version 95 |
|---|---|
| Master on Normal | Level-specific limits remove five moves on 104, 109, 117, 124, 129, 138, 144, 149, 154, 159, 205, 210, 216, 245, 250, 255 and 260. Seven fall below the 24-move floor. They are 129 and 205 (19 moves), 216 (20), 138, 210 and 255 (21), and 149 (23). |
| Blazing on Hard | On 042 a level-specific floor leaves 21 moves. The usual five-move reduction would leave 19. |
| Supported | 088 is Extra Hard and 129 is Normal. Both receive the extra move. The Hard exceptions for 124 and 138 have no effect because both deals are Normal. |
| Salt on 022 | Skilled, Blazing and Master raise Salt from nine to ten. The initial eligibility check counts the puppy, Salt and Gilding. The Salt increase checks only the two numeric quotas. |

| Pace | Effect during free play |
| --- | --- |
| Standard | Use the usual in-deal adjustments. |
| Supported | Use Standard with earlier Hard recovery as described above. |
| Master | Use Blazing with the Master targets. |
| Confident | When every goal is on pace and the average lead is at least 15 percentage points, skip automatic scoring setup after a scoring move. |
| Skilled | Require every goal on pace. Tutorials also require a lead of five percentage points. Check incoming corners for ready rectangles even on the third turn of the ordinary cycle. |
| Blazing | Without waiting for a lead, skip automatic scoring setup on every free turn, and check incoming corners as on Skilled. Skip the extra suit recovery after one scoreless move. |

Evaluate refill pressure from the first refill, protecting only required lesson pieces. On levels with compulsory moves, limit refill pressure to Confident after the guide. Restore ordinary scoring assistance when the player falls behind or has two or fewer moves left. Preserve normal rescue rules, dead-board recovery, the Fool’s shuffle and the player’s settled corners.


On Normal suit-quota boards, the final free-play refill also checks each unfinished suit that had fewer than two Aces before the move. If the suit is still short, it tries to form an adjacent pair using at least one incoming Ace. If a pair cannot fit and the suit is absent, it tries to deal one Ace. These adjustments apply when another counter advances too. They only change incoming Aces and leave at least two Aces of any other unfinished suit they draw from.

The archive introduces the Five’s ring and the orchard introduces the Six’s longer diagonals. The foundry adds Seven and the river adds Eight. The mint adds [Ten](#playable-justice).

Eight reaches the first three cells in each of the four orthogonal directions. Nine reaches the first three cells along each of the four diagonals.

**Later play.** Combining alchemical signs and introducing zodiacal signs are future directions. Combination recipes and the behaviour of zodiacal signs are open.

### Magician chapter elements

**Sulfur.** Collect adjacent Sulfur in a trace, close a Sulfur rectangle or hit it with a numbered card. A collected piece counts once toward its quota. A surviving piece kindles after two paid moves and burns away in a blue flame after four. The December 29 player correction keeps the same powder illustration throughout, yellow when fresh and red when kindled. Only burnout shows a flame. A piece that burns away earns no collection credit. A deal can set a stock cap for Sulfur refills. Fresh and kindled Sulfur count toward that cap until collected or burning. Both the scheduled refill and the next-move support wait for room before adding more.

**Mixed traces.** From 026, connect at least two different traceable elements by their sides. Fire follows every branch through Salt, Sulfur, Mercury, Copper, Gold nuggets and Phosphorus as they unlock. Each connected piece takes one hit in either direction. Burning Sulfur scores before burnout. Hardened Salt loses one layer. Diagonals, gaps and other pieces stop the spread. Different forms of one element count as one type. A wildcard can join any traceable elements but adds no type and carries no fire to its neighbours. Closed outlines still require matching corners.

### Wildcard balls

The Magician’s [Transmute](trumps.md#the-magician-in-the-redesign) drops four wildcard balls in the element campaign. The gold balls sit directly on the board without a coloured cell background. They land on pips when possible. If the pips are too crowded, other playable pieces can host a ball so all four have space, including diagonally. If spacing all four is impossible, the drops favour fewer touching pairs. Among spread-out placements the Magician favours settled boards with more playable outlines, straight lines and turning traces. The December 29 owner ruling applies to every suit and every traceable element, including later introductions. When a trace enters a ball, the ball takes the shape of the piece immediately before it in that trace. Show the inherited shape as the player traces. Two consecutive balls carry the same shape forward. On a closed outline the previous corner supplies the shape, even when the finger crossed other pips along the side. Backtracking past a ball restores its wildcard appearance. Tracing into it again sets its shape from the new path.

### Arcana reserve

**Trump supply.** On January 1 the owner restricted each playable trump to its own introduction. Put one copy on that opening board. Only 019 deals another copy during play, the [second Fool](trumps.md#the-fool-in-the-redesign). After the introduction the only way to put that trump on the board is to spend it from the reserve. This also applies to practice levels, other trumps’ introductions, retries and replays.

**Refill safety.** By the December 30 owner correction, every unfinished board must offer a legal stroke after refill without spending a power unless a compulsory teaching step requires it. Apply the usual move restoration when only optional trumps remain usable, including automatic repeats. Recheck the actual stroke after each proposed repair. The January 1 correction applies this rule to the whole chain. With the Pope present, check the actual batch placement before committing the last usable arrivals. A Bell Echo can trigger Rite even when the original tap misses the Pope. If every legal numbered tap still requires a power, try a legal incoming pair by deferring required material at its current stage under the same supply and shape restrictions. If a swap fails, use blanks or surplus incoming material, preserving required goal stock and returning unused staged supply. When tapping an incoming numbered card would force a power and other repairs fail, try its own suit as a pip beside a matching neighbour under the same checks. A move can still leave too little time to win. For Ink and Vines, apply [growth assistance](#growth-assistance) before declaring a takeover.

**Extra connection.** On January 1 the owner approved one additional connection per random refill from 001, even with a ready outline or four pairs. Before checking for a second choice, try changing one isolated surplus incoming pip to match an exposed neighbour across an open edge. Prefer new Gilding contact, then extending a trace. Break ties with the attempt seed and move. Protect existing corners and rescue pieces. Require a playable pair, no new outline or group of six and all existing supply limits. Skip unfinished compulsory guidance, Shuffle and Transmute.

**One remaining choice.** On January 1 the owner asked for emergency rules to start at the last independent choice. Check for a second distinct action at settlement. Count reverse traces with the same effect once. Compare the actual waves, companion destinations and board marks when direction matters. If only one choice survives, keep it and try to match an eligible incoming surplus suit pip to a neighbour. Verify both strokes, retain required stock and respect the refill streak, Gilding and shape restrictions. Do not introduce another shape or draw another card for this check. Leave the original play available when no such pairing works. Skip compulsory instructions and keep Shuffle and Transmute placements. This check is independent of the remaining turn budget and the number of arrivals.

**Last-resort repair.** The owner’s January 1 clarification keeps the deal playable through the final free turn and leaves powers optional. Use incoming pieces only. A settled pip remains protected after a fall. Check the actual move after each attempted repair and undo failed changes. Try legal incoming pairs, including matching elements under normal supply, stock, lane, repetition and cooldown limits. Preserve required stock, respect the independent shape rolls and keep Shuffle’s pieces. If ordinary repairs fail, use an eligible exposed arrival for an unlocked numbered card and verify its tap on the final board. Account for this emergency card separately from stall assistance and both shape fallbacks. The January 1 last-cell clarification protects only the final usable arrival when growth or a competing batch would otherwise leave no independent move. Prefer another legal spread destination. If a batch would consume that last chance, leave the displaced unit in its queue for a later fall. By the January 1 owner clarification, if growth would block the sole independent play, try other legal destinations in seeded order to preserve the whole stroke at the same growth count. A reversible pair needs both ends. If there is no eligible arrival to repair, reserve the last play even when growth has no other destination. A single remaining play does not by itself award another card or alter the move budget. Keep settled pieces and the existing takeover rule for an ignored response. When a required refillable element is the only eligible arrival and cannot provide a move, defer the element at its current stage to supply the emergency number. Return the deferred material on an eligible later refill under the same limits. Count each unit once and credit it only through ordinary play. An isolated objective or a remaining power alone never causes a deadlock loss. Preserve the separate growth response and takeover rules.

**Calibration.** The January 1 owner clarification supersedes the December 30 optional-power restriction for difficulty measurements. Keep the introductory trump and follow compulsory lessons first. On free turns use an available trump immediately, including the second Fool. For the Pope, fire a visible numbered card whose blast reaches it. For the Lovers, connect the heart to an eligible numbered card. Recheck after every turn when a power lacks a target. Apply this to all profiles, attempts and retries. Do not spend the reserve or simulate awards. Keep separate tests for using and deferring powers, including the independent refill safety checks.

Earning the Fool on the first clear of 019 opens the reserve. Once unlocked, the gauge can charge on subsequent deals, including replays of earlier levels. On the next deal, 020, an optional trace sets up a rectangle that starts a cascade and charges the gauge. Show the example only with the reserve unlocked. Each committed square, rectangle, diamond or cascade gets one reward roll. A shape adds 2.25 percentage points unless it qualifies for a higher cascade tier. The reserve supplies additional copies of unlocked trumps. See [trump supply](trumps.md). Count a hit for each targeted cell in each wave, including another hit on the same cell after a refill. Two waves add 4.5 percentage points to the saved chance. At least three waves or twelve hits add 9. At least four waves or twenty-four hits add 11.25. Use the highest applicable tier. Roll after adding the gain. A full gauge guarantees one card. When a roll awards a card, reset the gauge. Keep the probability of an award at the displayed gauge percentage regardless of the size of the unlocked pool. For each award, draw uniformly from distinct unlocked trumps, including on replay. With N unlocked trumps each has probability 1/N given an award. At a 20% gauge with four unlocked cards the chance of each card on that roll is 5%. With ten it is 2%. The overall chance remains 20%. Authored opening pieces and reserve stock do not affect this draw. A miss retains the increased chance. The reward roll uses randomness independent of the board supply. The closing cascade gets its own roll at half the usual gauge gains (2.25, 4.5 or 5.625 percentage points). The first guided Four firing on 034 fills the gauge even after an earlier award. Save that lesson with the reserve so retries and replays use normal gains. Reset Levels restores the lesson.

The gauge fills with ochre ink. If the first roll on 020 misses during play, a board hint points to the gauge from above and explains the increasing chance. Award and placement messages use the same bubble. After an award, the gauge pulses until the player taps it or makes the next accepted move. Reduced motion disables the pulse. The gauge announces available stock to screen readers. The first two awards highlight the awarded symbol when the wheel opens. When placement is unavailable during play, an illustration demonstrates the gesture. Save the current charge and stock with the unfinished deal so a resume continues from the last move. A win keeps the ending balance, including the closing cascade. A loss or confirmed exit restores the charge and stock from the start of that attempt, returning spent cards and discarding new awards. Skip the reward roll on a losing move. Tutorial history persists independently until Reset Levels.

Tap the gauge to open the wheel. All 22 symbols have fixed positions in Marseille order across two rings. Locks mark unearned trumps. Slide to preview a power. Tap or release on a stocked symbol during free play to spend one copy. Tap the gauge or outside the wheel to cancel. With no eligible cells the wheel allows inspection only. A dimmed earned symbol keeps its stock. Justice requires a positive rank limit. The Chariot can replace any eligible reserve pip even on a deal without elements. Both can still be awarded for use on another board.

Each placement replaces one uniformly random ordinary suit pip. It leaves the move count, goals, ageing and refill sequence unchanged. Highlight the new trump and name its cell at the gauge. Save that cell with the action so a resumed game restores the same board without drawing again. The trump follows its usual trigger, including the automatic Rite. Show the wildcards created by Transmute. After the Fool shuffles in free play, leave the player to find the next move. Authored routes and difficulty use an empty reserve.

## Playable City Archive

**Paid move.** Resolve the stroke and each armed card with its own fall and refill. On archive boards the Fool also shuffles before the spread. Read the settled board once for Mercury. Apply the combined changes, then age surviving Salt and Sulfur and open or close each surviving book once. Refill holes left by flames and evaporated beads together. Newly dealt pieces first change on the next paid move. Each collected piece advances its ordinary goal once.

**Mercury.** Collect beads with a trace, matching outline or hit. After the fall, convert at most one ordinary suit pip into Mercury across the whole board. Check beads in reading order and neighbours left, right, above, below. Choose the first eligible pip. If it is the last safe arrival reserved for a due objective, continue in the same order to the first other pip that preserves play after delivery. With no eligible neighbour, nothing converts.

Following the January 1 owner decision, each successful conversion has a 75% chance of evaporating the source bead. The new bead stays. Roll once per successful spread, independently of progress, using the attempt seed and paid move. A blocked bead cannot evaporate. Neither conversion nor evaporation earns collection credit. The two required Mercury tutorial moves teach spread and collection without demonstrating evaporation. Apply evaporation from the first free move there and from the first spread elsewhere. Salt keeps its layers and burning Sulfur expires normally without an explosion.

**Shield.** The Chariot introduces [directional obstacles](#directional-obstacles) at 169. In-progress deals from earlier versions keep their original obstacles until restart.

**Five.** Five matching pips entering a blank form a suited Five under the usual filling rules. A Five hits all eight neighbours. The Four still reaches two cells along each orthogonal axis. Each hit arms numbered cards for the normal settle-and-fire sequence.

**Cracked blank.** Accept the same suits and ranks as an ordinary blank. Consume the traced pips and fire the newly formed card from the blank’s original cell in the first wave. Then settle. Any other armed cards fire from their landing cells.

**Book.** Press to preview the full line, then release to spend the Popess. An open book sweeps its row and a closed book sweeps its column. Hatched cells stay fixed and a wall takes one hit. Each side of the sweep can reflect independently. Use the same hit targets as a numbered blast. The book has no suit, so leave blanks alone. Spare all other trumps, including the Pope. Arm numbered cards before the fall. After another paid action, each surviving book opens or closes, including a reserve book on an earlier replay. [Award and supply](trumps.md#the-popess-in-the-element-campaign)

## Playable orchard

The orchard uses the archive’s settled-board turn order. Fresh arrivals first age on a later paid move. Conversions and promotions earn no collection credit.

**Copper.** An ore chunk melts after one surviving paid move, becomes an ingot on the second and an ordinary Coin pip on the third. Collect any Copper stage with a pure or mixed trace, a Copper rectangle, a numbered hit or a book sweep. Each collected piece advances its Copper goal once. A third-turn Coin can complete a Coin shape or fill a blank. The next Mercury spread can threaten it like any other ordinary pip.

**Spread targets.** By owner correction on December 29, trumps form a separate family from cards. Vines and Ink can cover every current and future card variant, including pips, wildcards, numbered cards and blanks, and every eligible element. Clamped cards keep their clamps when freed. Both spreaders skip all trumps and other obstacles, including intact and warped Iron. Apply this to opening placements, ordinary growth and the final takeover. Skip water, occupied companion cells, destinations and masked cells. Gilding and canals are floor markings and do not protect the piece above them.

**Vines.** A leafy vine holds an exposed card or element in place. A Scroll, Shutter or other cover blocks growth onto that square, even during takeover. The trapped piece cannot age, fire, join a trace or outline, or receive a reserve card. End a trace of two or more matching suit pips on the vine or hit it with an effect to free the card. The cut leaves the card intact. A later effect can reach it, even in the same wave. Echo skips cards that are still trapped. Removing the last branch ends growth.

If no branch was cut during a paid move, grow one branch after all waves and refills. Apply the cover preference to distinct uncovered neighbors and shuffle ties. Apply the takeover rule below if this growth removes the last move. The same supply seed and moves reproduce the spread. See the [opening decisions](levels/03-the-empress.md#authored-playtest-deals) on 081 and 082.

**Saved deals from versions 68–71.** These keep fences until restart. On versions 70 and 71 each remaining rail counts once towards a fence goal. A rail sits on the shared side of two cells. A trace cannot cross it in either direction, including a stroke into a blank, an escort or the side of an outline. A diagonal may pass the end of a rail if at least one of the two routes around the corner is open. A shape can enclose a fence. Blasts and other effects reach across rails.

Four rails around a single cell hold its card in place. Board edges, gaps and loose tips do not count. Falls skip the held cell, and shuffles and Attraction cannot move the card. The card ages and changes normally. It can still be tapped if it has a tap action, hit by a chain or cleared by a matching board-wide effect. Clearing a neighbour opens the shared side and releases the card before that wave’s fall. The loose wooden tips leave the next edge open and do not predict where the fence will grow.

Clearing a card on either side removes every rail touching that card. Resolve all waves before checking growth. If any section came down, the fence skips growth for this paid move. Otherwise add one section across the whole board. Draw two unused edges that share a post with the fence, independently and uniformly, allowing the same edge twice. Choose the edge with the higher combined priority of its two cards, keeping the first on a tie. Each card contributes the fraction of its unfinished goal that one clear would satisfy, doubled for each side already fenced. Other cards contribute zero. Skip gaps and companion positions, homes and harnesses. With no available edge or no surviving fence, nothing grows. The board turn rotates fences and their contents together. The same supply seed and moves reproduce the same growth.

**Saved deals through version 67.** Root-bound pips retain their previous behaviour until restart. They stay put through falls and shuffles, still match and clear normally, resist transformations and reserve replacement, and clear under Purification.

**Six.** Trace six matching pips into a blank to make a Six. It reaches one and two cells along all four diagonals. Hit numbered cards join the existing chain and fire from their landing cells.

**Grow.** Hold the Empress to preview the eligible pips and numbered cards immediately above, below, left and right of her. Release to spend her and raise each eligible neighbour one rank, up to the higher of Six and the deal’s rank limit. On earlier boards, a reserve Empress can promote cards up to Six even when the deal has no numbered supply. Promoted pips become suited Twos. Promoted cards retain their suits and fire later by the usual rules. A filled press can grow in place. A tap without an eligible neighbour spends nothing.

**Press blank.** A pair of clamps marks a blank anchored at its opening position or where it landed. It accepts the same matching fills as an ordinary blank. The resulting card stays clamped at the same coordinate through falls and can wait, be tapped or be armed by another hit. It fires once from the press, freeing that cell. A cracked blank still fires immediately.

## Playable bridge

**Iron.** Every segment occupies a fixed cell from the [opening](#opening-only-stock). Orthogonally adjacent segments join immediately. A trace or the edge of an outline cannot pass through a segment. A hit bends it. A second hit destroys it and opens the cell to the fall. A bent segment still blocks the passage. Independent blasts during one move deal separate hits. Only destruction advances the Iron goal.

**Order.** The bridge introduces the Emperor’s trump. [Activation and firing order](trumps.md#the-emperor-in-the-element-campaign)

## Playable bell foundry

**Tin.** Tin falls and can receive a hit at the end of a pip trace. It cannot start a trace or serve as a corner. A hit collects it and strikes every eligible cell along its row and column, across gaps and barriers. Apply the [wave rule](#playable-fool-prologue) to the whole cross, including any further Tin or Silver.

**Seven.** The Seven combines Three and Four in one blast. Hit the four adjacent diagonals and the first two cells in each orthogonal direction, up to twelve neighbours. All four suits can arrive in supply or form from seven matching pips entering an ordinary, cracked or press blank. Grow can raise a Six. A suited Seven hitting an ordinary blank leaves a suited Six.

**Rite.** A numbered blast hitting the Pope repeats automatically once after refill, before the next armed card. Apply Tin to the new hits independently. The repeat is a wave in the same stroke. [Trigger and turn order](trumps.md#the-pope-in-the-element-campaign)

### The Bell

Each Bell falls with its remaining marks, occupies one square and blocks crossing traces and outline edges. The December 30 owner decision allows several Bells. Each starts with three marks. The shared goal shows their total remaining hits. End an open trace of at least two matching suit pips on the Bell, enclose it in a square, rectangle or diamond, or hit it with an effect. A diamond must enclose the Bell or trigger an effect that hits it. Each wave removes one mark from each Bell it hits unless two [Flower seeds](#flowers) strike it together. A Bell cracks on the first hit, cracks further on the second and disappears on the third. Its ring becomes more dissonant. Later waves can hit it again. Resolve all chains before checking victory. Between hits it trembles silently and rests still with reduced motion.

**Echo.** Each Bell sends up to three Echoes on its first hit, two on its second and one on its last. For simultaneous hits, resolve Bells in reading order without reusing targets in the wave. Each Echo highlights one of the distinct unarmed numbered cards or reactive pieces (Tin, Silver and Antimony) before the fall. Choose the group whose combined visible footprints advance outstanding counters the most, counting each target once and capping each goal at its remaining quota. Use reading order for ties. Ignore future refills. Fire all selected pieces once in the normal chain, with the usual falls, reactions and credit in this move. With no eligible piece, clear one random ordinary suit pip per Echo without replacement, or all available if fewer. The deal seed preserves the choice on resume.

**Two seeds on one Bell.** On December 31 the owner approved combining the Echoes for both marks lost to a single blossom. Previously the Bell credited both hits but sent only the first group. Starting with board version 123, a fresh Bell sends up to five Echoes (3 + 2) and a Bell with two marks sends up to three (2 + 1). Select one group for the combined allowance using the same quotas, exclusions, reading order and fallback above. Never top up a short group with pips. A Bell with one mark can take only one seed. Overlapping ordinary effects still ring a Bell only once per wave.

## Playable river crossing

**Silver.** Silver falls and can receive a hit at the end of a pip trace. It cannot start a trace or serve as a corner. A hit collects it and strikes the cell equally far from the opposite edge of the same row. Use the full grid width including gaps. A centre disc simply collects itself.

Tin and Silver can hit any element, clear pips or wildcards, hit directional obstacles, crack walls and arm numbered cards. Skip gaps, fixed hatches, blanks, trumps and the firing card. Two facing Silver discs reflect at each other once each. An armed card fires after the fall.

**Eight.** Fill a blank with eight pips, grow a Seven or use a dealt Eight under the existing rank supply rules. A suited Eight leaves a Seven of its suit in each ordinary blank it hits. Its reach is listed with the other numbered footprints above.

**Attraction.** Drag any numbered card, including a filled press, to the Lovers’ heart or drag from the heart to the card. Intervening pieces and fixed obstacles do not block selection. Highlight its first impact from the heart. Release at the opposite endpoint to spend the trump and one move. A drag back to its start, a missed target or cancellation spends nothing. Tapping the heart does nothing. Tapping a numbered card still fires it in place. Accessible activation selects the heart and then the card.

Vacate the source, move the card to the heart and fire it there before gravity. Keep its suit and rank. Remove both pieces in that first wave. No other stroke spends the Lovers. Resolve absorption, reflections, Tin, Rite, armed cards and falls as usual. Age survivors once. [Award and supply](trumps.md#the-lovers-in-the-element-campaign)

<a id="growth-assistance"></a>
**Growth assistance.** On December 30 the owner requested a chance to control Ink and Vines with numbered cards before a takeover. In version 119 check after growth when at least half the eligible hosts are covered or play is blocked. Prefer an exposed number that can hit the contaminant without a power. Otherwise use the [weighted recovery order](#refill-variety) on exposed incoming pips, retaining their suits. If no pip works, try a new blank or surplus incoming material under the same stock safeguards as ordinary recovery. Preserve clamps and required goal stock. Verify the hit through the actual action and its waves. Offer one response until the player hits the contaminant. If the player uses it and another pool grows, check again. A player who ignores it can lose. This applies to both contaminants, including deals without planned blanks. Gilding and Canals have no takeover.

**Takeover.** When growth leaves no independent action after assistance and ordinary recovery, cover all remaining eligible squares and fail the deal. Leave every Arcana uncovered. Name the contaminant in the failure dialog. A win takes precedence. Ink and Vines use the attempt seed so resuming reproduces their growth.

**Ink.** A stain covers an exposed card or element following the shared spread targets. Use the India ink treatment selected on December 29. Join stains into one deep indigo pool with a smooth irregular edge, sparse reflections and clear openings around protected pieces. The owner’s December 29 visual correction requires a visible gap around every uncovered piece throughout growth. Let small spatters land only in the white space between pieces. Where four stained squares meet, leave no hole. It blocks traces, shape edges, reserve placement and flight. End an open trace of two or more matching suit pips on the stain or hit it with an effect. The hit washes the square even when the underlying piece survives. Ink stays on the square through falls. At the start of a move, group side-connected stains into pools. After the last wave, each untouched pool spreads once to an unstained side neighbour if one is available. Skip water, companions and destinations. Recompute pools for the next move.

## Playable harbour road

**Lead.** Start each ingot, including each later arrival, at the top of an uninterrupted column leading to the bottom row. Match the delivery quota to opening plus pending ingots. Lead cannot join a trace or be shuffled. A hit swaps it with the surviving piece directly below if possible. An opening below already allows a fall. On reaching the bottom row it leaves immediately, earns one delivery and frees its space for refill.

**Foals.** The white and black foals share one goal. Start a [companion trace](#companion-goals) on either free foal and finish at either vacant harness beside the stationary chariot body. The first stays attached while the other moves. Both must be attached to complete the goal. The body and harnesses block ordinary paths. The stationary body is separate from the playable trump.

**Nine.** Fire along all four diagonals, reaching the first three cells in each direction. Apply normal numbered blast rules.

**Advance.** Spend one move and the Chariot to apply the element hit of Purification once to each exposed element, including Lead, both forms of Gold and every colour of Phosphorus. Apply the same reactions as Purification. Advance skips the matching suit clear and direct obstacle hits outside the elements. Skip Iron and covered squares. Under the December 29 owner decision, a tap without exposed elements still spends the Chariot and one move. [Award and supply](trumps.md#the-chariot-in-the-element-campaign)

## Playable Justice

**Gold.** Ingots fall intact. Any hit can break one. Unranked hits and ranks 2–4 yield two nuggets, 5–7 yield three and 8–10 yield four. Use the rank at firing, including any increase from Equalize. One nugget replaces the ingot. The rest replace the nearest surviving ordinary pips before gravity, by orthogonal distance then reading order. Resolve simultaneous ingots in reading order. Skip Ink, companion cells and earlier placements. If there is too little space, leave the ingot intact. Under the December 31 supply correction, a nugget created by a split is a conversion, including when it replaces a pip from an earlier wave. Preserve shapes created by the split. Holding the card previews the first wave’s placements.

Breaking Gold earns no credit. Nuggets fall and follow the usual traceable element rules, including mixed traces and board-wide shapes. A later blast, even in the same chain, can collect them. Each nugget counts once. Supply ingots in the opening and keep the quota within the yield of low ranks.

**Ten.** A Ten hits every playable square along its entire row and column. Gaps remain empty. Resolve blasts, chains and blanks as for the other numbered cards. From 186 a ten-pip fill or Grow on a Nine makes a Ten.

**Equalize.** Tap Justice to raise each free numbered card by one rank, keeping its suit. Cards trapped by vines stay unchanged. Stop at the deal’s rank limit. Single pips stay unchanged. The tap needs at least one card that can rise. Spend Justice and one move. Upgraded cards stay in place without firing. Resolve ordinary ageing, falls and Ink spread.

**Magpie.** Follow the [companion rules](#companion-goals), using only Coins. The bird can take diagonal steps as well as side steps. Collect each Coin on the route and stop on the last one or enter the nest. An adjacent nest accepts a direct step. A possible escape needs an uncovered route toward home and excludes landings with an immediate flight home.

The [early simulation](design-notes.md#justice-difficulty-trial) used borrowed layouts and a simplified player.

## Playable lighthouse

**Phosphorus.** Crystals fall with the board. The opening can use any form. Refills supply white crystals. A hit turns white to red, red to violet, violet to black and collects black for one credit. A surviving crystal keeps its form between moves. Trace at least two side-adjacent crystals of any colours. Each traced crystal takes one hit. Include crystals in mixed fire. Four Phosphorus corners of any colours hit every crystal on the board.

End a trace of at least two matching suit pips on a crystal to hit it. A direct blast, sweep, Advance or Purification also hits it. Count each crystal once per wave. A later blast checks the settled board again.

**Fragile Wings.** Start on the moth and follow the [companion rules](#companion-goals) to reach the lamp. After the first ordinary pip, each side step must change suit. Cups, Wands, Cups is legal. Two consecutive Cups stop the flight. The lamp accepts a direct step or the end of a flight. After landing, a new flight may start on any suit.

**Solitude.** Tap the lantern. Before anything falls, find every ordinary pip free of Ink with no pip of the same suit directly above, below or beside it. Numbered cards, wildcards and diagonals do not pair a pip. Clear all selected pips together for normal credit and spend the lantern and one move. If none qualify, keep both. [Award](trumps.md#the-hermit-in-the-element-campaign)

## Wheel of Fortune design

The playable clock tower follows the lighthouse. The [ranked Wheel](trumps.md) has its own design.

**Palm squirrel.** Follow the [companion rules](#companion-goals) to its nest. From the squirrel, trace one suit along a single row or column. Keep the same direction through the final step into the nest. Lift and spend another move to turn or change suits. An adjacent squirrel can step directly home. Ordinary card traces can still bend. After an escape, the opening trace towards the nest must also be straight. An earlier saved squirrel deal retains its original turns and move limit until restart.

**Antimony.** Tap a crystal for one move or hit it with an effect. It clears itself and fires straight up the screen, turning at Mirrors and stopping at the first solid barrier. A gap ends the shot. Other crystals in its path fire in the same wave. Numbered cards caught by the blast fire after the fall. Blanks and trumps survive. Antimony can end a suit trace but cannot join an element trace. Advance and Purification can trigger it.

**Revolution.** Choose clockwise or counterclockwise to spend the Wheel and one move. Dismissing the choice costs nothing. Rotate the entire board a quarter turn, including gaps, fixed obstacles, companions and their destinations. Rectangular boards exchange width and height. Keep the new orientation for the rest of the deal, including after a save. Resolve gravity towards the screen bottom and refill from the top. Lead exits below. Sliders, numbered effects, powers and Antimony keep their screen directions.

### Directional obstacles

[Shields](campaign.md#playable-popess-schedule) and [Cogwheels](campaign.md#playable-hermit-schedule) fall as single pieces and keep their facing during a fall. The Shield’s handle and the Cogwheel’s missing tooth mark their vulnerable sides. A hit needs a source directly in line with the opening. Side, diagonal and directionless hits are absorbed.

**Shields.** A hit on the reinforced face stops there. A hit from behind breaks the shield. Its handle always faces the same screen direction, including after Revolution.

**[Mirrors](campaign.md#playable-justice-schedule).** A Mirror falls with its facing intact. To break it, trace at least two matching suit pips and end the open trace on the adjacent glass. A Mirror cannot start a trace, sit between pieces or form a corner.

Only the blue glass reflects. The brass back and narrow ends absorb a blast. Neither hit breaks the Mirror. When the glass faces the upper left, a shot from the left goes up and one from above turns left. A diagonal blast that hits the glass squarely returns along its own path.

Each reflected ray starts its usual range at the glass, so even a Two reaches one more cell. Numbered blasts, the Popess’s sweep, Tin and Antimony can bounce between aligned Mirrors. Silver reflects when its opposite cell presents the glass. Check the face independently at each bounce. Only the resulting hits earn ordinary credit. A chain has no objective or bonus of its own. A reflected shot strikes a Shield or Cogwheel from its final direction. Stop a ray that returns to its source or repeats a Mirror and incoming direction.

All waves use the same angle. After the last cascade of each paid move, rotate each surviving Mirror 90° clockwise. A preview, cancelled gesture or reserve placement leaves the angle unchanged.

**Cogwheels.** A hit clears a cogwheel only if it enters through the missing tooth. The other teeth absorb the hit. After every paid move, turn the opening of each surviving cogwheel 90° clockwise once, after the last cascade. All waves of a chain see the same opening. Reserve placement and cancelled gestures leave it alone.

Revolution moves each obstacle to its new square. Only Mirrors and Cogwheels turn with the board. Each uncovered survivor of those two types then takes its usual clockwise quarter turn. A Shield keeps its facing. Its goal icon always stands upright, independent of the board facing.

## Strength design

**Lion.** Jump exactly three or four squares along one row or column. Count the landing square and exclude the starting square. The two or three cards in between can be of any suit. The jump leaves them untouched. Enter the den only by landing exactly on it. No short steps, turns or diagonal jumps.

By the December 30 owner correction, the lion cannot land on obstacles. Stone, either stage of Iron, Bells, Shields, Mirrors, Cogwheels, elastic ends, gaps and covered squares block the jump. Trigger the eligible landing piece once and clear it completely, even if it would normally survive. A pip scores, a numbered card fires, Tin strikes its row and column, and a grain of Salt is collected in any stage. A trump uses its usual choices. Keep any required input in the same move. A piece with no effect simply clears. Reserve the landing square for the lion before gravity. Apply the complete clear only to the landing target. Blasts and cascades follow their usual rules and can hit cards the lion jumped over.

From A4 the lion can jump right to D4 or E4. With a Five at D4 and the den at E4, jumping four squares goes straight home and leaves the Five alone. Jumping three fires the Five and leaves the lion too close to enter. With an open row it can jump back to A4, then four squares to E4.

Highlight legal landings when the player touches the lion. For an [escape](#companion-goals), require a legal jump towards the den and exclude any square from which the lion can jump straight home. Check both the opening and possible escape routes for reachable takeoff squares.

**Zinc.** Whenever the board settles, two or more Zinc pieces in the same row or column automatically arc from the first Zinc to the last. Consume all Zinc on that span and hit every eligible piece between the endpoints. The arc stops at both ends. A triggered effect can still reach beyond them.

Check the opening and every settled fall and refill, including those within a cascade. Read all qualifying rows and columns before removing any pieces. Resolve their spans together under the one-hit-per-wave rule. A Zinc at a crossing conducts along both axes. Arm numbered cards in the usual order and let them fire from their landing cells. Check again after the fall. Arcs cost no extra move. Limit new Zinc to one board’s worth per move so an unusually dense refill cannot cause an endless series of discharges.

For example, Zinc at B4, D4 and F4 arcs across B4–F4 once. A4 and G4 are outside the arc. With another Zinc at D6, D4–D6 arcs in the same wave.

### Elastic bands

**Owner correction, December 30, version 115.** Start at any exposed end and trace to another exposed end along side-adjacent cards of any suit, including blanks, numbered cards, wild cards and trumps. On the same row or column, go straight. Otherwise turn once at either shared corner, always toward the destination. Elements, obstacles, covered squares, gaps, fences and intervening ends block the route. Show the band along the trace. Backtracking undoes steps. An incomplete trace costs nothing.

**Contraction.** Release on the second end to spend one move. Both ends follow the exact trace inward, meeting on the middle square or at the edge between the two middle squares. Resolve the traced squares once in one wave before gravity. Clear pips and arm numbered cards as usual. Secondary effects may reach beyond the trace. Hits alone never release a band. Credit one pair and remove both ends. Unused ends fall with their lanes and can connect from their new positions. There are no assigned partners. The goal counts all opening pairs.

**Historical replay.** Through version 114 the ends stayed anchored and free turns and detours were allowed. Through version 90 each end scored separately.

### Whirlwind

Tap Strength to spend the trump and one move. The sword pivots on its own square and sweeps through 360°. Hold to preview the affected squares. Centre a 5 × 5 area on the sword and leave out the four corners. The sword occupies the centre, leaving up to 20 targets. Ignore gaps and squares beyond the board.

Resolve the sweep as one wave before the fall. Clear ordinary pips of every suit, apply one normal hit to each element and breakable obstacle, and arm numbered cards for the usual chain. The sword has no suit. Blanks, other trumps, companions and fixed terrain stay in place during the sweep. With reduced motion, show the same area and resolve it immediately. [Award and practice](campaign.md#playable-strength-schedule)

## The core in one page

The following section describes the proposed ranked design. The playable campaign uses the chapter rules above.

1. **Cards have a suit and a rank.** Wands, Cups, Swords and Coins, from Ace upward.
2. **Rank up between neighbors.** Tap a card and then an orthogonal neighbor of the same suit to move its pips into the second card.
3. **Collected pips set jump distance.** A trace gathers pips as it goes, up to the rank limit for reach.
4. **Draw into a target to fill it.** Pip targets count every pip in the chain. Suit requests check the last card, then show the next suit. Releasing a legal trace clears its cards.
5. **Shapes clear.** Squares and rectangles clear their area. Use one suit or one of each suit at their four corners. Diamonds need one suit at all four tips and clear that suit across the board. Any ranks work. Shapes score nothing.
6. **Trumps are wild and fire when cleared.** The Fool leaves four canes. Trace through one to sweep a row or column and feed the matching markers it crosses.

Shapes and trace clears rearrange the board. Deliveries advance the targets. These rules hold from the level that teaches them to the end of the game.

## Cards

- **Suit.** Wands, Cups, Swords and Coins.
- **Rank.** An Ace is worth one. A card shows as many emblems as its rank.
- **Rank limit.** A card holds at most the chapter's limit.

| Chapters | Limit | Status |
|---|---|---|
| The Fool · 001–024 | Four | Adopted |
| I · The Magician onward · from 025 | Five | Adopted |
| Later raises, up to Ten | Each raise opens an act. Seven from 171 and Ten from 311 are the draft. | Proposed, subject to a thumb-size reading test |

Raising the limit changes a number in a known rule, so it uses no debut slot. Ranks above the limit are never dealt or made.

- **Rank mix.** Each level's supply states the ranks it deals as well as its suits. The mix is the main difficulty dial. [Choosing a rank mix](#choosing-a-rank-mix)

## Strokes

A move is a rank-up or a stroke. A stroke is a trace or a shape. Each committed action spends one move. The first segment sets the gesture's direction type. Row and column strokes accept horizontal and vertical segments. Diamonds accept diagonal segments. Backtrack to the start to switch direction type.

### Rank up

Tap an ordinary card, then an orthogonally adjacent card of the same suit that is below the rank limit. The second card takes the first card’s pips up to the limit. The first card empties or keeps any excess pips. A pair of Twos with a limit of Three leaves an Ace in the first cell and a Three in the second. Rank-up spends one move and can advance a moving target. To rank up using the keyboard, mark the pair with Space and press R.

### Trace

- **Path.** Join cards of one suit along rows and columns. The path can turn and visits each cell once. Every trace needs at least two cards, including a trace into a target.
- **Jump.** A step goes in a straight line to the next matching card or target within the pips collected so far, up to the rank limit. An Ace reaches the next cell, a Two skips one, a Three skips two and a Four skips three. Ace → Ace collects two pips, so its next step can skip one. A jump can pass over water, cards it cannot join, targets displaying a different suit, and completed suit requests. Walls, joinable cards, and targets displaying the suit of the last ordinary card stop the jump. Before the trace has a suit, any target stops it.
- **Pivot.** From its debut, a step can also join two cards of the same rank and different suits. The last ordinary card sets the trace’s final suit.
- **Drawing.** Dragging across the skipped cells makes the same jump. Slide back to shorten the path, or return to its start to choose again. Release commits. On the keyboard, use the arrow keys to move, Space to mark, Enter to commit and Escape to cancel.
- **Total.** Add the ranks of the ordinary cards. Trumps add nothing.

**Delivering.** End the path on a target. Go straight through the last card into the target. The collected pips set the final jump and the last ordinary card sets the suit. Match any printed direction. A pip target counts the whole chain, including pips before a pivot, and its count can exceed the rank limit. A suit request advances by one when the last card before the target is an ordinary card of the displayed suit. The delivery clears every traced card. If the target refuses the delivery, the trace spends nothing.

Releasing a legal trace away from a target clears the traced cards. While drawing, show the path with an unbroken arc across water. When a delivery locks on, point an arrow at the target’s current cell and show the projected progress and cells its power would change.

### Squares and rectangles

A square is a rectangle with equal sides. Both follow the same rules.

- **Outline.** Close four straight sides along rows and columns. Start at a corner or along a side, in either direction. The guide and any recognised outline follow the straight perimeter as you draw, including across cards that a trace could jump over. Close the outline before releasing to commit it.
- **Corners.** Use one suit at all four corners or one of each suit. Ranks may match, vary or repeat under either suit pattern. A target is never a corner. A trump matches anything, and at least two corners hold ordinary cards.
- **Sides** can pass over any card, target or trump. Water and walls must stay off the outline and may lie inside it. The preview breaks at an obstacle on a blocked outline.
- **Clear.** Every card inside and along the outline clears. Shapes score nothing and fire no target powers.

### Diamonds

- **Outline.** Four equal diagonal sides with tips the same distance from one centre. The smallest spans two cell steps. The sides stay on playable cells and can enclose water.
- **Tips.** All four tips must have the same suit. They can be any rank. A target is never a tip.
- **Clear.** Every card of the tips’ suit clears at every rank, inside and outside the outline. Cards of other suits stay in place until gravity and refill. Diamonds score nothing.

### Invalid strokes

A gesture that forms no legal stroke spends nothing and changes nothing.

## Targets

- **Fixed targets** are board objects with a name, an artwork, a suit and a goal. Wands light lamps and markers, Cups fill inlets and basins, Swords cut cords, Coins load pans and ring bells.
- **Pips.** Most targets have a goal in pips. A delivery fills as many pips as the entire chain contains. Goals are multiples of five, up to 50.
- **Requests.** Some fixed targets ask for an ordered sequence of suits. They show the current suit and the number of deliveries made. A hit replaces the suit symbol with the next one in the sequence. When the sequence is complete, the symbol leaves the target cell and its final suit stays in the board’s status rail.
- **Count.** Show progress over the goal, such as 12/35. The level clears when every goal is met. Filled pips stay filled, except on fading targets.

### Target powers

From their debut, each delivery acts once on the cards in the eight cells around the target. The power fires after the trace clears and before the fall. Fixed objects, water and empty cells are skipped.

| Target | Power | Effect on the cards around it |
|---|---|---|
| Wands | Kindle | Rise one rank, up to the limit |
| Cups | Flow | Move one step clockwise around it |
| Swords | Cut | Clear |
| Coins | Weigh | Take the rank of the delivered card |

### Moving targets

A moving target takes cards at its current cell, and its power acts there. After refill it wanders to an available orthogonally adjacent cell in its authored area. Land markers trade places with the card there. It prefers unvisited cells, then the least recently visited. Authored order settles ties and can guide the opening lesson. Clears, rank-ups and missed deliveries advance it too. It waits if every neighboring berth in its area is occupied by another marker. A gate can keep a marker in its berth and prevent collection until its fixed target is filled. Completing the deal holds each marker where it is.

A skiff sails between authored water berths. Aim from shore at the cell it occupies. Empty berths act as ordinary water. The canal stays clear of cards and blocks rectangle and diamond outlines.

## Trumps

These rules describe the separate ranked design. For the playable campaign see [Arcana reserve](#arcana-reserve).

A trump is a Major Arcana card on the board. It has no suit and no rank.

- **Earning.** Each trump is earned on a set level. That level puts it on the opening board, and the first clear adds it to the album permanently.
- **Dropping.** On later levels an owned trump can arrive in the supply like any card. Each level states which trumps it deals and how often. A trump never arrives before the level that awards it.
- **Wild.** A trump joins a trace of any suit, at any point on the path, and matches any corner or tip. A trace needs at least one ordinary card, which sets its suit.
- **Firing.** A trump fires whenever a stroke clears it: on the path, at a corner, or anywhere inside or along a shape. Inside or along a diamond counts as cleared.
- **No aim and no second input.** A power reads the trump's cell, the stroke's mark and the board, so it works the same from a trace or a shape.
- **What it sees.** A power acts on the cards still on the board after the stroke’s clear, before they fall. A trump covered by a large shape may find its neighbours already gone, so where it fires matters.
- **Chains.** Resolve powers in the order they are triggered, before gravity and refill. Start with powers used by the trace in path order, then powers cleared by the opening effect in board order. Powers cleared during a sweep join the end of the queue. Continue until the queue is empty. A piece fires at most once in a stroke.
- **Order.** Fire along the path for a trace, and from the top-left cell row by row for a shape.
- **Lasting powers** count paid strokes after the one that fired them. Show the count.
- **Falling.** Trumps fall and are displaced like any card.

### The Fool and canes

The Fool can bridge suits in a trace or stand in for a missing corner or tip. Suit traces use the last ordinary card’s suit and count only ordinary pips.

When consumed by a trace, shape, or another power, the Fool replaces four distinct playable cells with canes. The deal seeds the choice with the level’s number and paid move number, so the preview and commit agree. It uses occupied ordinary cells first and fills vacancies if needed.

A cane joins a trace or a delivery without adding pips. It sweeps the row or column of the segment into it. A cane that starts the trace uses the outgoing segment. A sweep clears the full line across gaps and hits any power on that line. Each cane hit by a sweep queues a perpendicular sweep. A cane consumed by a shape leaves with the shape. A cane created earlier in the same resolution can join the queue if a later sweep reaches it.

After the trace and marker effect, each sweep feeds open pip markers on its row or column with pips from matching ordinary cards that it clears. A moving marker uses the cell it occupies when the stroke lands. Where sweeps cross, a card counts only for the sweep that clears it first. Suit requests advance through aimed deliveries. The preview marks swept cells and Fool replacements. Each replacement cane flies from the Fool to its cell. A fired cane sends a ray along its line, clearing cards as it reaches them. Collected pips fly to their markers before the fall.

[All 22 powers](trumps.md)

## Turn order

1. Clear the stroke’s cards or resolve the adjacent rank-up.
2. Deliver the card and fill pips or a request.
3. Fire the target's power.
4. Fire trumps in order.
5. If every goal is met, the level clears.
6. Fade missed targets and resolve spills, on boards that use them.
7. Settle and refill.
8. Step moving targets.
9. Shorten lasting powers. Check the move limit.

A level can clear on its last move.

## Gravity and supply

- **Fall.** Each column settles downward. Cards keep their order and pass fixed targets and water. New cards enter at the top.
- **Authored arrivals** supply exact cards for guided strokes.
- **Measured ribbons** give each column its own repeating sequence.
- **Guided supply** draws several candidate refills from seeded suit and rank weights and keeps the best-scoring one. Its scoring favours playable pairs and shapes. In ranked levels it also favours legal deliveries using two or three cards into unfinished fixed targets. It checks the target's next requested rank and approach direction, gives extra weight to two-card traces, and rewards distinct directions into a target. When scoring ranked refills, it favours boards that offer a different move after a shape or delivery. It gives other approaches more weight when the player repeatedly delivers into a target from the same direction. Author the supply weights per level and check that matching clusters and the ranks dealt stay near the intended rates.
- **Element campaign.** Use the [random adaptive supply](#refill-variety) for playable deals, including The Drawbridge. The ranked supply options here do not govern those deals.
- **Rarer diamonds.** A level can limit the diamonds its guided refill deals. It adjusts each candidate's arrivals within the level's supply to break ready diamonds above the limit and sets of three tips of the same suit, then scores the adjusted board. It never changes cards already on the board.
- **Always playable.** If a refill would leave no legal stroke, adjust an arrival within the level's supply.
- **Deterministic replay.** The same rules, seed, initial state and choices reproduce the same refill.
- **Fixed levels.** Entry, replay and retry use the same board and supply. A different layout is a different level.

### Choosing a rank mix

Calculated chances under the previous corner rule, for independently drawn cards, four equal suits and an open 6 × 6 board with 225 rectangle outlines. The all-different requirement reduces legal shapes. Trumps and grouped cards change these counts during play.

| Ranks dealt, in % | Limit | Legal shapes, average | Pairs that free a cell | Pairs that change nothing or only swap |
|---|---|---:|---:|---:|
| Ace 70 · Two 20 · Three 10 | Three | 57 | 77% | 19% |
| Ace 60 · Two 25 · Three 15 | Three | 33 | 66% | 28% |
| Ace 50 · Two 30 · Three 20 | Three | 20 | 55% | 36% |
| Equal Ace to Three | Three | 12 | 33% | 56% |
| 35 · 25 · 20 · 10 · 10 | Five | 8 | 67% | 19% |
| Equal Ace to Five | Five | 5 | 40% | 36% |

Open 001–003 with Aces and use Aces for their guided arrivals, so their lessons make higher cards through adjacent rank-ups. Keep 001's refill all-Ace. From 002, use mixed ranks in free-play refills so an outline can change after it clears. Keep suits close to even: opening boards before this revision matched 34% of neighbours, against 25% for four even suits.

## Board size

Every playable campaign board has five to eight columns and five to eight rows, following the 28 December 2026 playtest correction. Historical saves retain their original dimensions. Count the full rectangular grid, including water and blocked cells. A stone and its strength occupy one cell.

## Water and obstacles

In the ranked campaign, water is on boards from 002. A water cell blocks traces and outlines. A shape can enclose it, and cards fall past it. It is the only obstacle before the Magician. [Board silhouette](product-requirements.md#board-obstacles)

**Stone obstacles in the element campaign.** A standing wall blocks its entire cell. The level sets the number of pale mortar studs on each section. Per the January 1 owner decision, every Stone deal uses one, two and three studs in as even a mix as possible across opening and queued walls. Each hit cracks exactly one stud, regardless of source or strength. Overlapping effects in one wave hit each wall once. Separate waves in a chain can each crack a stud. The intact studs show how many more hits the wall needs. Draw cracks against the starting strength of the wall that actually arrived, even when it occupies a previous wall’s cell. Purification alone leaves walls intact. When the last stud splits, the masonry breaks apart and disappears. Pieces fall into the opened cell during the usual refill. The wall objective shows the number of walls still to crumble and drops by one for each broken wall.

## Flowers

**Owner correction, December 30, version 112.** Each Flower occupies its own square and falls into empty space below it (`✿` in the catalog). There is no card or element behind it. End a trace of at least two matching pips directly on a Flower or strike it with an effect, including a later wave. Passing beside it does nothing. On its first hit it blossoms, releases three seeds and disappears. Count one Flower and refill the square normally. A miss leaves the flowers alone. This replaces version 111’s covers and growth on misses.

Unlike a [Bell](#the-bell), a Flower has no remaining hit stages. Its seeds prefer obstacles even when a numbered card would score more.

**Seed hits.** Use the deal seed to pick random targets in the current wave. Choose hittable obstacles first, then exposed elements for unfinished goals, then pips and other hittable cards. Respect directional openings and ordinary hit effects. A seed can arm a numbered card. A band still needs a trace between its ends. Resolve impacts before the fall, without spending another move.

Choose distinct targets except when a piece can advance through several stages. Give such a piece 25% extra selection weight within its group and allow up to two seeds from one blossom to strike it. Apply both transitions, counting only the usual scoring units. Use the [combined Echo allowance](#the-bell) for two hits on a Bell. Consecutive-move rules still apply. Two seeds cannot unroll a closed Scroll in a single move.

## Later board rules

Each uses its own debut slot. [Schedule](campaign.md#schedule)

| Rule | What it does | Status |
|---|---|---|
| **Blank stones** | Cards with no suit or rank. They fall, block traces and can't be a corner. A shape's outline can pass over one. They clear only inside or along a square or rectangle. | Adopted |
| **Pivot traces** | A trace can step between cards of the same rank and different suits. | Adopted |
| **Directional targets** | Accept only a last step along the printed arrow. | Adopted |
| **Stone walls** | Fixed cells that block traces and outlines, like water. | Adopted |
| **Fading targets** | Lose the printed pips after a paid stroke that gives them nothing, down to none. | Adopted |
| **Simultaneous fills** | Two targets must finish within two strokes of each other. One that waits longer spills back by one. | Proposed |
| **Tree trunks · broken flooring** | Blocked cells with their own silhouettes. | Proposed |
| **Stone shelves** | Stop cards falling across a horizontal edge. | Proposed |
| **Iron railings** | Block the edge between two playable cells. Both cells still hold cards. | Proposed |
| **Thorns** | Block a cell until a Sword trace ends on them. | Proposed |
| **Gates** | Hold a moving target until a named target is filled or cut. | Adopted |
| **Competing berths** | Several moving targets share route cells. | Adopted |
| **Elemental dignities** | A trace that delivers nothing and whose last segment points at a card of another suit changes that card's rank. Friendly suits raise it by one: Wands with Swords, Cups with Coins. Contrary suits lower it by one, and an Ace becomes a blank stone: Wands with Cups, Swords with Coins. Other pairs do nothing. | Adopted |
| **Court cards** | Page, Knight, Queen and King of each suit. Four of one court rank share a rank for corners. Each rank has one behaviour. | Adopted in outline, details below |

**Court cards.** The Page can't be traced. It falls and gives its suit's nearest adjacent target one progress where it lands. The Knight steps one cell along its facing after each paid stroke, trading places with a card. The Queen stays when a stroke clears her. The King makes a trace that includes him aim in his facing. Settle each rank's value in a total before its debut.

**Reserve ideas** without a slot: sealed chambers, spreading water or rubble, rising and falling runs, loose relics, and the chapter rules listed in the [chapter sheets](campaign.md#chapter-sheets). Each needs approval and a slot.

## Moves, lives and progress

- **Attempt.** Every level has a move limit. A committed stroke is final. There is no Undo.
- **Stars.** The campaign uses [moves remaining](#playable-fool-prologue). One star is enough to advance.
- **Save compatibility.** The December 29 owner decision applies until app release 1.0, independently of the catalog version. There is no requirement to migrate incompatible saves during development. Whenever the board format or a gameplay change breaks compatibility, reset the entire run and start the bundled campaign at 001. Revisit the compatibility policy for release 1.0. Advance `PuzzleCatalog.boardVersion` for each such change. Keep it stable for compatible updates. Before restoring progress, check the saved campaign version even between deals. A missing or different version, or an incompatible active checkpoint, clears the deal, unlocks, ratings, rewards, guide, reserve and pace and restores five lives. Keep personal settings and playthrough logs. Record the current version after clearing so subsequent launches resume normally. On December 31 the owner prohibited retaining old deals in tests. Use the live writer and current rules. Check incompatibility by changing the version field on a fresh checkpoint. Use old playthrough logs for [recorded behaviour](playthrough-diagnostics.md) only. Never rebuild previous boards or simulate alternatives for old runs.
- **Version 122.** The December 31 owner decision combines the quantity and supply revision with version 121’s inert covered pieces and crystallised Salt lesson. Reset incompatible saves to 001, including between deals. Keep settings and playthrough logs. Use current deals and the current writer for tests.
- **Version 121.** Covered pieces no longer participate in matching sweeps. The opening and goals of 019 also changed. Reset incompatible runs to 001, including between deals. Retain settings and playthrough logs.
- **Resuming a deal.** The game reopens on Home. Play resumes the unfinished board after the last accepted move or reserve placement. Closing the app costs no life. Hearts continue to recover while away. Confirming departure, finishing the deal or resetting levels clears the saved board.
- **Lives.** The campaign shares five. Failing a level, or confirming departure from an unfinished one, spends one. Each returns after 20 minutes on its own timer, with the app closed too. Playing and retrying need a life.
- **Retry** appears after a failure. Start a fresh attempt with the authored opening, reset progress and a new refill seed.
- **Campaign.** Clear a level to open the next. Cleared levels stay replayable. Play locked levels bypasses only the entry check. A win ahead of the campaign saves the best stars and earns that level’s rewards once. Skipped levels stay uncleared. The Path remembers the first gap and advances past previously cleared levels when the gap closes. Each playable Arcana has ten fragments. Award one on the first clear of the chapter opener and the last on the level immediately before the [power unlock](trumps.md). Each trump debuts with five levels remaining in its chapter. Draw eight intermediate levels without replacement and keep the assignments fixed for every player. Each eligible first clear yields exactly one piece. Count saved clears, including out-of-order wins, once each. The power unlock stays tied to its scheduled level even when earlier pieces were skipped. Reset Levels resets campaign and help progress and refills every life.

## Build status

The [campaign](../assets/puzzles/elements.json) runs from the Fool through Strength, levels 001–260. See the [playable schedules](campaign.md#schedule) for introductions and the [chapter notes](levels/README.md) for replay evidence.
