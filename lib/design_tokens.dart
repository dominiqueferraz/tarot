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
const traceCopper = Color(0xFFBA592F);

abstract final class BoardStyle {
  static const spacing = 10.0;
  static const frameWidth = 1.4;
  static const outerPadding = 16.0;
  static const headerWidth = 526.0;
  static const resultMinHeight = 200.0;
  static const resultMinWidth = 250.0;
  static const gridGutter = 6.0;
  static const sceneGap = 4.0;
  static const trayInset = 4.0;
  static const compactStatusHeight = 40.0;
  static const statusHeight = 48.0;
  static const headingStatusHeight = 24.0;
  static const portraitTargetCellPitch = 40.0;

  static const controlSize = 56.0;
  static const tileUnits = 100.0;
  static const fixtureInset = .08;
  static const pieceScale = 1.42;
  static const abstractPieceScale = 1.26;
  static const hitRadius = .42;
  static const hintTail = 7.0;
  static const hintMargin = 4.0;
  static const hintWidth = 208.0;
  static const hintTypeSize = 13.0;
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
  static const phaseNumberSize = 34.0;
}

class GameMotion extends InheritedWidget {
  const GameMotion({required this.fast, required super.child, super.key});

  final bool fast;

  static bool isFast(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<GameMotion>()?.fast ?? false;

  static Duration durationOf(BuildContext context, Duration normal) =>
      isFast(context) ? normal ~/ 2 : normal;

  @override
  bool updateShouldNotify(GameMotion oldWidget) => fast != oldWidget.fast;
}

abstract final class BoardMotion {
  static const fall = Duration(milliseconds: 530);
  static const caneFall = Duration(milliseconds: 900);
  static const scene = Duration(milliseconds: 720);
  static const rejected = Duration(milliseconds: 180);
  static const guideLead = .40;
  static const guideStep = .33;
  static const guidePause = 1.05;
  static const fadeCueFraction = .60;
  static const _ordinaryRelease = .22;
  static const _ordinarySwapStart = .70;

  static double releaseFraction(bool caneMotion) =>
      caneMotion ? .56 : _ordinaryRelease;

  static double markerSwapStart(double release) =>
      release +
      (1 - release) *
          (_ordinarySwapStart - _ordinaryRelease) /
          (1 - _ordinaryRelease);

  static double markerSwapProgress(
    double frame,
    int index,
    int count, {
    required double release,
  }) {
    final start = markerSwapStart(release);
    final slice = (1 - start) / count;
    return Interval(
      start + index * slice,
      start + (index + 1) * slice,
      curve: Curves.easeInOut,
    ).transform(frame);
  }
}

abstract final class SceneLayout {
  static const width = 600.0;
  static const height = 110.0;
  static const ratio = width / height;
  static const ridgeTrail = [
    Offset(142, 98),
    Offset(232, 96),
    Offset(321, 75),
    Offset(397, 54),
    Offset(478, 73),
    Offset(543, 94),
  ];
  static const ridgeMarkerFoot = Offset(397, 58);
  static const quayLampFoot = Offset(275, 57);
  static const quayFool = Offset(166, 84);
  static const quayMooring = Offset(294, 84);
}

abstract final class SceneLight {
  static const lampScale = .66;
  static const lampFullScale = 1.04;
  static const lampFootOffset = 21.0;
  static const ridgeGlowRadius = 66.0;
  static const quayGlowRadius = 92.0;
  static const glowStops = [0.0, .40, 1.0];
  static const flareThreshold = .55;
  static const flareFullRadius = 17.0;
}
