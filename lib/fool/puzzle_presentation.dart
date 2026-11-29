import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../artwork.dart';
import '../design_tokens.dart';
import '../l10n/generated/app_localizations.dart';
import 'puzzle_definition.dart';
import 'stroke.dart';
import 'tableau_art.dart';

({String title, String objective}) puzzleWords(
  AppLocalizations strings,
  PuzzleTextKey key,
) => switch (key) {
  PuzzleTextKey.fairFare => (
    title: strings.fairFareTitle,
    objective: strings.fairFareObjective,
  ),
  PuzzleTextKey.ferryBell => (
    title: strings.ferryBellTitle,
    objective: strings.ferryBellObjective,
  ),
  PuzzleTextKey.upperBasin => (
    title: strings.upperBasinTitle,
    objective: strings.upperBasinObjective,
  ),
  PuzzleTextKey.nightCord => (
    title: strings.nightCordTitle,
    objective: strings.nightCordObjective,
  ),
  PuzzleTextKey.bankPath => (
    title: strings.bankPathTitle,
    objective: strings.bankPathObjective,
  ),
  PuzzleTextKey.landingTable => (
    title: strings.landingTableTitle,
    objective: strings.landingTableObjective,
  ),
  PuzzleTextKey.foolsStep => (
    title: strings.foolsStepTitle,
    objective: strings.foolsStepObjective,
  ),
  PuzzleTextKey.lamplighter => (
    title: strings.lamplighterTitle,
    objective: strings.lamplighterObjective,
  ),
  PuzzleTextKey.highWater => (
    title: strings.highWaterTitle,
    objective: strings.highWaterObjective,
  ),
  PuzzleTextKey.mooring => (
    title: strings.mooringTitle,
    objective: strings.mooringObjective,
  ),
  PuzzleTextKey.ferrymansFare => (
    title: strings.ferrymansFareTitle,
    objective: strings.ferrymansFareObjective,
  ),
  PuzzleTextKey.marketDay => (
    title: strings.marketDayTitle,
    objective: strings.marketDayObjective,
  ),
  PuzzleTextKey.fairSplit => (
    title: strings.fairSplitTitle,
    objective: strings.fairSplitObjective,
  ),
  PuzzleTextKey.fromBehind => (
    title: strings.fromBehindTitle,
    objective: strings.fromBehindObjective,
  ),
  PuzzleTextKey.keepMeAPartner => (
    title: strings.keepMeAPartnerTitle,
    objective: strings.keepMeAPartnerObjective,
  ),
  PuzzleTextKey.nightFishing => (
    title: strings.nightFishingTitle,
    objective: strings.nightFishingObjective,
  ),
  PuzzleTextKey.brokenRoad => (
    title: strings.brokenRoadTitle,
    objective: strings.brokenRoadObjective,
  ),
  PuzzleTextKey.drawbridge => (
    title: strings.drawbridgeTitle,
    objective: strings.drawbridgeObjective,
  ),
  PuzzleTextKey.landingLight => (
    title: strings.landingLightTitle,
    objective: strings.landingLightObjective,
  ),
  PuzzleTextKey.acrossTheWeir => (
    title: strings.acrossTheWeirTitle,
    objective: strings.acrossTheWeirObjective,
  ),
  PuzzleTextKey.sharedBerth => (
    title: strings.sharedBerthTitle,
    objective: strings.sharedBerthObjective,
  ),
  PuzzleTextKey.quayAtDusk => (
    title: strings.quayAtDuskTitle,
    objective: strings.nightFishingObjective,
  ),
  PuzzleTextKey.brokenJetty => (
    title: strings.brokenJettyTitle,
    objective: strings.lampAndLineObjective,
  ),
  PuzzleTextKey.gatedCrossing => (
    title: strings.farBankTitle,
    objective: strings.gatedCrossingObjective,
  ),
  PuzzleTextKey.farBank => (
    title: strings.farBankTitle,
    objective: strings.farBankObjective,
  ),
  PuzzleTextKey.quayCord => (
    title: strings.quayCordTitle,
    objective: strings.quayCordObjective,
  ),
  PuzzleTextKey.twoPans => (
    title: strings.twoPansTitle,
    objective: strings.twoPansObjective,
  ),
  PuzzleTextKey.millBasins => (
    title: strings.millBasinsTitle,
    objective: strings.millBasinsObjective,
  ),
  PuzzleTextKey.acrossTheChannel => (
    title: strings.acrossTheChannelTitle,
    objective: strings.acrossTheChannelObjective,
  ),
  PuzzleTextKey.lampAndLine => (
    title: strings.lampAndLineTitle,
    objective: strings.lampAndLineObjective,
  ),
  PuzzleTextKey.theCrossing => (
    title: strings.theCrossingTitle,
    objective: strings.theCrossingObjective,
  ),
  PuzzleTextKey.slackWater => (
    title: strings.slackWaterTitle,
    objective: strings.slackWaterObjective,
  ),
  PuzzleTextKey.theTraveller => (
    title: strings.theTravellerTitle,
    objective: strings.theTravellerObjective,
  ),
};

