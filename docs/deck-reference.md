# Deck reference

This is an authoring inventory for all 78 cards in each tradition. The motif columns identify the parts of the card that can carry a game rule, such as a tool, vessel, creature, structural feature, repeated shape, or spatial relationship. The level uses are design proposals. Use Major Arcana motifs in their campaign chapters or later reprises. Draw on the numbered and court cards for Minor Arcana levels and encounters. A trump takes its power from [Trumps](trumps.md); these motifs supply places, targets and scenes. These are candidates for future deals and do not assign level numbers or require a separate mechanic for every card.

Use a fixed fixture for an addressable source, receiver, store, gate, switch or support. Give moving creatures and figures a cell or marked route that a fixture can affect. Shape and spacing can supply the level layout or its win condition. For each selected motif, specify the initiating stroke, the visible state change and the decision it creates. Reuse the [existing rules and turn order](mechanics.md). A motif that needs a new rule needs approval and a [schedule](campaign.md#schedule) slot.

## Deck type

The game uses Marseille names and numbering in every language. The Rider–Waite–Smith column is an authoring reference.

| Tarot de Marseille (in game) | Rider–Waite–Smith |
|---|---|
| The Fool (unnumbered) | 0 · The Fool |
| II · The Popess | II · The High Priestess |
| V · The Pope | V · The Hierophant |
| VI · The Lover | VI · The Lovers |
| VIII · Justice | VIII · Strength |
| XI · Strength | XI · Justice |
| XIII (untitled) | XIII · Death |
| XVI · The House of God | XVI · The Tower |

## Engraved deck

The [manifest](../assets/decks/engraved/manifest.json) lists 22 Major Arcana, 16 courts and 40 numbered cards. Each illustration uses coloured engraved lines on ivory paper. Stage the playable Arcana as [Marseille scenes](#marseille--major-arcana). Keep the Path characters’ features, colours and identifying objects. Frame each figure far enough back to show its pose, companions and principal symbols together. The numbered cards repeat one engraved suit symbol exactly as many times as the rank. Courts and numbered cards remain available for future use.

The shared 70 × 120 face adds a double rule, gold foliage and fixed numeral and localized title bands. A star marks the unnumbered Fool. XIII keeps its empty title band in Marseille.

Use the [artwork workflow](artwork.md#engrave-the-card) to translate the historical motifs into the current game. Keep these choices when revising the playable cards.

- **I · The Magician** raises a baton in one hand and holds a coin in the other. Set the three-legged table low enough to see her waist and hips above it and her boots below. Keep the pale orb from her chapter on the table beside the cup, dice, blade and coins.
- **V · The Pope** raises two fingers in blessing between two kneeling attendants. His staff has three crossbars. Keep the bell as his link to the foundry.
- **VI · The Lover** shows only the boatbuilder and ferryman dancing as in [their chapter finale](../assets/art/chapters/160.webp). Keep their joined hands and the small sun above them. Omit the third person, cherub, bow and arrow.
- **VII · The Chariot** shows the Charioteer under a canopy, with a winged star between the equally prominent ivory and charcoal foals.
- **VIII · Justice** sits facing forward with level pans and an upright sword. The [painted scenes](product-requirements.md#one-scene-one-puzzle-state) keep the sword sheathed.
- **X · Wheel of Fortune** seats the clockmaker above a six-spoked wheel. Keep her winding key, the two animal riders and the crank attached to the central axle.
- **XI · Strength** shows the [lion keeper](artwork.md#character-references) gently holding the seated lion’s open jaws. Keep his hair tied high, his head bare and the shell visible. Use deep raspberry as the single chapter ink, leaving ivory paper open for the white mane. Reserve the sword for the board.

## Deck artwork references

The retired deck collections are available in Git at revision `d490264` under `assets/decks/`. Look up the same illustration filename in `scenic-marseille/illustrations/` for the older composition. The abstract Rider–Waite–Smith reference faces are in `rider-waite-smith-abstract/` there. The [Major Arcana test fixture](../test/fixtures/rider-waite-smith.json) retains the scenic edition’s titles and numerals.

The original Portuguese sheet is the source for the Marseille Major Arcana. It is stored as `deck/reference/tarot.png` in `Arcana-Code-and-Prototype.zip` in Downloads.

## Marseille tarot · reference and use

Use Jean Dodal's Lyon pack, dated 1701–1715 by the BnF, as this inventory's historical reference. Details vary among Marseille prints. The game uses its own Marseille-based artwork for the [engraved deck](#engraved-deck). Read the numbered cards through their suit emblems, quantities, divisions and ornament. For example, crossed batons can suggest routes and curved swords can suggest boundaries. The board arrangements below are adaptations of the pip patterns. [BnF catalogue record](https://catalogue.bnf.fr/ark:/12148/cb40918567t) · [Original card scans held by the BnF](https://commons.wikimedia.org/wiki/Category:Jeu_de_tarot_de_Marseille_destin%C3%A9_%C3%A0_l%27exportation_-_jeu_de_cartes,_estampe_-_btv1b10537343h)

The English card titles use Popess for *La Papesse*, Pope for *Le Pape*, Lover for *L’Amoureux* and the literal House of God for *La Maison Dieu*. Card XIII has no title. [French titles and English translations in the Conver–Ben-Dov booklet](https://cbdtarot.com/dload/cbdlwb.pdf#page=5)

### Marseille · Major Arcana

| Card | Usable motifs | Candidate for future levels |
|---|---|---|
| Fool · unnumbered | Traveller, walking staff, shoulder bundle, animal at his heels | Use two fixed trail markers to guide the traveller and pack animal past the gap. One shape with a free corner can light both. |
| I · Magician | Worktable, raised baton, vessels, counters and small implements, table legs | A workbench accepts tools from distinct lanes and changes the suit of the next piece that lands on its stamp. Clear a table support to bring a stored tool into reach. |
| II · Popess | Open book, facing pages, veil or drapery, seat and headdress | Make paired page panels that expose one suit or gate at a time. A seal holds one leaf in place while its partner turns. |
| III · Empress | Eagle shield, sceptre, crown, throne | Put a sceptre-shaped feed post beside a seed plot. The shield protects a grown piece while the player clears its neighbours. |
| IV · Emperor | Throne, sceptre, eagle shield, crossed legs and solid seat | Build a shelf on supports. Its shield arrests a falling piece, and the space below it becomes a measured chamber. |
| V · Pope | Crozier, raised blessing hand, two attendants, tiered headpiece | Use a crozier-shaped signal post to route two actions to the attendants in order. An inscribed bell can report the accepted sequence. |
| VI · Lover | Three figures, blindfolded winged archer, bow and arrow | Aim at one of two paired latches. Both must receive their marked actions within the same stroke window. Use the arrow to mark which latch the stroke reaches. |
| VII · Chariot | Wheeled car, two horses, canopy and its posts, shield on the car | Put cargo on a cart whose two approaches meet at a switch. A canopy post can narrow a lane. Clear a wheel stop before releasing the cart. |
| VIII · Justice | Balance beam and pans, sword, winged seated judge | Load the two pans to a stated balance. The beam tilts a runner's rail. The sword can release a stop when the right pan is level. |
| IX · Hermit | Lamp or lantern, staff, cloak and solitary figure | Put the lantern on a fixed light post. A screen stops its beam. Shift the staff-shaped support to open a sightline while leaving shade on a second cell. |
| X · Wheel of Fortune | Wheel, rim, axle, support frame and riders at different positions | Rotate a printed rim one step per paid stroke. The axle can hold the inner area steady. Meet a rider or a socket at the right phase. |
| XI · Strength | Figure's hands and the lion's open jaws, broad hat | Give the lion a visible patrol and a gate whose access depends on its pose. Hold its current pose for a delivery through the gate. |
| XII · Hanged Man | Suspended figure, ankle tether, crossbar, two supports, bent free leg | Set a hanging weight across an upward shaft and a downward lane. Cutting its tether releases it. Temporarily reversing a column lets the other load reach a ceiling socket. |
| XIII · Untitled | Skeleton, scythe, dark ground and scattered heads or limbs | Use scythe-shaped clearing lanes and stubble squares. Clear a marked crop for its support effect and let the stubble supply a known replacement. |
| XIV · Temperance | Winged figure, two vessels, stream between them, high and low positions | Pour between basins with distinct capacities. An overflow channel connects them. The decision is how much to transfer while keeping both within their marks. |
| XV · Devil | Winged figure, face on the torso, pedestal, raised implement, two tethered figures, cords | Tie two loose loads to a post so one can hold the other above a socket. The second face can show the shared load. Cut the tether once both loads have safe destinations. |
| XVI · House of God | Masonry, openings, displaced crown, upward burst, falling figures, scattered drops | Separate a removable keystone from the foundation. Once it clears, the crown and rubble fall into marked cells and open a route. |
| XVII · Star | Large star and smaller stars, two ewers, water and bank, vegetation and bird | Divide one pour between a stream channel and a seed bed. A star marker records a completed branch. A bird can carry a relic between two fixed perches. |
| XVIII · Moon | Frontal moon, rays and drops, two towers, two canids, pool and crustacean | Use two light sockets to control guarded banks. A Cup action lures the crustacean from the pool toward a marked exit. Use reflected light to affect the far tower. |
| XIX · Sun | Sun and rays, two figures, low wall and falling drops | Let the wall cast a grid shadow. Open a window to charge one yard while protecting a seedling or freeing the route between the two figures. |
| XX · Judgement | Cloud-borne angel, trumpet, banner, rising figure, tomb and witnesses | A trumpet post recalls a suit on a memorial cell. Choose when to repeat a stroke so the restored pieces open the tomb and finish the sequence. |
| XXI · World | Wreath, central figure and baton, human or angel, eagle, bull and lion at the corners | Use the wreath as a visible seam between edges. Give its four landmarks distinct suit goals, then complete a route across the linked edges. |

### Marseille · Wands

The cut baton, crossing diagonals and the spaces between them inform spark sources, supports and route junctions.

| Card | Usable motifs | Candidate for future levels |
|---|---|---|
| Ace | Single heavy baton, grip and branch stubs | Mark the top cell of a Wand ribbon with an Ace. The player clears a column to draw its next piece and form the first spark. |
| Two | Two crossing batons, central junction | Use an X-shaped switch that sends the spark along one of two marked routes. |
| Three | Crossed pair and central baton | Add a straight branch through a switch. Keep one clear route for the lamp while opening the other. |
| Four | Even crossed frame, enclosed centre | Four posts define a bay. A trace can clear its supports to drop a useful piece into the centre. |
| Five | Crossed framework around a central baton | Give the central post the last stop on a five-unit relay. Feed it after the side branches are ready. |
| Six | Repeated diagonal bars and crossings | Fit two banks of three contacts into a shared rack. Use one trace to prepare the second bank's alignment. |
| Seven | Dense crossed frame with a central axis | Reach a central relay through a rack of supports. The first clear changes which side can aim in. |
| Eight | Dense lattice and remaining gaps | Arrange two four-post banks. Choose which side of the lattice to open so a long spark keeps a clear lane. |
| Nine | Layered bars and central axis | Place a braced long relay with one usable approach at a time. Clear the correct brace to keep a second spark available. |
| Ten | Full intersecting array | Use the whole rack as a measured supply puzzle. Sequence clears so the final fall joins the last two Wand groups. |
| Page | Standing attendant, carried baton, direction of pose | A falling Page ignites the beacon at its landing post. Choose the support that puts the post below it. |
| Knight | Rider, horse and baton | A mounted courier follows a track and sends a spark when it reaches a marked post. Switch its route before it arrives. |
| Queen | Seated figure, baton and throne | A fixed court piece can add one to a Wand trace that passes through it. Use its seat as the junction between two potential paths. |
| King | Crowned seated figure and upright baton | Give the King a printed firing direction. Form a trace that can use the King to reach a lamp across another lane. |

### Marseille · Cups

Bowl, stem, foot, vessel openings and floral divisions inform containers, capacity marks, channels and planted ground.

| Card | Usable motifs | Candidate for future levels |
|---|---|---|
| Ace | One large chalice, architectural lid, bowl and pedestal | Use a covered Cup source with an inlet below. A seal opens the lid. Clear the right column to obtain the arriving partner. |
| Two | Paired chalices, central ornament and maker's banner | Fill two cisterns on opposite banks, using the central divider to keep their supplies separate. Use the banner to label the shared capacity. |
| Three | Three vessels with a divided arrangement | Supply three small basins from two sides. Preserve a short pour for the last low-capacity basin. |
| Four | Four chalices around the centre | Place corner vessels around a central valve. The valve opens once all four reach their printed marks. |
| Five | Four outer vessels and an extra cup in the centre | Feed outer cups to release a reserve in the middle. Use the reserve to finish a basin the outer channels cannot reach. |
| Six | Two repeated groups of three vessels | Form two banks of three tanks. Pass water through the shared channel without overflowing the near bank. |
| Seven | Two groups with a distinct middle vessel | Feed a central header tank and choose the branch that remains available for the final pour. |
| Eight | Multiple rows of paired vessels | Alternate two outlets along a chain of cups. Find the trace that fills the last pair within the remaining moves. |
| Nine | Nine repeated cup positions | Divide a cistern field into three groups of three goals. Use an area clear to prepare several aiming lanes at once. |
| Ten | Full array of ten cups | Use a large catchment with a final overflow target. Set the early water levels so the last pour reaches the exit. |
| Page | Standing attendant with displayed vessel | Drop a carried cup onto one of two water sockets. Its landing selects which basin receives the pour. |
| Knight | Horse, rider and upright cup | Deliver water to a marked trough on a beat track. A valve can send it to the next stop instead. |
| Queen | Seated figure, prominent covered vessel and throne | Put a fixed Cup court piece beside a reservoir. Its extra unit can fill the high basin, so reserve a shorter path for the low one. |
| King | Crowned figure with cup and seat | Fix the direction of a royal outlet. Use a bent trace to supply the court piece while its pour faces a second lane. |

### Marseille · Swords

Use curved blades, their oval enclosure, central ornament, straight blades and paired ends as cues for boundaries, cut points and open lanes.

| Card | Usable motifs | Candidate for future levels |
|---|---|---|
| Ace | Hand-held straight blade with crown and foliage | Put a marked Sword source over a single binding. The first arriving pair reaches the cut point that frees a load. |
| Two | Paired curves around a central space | Place two cuttable boundaries around a chamber. Decide which side to open to preserve the other side's support. |
| Three | Curved frame with a straight central blade | A central cut releases the inner load. Either outer boundary can provide the setup for the aimed stroke. |
| Four | Nested curves enclosing a centre | Use two layers of bindings around an object. Open the outer route before spending the inner cut. |
| Five | Nested blade frame and one central straight blade | Put one indispensable cutting lane through two enclosing boundaries. Use a separate setup to make its last step face in. |
| Six | Repeated curved blades and a central enclosure | Arrange three paired barriers across a corridor. Opening the first pair changes which way the next pair is reachable. |
| Seven | Dense enclosure with a straight axis | Use an inner drop marked by the straight blade. Clear one bank so the falling relic reaches it while the other stays supported. |
| Eight | Dense rings around an open centre | Work around a fenced central area. Cut a path for an actor while leaving a brace that keeps the upper route open. |
| Nine | Dense frame with a final central blade | Place the last useful Sword behind several bindings. Plan the release that leaves it aligned with the final cord. |
| Ten | Full oval made of curved blades with two interior straight blades | Use a two-lane centre for two final cuts. Opening the outside lets the player decide which load to release first. |
| Page | Standing attendant and raised or carried sword | A falling Page cuts at the landing marker. A side release can redirect the fall to another binding. |
| Knight | Mounted figure and sword | Send a cutter along a marked route to a series of cords. The chosen track determines which binding it reaches first. |
| Queen | Seated figure, sword and throne | Make a fixed court piece strengthen an aimed cut. Preserve the weaker path for a fragile support. |
| King | Crowned seated figure and displayed sword | A fixed-direction court piece opens a gate normally inaccessible from the remaining Sword cluster. |

### Marseille · Coins

Use rosetted discs, round holes and repeated placements for weight, sockets, payments and balanced arrangements.

| Card | Usable motifs | Candidate for future levels |
|---|---|---|
| Ace | Large ornamented disc inside surrounding foliage | Make a mint the visible source of a measured Coin ribbon. Time its first useful fall into the pan lane. |
| Two | Two discs linked by a maker's ribbon | Use a pair of pans coupled by a ribbon or belt. Load one to move the other into reach. |
| Three | Three discs arranged around an open interval | Give a rail junction three sockets. Two deposits free a rolling weight for the remaining socket. |
| Four | Four discs framing an interior | Four weights lock a square plate. Remove a support to shift one weight while holding the opposite corners steady. |
| Five | Four outer discs and a central disc | A heavy centre weight opens access only after side pans are loaded. Decide where to bank the scarce fifth Coin. |
| Six | Two repeated banks of three discs | Balance two banks of three sockets. Split a trace across the quota over several moves. |
| Seven | Paired outer discs and an extra centre position | Keep both sides balanced while allocating a reserve Coin to the central pan. |
| Eight | Eight discs around a patterned field | Give two paths to fill eight sockets. Alternate the deposit lanes so each release brings a new pair into line. |
| Nine | Nine repeated disc positions | Use a three-part payment with a rolling Coin that can finish whichever group the player leaves short. |
| Ten | Full field of ten discs | Make a mint inventory with a complete set of weight sockets. Finish the two banks with the same stock under a printed limit. |
| Page | Standing attendant and displayed disc | A falling Page pays the socket where it lands. Clear a support to choose the destination. |
| Knight | Horse, rider and displayed disc | Send a weight courier to a toll post along a switched track. The player can pay early on one route or later on the other. |
| Queen | Seated figure, disc and throne | Put a fixed court piece at a counting bench to add one to a deposit. Pick the pan whose capacity can take the stronger trace. |
| King | Seated ruler, disc and dais or throne | Turn a court piece into a directional till. A trace routed through it can deposit into a pan outside the trace's usual aim. |

## Rider–Waite–Smith · reference and new deck requirement

Use Pamela Colman Smith's designs for Arthur Edward Waite and William Rider as the reference. The deck was first published in 1909. Use the card plates for visual details and Waite's accompanying descriptions as a cross-check. The ordinary scenes on the numbered cards supply locations, tools and actions as well as pip counts. [Morgan Library & Museum exhibition and collection examples](https://www.themorgan.org/exhibitions/tarot) · [Waite and Smith's Major Arcana plates](https://en.wikisource.org/wiki/The_Pictorial_Key_to_the_Tarot/Part_2) · [Their Minor Arcana plates](https://en.wikisource.org/wiki/The_Pictorial_Key_to_the_Tarot/Part_3)

**Future production deliverable.** Develop the 78 [abstract Rider–Waite–Smith reference faces](#deck-artwork-references) into a separate production deck before releasing its levels. Complete the card back, suit and court marks, and board-scale artwork for the fixtures and actors selected below. Preserve the distinctive scenes, Pentacles, the numbered Fool at 0, Strength VIII, Justice XI and the title Death on XIII. The Marseille album and campaign keep their own artwork and order. Give matching card identities stable names across the two editions so a different printed numeral can never change a rule or a saved deal. Keep Pentacles on the shared deposit and weight rules carried by Coins. Establish the art and playtest sample boards before assigning a chapter or release date.

### Rider–Waite–Smith · Major Arcana

| Card | Usable motifs | Candidate for future levels |
|---|---|---|
| 0 · Fool | Cliff edge, traveller and staff, bundle, white rose, small dog, mountains and sun | Put two trail markers along a cut in the mountain path. One shape with a free corner can light both. |
| I · Magician | Table with wand, cup, sword and pentacle, raised rod, pointing hand, infinity sign, flower border | Use a four-suit workbench with one source above and one receiver below. Feed it from a chosen side to transform the next arrival. A flower border can delimit the affected area. |
| II · High Priestess | B and J pillars, patterned veil with palms and pomegranates, scroll, crescent, water beyond | Put a reversible screen between two keyed columns. Use a scroll seal to keep one bank unchanged while turning the veil to expose the other. |
| III · Empress | Wheat, stream and trees, Venus shield, sceptre, throne and star crown | Set a water channel beside wheat plots. The shield shelters one plot from a clear while the stream feeds the next stage of growth. |
| IV · Emperor | Ram-headed stone throne, mountains, orb and ankh sceptre, armour | Assign strong supports to the ram posts. A counterweight socket releases the slab above a chamber once both posts are safe. |
| V · Hierophant | Two pillars, crossed keys, triple cross, raised hand and two attendants | Open one post per key, then route the two attendant signals through the cross in a printed order. |
| VI · Lovers | Angel and sun, two figures, fruit tree and serpent, tree with flames, mountain | Feed the two gardens through different actions. A shared gate opens while the two signals overlap. The serpent can occupy a printed path to the fruit. |
| VII · Chariot | Light and dark sphinxes, wheeled car, star canopy, wand, winged emblem on the car, city and water | A cart with two distinct inputs can take one of two routes. Set a switch beside the water gate before committing the second input. |
| VIII · Strength | Lion, figure's hands, flower garland, infinity sign | Use a garland post to hold the lion's current stance for a fixed number of turns. Route the delivery before its gate closes again. |
| IX · Hermit | High ridge, staff, six-pointed star inside a lantern, cloak | Make an elevated lantern illuminate a single mountain path. Move a support so the beam reaches a lower socket without uncovering the unsafe route. |
| X · Wheel of Fortune | Inscribed wheel, sphinx with sword, serpent and ascending figure, four winged readers with books | Keep the four corner posts fixed while the rim rotates. Align a marked spoke with its corresponding reader before releasing the rim rider. |
| XI · Justice | Scales, upright sword, twin pillars, curtain, throne | Load the pans to an exact balance to raise the curtain. A Sword action cuts the stop only when the scale opens its lane. |
| XII · Hanged Man | Living T-shaped crossbar, leaves, ankle tether, halo and crossed leg | Suspend a load between a growing support and a ceiling socket. Use the halo as the ceiling marker and cut the tether after the opposing fall. |
| XIII · Death | Armoured rider, white horse, black flag with a white flower, figures, river, twin towers and rising sun | Run a reset procession along a marked route. Its banner clears spent growth and exposes replacement seeds. Time the crossing before the tower gate changes phase. |
| XIV · Temperance | Winged figure, two cups and water transfer, one foot on land and one in water, irises, path, distant crown, triangle inside square | Use a split-capacity basin beside an irrigated bank. A measured transfer opens the path to a crown socket without drowning the flower bed. |
| XV · Devil | Winged figure, chained pair, post, inverted pentagram, lowered torch and contrasting tails | Connect movable weights to a fixed post with visible slack. A torch can open a latch on one side, while a cut releases the pair once two landing cells are clear. |
| XVI · Tower | Lightning bolt, displaced crown, windows, flame and sparks, two falling figures, rocky foundation | Feed a lightning receiver at the top to release the crown. Prepare both rubble landings so a falling piece opens one gate while the other route stays usable. |
| XVII · Star | One large star and seven smaller ones, two vessels, pool and land, branching rivulets, bird on a tree | Separate the board into a deep reservoir and several irrigation channels. Light stars at outlets in order. A perch can signal that one isolated branch is complete. |
| XVIII · Moon | Moon with faces and rays, falling droplets, dog and wolf, crayfish, pool, path, two towers and hills | Route an actor through two tower windows. Reflected light changes which side is guarded, and a Cup trace can draw the crayfish across an exposed bank. |
| XIX · Sun | Sun disc, white horse and child, red banner, sunflowers and wall | Open gaps in the wall to light the flowers as the rider advances. The banner marks the route where a shadow must be removed first. |
| XX · Judgement | Trumpet and cross banner, angel and clouds, groups rising from coffins, water and mountains | Send one trumpet action through two banks of memory cells. Restore the correct suit groups in sequence to open their lids and reveal a route. |
| XXI · World | Oval wreath with tied ribbons, central figure and two batons, human or angel, eagle, bull and lion in the corners | Pair two edge seams with the ribbon knots as switches. Two baton-shaped sockets allow crossings in alternate directions once the four corner goals are ready. |

### Rider–Waite–Smith · Wands

| Card | Usable motifs | Candidate for future levels |
|---|---|---|
| Ace | Cloud-hand and sprouting staff, river and distant castle | A cloud gate releases the next Wand into a ribbon. Use a fall to complete the spark that reaches the castle lamp across the river. |
| Two | Figure on battlements, globe, two staffs with one fastened, coast or harbour | Use a signal turret with fixed and selectable beams. Set the globe-shaped switch to choose the coast or the inner yard. |
| Three | Three planted staffs, watcher on a height, ships and water | Light three lookout posts while a boat crosses the lower track. Choose the post that gives enough time for the last signal. |
| Four | Four poles, suspended garland, raised bouquets, figures and buildings | Set a garland gate over four sockets. Completing its corner posts opens a route for the party crossing the courtyard. |
| Five | Five figures and intersecting staffs | Several moving bars share a crossing. Clear the correct post to free one line while preserving another for the next spark. |
| Six | Mounted figure, laurel and wreath-topped staff, procession with poles | Deliver a wreath to a finish post. The route asks the player to move the procession through two gates in order. |
| Seven | Raised defender, six staffs from below, high ground | Place a relay on a high shelf. The bank below offers several places to clear, and just one setup brings a useful aiming pair onto the shelf. |
| Eight | Eight airborne staffs, diagonals, hills and river | Mark a falling relay's landing cells across a river. Free its supports in the order that leaves the destination open. |
| Nine | Bandaged watcher and staff, row of upright staffs | Use a palisade with a single removable stop. Keep enough support for the watch post while opening a channel for a second trace. |
| Ten | Carrier, bundle of ten staffs, town and road | A porter can carry a limited load. Split the bundle at a staging post so both the porter and the spare cargo reach town. |
| Page | Young figure, sprouting staff, desert and distant hills | An announcement post lights where the Page lands. Route the Page to the post that can signal the next lane. |
| Knight | Rider with staff, rearing horse, desert and pyramids, patterned clothing | Put a courier on a printed route with a departure gate. Open its turn before it reaches the fork. |
| Queen | Sunflower, staff, black cat, lion-marked throne | Add a sunflower receiver and a cat that moves between perches. A court trace can feed the flower while its shadow keeps the cat's route open. |
| King | Flowering staff, crown and throne, lions and salamanders | Use a directional fire post with a salamander-shaped track. Aim its boosted Wand shot across the square that releases the next support. |

### Rider–Waite–Smith · Cups

| Card | Usable motifs | Candidate for future levels |
|---|---|---|
| Ace | Cloud-hand, overflowing cup, descending dove and wafer, falling water, lily pool | Seat a round relic in the cup to open a multi-outlet fountain. Direct the overflow toward a basin and a lily bed. |
| Two | Exchanged cups, paired serpents and winged lion head, two figures | Two coupled vessels share a short window. Feed either to start the interval, then complete the other before the connection fades. |
| Three | Three raised cups, celebrants, fruit and ground | Fill three separate cups to open a market gate. Each successful pour can also water an adjacent plot. |
| Four | Seated figure under a tree, three cups on the ground, fourth held by a cloud-hand | Start with three reachable vessels and a fourth supplied from above. Trigger its arrival after moving a blockage below the tree. |
| Five | Three spilled cups and two upright, cloak, water, bridge and keep | Recover two remaining reservoirs after a spill. Open the bridge by routing the precious water away from the tipped cups. |
| Six | Children, flower-filled cups, courtyard and buildings | Fill two flower sockets in a handoff. The first delivery grows a support that allows the second vessel to reach its bed. |
| Seven | Seven cloud-borne cups with a head, veiled figure, serpent, tower, jewels, wreath and dragon, skull mark on the wreath cup | Use seven marked sockets with distinct outputs. Choose the socket whose printed icon matches the missing tool or route. |
| Eight | Stacked cups with a gap, traveller with staff, rocky stream and moon | The visible gap becomes an exit lane past a cluster of stores. Save a Cup for the far crossing while the traveller moves uphill. |
| Nine | Nine cups on a draped display, seated host and bench | Fill a rack of small stores without using a scarce reserve. A fold in the display can uncover a lower outlet once the rack is charged. |
| Ten | Arc of cups in a rainbow, family, house and river valley | Use the arc as a sequence of connected outlets. Complete the home basin while enough water remains to open the return path. |
| Page | Cup with emerging fish, attendant and shore | Land a carried cup on a water socket to release the fish into a marked channel. Prepare the exit before the fish begins moving. |
| Knight | Rider with cup, winged helmet and stream crossing | Deliver a measured cup on a slow route. Raise or lower the ford with an inlet before the courier reaches it. |
| Queen | Ornate covered cup, carved throne, shore and stones | Use a lidded reservoir on a fixed court cell. Open its seal with a short pour and use the strengthened trace to reach the far bank. |
| King | Throne amid the sea, cup and sceptre, ship and leaping sea creature | Put a directional outlet at a sea throne. Feed it in time to raise the ship's lane while keeping the creature's channel open. |

### Rider–Waite–Smith · Swords

| Card | Usable motifs | Candidate for future levels |
|---|---|---|
| Ace | Cloud-hand, upright sword through a crown, foliage and mountain horizon | Open one crowned latch with a straight cut. Free the support that lets a Sword pair land in the marked lane. |
| Two | Blindfold, crossed swords, stone seat, rocky sea and crescent | Print two opposed barriers with visible destinations. Choose which to release based on the next fall, then reach the other from a new angle. |
| Three | Heart, three blades, rain and clouds | Use a heart-shaped seal with three cut points on separate approaches. Drain a rain basin as the last binding opens. |
| Four | Recumbent effigy, tomb, three swords above and one below, stained-glass window | Keep three wall bindings fixed while freeing the single support beneath a chamber. Align the window signal with the released block. |
| Five | Three gathered blades, two grounded blades, departing figures, shore and clouds | Route three portable tools to a rack. Keep the two fixed tools in place as supports for the exit lane. |
| Six | Punt, ferryman and passengers, six carried swords, calm and rough water | Shift cargo to control a ferry's load, then open the landing gate before the boat's next step. |
| Seven | Five carried swords, two left planted, tents and camp | Move the portable blades to a stockpile while keeping the planted pair for a later cut. Decide which gate to open first. |
| Eight | Bound and blindfolded figure, blade enclosure, wet ground and fortress | Cut a binding and open one side of a fenced route. Keep the other side in place until the traveller has passed. |
| Nine | Row of swords overhead, bed, patterned cover and seated figure | Time the release of an overhead row into side sockets. Preserve the covered resting cell by choosing which beam to clear first. |
| Ten | Ten blades and prone figure, shore and dawn | Use a pinned load beside a shoreline. Clear enough pins to free it once its printed landing is open. |
| Page | Two-handed upright sword, uneven ground, windblown clouds and birds | A relay changes which approach the Page watches on each beat. Clear the footing that drops the Page next to the needed binding. |
| Knight | Charging rider, drawn sword, windswept trees and clouds | Commit a fast mounted cutter to a lane. Open its switch before it crosses so it reaches the correct cord. |
| Queen | Upright blade, open hand, carved throne and clouds | A fixed court piece strengthens an aimed cut. Use the open-hand side as a receiving socket for a released relic. |
| King | Seated figure, unsheathed blade, decorated throne and trees | A fixed court piece directs a cut along its printed line. Arrange two groups so one uses the King's reach and the other saves a support. |

### Rider–Waite–Smith · Pentacles

| Card | Usable motifs | Candidate for future levels |
|---|---|---|
| Ace | Cloud-hand with pentacle, garden path, hedge arch and mountains | Put a measured deposit source above a garden arch. Load the marked socket to open the path through it. |
| Two | Two pentacles joined by a figure-eight cord, juggler, ships on waves | Couple two pans so one descends as the other rises. Time the shared movement to bring a boat to the correct landing. |
| Three | Three pentacles set above a stone arch, mason, bench and people with plans | Restore a three-socket arch. The mason's bench acts as a support, and the plans can show the order in which sockets accept load. |
| Four | Disc held at the chest, one over the crown, two beneath the feet, seat and city | Anchor two floor weights and a top weight around a central store. Change which release moves the store while keeping one pan loaded. |
| Five | Lit stained-glass window with five pentacles, snow, two travellers, crutches | Light a warming window with a deposit quota, then open a sheltered route for the travellers before they pass it. |
| Six | Scales, donor and two recipients, distributed coins | Weigh and divide one supply between two receivers. Use a split trace to leave the final payment within both capacity marks. |
| Seven | Six discs on foliage and one near the worker's foot, garden and staff or tool | Grow weights on a vine in visible stages. Use the accessible ground disc now, or wait for a later fall that completes a larger payment. |
| Eight | Artisan, workbench, tools and pentacles in different stages of placement, town | Use a workbench with finished sockets and a live work socket. Deposits advance the work one place so the player can time the final handoff. |
| Nine | Vineyard, nine discs, hooded bird on a glove, snail and estate | Send a bird between perches as the vineyard gains weight. Keep one shaded corridor clear for a slower actor moving along the ground. |
| Ten | Ten pentacles, archway, elder, family, two dogs and estate | Open a courtyard arch after arranging deposits at inherited sockets. Route the dogs on separate tracks to open the two final latches. |
| Page | Raised pentacle, young figure, field and distant mountain | Drop a portable weight from a visible holder. Its landing chooses which weighing post advances the objective. |
| Knight | Heavy horse at rest, rider, pentacle and ploughed field | Send a slow weight courier along a furrow track. Use the longer safe lane if the nearest socket cannot accept its load. |
| Queen | Seated figure with pentacle, carved throne, roses and rabbit | Keep a fixed court store beside a garden gate. A deposit feeds the load socket and frees the rabbit's route through the hedge. |
| King | Pentacle, sceptre, bull-marked throne, vines and castle | Use a fixed-direction till to load a winepress or gate counterweight. Time the deposit so the rising gate preserves the vineyard's useful supports. |
