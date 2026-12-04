part of 'element_page.dart';

class _ReserveBar extends StatelessWidget {
  const _ReserveBar({
    required this.artwork,
    required this.reserve,
    required this.chance,
    required this.cards,
    required this.selected,
    required this.enabled,
    required this.onSelect,
    required this.onHelp,
  });

  final Artwork artwork;
  final ArcanaReserve reserve;
  final int chance;
  final List<ElementTile> cards;
  final ElementTile? selected;
  final bool enabled;
  final ValueChanged<ElementTile> onSelect;
  final VoidCallback onHelp;

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context)!;
    final state = switch (chance) {
      0 => s.reserveEmpty,
      < 35 => s.reserveLow,
      < 70 => s.reserveMiddle,
      < 100 => s.reserveHigh,
      _ => s.reserveFull,
    };
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Center(
        child: StoryPaper(
          key: const Key('arcana-reserve-tray'),
          padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 3),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                key: const Key('reserve-gauge'),
                tooltip: s.labelWithDetail(s.reserveTitle, state),
                onPressed: onHelp,
                style: IconButton.styleFrom(minimumSize: const Size.square(48)),
                icon: TweenAnimationBuilder<double>(
                  duration: MediaQuery.disableAnimationsOf(context)
                      ? Duration.zero
                      : const Duration(milliseconds: 300),
                  tween: Tween(end: chance / 100),
                  builder: (_, fill, _) => _ReserveGauge(fill),
                ),
              ),
              Container(
                height: 24,
                width: 1,
                margin: const EdgeInsets.symmetric(horizontal: 3),
                color: rule,
              ),
              for (final card in cards)
                Semantics(
                  selected: card == selected,
                  child: TextButton(
                    key: ValueKey('reserve-${card.name}'),
                    onPressed: enabled && reserve.count(card) > 0
                        ? () => onSelect(card)
                        : null,
                    style: TextButton.styleFrom(
                      backgroundColor: selected == card ? celadonWash : null,
                      foregroundColor: ink,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(6),
                        side: card == selected
                            ? const BorderSide(color: washIndigo)
                            : BorderSide.none,
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 7),
                      minimumSize: const Size(52, 48),
                    ),
                    child: Semantics(
                      label: s.reserveStock(
                        elementName(s, card),
                        reserve.count(card),
                      ),
                      excludeSemantics: true,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        spacing: 5,
                        children: [
                          SizedBox.square(
                            dimension: 28,
                            child: ElementGlyph(card, artwork),
                          ),
                          Text(
                            '${reserve.count(card)}',
                            style: boardValueType(16),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ReserveGauge extends StatelessWidget {
  const _ReserveGauge(this.fill);
  final double fill;

  @override
  Widget build(BuildContext context) => Container(
    width: 23,
    height: 32,
    clipBehavior: Clip.antiAlias,
    decoration: BoxDecoration(
      color: paper,
      border: Border.all(color: ink, width: 1.5),
      borderRadius: BorderRadius.circular(4),
    ),
    child: Stack(
      alignment: Alignment.center,
      children: [
        Positioned.fill(
          child: Align(
            alignment: Alignment.bottomCenter,
            child: FractionallySizedBox(
              widthFactor: 1,
              heightFactor: fill,
              child: const ColoredBox(color: Color(0xFFD9A24A)),
            ),
          ),
        ),
        const Icon(Icons.auto_awesome, color: ink, size: 15),
      ],
    ),
  );
}
