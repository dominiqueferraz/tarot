import 'package:material_ui/material_ui.dart';

import '../display_card.dart';
import '../illustrated_chrome.dart';
import '../visuals.dart';

class DeckPower {
  const DeckPower({
    required this.command,
    required this.card,
    required this.symbol,
    required this.selected,
    required this.onSelected,
    this.key,
  });

  final String command;
  final Widget card;
  final Widget symbol;
  final bool selected;
  final VoidCallback onSelected;
  final Key? key;
}

class PowerDeck extends StatelessWidget {
  const PowerDeck({required this.label, required this.powers, super.key});

  static const faceWidth = 38.0;

  final String label;
  final List<DeckPower> powers;

  @override
  Widget build(BuildContext context) {
    final minimalist = CardEditionScope.of(context).isAbstract;
    final armed = powers.any((power) => power.selected);
    return PopupMenuButton<DeckPower>(
      tooltip: label,
      position: PopupMenuPosition.under,
      color: paper,
      surfaceTintColor: Colors.transparent,
      menuPadding: const EdgeInsets.symmetric(vertical: 4),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(minimalist ? 4 : 10),
        side: BorderSide(
          color: minimalist ? ink : const Color(0xFFC7A775),
          width: minimalist ? 1 : 1.4,
        ),
      ),
      onSelected: (power) => power.onSelected(),
      itemBuilder: (context) => [
        for (final power in powers)
          PopupMenuItem(
            key: power.key,
            value: power,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: 10,
              children: [
                SizedBox(width: 49, child: power.card),
                Flexible(
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    spacing: 6,
                    children: [
                      power.symbol,
                      Flexible(
                        child: Text(
                          power.command,
                          style: minimalist
                              ? displayType(22)
                              : boardValueType(19),
                        ),
                      ),
                    ],
                  ),
                ),
                if (power.selected)
                  const Icon(Icons.check_rounded, color: ink, size: 17),
              ],
            ),
          ),
      ],
      icon: Container(
        key: const Key('power-deck-face'),
        width: faceWidth,
        height: 32,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: armed ? (minimalist ? ink : paleGold) : paper,
          border: Border.all(color: minimalist ? ink : const Color(0xFF99774D)),
          borderRadius: BorderRadius.circular(minimalist ? 2 : 6),
        ),
        child: minimalist
            ? Icon(Icons.style_outlined, size: 20, color: armed ? paper : ink)
            : StoryCards(selected: armed, scale: .68),
      ),
      style: IconButton.styleFrom(
        fixedSize: const Size.square(BoardStyle.statusHeight),
        padding: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(minimalist ? 4 : 8),
        ),
      ),
    );
  }
}

class LinkSymbol extends StatelessWidget {
  const LinkSymbol({super.key});

  @override
  Widget build(BuildContext context) => const ExcludeSemantics(
    child: Icon(Icons.link_rounded, color: ink, size: 26),
  );
}
