import 'package:flutter/widgets.dart';

const paper = Color(0xFFF5EDD9);
const parchment = Color(0xFFEDE1C3);
const ink = Color(0xFF252720);
const mutedInk = Color(0xFF645B4B);
const rule = Color(0xFFB8A98A);
const gold = Color(0xFFCA922F);
const paleGold = Color(0xFFF6D784);
const blue = Color(0xFF194D68);
const rust = Color(0xFF9F4027);
const ricePaper = Color(0xFFF9F6EE);
const washIndigo = Color(0xFF465E66);
const celadonWash = Color(0xFFE4E9DF);
const traceCopper = Color(0xFFBA592F);

abstract final class GameViewport {
  static bool isLarge(Size size) => size.shortestSide >= 600;

  static bool isPortraitTablet(Size size) =>
      size.width > 740 && size.height > size.width;

  static double dialogHeight(double height) =>
      (height * .70).clamp(360.0, 640.0);

  static double previewWidth(Size size) => !isLarge(size)
      ? 358
      : size.width > 740
      ? 576
      : 466;
}

abstract final class BoardStyle {
  static const _iconPercent = int.fromEnvironment(
    'TAROT_ICON_PERCENT',
    defaultValue: 100,
  );
  static const iconScale = _iconPercent == 90
      ? .9
      : _iconPercent == 60
      ? .6
      : 1.0;

  static Widget scaleIcon(Widget child) => iconScale == 1
      ? child
      : Transform.scale(
          scale: iconScale,
          transformHitTests: false,
          child: child,
        );

  static const lightCell = Color(0xFFF9F6EC);
  static const shadedCell = Color(0xFFF5F2E9);
  static const targetCell = Color(0xFFEFE4CB);
  static const gridInk = Color(0xFFCEC9BC);
  static const spacing = 10.0;
  static const frameWidth = 1.4;
  static const outerPadding = 16.0;
  static const headerWidth = 526.0;
  static const resultMinHeight = 200.0;
  static const resultMinWidth = 250.0;
  static const gridGutter = 6.0;
  static const sceneGap = 4.0;
  static const maxCellSide = 72.0;
  static const maxGridSide = 480.0;
  static const trayInset = 10.0;
  static const minSceneHeight = 54.0;
  static const statusHeight = 48.0;
  static const readoutHeight = statusHeight - 4;
  static const railGap = 2.0;
  static const sceneAllowance =
      readoutHeight + 2 * trayInset - statusHeight - 2 * railGap;
  static const goalIconSize = 24.0;

  static const controlSize = 48.0;
  static const tileUnits = 100.0;
  static const fixtureInset = .08;
  static const pieceScale = 1.42;
  static const hitRadius = .42;
  static const hintTail = 7.0;
  static const hintMargin = 4.0;
  static const hintWidth = 300.0;
  static const hintPadding = EdgeInsets.symmetric(horizontal: 16, vertical: 12);
  static const fadeHaloRadius = 24.0;
  static const fadeHaloTravel = 12.0;
  static const fadeHaloStroke = 3.0;
  static const fadeHaloOpacity = .72;
}

abstract final class CampaignStyle {
  static const maxWidth = 460.0;
  static const phaseSpacing = 212.0;
  static const minimumPhaseSpacing = 115.0;
  static const phaseSpacingFraction = .305;
  static const lowerMargin = 160.0;
  static const upperMargin = 110.0;
  static const medallion = 62.0;
  static const medallionAspectRatio = 1.32;
  static const medallionWidth = medallion * medallionAspectRatio;
  static const phaseNumberSize = 34.0;
}

class GameMotion extends InheritedWidget {
  const GameMotion({
    required this.fast,
    required this.onFastModeChanged,
    required super.child,
    super.key,
  });

  static const defaultFast = true;
  final bool fast;
  final ValueChanged<bool> onFastModeChanged;

  static GameMotion of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<GameMotion>()!;

  static bool isFast(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<GameMotion>()?.fast ??
      defaultFast;

  static Duration durationOf(BuildContext context, Duration normal) =>
      isFast(context) ? normal ~/ 2 : normal;

  @override
  bool updateShouldNotify(GameMotion oldWidget) =>
      fast != oldWidget.fast ||
      onFastModeChanged != oldWidget.onFastModeChanged;
}

abstract final class BoardMotion {
  static const coverDuration = Duration(milliseconds: 400);
  static double refillOffset(int rows, double progress) {
    if (rows == 0 || progress >= 1) return 0;
    const landing = .55;
    if (progress < landing) {
      final remaining = 1 - progress / landing;
      return -rows * remaining * remaining;
    }
    final rebound = (progress - landing) / (1 - landing);
    return -.055 * 4 * rebound * (1 - rebound);
  }
}
