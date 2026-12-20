part of 'element_page.dart';

class _ReserveGaugeButton extends StatelessWidget {
  const _ReserveGaugeButton({
    required this.chance,
    required this.chapter,
    required this.onOpen,
    required this.awardTooltip,
    this.award,
  });

  final double chance;
  final GlobalKey<TooltipState> awardTooltip;
  final String? award;
  final ChapterPainting chapter;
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
    final gauge = Semantics(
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
          builder: (_, fill, _) => _ReserveGauge(
            fill,
            chapter: chapter,
            key: const Key('reserve-gauge-face'),
          ),
        ),
      ),
    );
    return award == null
        ? gauge
        : Tooltip(
            key: awardTooltip,
            message: award!,
            preferBelow: false,
            triggerMode: TooltipTriggerMode.manual,
            child: gauge,
          );
  }
}

class _ReserveGauge extends StatelessWidget {
  const _ReserveGauge(
    this.fill, {
    this.chapter = ChapterPainting.magician,
    super.key,
  });
  final ChapterPainting chapter;
  final double fill;

  @override
  Widget build(BuildContext context) => BoardControlFace(
    chapter: chapter,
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
        const Icon(Icons.auto_awesome, color: ink, size: 20),
      ],
    ),
  );
}

DisplayCard _displayCard(ElementTile tile) => switch (tile) {
  ElementTile.fool => DisplayCard.fool,
  ElementTile.magician => DisplayCard.magician,
  ElementTile.popessRow || ElementTile.popessColumn => DisplayCard.popess,
  ElementTile.lovers => DisplayCard.lovers,
  ElementTile.pope => DisplayCard.pope,
  ElementTile.emperor => DisplayCard.emperor,
  ElementTile.empress => DisplayCard.empress,
  _ => throw ArgumentError.value(tile, 'tile'),
};
