part of 'element_page.dart';

class _ReserveBar extends StatelessWidget {
  const _ReserveBar({
    required this.reserve,
    required this.chance,
    required this.cards,
    required this.selected,
    required this.onOpen,
    required this.onHelp,
  });

  final ArcanaReserve reserve;
  final int chance;
  final List<ElementTile> cards;
  final ElementTile? selected;
  final ValueChanged<Rect> onOpen;
  final VoidCallback onHelp;

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context)!;
    final visible = cards.skip(math.max(0, cards.length - 4)).toList();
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
                style: IconButton.styleFrom(fixedSize: const Size.square(48)),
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
              Builder(
                builder: (buttonContext) => TextButton(
                  key: const Key('reserve-wheel'),
                  style: TextButton.styleFrom(
                    minimumSize: const Size(86, 48),
                    padding: const EdgeInsets.symmetric(horizontal: 3),
                    backgroundColor: selected == null ? null : celadonWash,
                  ),
                  onPressed: () {
                    final box = buttonContext.findRenderObject() as RenderBox;
                    final center = box.localToGlobal(
                      box.size.center(Offset.zero),
                    );
                    onOpen(
                      Rect.fromCenter(center: center, width: 38, height: 38),
                    );
                  },
                  child: Semantics(
                    label: selected == null
                        ? s.reserveChoose
                        : s.labelWithDetail(
                            s.reserveChoose,
                            s.reserveStock(
                              elementName(s, selected!),
                              reserve.count(selected!),
                            ),
                          ),
                    excludeSemantics: true,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (selected case final card?) ...[
                          SizedBox.square(
                            dimension: 34,
                            child: ArcanaSymbol(_displayCard(card)),
                          ),
                          SizedBox(
                            width: 27,
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                s.puzzleIndex(reserve.count(card)),
                                style: boardValueType(16),
                              ),
                            ),
                          ),
                        ] else
                          SizedBox(
                            width: 100,
                            height: 32,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                for (final card in visible)
                                  SizedBox.square(
                                    dimension: 25,
                                    child: ArcanaSymbol(_displayCard(card)),
                                  ),
                              ],
                            ),
                          ),
                        const Icon(
                          Icons.expand_more_rounded,
                          size: 18,
                          color: ink,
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

DisplayCard _displayCard(ElementTile tile) => switch (tile) {
  ElementTile.fool => DisplayCard.fool,
  ElementTile.magician => DisplayCard.magician,
  ElementTile.priestessRow ||
  ElementTile.priestessColumn => DisplayCard.highPriestess,
  ElementTile.empress => DisplayCard.empress,
  _ => throw ArgumentError.value(tile, 'tile'),
};
