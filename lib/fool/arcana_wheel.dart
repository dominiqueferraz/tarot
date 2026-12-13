part of 'element_page.dart';

class ArcanaSymbol extends StatelessWidget {
  const ArcanaSymbol(this.card, {super.key});
  final DisplayCard card;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Padding(
      padding: const EdgeInsets.all(2),
      child: switch (card) {
        DisplayCard.fool => Image.asset(
          AppAssets.foolBoard,
          fit: BoxFit.contain,
        ),
        DisplayCard.magician => const CustomPaint(
          painter: _ElementMark(ElementTile.wild),
        ),
        DisplayCard.popess => const CustomPaint(
          painter: _ArchiveMark(ElementTile.popessRow),
        ),
        DisplayCard.empress => const CustomPaint(
          painter: _OrchardMark(ElementTile.empress),
        ),
        DisplayCard.hermit => Image.asset(
          Art.lantern.path,
          fit: BoxFit.contain,
        ),
        DisplayCard.star => Image.asset(
          'assets/art/trail-star.webp',
          fit: BoxFit.contain,
        ),
        _ => SvgPicture.asset(
          'assets/art/arcana-${card.name}.svg',
          fit: BoxFit.contain,
        ),
      },
    ),
  );
}

class ArcanaWheelLayout {
  ArcanaWheelLayout(
    Rect bounds,
    this.anchor, [
    DeckTradition tradition = DeckTradition.marseille,
  ]) {
    diameter = math.min(308.0, bounds.shortestSide);
    Offset clampTo(Rect r, Offset p) =>
        Offset(p.dx.clamp(r.left, r.right), p.dy.clamp(r.top, r.bottom));
    final source = anchor.center;
    while (true) {
      final radius = diameter / 2;
      final allowed = bounds.deflate(radius);
      center = clampTo(allowed, source);
      final corners = [
        anchor.topLeft,
        anchor.topRight,
        anchor.bottomLeft,
        anchor.bottomRight,
      ];
      if (corners.every(
        (p) => (p - center).distance <= radius - 2 * target - ringGap,
      )) {
        break;
      }
      bool clearsCell(Offset p) =>
          (p - clampTo(anchor, p)).distance >= radius + 4;
      Offset? nearest;
      for (final edge in [
        allowed.topCenter,
        allowed.bottomCenter,
        allowed.centerLeft,
        allowed.centerRight,
        allowed.topLeft,
        allowed.topRight,
        allowed.bottomLeft,
        allowed.bottomRight,
      ]) {
        if (!clearsCell(edge)) continue;
        var near = center;
        var far = edge;
        for (var i = 0; i < 10; i++) {
          final mid = (near + far) / 2;
          if (clearsCell(mid)) {
            far = mid;
          } else {
            near = mid;
          }
        }
        if (nearest == null ||
            (far - source).distance < (nearest - source).distance) {
          nearest = far;
        }
      }
      if (nearest != null) {
        center = nearest;
        break;
      }
      if (diameter <= 160) break;
      diameter -= 8;
    }
    final radius = diameter / 2;
    final outer = radius - target / 2;
    final inner = outer - target - ringGap;
    void ring(List<DisplayCard> cards, double radius) {
      for (final (i, card) in cards.indexed) {
        final angle = 2 * math.pi * i / cards.length;
        centers[card] =
            center + Offset(math.sin(angle), -math.cos(angle)) * radius;
      }
    }

    ring(DisplayCard.values.sublist(0, 8), inner);
    ring(
      DisplayCard.values.sublist(
        8,
      )..sort((a, b) => tradition.position(a).compareTo(tradition.position(b))),
      outer,
    );

    final dial = Rect.fromCircle(center: center, radius: radius + panelGap);
    final bands = [
      Rect.fromLTRB(bounds.left, bounds.top, bounds.right, dial.top),
      Rect.fromLTRB(bounds.left, dial.bottom, bounds.right, bounds.bottom),
      Rect.fromLTRB(bounds.left, bounds.top, dial.left, bounds.bottom),
      Rect.fromLTRB(dial.right, bounds.top, bounds.right, bounds.bottom),
    ];
    final candidates = <Rect>[];
    for (final band in bands.where((b) => b.width > 0 && b.height > 0)) {
      final cut = anchor.inflate(6);
      if (!band.overlaps(cut)) {
        candidates.add(band);
      } else {
        candidates.addAll(
          [
            Rect.fromLTRB(band.left, band.top, band.right, cut.top),
            Rect.fromLTRB(band.left, cut.bottom, band.right, band.bottom),
            Rect.fromLTRB(band.left, band.top, cut.left, band.bottom),
            Rect.fromLTRB(cut.right, band.top, band.right, band.bottom),
          ].map((r) => r.intersect(band)),
        );
      }
    }
    double space(Rect r) =>
        math.max(0.0, math.min(312.0, r.width)) *
        math.max(0.0, math.min(168.0, r.height));
    caption = candidates.fold(
      Rect.zero,
      (a, b) => space(a) >= space(b) ? a : b,
    );
  }

