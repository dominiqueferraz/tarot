import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../artwork.dart';
import '../l10n/generated/app_localizations.dart';
import 'puzzle_definition.dart';
import 'stroke.dart';
import 'tableau_art.dart';

({String title, String objective}) puzzleWords(
  AppLocalizations strings,
  PuzzleTextKey key,
) => switch (key) {
  PuzzleTextKey.archive051 => (
    title: strings.archive051Title,
    objective: strings.archive051Objective,
  ),
  PuzzleTextKey.archive052 => (
    title: strings.archive052Title,
    objective: strings.archive052Objective,
  ),
  PuzzleTextKey.archive053 => (
    title: strings.archive053Title,
    objective: strings.archive053Objective,
  ),
  PuzzleTextKey.archive054 => (
    title: strings.archive054Title,
    objective: strings.archive054Objective,
  ),
  PuzzleTextKey.archive055 => (
    title: strings.archive055Title,
    objective: strings.archive055Objective,
  ),
  PuzzleTextKey.archive056 => (
    title: strings.archive056Title,
    objective: strings.archive056Objective,
  ),
  PuzzleTextKey.archive057 => (
    title: strings.archive057Title,
    objective: strings.archive057Objective,
  ),
  PuzzleTextKey.archive058 => (
    title: strings.archive058Title,
    objective: strings.archive058Objective,
  ),
  PuzzleTextKey.archive059 => (
    title: strings.archive059Title,
    objective: strings.archive059Objective,
  ),
  PuzzleTextKey.archive060 => (
    title: strings.archive060Title,
    objective: strings.archive060Objective,
  ),
  PuzzleTextKey.archive061 => (
    title: strings.archive061Title,
    objective: strings.archive061Objective,
  ),
  PuzzleTextKey.archive062 => (
    title: strings.archive062Title,
    objective: strings.archive062Objective,
  ),
  PuzzleTextKey.archive063 => (
    title: strings.archive063Title,
    objective: strings.archive063Objective,
  ),
  PuzzleTextKey.archive064 => (
    title: strings.archive064Title,
    objective: strings.archive064Objective,
  ),
  PuzzleTextKey.archive065 => (
    title: strings.archive065Title,
    objective: strings.archive065Objective,
  ),
  PuzzleTextKey.archive066 => (
    title: strings.archive066Title,
    objective: strings.archive066Objective,
  ),
  PuzzleTextKey.archive067 => (
    title: strings.archive067Title,
    objective: strings.archive067Objective,
  ),
  PuzzleTextKey.archive068 => (
    title: strings.archive068Title,
    objective: strings.archive068Objective,
  ),
  PuzzleTextKey.archive069 => (
    title: strings.archive069Title,
    objective: strings.archive069Objective,
  ),
  PuzzleTextKey.archive070 => (
    title: strings.archive070Title,
    objective: strings.archive070Objective,
  ),
  PuzzleTextKey.archive071 => (
    title: strings.archive071Title,
    objective: strings.archive071Objective,
  ),
  PuzzleTextKey.archive072 => (
    title: strings.archive072Title,
    objective: strings.archive072Objective,
  ),
  PuzzleTextKey.archive073 => (
    title: strings.archive073Title,
    objective: strings.archive073Objective,
  ),
  PuzzleTextKey.archive074 => (
    title: strings.archive074Title,
    objective: strings.archive074Objective,
  ),
  PuzzleTextKey.archive075 => (
    title: strings.archive075Title,
    objective: strings.archive075Objective,
  ),
  PuzzleTextKey.orchard076 => (
    title: strings.orchard076Title,
    objective: strings.orchard076Objective,
  ),
  PuzzleTextKey.orchard077 => (
    title: strings.orchard077Title,
    objective: strings.orchard077Objective,
  ),
  PuzzleTextKey.orchard078 => (
    title: strings.orchard078Title,
    objective: strings.orchard078Objective,
  ),
  PuzzleTextKey.orchard079 => (
    title: strings.orchard079Title,
    objective: strings.orchard079Objective,
  ),
  PuzzleTextKey.orchard080 => (
    title: strings.orchard080Title,
    objective: strings.orchard080Objective,
  ),
  PuzzleTextKey.orchard081 => (
    title: strings.orchard081Title,
    objective: strings.orchard081Objective,
  ),
  PuzzleTextKey.orchard082 => (
    title: strings.orchard082Title,
    objective: strings.orchard082Objective,
  ),
  PuzzleTextKey.orchard083 => (
    title: strings.orchard083Title,
    objective: strings.orchard083Objective,
  ),
  PuzzleTextKey.orchard084 => (
    title: strings.orchard084Title,
    objective: strings.orchard084Objective,
  ),
  PuzzleTextKey.orchard085 => (
    title: strings.orchard085Title,
    objective: strings.orchard085Objective,
  ),
  PuzzleTextKey.orchard086 => (
    title: strings.orchard086Title,
    objective: strings.orchard086Objective,
  ),
  PuzzleTextKey.orchard087 => (
    title: strings.orchard087Title,
    objective: strings.orchard087Objective,
  ),
  PuzzleTextKey.orchard088 => (
    title: strings.orchard088Title,
    objective: strings.orchard088Objective,
  ),
  PuzzleTextKey.orchard089 => (
    title: strings.orchard089Title,
    objective: strings.orchard089Objective,
  ),
  PuzzleTextKey.orchard090 => (
    title: strings.orchard090Title,
    objective: strings.orchard090Objective,
  ),
  PuzzleTextKey.orchard091 => (
    title: strings.orchard091Title,
    objective: strings.orchard091Objective,
  ),
  PuzzleTextKey.orchard092 => (
    title: strings.orchard092Title,
    objective: strings.orchard092Objective,
  ),
  PuzzleTextKey.orchard093 => (
    title: strings.orchard093Title,
    objective: strings.orchard093Objective,
  ),
  PuzzleTextKey.orchard094 => (
    title: strings.orchard094Title,
    objective: strings.orchard094Objective,
  ),
  PuzzleTextKey.orchard095 => (
    title: strings.orchard095Title,
    objective: strings.orchard095Objective,
  ),
  PuzzleTextKey.orchard096 => (
    title: strings.orchard096Title,
    objective: strings.orchard096Objective,
  ),
  PuzzleTextKey.orchard097 => (
    title: strings.orchard097Title,
    objective: strings.orchard097Objective,
  ),
  PuzzleTextKey.orchard098 => (
    title: strings.orchard098Title,
    objective: strings.orchard098Objective,
  ),
  PuzzleTextKey.orchard099 => (
    title: strings.orchard099Title,
    objective: strings.orchard099Objective,
  ),
  PuzzleTextKey.bridge101 => (
    title: strings.bridge101Title,
    objective: strings.bridge101Objective,
  ),
  PuzzleTextKey.bridge102 => (
    title: strings.bridge102Title,
    objective: strings.bridge102Objective,
  ),
  PuzzleTextKey.bridge103 => (
    title: strings.bridge103Title,
    objective: strings.bridge103Objective,
  ),
  PuzzleTextKey.bridge104 => (
    title: strings.bridge104Title,
    objective: strings.bridge104Objective,
  ),
  PuzzleTextKey.bridge105 => (
    title: strings.bridge105Title,
    objective: strings.bridge105Objective,
  ),
  PuzzleTextKey.bridge106 => (
    title: strings.bridge106Title,
    objective: strings.bridge106Objective,
  ),
  PuzzleTextKey.bridge107 => (
    title: strings.bridge107Title,
    objective: strings.bridge107Objective,
  ),
  PuzzleTextKey.bridge108 => (
    title: strings.bridge108Title,
    objective: strings.bridge108Objective,
  ),
  PuzzleTextKey.bridge109 => (
    title: strings.bridge109Title,
    objective: strings.bridge109Objective,
  ),
  PuzzleTextKey.bridge110 => (
    title: strings.bridge110Title,
    objective: strings.bridge110Objective,
  ),
  PuzzleTextKey.bridge111 => (
    title: strings.bridge111Title,
    objective: strings.bridge111Objective,
  ),
  PuzzleTextKey.bridge112 => (
    title: strings.bridge112Title,
    objective: strings.bridge112Objective,
  ),
  PuzzleTextKey.bridge113 => (
    title: strings.bridge113Title,
    objective: strings.bridge113Objective,
  ),
  PuzzleTextKey.bridge114 => (
    title: strings.bridge114Title,
    objective: strings.bridge114Objective,
  ),
  PuzzleTextKey.bridge115 => (
    title: strings.bridge115Title,
    objective: strings.bridge115Objective,
  ),
  PuzzleTextKey.bridge116 => (
    title: strings.bridge116Title,
    objective: strings.bridge116Objective,
  ),
  PuzzleTextKey.bridge117 => (
    title: strings.bridge117Title,
    objective: strings.bridge117Objective,
  ),
  PuzzleTextKey.bridge118 => (
    title: strings.bridge118Title,
    objective: strings.bridge118Objective,
  ),
  PuzzleTextKey.bridge119 => (
    title: strings.bridge119Title,
    objective: strings.bridge119Objective,
  ),
  PuzzleTextKey.lovers141 => (
    title: strings.lovers141Title,
    objective: strings.lovers141Objective,
  ),
  PuzzleTextKey.lovers142 => (
    title: strings.lovers142Title,
    objective: strings.lovers142Objective,
  ),
  PuzzleTextKey.lovers143 => (
    title: strings.lovers143Title,
    objective: strings.lovers143Objective,
  ),
  PuzzleTextKey.lovers144 => (
    title: strings.lovers144Title,
    objective: strings.lovers144Objective,
  ),
  PuzzleTextKey.lovers145 => (
    title: strings.lovers145Title,
    objective: strings.lovers145Objective,
  ),
  PuzzleTextKey.lovers146 => (
    title: strings.lovers146Title,
    objective: strings.lovers146Objective,
  ),
  PuzzleTextKey.lovers147 => (
    title: strings.lovers147Title,
    objective: strings.lovers147Objective,
  ),
  PuzzleTextKey.lovers148 => (
    title: strings.lovers148Title,
    objective: strings.lovers148Objective,
  ),
  PuzzleTextKey.lovers149 => (
    title: strings.lovers149Title,
    objective: strings.lovers149Objective,
  ),
  PuzzleTextKey.lovers150 => (
    title: strings.lovers150Title,
    objective: strings.lovers150Objective,
  ),
  PuzzleTextKey.lovers151 => (
    title: strings.lovers151Title,
    objective: strings.lovers151Objective,
  ),
  PuzzleTextKey.lovers152 => (
    title: strings.lovers152Title,
    objective: strings.lovers152Objective,
  ),
  PuzzleTextKey.lovers153 => (
    title: strings.lovers153Title,
    objective: strings.lovers153Objective,
  ),
  PuzzleTextKey.lovers154 => (
    title: strings.lovers154Title,
    objective: strings.lovers154Objective,
  ),
  PuzzleTextKey.lovers155 => (
    title: strings.lovers155Title,
    objective: strings.lovers155Objective,
  ),
  PuzzleTextKey.lovers156 => (
    title: strings.lovers156Title,
    objective: strings.lovers156Objective,
  ),
  PuzzleTextKey.lovers157 => (
    title: strings.lovers157Title,
    objective: strings.lovers157Objective,
  ),
  PuzzleTextKey.lovers158 => (
    title: strings.lovers158Title,
    objective: strings.lovers158Objective,
  ),
  PuzzleTextKey.lovers159 => (
    title: strings.lovers159Title,
    objective: strings.lovers159Objective,
  ),
  PuzzleTextKey.lovers160 => (
    title: strings.lovers160Title,
    objective: strings.lovers160Objective,
  ),
  PuzzleTextKey.foundry121 => (
    title: strings.foundry121Title,
    objective: strings.foundry121Objective,
  ),
  PuzzleTextKey.foundry122 => (
    title: strings.foundry122Title,
    objective: strings.foundry122Objective,
  ),
  PuzzleTextKey.foundry123 => (
    title: strings.foundry123Title,
    objective: strings.foundry123Objective,
  ),
  PuzzleTextKey.foundry124 => (
    title: strings.foundry124Title,
    objective: strings.foundry124Objective,
  ),
  PuzzleTextKey.foundry125 => (
    title: strings.foundry125Title,
    objective: strings.foundry125Objective,
  ),
  PuzzleTextKey.foundry126 => (
    title: strings.foundry126Title,
    objective: strings.foundry126Objective,
  ),
  PuzzleTextKey.foundry127 => (
    title: strings.foundry127Title,
    objective: strings.foundry127Objective,
  ),
  PuzzleTextKey.foundry128 => (
    title: strings.foundry128Title,
    objective: strings.foundry128Objective,
  ),
  PuzzleTextKey.foundry129 => (
    title: strings.foundry129Title,
    objective: strings.foundry129Objective,
  ),
  PuzzleTextKey.foundry130 => (
    title: strings.foundry130Title,
    objective: strings.foundry130Objective,
  ),
  PuzzleTextKey.foundry131 => (
    title: strings.foundry131Title,
    objective: strings.foundry131Objective,
  ),
  PuzzleTextKey.foundry132 => (
    title: strings.foundry132Title,
    objective: strings.foundry132Objective,
  ),
  PuzzleTextKey.foundry133 => (
    title: strings.foundry133Title,
    objective: strings.foundry133Objective,
  ),
  PuzzleTextKey.foundry134 => (
    title: strings.foundry134Title,
    objective: strings.foundry134Objective,
  ),
  PuzzleTextKey.foundry135 => (
    title: strings.foundry135Title,
    objective: strings.foundry135Objective,
  ),
  PuzzleTextKey.foundry136 => (
    title: strings.foundry136Title,
    objective: strings.foundry136Objective,
  ),
  PuzzleTextKey.foundry137 => (
    title: strings.foundry137Title,
    objective: strings.foundry137Objective,
  ),
  PuzzleTextKey.foundry138 => (
    title: strings.foundry138Title,
    objective: strings.foundry138Objective,
  ),
  PuzzleTextKey.foundry139 => (
    title: strings.foundry139Title,
    objective: strings.foundry139Objective,
  ),
  PuzzleTextKey.foundry140 => (
    title: strings.foundry140Title,
    objective: strings.foundry140Objective,
  ),
  PuzzleTextKey.bridge120 => (
    title: strings.bridge120Title,
    objective: strings.bridge120Objective,
  ),
  PuzzleTextKey.orchard100 => (
    title: strings.orchard100Title,
    objective: strings.orchard100Objective,
  ),
  PuzzleTextKey.firstEmber => (
    title: strings.firstEmberTitle,
    objective: strings.firstEmberObjective,
  ),
  PuzzleTextKey.powderFold => (
    title: strings.powderFoldTitle,
    objective: strings.powderFoldObjective,
  ),
  PuzzleTextKey.fourMeasures => (
    title: strings.fourMeasuresTitle,
    objective: strings.fourMeasuresObjective,
  ),
  PuzzleTextKey.painterBasin => (
    title: strings.painterBasinTitle,
    objective: strings.painterBasinObjective,
  ),
  PuzzleTextKey.twoClocks => (
    title: strings.twoClocksTitle,
    objective: strings.twoClocksObjective,
  ),
  PuzzleTextKey.quietBench => (
    title: strings.quietBenchTitle,
    objective: strings.quietBenchObjective,
  ),
  PuzzleTextKey.stoneMortar => (
    title: strings.stoneMortarTitle,
    objective: strings.stoneMortarObjective,
  ),
  PuzzleTextKey.stoneSill => (
    title: strings.stoneSillTitle,
    objective: strings.stoneSillObjective,
  ),
  PuzzleTextKey.pigmentPress => (
    title: strings.pigmentPressTitle,
    objective: strings.pigmentPressObjective,
  ),
  PuzzleTextKey.inkChannels => (
    title: strings.inkChannelsTitle,
    objective: strings.inkChannelsObjective,
  ),
  PuzzleTextKey.heavyPress => (
    title: strings.heavyPressTitle,
    objective: strings.heavyPressObjective,
  ),
  PuzzleTextKey.sulfurLine => (
    title: strings.sulfurLineTitle,
    objective: strings.sulfurLineObjective,
  ),
  PuzzleTextKey.pastTheBend => (
    title: strings.pastTheBendTitle,
    objective: strings.pastTheBendObjective,
  ),
  PuzzleTextKey.dryChannel => (
    title: strings.dryChannelTitle,
    objective: strings.dryChannelObjective,
  ),
  PuzzleTextKey.secondProof => (
    title: strings.secondProofTitle,
    objective: strings.secondProofObjective,
  ),
  PuzzleTextKey.crossGrain => (
    title: strings.crossGrainTitle,
    objective: strings.crossGrainObjective,
  ),
  PuzzleTextKey.looseType => (
    title: strings.looseTypeTitle,
    objective: strings.looseTypeObjective,
  ),
  PuzzleTextKey.backRoom => (
    title: strings.backRoomTitle,
    objective: strings.backRoomObjective,
  ),
  PuzzleTextKey.theSill => (
    title: strings.theSillTitle,
    objective: strings.theSillObjective,
  ),
  PuzzleTextKey.visitor => (
    title: strings.visitorTitle,
    objective: strings.visitorObjective,
  ),
  PuzzleTextKey.tray => (
    title: strings.trayTitle,
    objective: strings.trayObjective,
  ),
  PuzzleTextKey.printerLamp => (
    title: strings.printerLampTitle,
    objective: strings.printerLampObjective,
  ),
  PuzzleTextKey.oneWayIn => (
    title: strings.oneWayInTitle,
    objective: strings.oneWayInObjective,
  ),
  PuzzleTextKey.twoDoors => (
    title: strings.twoDoorsTitle,
    objective: strings.twoDoorsObjective,
  ),
  PuzzleTextKey.printersError => (
    title: strings.printersErrorTitle,
    objective: strings.printersErrorObjective,
  ),
  PuzzleTextKey.signPainter => (
    title: strings.signPainterTitle,
    objective: strings.signPainterObjective,
  ),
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
      6 => 'six',
      7 => 'seven',
      8 => 'eight',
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
