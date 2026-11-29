import 'package:material_ui/material_ui.dart';

import '../l10n/generated/app_localizations.dart';
import '../visuals.dart';
import 'puzzle_definition.dart';

enum BoardTargetPlacement {
  footer,
  side,
  exact,
  exactStacked;

  bool get stacked => this == side || this == exactStacked;

  Rect get counterBounds => switch (this) {
    footer => const Rect.fromLTRB(.08, .66, .92, .92),
    side => const Rect.fromLTRB(.53, .40, .92, .92),
    exact => const Rect.fromLTRB(.08, .08, .50, .34),
    exactStacked => const Rect.fromLTRB(.08, .08, .50, .46),
  };

  Rect get suitBounds => switch (this) {
    footer || side => const Rect.fromLTRB(.62, .08, .92, .38),
    exact || exactStacked => const Rect.fromLTRB(.52, .08, .92, .42),
  };

  Rect get fixtureBounds => switch (this) {
    footer => const Rect.fromLTRB(.08, .08, .62, .66),
    side => const Rect.fromLTRB(.08, .12, .50, .92),
    exact => const Rect.fromLTRB(.08, .46, .92, .92),
    exactStacked => const Rect.fromLTRB(.08, .46, .92, .92),
  };
}

Rect targetCellRect(Rect bounds, double pitch, {Offset origin = Offset.zero}) =>
    Rect.fromLTRB(
      origin.dx + bounds.left * pitch,
      origin.dy + bounds.top * pitch,
      origin.dx + bounds.right * pitch,
      origin.dy + bounds.bottom * pitch,
    );

TextStyle boardCounterType(double size, {Color color = ink}) => TextStyle(
  color: color,
  fontSize: size,
  fontWeight: FontWeight.w700,
  height: 1.06,
  fontFeatures: const [FontFeature.tabularFigures()],
);

Map<int, BoardTargetPlacement> boardTargetPlacements(
  BuildContext context,
  AppLocalizations strings,
  PuzzleDefinition puzzle,
  double pitch,
) {
  final painter = TextPainter(
    textDirection: Directionality.of(context),
    textScaler: TextScaler.noScaling,
    locale: Localizations.maybeLocaleOf(context),
  );
  bool fits(PuzzleTarget target, BoardTargetPlacement placement) {
    painter.text = TextSpan(
      text: strings.targetProgress(target.quota, target.quota),
      style: DefaultTextStyle.of(context).style.merge(boardCounterType(11)),
    );
    painter.layout();
    return painter.width + 4 <= pitch * placement.counterBounds.width;
  }

  final stackTotals = puzzle.targets.values.any(
    (target) => !target.isExact && !fits(target, BoardTargetPlacement.footer),
  );
  final placements = <int, BoardTargetPlacement>{
    for (final entry in puzzle.targets.entries)
      entry.key: entry.value.isExact
          ? (fits(entry.value, BoardTargetPlacement.exact)
                ? BoardTargetPlacement.exact
                : BoardTargetPlacement.exactStacked)
          : (stackTotals
                ? BoardTargetPlacement.side
                : BoardTargetPlacement.footer),
  };
  painter.dispose();
  return placements;
}

class BoardTargetCounter extends StatelessWidget {
  const BoardTargetCounter({
    required this.valueKey,
    required this.value,
    required this.pitch,
    required this.placement,
    required this.abstractStyle,
    this.previewing = false,
    this.onWater = false,
    super.key,
  });

  final Key valueKey;
  final String value;
  final double pitch;
  final BoardTargetPlacement placement;
  final bool abstractStyle;
  final bool previewing;
  final bool onWater;

  @override
  Widget build(BuildContext context) {
    final stacked = placement.stacked && value.contains('/');
    final size = (pitch * .27).clamp(11.0, 16.0);
    final color = !previewing && (onWater || abstractStyle) ? paper : ink;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: onWater
            ? (previewing ? const Color(0xFFD4ECE3) : const Color(0xCC23464D))
            : previewing
            ? paleGold
            : abstractStyle
            ? ink
            : const Color(0xFFFFF3D8),
        borderRadius: BorderRadius.circular(
          onWater ? 8 : (abstractStyle ? 2 : 4),
        ),
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: stacked ? 1 : 2),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Stack(
            children: [
              Text(
                stacked ? value.replaceFirst('/', '\n') : value,
                key: valueKey,
                textAlign: TextAlign.center,
                textScaler: TextScaler.noScaling,
                style: boardCounterType(
                  size,
                  color: color,
                ).copyWith(height: stacked ? 1.18 : 1.06),
              ),
              if (stacked)
                Positioned.fill(
                  child: Center(
                    child: SizedBox(
                      width: double.infinity,
                      height: .7,
                      child: ColoredBox(color: color.withValues(alpha: .65)),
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