String targetName(AppLocalizations strings, TargetLabel label) =>
    switch (label) {
      TargetLabel.trailMarker => strings.trailMarker,
      TargetLabel.quayLamp => strings.quayLamp,
      TargetLabel.millInlet => strings.millInlet,
      TargetLabel.bowCord => strings.bowCord,
      TargetLabel.sternCord => strings.sternCord,
      TargetLabel.westPan => strings.westPan,
      TargetLabel.eastPan => strings.eastPan,
      TargetLabel.marketLamp => strings.marketLamp,
      TargetLabel.marketInlet => strings.marketInlet,
      TargetLabel.paymentPan => strings.paymentPan,
      TargetLabel.westFloat => strings.westFloat,
      TargetLabel.eastFloat => strings.eastFloat,
      TargetLabel.westFacingLamp => strings.westFacingLamp,
      TargetLabel.landingBasin => strings.landingBasin,
      TargetLabel.harbourLamp => strings.harbourLamp,
      TargetLabel.mooringCord => strings.mooringCord,
      TargetLabel.farBankBell => strings.farBankBell,
      TargetLabel.nearBankBell => strings.nearBankBell,
      TargetLabel.drawbridgeInlet => strings.drawbridgeInlet,
      TargetLabel.floatingLantern => strings.floatingLantern,
      TargetLabel.weirCord => strings.weirCord,
      TargetLabel.floatingBarrel => strings.floatingBarrel,
      TargetLabel.landingLamp => strings.landingLamp,
      TargetLabel.skiffFare => strings.skiffFare,
      TargetLabel.passageCord => strings.passageCord,
      TargetLabel.outerTender => strings.outerTender,
      TargetLabel.innerTender => strings.innerTender,
    };

String aimDirectionName(AppLocalizations strings, BoardDirection direction) =>
    switch (direction) {
      BoardDirection.north => strings.aimUp,
      BoardDirection.east => strings.aimRight,
      BoardDirection.south => strings.aimDown,
      BoardDirection.west => strings.aimLeft,
    };

String targetAmount(AppLocalizations strings, TargetKind kind, int amount) =>
    switch (kind) {
      TargetKind.marker || TargetKind.lantern => strings.lightGoal(amount),
      TargetKind.inlet || TargetKind.barrel => strings.waterGoal(amount),
      TargetKind.cord => strings.strandAmount(amount),
      TargetKind.pan ||
      TargetKind.bell ||
      TargetKind.skiff => strings.coinAmount(amount),
    };

String suitName(AppLocalizations strings, Suit suit) => switch (suit) {
  Suit.wand => strings.wands,
  Suit.cup => strings.cups,
  Suit.sword => strings.swords,
  Suit.coin => strings.coins,
};

String suitNames(AppLocalizations strings, Iterable<Suit> suits) => suits
    .map((suit) => suitName(strings, suit))
    .reduce(strings.labelWithDetail);

String rankedPieceName(AppLocalizations strings, Suit suit, int value) =>
    strings.rankedPieceName(switch (value) {
      1 => 'ace',
      2 => 'two',
      3 => 'three',
      4 => 'four',
      _ => 'five',
    }, suitName(strings, suit));

String markerRequestLabel(
  AppLocalizations strings,
  PuzzleTarget target, {
  int progress = 0,
}) {
  final count = strings.targetProgress(progress, target.quota);
  final suit = target.suitAt(progress);
  if (suit == null) return count;
  final request = target.switchesSuit
      ? suitName(strings, suit)
      : rankedPieceName(strings, suit, target.rank);
  return strings.labelWithDetail(request, count);
}

List<Offset> suitOffsets(int count, double radius, {required double start}) =>
    List.generate(count, (index) {
      final angle = start + index * 2 * math.pi / count;
      return Offset(math.cos(angle) * radius, math.sin(angle) * radius);
    });

String difficultyName(AppLocalizations strings, PuzzleDifficulty difficulty) =>
    switch (difficulty) {
      PuzzleDifficulty.normal => strings.normalDifficulty,
      PuzzleDifficulty.hard => strings.hardDifficulty,
      PuzzleDifficulty.superHard => strings.superHardDifficulty,
    };

