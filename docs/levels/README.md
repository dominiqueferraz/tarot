# Level notes

Every level, shipped or planned, uses the same entry. Each chapter has one file. [The Fool](00-the-fool.md) · [The Magician](01-the-magician.md) · [The Popess](02-the-popess.md) · [The Empress](03-the-empress.md) · [The Emperor](04-the-emperor.md) · [Later chapter sheets](../campaign.md#chapter-sheets)

## Where things live

| Information | Home |
|---|---|
| Board, supply, goals, moves, par, guide | [Element campaign](../../assets/puzzles/elements.json), [marker archive](../../assets/puzzles/fool.json) and [ranked playtest](../../assets/puzzles/marks.json) |
| Titles, goals, hints | [Locale files](../../lib/l10n/) |
| Clears, recoveries and losses | [Fool replays](../../test/element_replays.dart), [Magician replays](../../test/magician_replays.dart), [archive replays](../../test/archivist_replays.dart), [orchard replays](../../test/orchard_replays.dart), [marker replays](../../test/campaign_replays.dart), [calibration](../../test/campaign_calibration.dart), and [ranked replays](../../test/marks_replays.dart) |
| What the level is for | The chapter file here |
| Rules | [Mechanics](../mechanics.md) and [trumps](../trumps.md) |

Don't copy catalog numbers into these notes. A note says what a level asks of the player and why it exists.

## Entry

| Field | Question |
|---|---|
| **Level and title** | Its number, name and story goal |
| **State** | *Brief*, *authored*, *shipped*, or *recheck* when a rule change affects it |
| **Role** | Debut, practice, combination, reprise, twist, rest, hard or encounter |
| **Debut** | The one new thing, or none. It must match the [schedule](../campaign.md#schedule). |
| **Goals** | Each target, its suit, goal or requests, power and movement |
| **Supply** | Suits, ranks and trumps dealt, and whether it is guided or measured |
| **Decision** | What the player chooses between, and what each choice costs |
| **Payoff** | The stroke that does two jobs or completes a visible chain |
| **Losing line** | A reasonable mistake that can lose the level |
| **Recovery** | What a weak move costs and how to come back |

Chapter files show level, title, role, goals and decision in a table. Add the remaining fields under the table when a level is authored.

## Making a level

1. **Start from the decision.** Choose one thing to manage: a changing suit request, a jump to line up, a corner to finish, a trump to lower, a moving target to meet.
2. **Place the goals and a few cards around it.** Building backward from a satisfying fall works well.
3. **Set the lanes.** Check how many cards can enter each target, and from how far. Use goals that are multiples of five.
4. **Set the suit and rank mix.** [Choosing a rank mix](../mechanics.md#choosing-a-rank-mix)
5. **Make at least two approaches work.** Aim for three on ordinary levels. Approaches differ in the target, resource, fall or power they use.
6. **Play a weak move and carry on.** Keep a recovery within the limit.
7. **Validate it.** [Level validation](../product-requirements.md#level-validation)