  final Rect anchor;
  late double diameter;
  static const ringGap = 2.0;
  static const panelGap = 20.0;
  static final innerRingSpacing = 3 + 1 / math.sin(math.pi / 8);
  double get target =>
      math.min(48.0, (diameter - 2 * ringGap) / innerRingSpacing);
  late Offset center;
  late final Rect caption;
  final centers = <DisplayCard, Offset>{};

  DisplayCard? hit(Offset point) {
    if (anchor.contains(point)) return null;
    for (final entry in centers.entries) {
      if ((entry.value - point).distance <= target / 2) return entry.key;
    }
    return null;
  }
}

class ArcanaWheel extends StatefulWidget {
  const ArcanaWheel({
    required this.anchor,
    required this.stock,
    required this.canPlace,
    required this.powerFor,
    required this.onChoose,
    required this.onCancel,
    this.selected,
    this.lessonCard,
    this.held = false,
    super.key,
  });
  final Rect anchor;
  final Map<DisplayCard, int> stock;
  final bool canPlace;
  final String Function(DisplayCard) powerFor;
  final ValueChanged<DisplayCard> onChoose;
  final VoidCallback onCancel;
  final DisplayCard? selected, lessonCard;
  final bool held;

  @override
  State<ArcanaWheel> createState() => _ArcanaWheelState();
}

class _ArcanaWheelState extends State<ArcanaWheel> {
  late DisplayCard? focused = widget.selected;
  late ArcanaWheelLayout layout;
  int? pointer;
  DisplayCard? at(Offset global) {
    final box = context.findRenderObject() as RenderBox;
    final card = layout.hit(box.globalToLocal(global));
    return widget.stock.containsKey(card) ? card : null;
  }

  void preview(DisplayCard? card) {
    if (focused != card) setState(() => focused = card);
  }

  void track(Offset global) => preview(at(global));