class ScoringSuits extends StatelessWidget {
  const ScoringSuits({
    required this.artwork,
    required this.suits,
    required this.strings,
    required this.size,
    this.rankedCards = const {},
    this.maxWidth = double.infinity,
    super.key,
  });

  static const symbolGap = 12.0;

  final Artwork artwork;
  final Set<Suit> suits;
  final AppLocalizations strings;
  final double size;
  final Set<({Suit suit, int rank})> rankedCards;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    final symbols =
        <({Key key, String label, CustomPainter painter, double width})>[
          for (final suit in suits)
            (
              key: Key('puzzle-suit-${suit.name}'),
              label: suitName(strings, suit),
              painter: ScoringSuitPainter(artwork, suit),
              width: ScoringSuitPainter(artwork, suit).widthFor(size),
            ),
          for (final (:suit, :rank) in rankedCards)
            (
              key: Key('puzzle-card-${suit.name}-$rank'),
              label: rankedPieceName(strings, suit, rank),
              painter: RankedPipsPainter(artwork, suit, rank),
              width: size,
            ),
        ];
    final gaps = math.max(0, symbols.length - 1);
    final spacing = math.min(symbolGap, maxWidth / (2 * math.max(1, gaps)));
    final naturalWidth = symbols.fold(
      0.0,
      (width, symbol) => width + symbol.width,
    );
    final availableWidth = maxWidth - gaps * spacing;
    final scale = math.min(1.0, availableWidth / math.max(naturalWidth, 1));
    return Row(
      key: const Key('fool-suit-panel'),
      mainAxisSize: MainAxisSize.min,
      spacing: spacing,
      children: [
        for (final symbol in symbols)
          Semantics(
            key: symbol.key,
            label: symbol.label,
            image: true,
            child: CustomPaint(
              size: Size(symbol.width * scale, size * scale),
              painter: symbol.painter,
            ),
          ),
      ],
    );
  }
}

class PuzzleIllustration extends StatelessWidget {
  const PuzzleIllustration({
    required this.artwork,
    required this.puzzle,
    this.progress = const {},
    this.motion = 0,
    this.lanternTravel = 0,
    this.markerPositions = const {},
    this.sceneFrame,
    super.key,
  });

  final Artwork artwork;
  final PuzzleDefinition puzzle;
  final Map<int, double> progress;
  final double motion;
  final double lanternTravel;
  final Map<int, Offset> markerPositions;
  final Rect? sceneFrame;

