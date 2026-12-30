part of 'element_page.dart';

class _ReserveGaugeButton extends StatelessWidget {
  const _ReserveGaugeButton({
    required this.height,
    required this.chance,
    required this.chapter,
    required this.onOpen,
    required this.awardTooltip,
    required this.ready,
    required this.flash,
    this.award,
    this.card,
  });

  final double height;
  final double chance;
  final bool ready, flash;
  final OverlayPortalController awardTooltip;
  final String? award;
  final DisplayCard? card;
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
    final gauge = MergeSemantics(
      child: Semantics(
        hint: s.reserveChoose,
        value: ready ? s.reserveReady : null,
        child: HintBubble.tooltip(
          message: s.labelWithDetail(s.reserveTitle, state),
          child: IconButton(
            key: const Key('reserve-gauge'),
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
                width:
                    BoardControlFace.width * height / BoardStyle.readoutHeight,
                child: FittedBox(
                  child: _ReserveGauge(
                    fill,
                    flash: flash && ready,
                    chapter: chapter,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    return OverlayPortal.overlayChildLayoutBuilder(
      controller: awardTooltip,
      overlayChildBuilder: (context, info) {
        final anchor = MatrixUtils.transformPoint(
          info.childPaintTransform,
          info.childSize.topCenter(
            const Offset(0, -BoardStyle.railGap - BoardStyle.spacing),
          ),
        );
        return GuideHint(
          bubbleKey: const Key('reserve-hint'),
          centerTail: true,
          placement: (x: anchor.dx, y: anchor.dy, tail: HintTail.bottom),
          pitch: 1,
          explanation: award!,
          leading: card == null
              ? null
              : SizedBox.square(
                  dimension: BoardStyle.goalIconSize,
                  child: ArcanaSymbol(card!),
                ),
        );
      },
      child: gauge,
    );
  }
}

class _ReserveGauge extends StatelessWidget {
  const _ReserveGauge(
    this.fill, {
    this.flash = false,
    this.chapter = ChapterPainting.magician,
  });
  final ChapterPainting chapter;
  final double fill;
  final bool flash;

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
        if (flash && !MediaQuery.disableAnimationsOf(context))
          const Positioned.fill(child: _AwardPulse()),
        const Icon(Icons.auto_awesome, color: ink, size: 20),
      ],
    ),
  );
}

class _AwardPulse extends StatefulWidget {
  const _AwardPulse();
  @override
  State<_AwardPulse> createState() => _AwardPulseState();
}

class _AwardPulseState extends State<_AwardPulse> {
  bool bright = true;
  late final Timer timer;

  @override
  void initState() {
    super.initState();
    timer = Timer.periodic(const Duration(milliseconds: 800), (_) {
      setState(() => bright = !bright);
    });
  }

  @override
  void dispose() {
    timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedContainer(
    key: const Key('reserve-flash'),
    duration: const Duration(milliseconds: 450),
    color: const Color(0xFFD9A24A).withValues(alpha: bright ? .38 : .04),
  );
}

DisplayCard _displayCard(ElementTile tile) => switch (tile) {
  ElementTile.fool => DisplayCard.fool,
  ElementTile.magician => DisplayCard.magician,
  ElementTile.popessRow || ElementTile.popessColumn => DisplayCard.popess,
  ElementTile.justice => DisplayCard.justice,
  ElementTile.strength => DisplayCard.strength,
  ElementTile.wheel => DisplayCard.wheelOfFortune,
  ElementTile.hermit => DisplayCard.hermit,
  ElementTile.chariot => DisplayCard.chariot,
  ElementTile.lovers => DisplayCard.lovers,
  ElementTile.pope => DisplayCard.pope,
  ElementTile.emperor => DisplayCard.emperor,
  ElementTile.empress => DisplayCard.empress,
  _ => throw ArgumentError.value(tile, 'tile'),
};