  void release(Offset global, {required bool dismissOnMiss}) {
    final card = at(global);
    if (card != null && widget.canPlace && widget.stock[card]! > 0) {
      widget.onChoose(card);
    } else if (dismissOnMiss) {
      widget.onCancel();
    } else {
      preview(card);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context)!;
    final padding = MediaQuery.paddingOf(context);
    return Material(
      type: MaterialType.transparency,
      child: LayoutBuilder(
        builder: (_, box) {
          final bounds = Rect.fromLTRB(
            padding.left + 6,
            padding.top + 6,
            box.maxWidth - padding.right - 6,
            box.maxHeight - padding.bottom - 6,
          );
          layout = ArcanaWheelLayout(
            bounds,
            widget.anchor,
            DeckTradition.of(context),
          );
          final active = focused;
          final lesson = widget.lessonCard;
          final outer = (layout.diameter - layout.target) / 2;
          return BlockSemantics(
            child: Listener(
              behavior: HitTestBehavior.opaque,
              onPointerDown: (e) {
                if (pointer != null) return;
                pointer = e.pointer;
                track(e.position);
              },
              onPointerMove: (e) {
                if (pointer == e.pointer) track(e.position);
              },
              onPointerUp: (e) {
                if (pointer != e.pointer) return;
                pointer = null;
                final point = (context.findRenderObject() as RenderBox)
                    .globalToLocal(e.position);
                release(
                  e.position,
                  dismissOnMiss:
                      widget.anchor.contains(point) ||
                      (point - layout.center).distance > layout.diameter / 2,
                );
              },
              onPointerCancel: (e) {
                if (pointer == e.pointer) {
                  pointer = null;
                  widget.onCancel();
                }
              },
              child: Stack(
                fit: StackFit.expand,
                children: [
                  TweenAnimationBuilder<double>(
                    duration: MediaQuery.disableAnimationsOf(context)
                        ? Duration.zero
                        : const Duration(milliseconds: 130),
                    tween: Tween(begin: 0, end: 1),
                    builder: (_, fade, _) =>
                        CustomPaint(painter: _WheelBackdrop(layout, fade)),
                  ),
                  for (final radius in [
                    outer - layout.target - ArcanaWheelLayout.ringGap,
                    outer,
                  ])
                    Positioned.fromRect(
                      rect: Rect.fromCircle(
                        center: layout.center,
                        radius: radius,
                      ),
                      child: IgnorePointer(
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: ricePaper.withValues(alpha: .45),
                            ),
                          ),
                        ),
                      ),
                    ),
                  for (final entry in layout.centers.entries)
                    Positioned(
                      left: entry.value.dx - layout.target / 2,
                      top: entry.value.dy - layout.target / 2,
                      width: layout.target,
                      height: layout.target,
                      child: choice(s, entry.key),
                    ),
                  if (lesson != null && widget.held && active == null)
                    Positioned.fill(
                      child: IgnorePointer(
                        child: CustomPaint(
                          painter: _CardArrow(
                            layout.anchor.center,
                            layout.centers[lesson]!,
                            layout.target,
                          ),
                        ),
                      ),
                    ),
                  Positioned.fromRect(
                    rect: layout.caption,
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 340),
                        child: Semantics(
                          liveRegion: true,
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Container(
                              width: layout.caption.width.clamp(220.0, 312.0),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 12,
                              ),
                              decoration: BoxDecoration(
                                color: ricePaper,
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(color: mutedInk, width: 1.5),
                                boxShadow: const [
                                  BoxShadow(
                                    color: Color(0x40000000),
                                    blurRadius: 8,
                                    offset: Offset(0, 3),
                                  ),
                                ],
                              ),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  if (active == null)
                                    Text(
                                      s.reserveTitle,
                                      style: boardValueType(18)
                                          .copyWith(color: ink),
                                    )
                                  else
                                    _ArcanaPowerTitle(
                                      card: active,
                                      count: widget.stock[active]!,
                                    ),
                                  const SizedBox(height: 8),
                                  Text(
                                    active == null
                                        ? (lesson != null
                                              ? (widget.held
                                                    ? s.reserveSlideLesson
                                                    : s.reserveTapLesson)
                                              : widget.stock.isEmpty
                                              ? s.reserveAllLocked
                                              : s.reserveWheelHint)
                                        : widget.powerFor(active),
                                    style: labelType.copyWith(
                                      color: ink,
                                      fontSize: 16,
                                      fontWeight: FontWeight.w500,
                                      height: 1.32,
                                      letterSpacing: 0,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  Positioned.fromRect(
                    rect: widget.anchor,
                    child: Semantics(
                      button: true,
                      label: s.reserveCancel,
                      onTap: widget.onCancel,
                      child: const SizedBox.expand(
                        key: Key('arcana-wheel-origin'),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget choice(AppLocalizations s, DisplayCard card) {
    final count = widget.stock[card];
    final name =
        card.localizedTitle(context) ?? DeckTradition.of(context).numeral(card);
    final selected = card == focused;
    return Semantics(
      button: true,
      enabled: count != null,
      selected: selected,
      sortKey: OrdinalSortKey(
        DeckTradition.of(context).position(card).toDouble(),
      ),
      label: count == null
          ? s.labelWithDetail(name, s.lockedPhase)
          : s.reserveStock(name, count),
      hint: count == null ? null : widget.powerFor(card),
      onTap: count == null ? null : () => selectCard(card),
      excludeSemantics: true,
      child: FocusableActionDetector(
        enabled: count != null,
        onShowFocusHighlight: (show) {
          if (show) preview(card);
        },
        actions: {
          ActivateIntent: CallbackAction<ActivateIntent>(
            onInvoke: (_) {
              selectCard(card);
              return null;
            },
          ),
        },
        child: _WheelSymbol(
          key: ValueKey('arcana-choice-${card.name}'),
          card: card,
          count: count,
          selected: selected || (focused == null && card == widget.lessonCard),
        ),
      ),
    );
  }

  void selectCard(DisplayCard card) {
    preview(card);
    if (widget.canPlace && (widget.stock[card] ?? 0) > 0) widget.onChoose(card);
  }
}

class _WheelSymbol extends StatelessWidget {
  const _WheelSymbol({
    required this.card,
    required this.count,
    required this.selected,
    super.key,
  });
  final DisplayCard card;
  final int? count;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context)!;
    return SizedBox.expand(
      child: Container(
        padding: const EdgeInsets.all(2.5),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: count == null
              ? Color.lerp(ricePaper, mutedInk, .42)
              : ricePaper,
          border: Border.all(color: ink, width: 2),
        ),
        foregroundDecoration: selected
            ? BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: gold,
                  width: 3,
                  strokeAlign: BorderSide.strokeAlignInside,
                ),
              )
            : null,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(3, 0, 3, 9),
              child: Opacity(
                opacity: count == null ? .43 : 1,
                child: ArcanaSymbol(card),
              ),
            ),
            Align(
              alignment: Alignment.bottomCenter,
              child: count == null
                  ? const Icon(Icons.lock_outline, color: ink, size: 14)
                  : Container(
                      height: 15,
                      constraints: const BoxConstraints(
                        minWidth: 24,
                        maxWidth: 40,
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      decoration: BoxDecoration(
                        color: count! > 0 ? washIndigo : mutedInk,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          s.puzzleIndex(count!),
                          style: boardValueType(13).copyWith(color: ricePaper),
                        ),
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ArcanaPowerTitle extends StatelessWidget {
  const _ArcanaPowerTitle({required this.card, required this.count});

  final DisplayCard card;
  final int count;

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context)!;
    final title = card.localizedTitle(context);
    final numeral = DeckTradition.of(context).numeral(card);
    final stockLabel = s.reserveStock(title ?? numeral, count);
    return Semantics(
      header: true,
      excludeSemantics: true,
      label: title != null && numeral.isNotEmpty
          ? s.labelWithDetail(numeral, stockLabel)
          : stockLabel,
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            alignment: Alignment.center,
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: washIndigo,
              border: Border.all(color: gold, width: 1.5),
            ),
            child: numeral.isEmpty
                ? ArcanaSymbol(card)
                : FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      numeral,
                      style: boardValueType(18)
                          .copyWith(color: ricePaper, height: 1),
                    ),
                  ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: title == null
                ? const SizedBox.shrink()
                : Text(
                    title,
                    style: boardValueType(20)
                        .copyWith(color: ink, height: 1.12),
                  ),
          ),
          const SizedBox(width: 8),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                key: const Key('arcana-reserve-count'),
                width: 30,
                height: 30,
                padding: const EdgeInsets.all(4),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: paleGold,
                  border: Border.all(color: mutedInk, width: 1.5),
                ),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    s.puzzleIndex(count),
                    style: boardValueType(17).copyWith(color: ink, height: 1),
                  ),
                ),
              ),
              const SizedBox(height: 2),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 78),
                child: Text(
                  s.inReserve,
                  textAlign: TextAlign.center,
                  style: labelType.copyWith(
                    color: mutedInk,
                    fontSize: 12,
                    height: 1.15,
                    letterSpacing: 0,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _WheelBackdrop extends CustomPainter {
  const _WheelBackdrop(this.layout, this.fade);
  final ArcanaWheelLayout layout;
  final double fade;
  @override
  void paint(Canvas canvas, Size size) {
    final hole = RRect.fromRectAndRadius(
      layout.anchor,
      const Radius.circular(6),
    );
    final mask = Path()
      ..fillType = PathFillType.evenOdd
      ..addRect(Offset.zero & size)
      ..addRRect(hole);
    canvas.drawPath(mask, Paint()..color = ink.withValues(alpha: .84 * fade));
    final pen = Paint()
      ..color = ricePaper.withValues(alpha: .9 * fade)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    canvas.drawRRect(hole, pen);
  }

  @override
  bool shouldRepaint(_WheelBackdrop old) =>
      old.fade != fade ||
      old.layout.anchor != layout.anchor ||
      old.layout.center != layout.center ||
      old.layout.diameter != layout.diameter;
}
