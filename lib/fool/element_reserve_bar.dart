part of 'element_page.dart';

class _ReserveGaugeButton extends StatelessWidget {
  const _ReserveGaugeButton({
    required this.chance,
    required this.onOpen,
    required this.height,
  });
  final double height;

  final int chance;
  final ValueChanged<Rect> onOpen;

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
    return Semantics(
      hint: s.reserveChoose,
      child: IconButton(
        key: const Key('reserve-gauge'),
        tooltip: s.labelWithDetail(s.reserveTitle, state),
        onPressed: () {
          final box = context.findRenderObject() as RenderBox;
          onOpen(box.localToGlobal(Offset.zero) & box.size);
        },
        style: IconButton.styleFrom(
          fixedSize: const Size.square(BoardStyle.statusHeight),
          padding: EdgeInsets.zero,
        ),
        icon: TweenAnimationBuilder<double>(
          duration: MediaQuery.disableAnimationsOf(context)
              ? Duration.zero
              : const Duration(milliseconds: 300),
          tween: Tween(end: chance / 100),
          builder: (_, fill, _) => SizedBox(
            key: const Key('reserve-gauge-face'),
            height: height,
            child: FittedBox(child: _ReserveGauge(fill)),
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
      color: BoardReadout.paperColor,
      borderRadius: BorderRadius.circular(10),
    ),
    foregroundDecoration: const BoxDecoration(
      image: DecorationImage(
        image: AssetImage('assets/art/board-readout-ink.webp'),
        scale: 3.75,
        fit: BoxFit.fill,
        centerSlice: Rect.fromLTRB(10, 9.5, 22, 10.5),
      ),
    ),
    padding: const EdgeInsets.all(1),
    child: ClipRRect(
      borderRadius: BorderRadius.circular(9),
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
    ),
  );
}

DisplayCard _displayCard(ElementTile tile) => switch (tile) {
  ElementTile.fool => DisplayCard.fool,
  ElementTile.magician => DisplayCard.magician,
  ElementTile.popessRow || ElementTile.popessColumn => DisplayCard.popess,
  ElementTile.pope => DisplayCard.pope,
  ElementTile.emperor => DisplayCard.emperor,
  ElementTile.empress => DisplayCard.empress,
  _ => throw ArgumentError.value(tile, 'tile'),
};