  @override
  Widget build(BuildContext context) {
    final targets = [
      for (final entry in puzzle.targets.entries)
        (target: entry.value, progress: progress[entry.key] ?? 0.0),
    ];
    double? targetProgress(TargetKind kind, {TargetLabel? label}) => targets
        .where(
          (entry) =>
              entry.target.kind == kind &&
              (label == null || entry.target.label == label),
        )
        .firstOrNull
        ?.progress;
    double progressOf(TargetKind kind, {TargetLabel? label}) =>
        targetProgress(kind, label: label) ?? 0;

    Offset positionOf(TargetLabel label) {
      final cell = puzzle.targets.entries
          .firstWhere((entry) => entry.value.label == label)
          .key;
      return markerPositions[cell] ??
          Offset(
            puzzle.size.columnOf(cell).toDouble(),
            puzzle.size.rowOf(cell).toDouble(),
          );
    }

    double landingTravel() {
      final marker = puzzle.movingMarkers.values.firstOrNull;
      if (marker is! MarkerCircuit) {
        return lanternTravel;
      }
      Offset origin(int cell) => Offset(
        puzzle.size.columnOf(cell).toDouble(),
        puzzle.size.rowOf(cell).toDouble(),
      );
      final start = origin(marker.start);
      final current = markerPositions[marker.start] ?? start;
      final extent = marker.cells
          .map((cell) => (origin(cell) - start).distance)
          .reduce(math.max);
      return ((current - start).distance / extent).clamp(0, 1);
    }

    final frame = sceneFrame;
    final sceneArtwork = frame == null
        ? artwork
        : artwork.withFoolScale((frame.width / 300).clamp(1.0, 1.4));
    final painter = switch (puzzle.scene) {
      PuzzleScene.ridge => RidgePainter(
        artwork: sceneArtwork,
        light: progressOf(TargetKind.marker),
        walk: motion,
      ),
      PuzzleScene.quay => QuayPainter(
        artwork: sceneArtwork,
        light: progressOf(TargetKind.lantern),
      ),
      PuzzleScene.mill => MillPainter(
        artwork: sceneArtwork,
        water: progressOf(TargetKind.inlet),
        motion: motion,
      ),
      PuzzleScene.dock => DockPainter(
        artwork: sceneArtwork,
        bow: progressOf(TargetKind.cord, label: TargetLabel.bowCord),
        stern: targetProgress(TargetKind.cord, label: TargetLabel.sternCord),
        motion: motion,
      ),
      PuzzleScene.market => MarketPainter(
        artwork: sceneArtwork,
        targets: targets,
        motion: motion,
      ),
      PuzzleScene.breadStall => BreadStallPainter(
        artwork: sceneArtwork,
        light: progressOf(TargetKind.lantern),
        water: progressOf(TargetKind.inlet),
        payment: progressOf(TargetKind.pan),
        motion: motion,
      ),
      PuzzleScene.sluice => SluicePainter(
        artwork: sceneArtwork,
        west: progressOf(TargetKind.inlet, label: TargetLabel.westFloat),
        east: progressOf(TargetKind.inlet, label: TargetLabel.eastFloat),
        motion: motion,
      ),
      PuzzleScene.lampPath => LampPathPainter(
        artwork: sceneArtwork,
        light: progressOf(TargetKind.lantern),
        walk: motion,
      ),
      PuzzleScene.fishingLanding => FishingLandingPainter(
        artwork: sceneArtwork,
        water: progressOf(TargetKind.inlet),
        walk: motion,
      ),
      PuzzleScene.nightFishing => NightFishingPainter(
        artwork: sceneArtwork,
        light: progressOf(TargetKind.lantern),
        cut: progressOf(TargetKind.cord),
        sail: motion,
      ),
      PuzzleScene.drawbridge => DrawbridgePainter(
        artwork: sceneArtwork,
        water: progressOf(TargetKind.inlet, label: TargetLabel.drawbridgeInlet),
        secondInlet: targetProgress(
          TargetKind.inlet,
          label: TargetLabel.landingBasin,
        ),
        motion: motion,
      ),
      PuzzleScene.landingLight => LandingLightPainter(
        artwork: sceneArtwork,
        light: progressOf(TargetKind.lantern),
        travel: landingTravel(),
        walk: motion,
      ),
      PuzzleScene.acrossTheWeir => WeirPainter(
        artwork: sceneArtwork,
        cut: targetProgress(TargetKind.cord),
        water: progressOf(TargetKind.barrel),
        barrelPosition: positionOf(TargetLabel.floatingBarrel),
        settle: motion,
      ),
      PuzzleScene.farBank => FarBankPainter(
        artwork: sceneArtwork,
        light: targetProgress(TargetKind.lantern),
        cut: targetProgress(TargetKind.cord),
        fare: progressOf(TargetKind.skiff),
        berth: positionOf(TargetLabel.skiffFare),
      ),
      PuzzleScene.sharedBerth => SharedBerthPainter(
        artwork: sceneArtwork,
        cut: progressOf(TargetKind.cord),
        outerFare: progressOf(TargetKind.skiff, label: TargetLabel.outerTender),
        innerFare: progressOf(TargetKind.skiff, label: TargetLabel.innerTender),
        outerBerth: positionOf(TargetLabel.outerTender),
        innerBerth: positionOf(TargetLabel.innerTender),
      ),
      PuzzleScene.brokenRoad => BrokenRoadPainter(
        artwork: sceneArtwork,
        rung: progressOf(TargetKind.bell, label: TargetLabel.farBankBell) >= 1,
        nearBellRung: switch (targetProgress(
          TargetKind.bell,
          label: TargetLabel.nearBankBell,
        )) {
          final value? => value >= 1,
          null => null,
        },
        motion: motion,
      ),
    };
    return CustomPaint(
      painter: frame == null ? painter : _FramedScenePainter(painter, frame),
    );
  }
}

class _FramedScenePainter extends CustomPainter {
  const _FramedScenePainter(this.painter, this.frame);

  final CustomPainter painter;
  final Rect frame;

  @override
  void paint(Canvas canvas, Size size) {
    final scale = math.min(
      size.width / frame.width,
      size.height / frame.height,
    );
    canvas.save();
    canvas.clipRect(Offset.zero & size);
    canvas.translate(
      (size.width - frame.width * scale) / 2 - frame.left * scale,
      (size.height - frame.height * scale) * .82 - frame.top * scale,
    );
    canvas.scale(scale);
    canvas.clipRect(frame);
    painter.paint(canvas, const Size(SceneLayout.width, SceneLayout.height));
    canvas.restore();
  }

  @override
  bool shouldRepaint(_FramedScenePainter oldDelegate) =>
      oldDelegate.frame != frame ||
      oldDelegate.painter.runtimeType != painter.runtimeType ||
      painter.shouldRepaint(oldDelegate.painter);
}
