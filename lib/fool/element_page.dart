import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart' show listEquals;
import 'package:flutter/gestures.dart'
    show PointerEvent, kPrimaryButton, kTouchSlop;
import 'package:flutter/semantics.dart' show OrdinalSortKey;
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../artwork.dart';
import '../campaign/cascade_audio.dart';
import '../diagnostics/board_metrics.dart';
import '../diagnostics/touch_trace.dart';
import '../dialogs.dart';
import '../display_card.dart';
import '../illustrated_chrome.dart';
import '../l10n/generated/app_localizations.dart';
import '../lives.dart';
import '../lives_indicator.dart';
import '../visuals.dart';
import 'arcana_reserve.dart';
import 'board_footprint.dart';
import 'chapter_painting.dart';
import 'companion_motion.dart';
import 'element_audio.dart';
import 'element_deal.dart';
import 'element_level.dart';
import 'element_wheel_art.dart';
import 'guide_hint.dart';
import 'ink_art.dart';
import 'active_deal.dart';
import 'help_progress.dart';
import 'mechanic_pages.dart';
import 'illustrated_board_layout.dart';
import 'hatch_slide.dart';
import 'puzzle_definition.dart';
import 'puzzle_presentation.dart';
import 'shape_feedback.dart';
import 'stroke.dart' show BoardSize, StrokeShape;
import 'stroke_input.dart';
import 'suit_art.dart';
import 'trace_halo.dart';

part 'companion_trail.dart';
part 'companion_art.dart';
part 'arcana_wheel.dart';
part 'element_help.dart';
part 'element_reserve_bar.dart';
part 'element_archive_art.dart';
part 'element_orchard_art.dart';
part 'element_magician_art.dart';
part 'element_iron_art.dart';
part 'element_hermit_art.dart';

String elementName(
  AppLocalizations s,
  ElementTile tile, [
  DeckTradition tradition = DeckTradition.marseille,
]) {
  if (tile.pip) return suitName(s, Suit.read(tile.symbol));
  if (tile.stamped) {
    return s.labelWithDetail(s.elementStamped, elementName(s, tile.cardSuit!));
  }
  if (tile.frozen) {
    return s.labelWithDetail(s.archiveIce, elementName(s, tile.cardSuit!));
  }
  if (tile.cardSuit case final suit?) {
    return rankedPieceName(s, Suit.read(suit.symbol), tile.rank);
  }
  if (tile.grain) {
    return switch (tile.hits) {
      3 => s.elementCrystal,
      2 => s.elementHalf,
      _ => s.elementFresh,
    };
  }
  if (tile.isSulfur) {
    return tile == ElementTile.sulfur || tile == ElementTile.kindling
        ? s.elementSulfurFresh
        : s.elementSulfurKindled;
  }
  return switch (tile) {
    ElementTile.copperOre => s.orchardOre,
    ElementTile.moltenCopper => s.orchardMolten,
    ElementTile.copperIngot => s.orchardIngot,
    ElementTile.gold => s.justiceGold,
    ElementTile.nugget => s.justiceNugget,
    ElementTile.lead => s.chariotLead,
    ElementTile.justice => s.justiceCard,
    ElementTile.wheel => s.wheelOfFortuneCard,
    ElementTile.antimony => s.antimony,
    ElementTile.shield => s.shield,
    ElementTile.cogwheel => s.cogwheel,
    ElementTile.hermit => s.hermitCard,
    ElementTile.phosphorus => s.phosphorusWhite,
    ElementTile.phosphorusRed => s.phosphorusRed,
    ElementTile.phosphorusViolet => s.phosphorusViolet,
    ElementTile.phosphorusBlack => s.phosphorusBlack,
    ElementTile.chariot => s.chariotCard,
    ElementTile.nine => s.chariotNine,
    ElementTile.ten => s.justiceTen,
    ElementTile.silver => s.loversSilver,
    ElementTile.lovers => s.riderLoversCard,
    ElementTile.tin => s.foundryTin,
    ElementTile.pope => tradition.pope(s),
    ElementTile.emperor => s.emperorCard,
    ElementTile.empress => s.empressCard,
    ElementTile.press => s.orchardPress,
    ElementTile.mercury => s.archiveMercury,
    ElementTile.cracked => s.archiveCracked,
    ElementTile.popessRow => s.archiveBookRow(tradition.shortPopess(s)),
    ElementTile.popessColumn => s.archiveBookColumn(tradition.shortPopess(s)),
    ElementTile.iron => s.bridgeIron,
    ElementTile.warpedIron => s.bridgeWarpedIron,
    ElementTile.stone => s.elementStone,
    ElementTile.wild => s.elementWild,
    ElementTile.magician => s.winterMagician,
    ElementTile.blank => s.elementBlank,
    ElementTile.water => s.elementWater,
    ElementTile.fool => s.foolChapter,
    _ => tile.symbol,
  };
}

String elementGoalName(AppLocalizations s, ElementTile tile) {
  if (tile.grain) return s.elementSalt;
  if (tile.isPhosphorus) return s.hermitPhosphorus;
  if (tile.isSulfur) return s.elementSulfur;
  return switch (tile) {
    ElementTile.two => s.helpTwoTitle,
    ElementTile.three => s.helpThreeTitle,
    ElementTile.four => s.helpFourTitle,
    ElementTile.five => s.archiveFive,
    ElementTile.six => s.orchardSix,
    ElementTile.seven => s.foundrySeven,
    ElementTile.eight => s.loversEight,
    ElementTile.copperOre => s.orchardCopper,
    _ => elementName(s, tile),
  };
}

String elementObjective(AppLocalizations strings, PuzzleDefinition puzzle) =>
    switch (puzzle.textKey) {
      PuzzleTextKey.foolsStep => strings.foolsStepErrand,
      PuzzleTextKey.lamplighter => strings.lamplighterErrand,
      PuzzleTextKey.highWater => strings.highWaterErrand,
      PuzzleTextKey.quayCord => strings.quayCordErrand,
      PuzzleTextKey.ferrymansFare => strings.ferrymansFareErrand,
      PuzzleTextKey.fairFare => strings.fairFareErrand,
      PuzzleTextKey.quayAtDusk => strings.quayAtDuskErrand,
      PuzzleTextKey.brokenJetty => strings.brokenJettyErrand,
      PuzzleTextKey.nightFishing => strings.nightFishingErrand,
      PuzzleTextKey.marketDay => strings.marketDayErrand,
      PuzzleTextKey.theCrossing => strings.theCrossingErrand,
      PuzzleTextKey.ferryBell => strings.ferryBellErrand,
      PuzzleTextKey.upperBasin => strings.upperBasinErrand,
      PuzzleTextKey.nightCord => strings.nightCordErrand,
      PuzzleTextKey.bankPath => strings.bankPathErrand,
      PuzzleTextKey.drawbridge => strings.drawbridgeErrand,
      PuzzleTextKey.brokenRoad => strings.brokenRoadErrand,
      PuzzleTextKey.acrossTheChannel => strings.acrossTheChannelErrand,
      PuzzleTextKey.lampAndLine => strings.lampAndLineErrand,
      PuzzleTextKey.mooring => strings.mooringErrand,
      PuzzleTextKey.landingLight => strings.landingLightErrand,
      PuzzleTextKey.slackWater => strings.slackWaterErrand,
      PuzzleTextKey.landingTable => strings.landingTableErrand,
      PuzzleTextKey.gatedCrossing => strings.gatedCrossingErrand,
      _ => puzzleWords(strings, puzzle.textKey).objective,
    };

extension CompanionWords on Companion {
  ({String name, String home, String hint}) words(AppLocalizations s) =>
      switch (this) {
        Companion.puppy => (name: s.puppy, home: s.kennel, hint: s.puppyHint),
        Companion.kitten => (
          name: s.kittenName,
          home: s.kittenHome,
          hint: s.kittenHint,
        ),
        Companion.owlet => (
          name: s.owletName,
          home: s.owletHome,
          hint: s.owletHint,
        ),
        Companion.eaglet => (
          name: s.eagletName,
          home: s.eagletHome,
          hint: s.eagletHint,
        ),
        Companion.ram => (name: s.ramName, home: s.ramHome, hint: s.ramHint),
        Companion.elephant => (
          name: s.elephantName,
          home: s.elephantHome,
          hint: s.elephantHint,
        ),
        Companion.squirrel => (
          name: s.squirrelName,
          home: s.squirrelHome,
          hint: s.squirrelHint,
        ),
        Companion.moth => (
          name: s.mothName,
          home: s.mothHome,
          hint: s.mothHint,
        ),
        Companion.magpie => (
          name: s.magpieName,
          home: s.magpieHome,
          hint: s.magpieHint,
        ),
        Companion.foals => (
          name: s.foalsName,
          home: s.foalsHome,
          hint: s.foalsHint,
        ),
        Companion.serpents => (
          name: s.serpentsName,
          home: s.serpentsHome,
          hint: s.serpentsHint,
        ),
      };
}

void showElementHelp(
  BuildContext context,
  Set<HelpMechanic> revealed,
  Artwork artwork,
  PuzzleCatalog catalog, [
  Companion? companion,
  BoardMetrics? metrics,
  bool legacySquirrel = false,
]) {
  final s = AppLocalizations.of(context)!;
  final rules = <(HelpMechanic?, String, String)>[
    (null, s.helpTraceTab, s.elementTrace),
    if (revealed.contains(HelpMechanic.elementShapes))
      (
        HelpMechanic.elementShapes,
        s.helpRectanglesTitle,
        s.elementRectangleRule,
      ),
    if (revealed.contains(HelpMechanic.elementWater))
      (HelpMechanic.elementWater, s.elementWater, s.elementWaterRule),
    if (revealed.contains(HelpMechanic.elementSlide))
      (HelpMechanic.elementSlide, s.elementSlide, s.elementSlideRule),
    if (revealed.contains(HelpMechanic.elementBlank))
      (HelpMechanic.elementBlank, s.elementBlank, s.elementCardRule),
    if (revealed.contains(HelpMechanic.elementTwo))
      (HelpMechanic.elementTwo, s.helpTwoTitle, s.elementTwo),
    if (revealed.contains(HelpMechanic.elementThree))
      (HelpMechanic.elementThree, s.helpThreeTitle, s.elementThree),
    if (revealed.contains(HelpMechanic.elementCascade))
      (HelpMechanic.elementCascade, s.helpCascadesTitle, s.elementCascadeRule),
    if (revealed.contains(HelpMechanic.elementDiamond))
      (
        HelpMechanic.elementDiamond,
        s.helpDiamondsTitle,
        '${s.elementDiamond} ${s.elementStrokeDirection}',
      ),
    if (revealed.contains(HelpMechanic.elementRankGoals))
      (
        HelpMechanic.elementRankGoals,
        s.elementRankGoals,
        s.elementRankGoalRule,
      ),
    if (revealed.contains(HelpMechanic.elementSalt))
      (HelpMechanic.elementSalt, s.elementSalt, s.elementSaltRule),
    if (revealed.contains(HelpMechanic.elementSaltShapes))
      (
        HelpMechanic.elementSaltShapes,
        s.helpSaltShapesTitle,
        s.elementSaltShapeRule,
      ),
    if (revealed.contains(HelpMechanic.elementFool))
      (HelpMechanic.elementFool, s.foolChapter, s.elementRenew),
    if (revealed.contains(HelpMechanic.arcanaReserve))
      (HelpMechanic.arcanaReserve, s.reserveTitle, s.reserveRule),
    if (revealed.contains(HelpMechanic.elementFour))
      (HelpMechanic.elementFour, s.helpFourTitle, s.elementFour),
    if (revealed.contains(HelpMechanic.elementSulfur))
      (HelpMechanic.elementSulfur, s.elementSulfur, s.elementSulfurRule),
    if (revealed.contains(HelpMechanic.elementSpark))
      (HelpMechanic.elementSpark, s.elementSpark, s.elementSparkRule),
    if (revealed.contains(HelpMechanic.elementStone))
      (HelpMechanic.elementStone, s.elementStone, s.elementStoneRule),
    if (revealed.contains(HelpMechanic.elementStamped))
      (HelpMechanic.elementStamped, s.elementStamped, s.elementStampedRule),
    if (revealed.contains(HelpMechanic.elementMagician))
      (HelpMechanic.elementMagician, s.elementTransmute, s.elementMagicianHint),
    if (revealed.contains(HelpMechanic.elementMercury))
      (HelpMechanic.elementMercury, s.archiveMercury, s.archiveMercuryRule),
    if (revealed.contains(HelpMechanic.elementIce))
      (
        HelpMechanic.elementIce,
        s.archiveIce,
        revealed.contains(HelpMechanic.elementPopess)
            ? '${s.archiveIceRule} ${s.archiveIceBook}'
            : s.archiveIceRule,
      ),
    if (revealed.contains(HelpMechanic.elementFive))
      (HelpMechanic.elementFive, s.archiveFive, s.archiveFiveRule),
    if (revealed.contains(HelpMechanic.elementPopess))
      (
        HelpMechanic.elementPopess,
        DeckTradition.of(context).popess(s),
        s.archiveBookHelp,
      ),
    if (revealed.contains(HelpMechanic.elementCracked))
      (HelpMechanic.elementCracked, s.archiveCracked, s.archiveCrackedRule),
    if (revealed.contains(HelpMechanic.elementCopper))
      (HelpMechanic.elementCopper, s.orchardCopper, s.orchardCopperRule),
    if (revealed.contains(HelpMechanic.elementRoot))
      (HelpMechanic.elementRoot, s.orchardRoot, s.orchardRootRule),
    if (revealed.contains(HelpMechanic.elementSix))
      (HelpMechanic.elementSix, s.orchardSix, s.orchardSixRule),
    if (revealed.contains(HelpMechanic.elementEmpress))
      (HelpMechanic.elementEmpress, s.empressCard, s.orchardGrowRule),
    if (revealed.contains(HelpMechanic.elementPress))
      (HelpMechanic.elementPress, s.orchardPress, s.orchardPressRule),
    if (revealed.contains(HelpMechanic.elementIron))
      (
        HelpMechanic.elementIron,
        s.bridgeIron,
        s.bridgeIronRule(DeckTradition.of(context).shortPopess(s)),
      ),
    if (revealed.contains(HelpMechanic.elementEmperor))
      (HelpMechanic.elementEmperor, s.emperorOrder, s.emperorOrderRule),
    if (revealed.contains(HelpMechanic.elementTin))
      (HelpMechanic.elementTin, s.foundryTin, s.foundryTinRule),
    if (revealed.contains(HelpMechanic.elementSeven))
      (HelpMechanic.elementSeven, s.foundrySeven, s.foundrySevenRule),
    if (revealed.contains(HelpMechanic.elementPope))
      (HelpMechanic.elementPope, s.foundryRite, s.foundryRiteRule),
    if (revealed.contains(HelpMechanic.elementSilver))
      (HelpMechanic.elementSilver, s.loversSilver, s.loversSilverRule),
    if (revealed.contains(HelpMechanic.elementInk))
      (HelpMechanic.elementInk, s.justiceInk, s.justiceInkRule),
    if (revealed.contains(HelpMechanic.elementEight))
      (HelpMechanic.elementEight, s.loversEight, s.loversEightRule),
    if (revealed.contains(HelpMechanic.elementLovers))
      (HelpMechanic.elementLovers, s.loversAttraction, s.loversAttractionRule),
    if (revealed.contains(HelpMechanic.elementLead))
      (HelpMechanic.elementLead, s.chariotLead, s.chariotLeadRule),
    if (revealed.contains(HelpMechanic.elementNine))
      (HelpMechanic.elementNine, s.chariotNine, s.chariotNineRule),
    if (revealed.contains(HelpMechanic.elementAdvance))
      (HelpMechanic.elementAdvance, s.chariotAdvance, s.chariotAdvanceRule),
    if (revealed.contains(HelpMechanic.elementShield))
      (HelpMechanic.elementShield, s.shield, s.shieldRule),
    if (revealed.contains(HelpMechanic.elementGold))
      (HelpMechanic.elementGold, s.justiceGold, s.justiceGoldRule),
    if (revealed.contains(HelpMechanic.elementTen))
      (HelpMechanic.elementTen, s.justiceTen, s.justiceTenRule),
    if (revealed.contains(HelpMechanic.elementEqualize))
      (HelpMechanic.elementEqualize, s.justiceEqualize, s.justiceEqualizeRule),
    if (revealed.contains(HelpMechanic.elementPhosphorus))
      (HelpMechanic.elementPhosphorus, s.hermitPhosphorus, s.phosphorusRule),
    if (revealed.contains(HelpMechanic.elementCogwheel))
      (HelpMechanic.elementCogwheel, s.cogwheel, s.cogwheelRule),
    if (revealed.contains(HelpMechanic.elementSolitude))
      (HelpMechanic.elementSolitude, s.hermitSolitude, s.hermitSolitudeRule),
    if (revealed.contains(HelpMechanic.elementAntimony))
      (HelpMechanic.elementAntimony, s.antimony, s.antimonyRule),
    if (revealed.contains(HelpMechanic.elementRevolution))
      (HelpMechanic.elementRevolution, s.revolution, s.revolutionRule),
  ];
  final examples = _HelpMove.examples(catalog);
  final topics = [
    for (final rule in rules) ...[
      rule.$1?.name ?? 'trace',
      if (rule.$1 == HelpMechanic.arcanaReserve) 'reservePlacement',
    ],
  ];
  showDeckDialog<void>(
    context: context,
    builder: (context) => MechanicPages([
      for (final (topic, title, caption) in rules) ...[
        (
          title,
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 12,
            children: [
              if (examples[topic]?.first case final example?)
                if (topic == HelpMechanic.arcanaReserve)
                  _ReserveCascadeDemo(example, artwork)
                else
                  _ElementDemo(example, artwork),
              Text(caption),
              for (final example
                  in (examples[topic] ?? const <_HelpMove>[]).skip(1))
                _ElementDemo(example, artwork),
              if (topic == null) ...[
                if (companion != null)
                  Text(
                    companion == Companion.magpie ||
                            companion == Companion.moth ||
                            companion == Companion.squirrel && !legacySquirrel
                        ? companion.words(s).hint
                        : s.companionRule,
                  ),
                Text(s.elementGoalRule),
                Text(s.resultScoreRule),
              ],
              if (topic == HelpMechanic.elementBlank) ...[
                if (revealed.contains(HelpMechanic.elementBlastBlank)) ...[
                  if (examples[HelpMechanic.elementBlastBlank]?.first
                      case final demo?)
                    _ElementDemo(demo, artwork),
                  Text(s.elementBlastAbsorption),
                ],
              ],
              if (topic == HelpMechanic.elementCascade &&
                  revealed.contains(HelpMechanic.elementMercury))
                Text(s.elementReactionPreview),
              if (topic == HelpMechanic.elementShapes &&
                  revealed.contains(HelpMechanic.elementBlank))
                Text(s.shapeCardsRule),
              if ((topic == HelpMechanic.elementShapes ||
                      topic == HelpMechanic.elementDiamond) &&
                  revealed.contains(HelpMechanic.elementSalt))
                Text(s.elementShapeHits),
              if (topic == HelpMechanic.arcanaReserve) Text(s.reserveDrawRule),
              if (topic == HelpMechanic.elementMagician)
                Text(s.elementWildcardRule),
              if (topic == HelpMechanic.elementIce) Text(s.archiveIceLimits),
              if (topic == HelpMechanic.elementRevolution &&
                  revealed.contains(HelpMechanic.elementShield) &&
                  revealed.contains(HelpMechanic.elementCogwheel))
                Text(s.revolutionObstacles),
              if (topic == HelpMechanic.elementSalt) const SaltStages(),
              if (topic == HelpMechanic.elementCopper)
                _ElementStages(artwork, const [
                  ElementTile.copperOre,
                  ElementTile.moltenCopper,
                  ElementTile.copperIngot,
                  ElementTile.coin,
                ]),
              if (topic == HelpMechanic.elementPhosphorus)
                _ElementStages(artwork, const [
                  ElementTile.phosphorus,
                  ElementTile.phosphorusRed,
                  ElementTile.phosphorusViolet,
                  ElementTile.phosphorusBlack,
                ]),
              if ((topic == HelpMechanic.elementDiamond ||
                      topic == HelpMechanic.elementPhosphorus) &&
                  revealed.contains(HelpMechanic.elementPhosphorus))
                Text(s.phosphorusDiamond),
              if (topic == HelpMechanic.elementSulfur) SulfurStages(artwork),
            ],
          ),
        ),
        if (topic == HelpMechanic.arcanaReserve)
          (
            s.reservePlacementTitle,
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 12,
              children: [
                _ReservePlacementDemo(artwork),
                Text(s.reservePlacementRule),
              ],
            ),
          ),
      ],
    ], onRead: (i) => metrics?.count('help', topics[i])),
  );
}

class SaltStages extends StatelessWidget {
  const SaltStages({super.key});

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context)!;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final tile in [
          ElementTile.salt,
          ElementTile.semi,
          ElementTile.crystal,
        ])
          Expanded(
            child: Column(
              children: [
                SizedBox.square(dimension: 36, child: _SaltGlyph(tile.hits)),
                Text(
                  elementName(s, tile, DeckTradition.of(context)),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class SulfurStages extends StatelessWidget {
  const SulfurStages(this.artwork, {super.key});
  final Artwork artwork;

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context)!;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final (name, icon) in [
          (s.elementSulfurFresh, ElementGlyph(ElementTile.sulfur, artwork)),
          (s.elementSulfurKindled, ElementGlyph(ElementTile.kindled, artwork)),
          (s.elementSulfurFlame, const CustomPaint(painter: _SulfurFlame(.5))),
        ])
          Expanded(
            child: Column(
              children: [
                SizedBox.square(dimension: 36, child: icon),
                Text(name, textAlign: TextAlign.center),
              ],
            ),
          ),
      ],
    );
  }
}

class ElementGoals extends StatelessWidget {
  const ElementGoals(
    this.puzzle,
    this.artwork, {
    this.progress,
    this.companionHome = false,
    this.attachedFoals = const {},
    this.escape,
    this.preview = false,
    super.key,
  });

  double get _iconSize => preview ? 34 : BoardStyle.goalIconSize;

  final bool companionHome;
  final Set<bool> attachedFoals;
  final Animation<double>? escape;
  final bool preview;

  final PuzzleDefinition puzzle;
  final Artwork artwork;
  final Map<ElementTile, int>? progress;

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context)!;
    final chapter = ChapterTheme.of(context);
    final goals = puzzle.elements.goals;
    final animal = puzzle.elements.companion;
    final icon = animal == Companion.foals
        ? const Size(44, 40)
        : animal?.goal.fit(40);
    final extra = icon == null ? 0.0 : icon.width - _iconSize;
    return ConstrainedBox(
      constraints: BoxConstraints(
        maxWidth:
            (goals.length + (animal != null ? 1 : 0)) *
                (preview ? 88.0 : BoardStyle.readoutHeight) +
            extra,
      ),
      child: SizedBox(
        height: preview ? 60 : BoardStyle.readoutHeight,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final available = constraints.maxWidth - goals.length;
            final slot = preview
                ? (available - extra) / (goals.length + 1)
                : (available - (icon?.width ?? 0) + _iconSize / 2) /
                      (goals.length + .5);
            return Row(
              children: [
                if (animal != null && icon != null)
                  SizedBox(
                    width: math.max(0, available - slot * goals.length),
                    child: Semantics(
                      label: animal.words(s).name,
                      checked: companionHome,
                      child: Align(
                        alignment: preview
                            ? Alignment.center
                            : Alignment.centerLeft,
                        child: _companionIcon(animal.goal, icon),
                      ),
                    ),
                  ),
                for (final (index, goal) in goals.entries.indexed) ...[
                  if (index > 0 || animal != null)
                    VerticalDivider(
                      width: 1,
                      thickness: .75,
                      indent: preview ? 5 : 10,
                      endIndent: preview ? 5 : 10,
                      color: chapter.accent.withValues(
                        alpha: preview ? .55 : .43,
                      ),
                    ),
                  Expanded(child: _goal(s, chapter, goal.key, goal.value)),
                ],
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _companionIcon(_CompanionSprite sprite, Size size) {
    if (sprite == _CompanionSprite.foalPair) {
      final portrait = CustomPaint(
        size: Size.square(size.height),
        painter: _CompanionGoal(sprite, artwork.image(Art.foalTeam)),
      );
      return SizedBox.fromSize(
        key: const Key('companion-goal'),
        size: size,
        child: Stack(
          alignment: Alignment.center,
          children: [
            for (final dark in [false, true])
              Opacity(
                opacity: attachedFoals.contains(dark) ? .34 : 1,
                child: ClipPath(clipper: _FoalProfile(dark), child: portrait),
              ),
          ],
        ),
      );
    }
    Widget icon(bool home) => Opacity(
      key: const Key('companion-goal'),
      opacity: home ? .34 : 1,
      child: CustomPaint(
        size: size,
        painter: _CompanionGoal(
          sprite,
          artwork.image(
            sprite == _CompanionSprite.magpieNestFull
                ? Art.magpie
                : Art.companions,
          ),
        ),
      ),
    );
    final animation = escape;
    if (animation == null) return icon(companionHome);
    return AnimatedBuilder(
      animation: animation,
      builder: (_, _) {
        final progress = _CompanionTrail.walkOut.transform(animation.value);
        final light = math.sin(progress * math.pi);
        return DecoratedBox(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: paleGold.withValues(alpha: light),
                blurRadius: 7,
                spreadRadius: 3,
              ),
            ],
          ),
          child: icon(progress == 0),
        );
      },
    );
  }

  Widget _goal(
    AppLocalizations s,
    ChapterPainting chapter,
    ElementTile tile,
    int quota,
  ) {
    final remaining = (quota - (progress?[tile] ?? 0)).clamp(0, quota);
    final name = elementGoalName(s, tile);
    return Semantics(
      label: tile.numbered
          ? s.elementRankGoalRemaining(name, remaining)
          : s.elementGoalRemaining(name, remaining),
      excludeSemantics: true,
      child: Column(
        children: [
          SizedBox.square(
            key: ValueKey('goal-icon-${tile.symbol}'),
            dimension: _iconSize,
            child: tile.pip
                ? CustomPaint(
                    painter: ScoringSuitPainter(
                      artwork,
                      Suit.read(tile.symbol),
                    ),
                  )
                : ElementGlyph(
                    tile.isPhosphorus ? ElementTile.phosphorusBlack : tile,
                    artwork,
                  ),
          ),
          Expanded(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                s.puzzleIndex(remaining),
                key: ValueKey('goal-remaining-${tile.symbol}'),
                style: boardValueType(
                  preview ? 22 : 18,
                  color: chapter.ink,
                ).copyWith(height: 1),
                maxLines: 1,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class ElementPage extends StatefulWidget {
  const ElementPage({
    this.active,
    required this.puzzle,
    required this.artwork,
    required this.lives,
    required this.onClear,
    this.onSound,
    this.musicPosition,
    required this.helpProgress,
    required this.catalog,
    this.reward,
    this.fragmentReward,
    this.reserve,
    this.earnedArcana = const [],
    super.key,
  });
  final ActiveDeal? active;
  final PuzzleDefinition puzzle;
  final Artwork artwork;
  final LifePool lives;
  final HelpProgress helpProgress;
  final PuzzleCatalog catalog;
  final ValueChanged<int> onClear;
  final ValueChanged<BoardNote>? onSound;
  final Duration Function()? musicPosition;
  final Future<void> Function(BuildContext)? reward;
  final Widget? fragmentReward;
  final ArcanaReserve? reserve;
  final List<ElementTile> earnedArcana;
  @override
  State<ElementPage> createState() => _ElementPageState();
}

Widget _turnBoard(
  Widget board,
  BoardSize size,
  List<int> path,
  double progress,
) {
  final angle = math.pi / 2 * Curves.easeInOut.transform(progress);
  final aspect = size.columns / size.rows;
  final scale =
      1 / (math.cos(angle) + math.sin(angle) * math.max(aspect, 1 / aspect));
  return Transform.scale(
    scale: scale,
    child: Transform.rotate(
      angle: path.length == 2 ? angle : -angle,
      child: board,
    ),
  );
}

class _ElementPageState extends State<ElementPage>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  Offset? previousSample;
  final _touches = <int, TouchTrace>{};
  final _restingTouches = <int, Offset>{};
  bool withinTapSlop = false;
  late var deal = widget.active?.elements ?? ElementDeal(widget.puzzle);
  List<int> path = [];
  bool _companionHintDismissed = false;
  late final _cascadeSounds = CascadeSounds(
    int.tryParse(widget.puzzle.id) ?? 0,
  );
  late final _feedback = BoardFeedback(
    (sound) => _playSound(sound, layer: SoundLayer.closure),
  );
  int? pointer;
  ({int pointer, int cell, Offset start})? _otherTouch;
  var keyboardCell = 0;
  bool leaving = false, allowPop = false;
  final focus = FocusNode();
  ElementStroke? firing;
  MercurySpread? spreading;
  bool settlingBeforeSpread = false;
  bool settling = false;
  bool shuffled = false;
  int? _cascadeChoiceCell;
  ElementTile? _wheelLesson;
  String? _notice;
  final _awards = <DisplayCard>[];
  Set<int> _powerHighlights = const {};
  double? _rolledChance;
  Timer? _gaugeTimer, _awardTimer;
  final _awardTooltip = OverlayPortalController();
  bool _showSuggestions = false;
  bool _explainedChance = false;
  bool _flashAward = false;
  bool get hasReserve =>
      widget.reserve != null && widget.earnedArcana.isNotEmpty;

  bool get _canSuggest =>
      deal.level.suggestions.isNotEmpty &&
      (widget.puzzle.id != ArcanaReserve.debut || hasReserve);

  ElementStroke? get _suggestion {
    if (!_showSuggestions || deal.moves >= deal.level.suggestions.length) {
      return null;
    }
    final stroke = deal.inspect(deal.level.suggestions[deal.moves]);
    if (deal.puzzle.textKey == PuzzleTextKey.hermit206 &&
        deal.moves == 1 &&
        (stroke == null ||
            stroke.kind != ElementMove.tap ||
            deal.board[stroke.path.first].rank != 2 ||
            !stroke.cells.any((i) => deal.board[i] == ElementTile.cogwheel))) {
      return null;
    }
    return stroke;
  }

  final _surfaceKey = GlobalKey();
  Rect? _wheelAnchor;

  void _playSound(BoardSound sound, {SoundLayer layer = SoundLayer.motion}) {
    widget.onSound?.call(
      _cascadeSounds.effect(
        sound,
        widget.musicPosition?.call() ?? Duration.zero,
        layer: layer,
      ),
    );
  }

  void _playWave(WaveAudio wave) {
    widget.onSound?.call(wave.lead);
    if (wave.detail case final detail?) widget.onSound?.call(detail);
  }

  void _openWheel(Rect globalAnchor) {
    _playSound(BoardSound.wheel);
    final box = _surfaceKey.currentContext!.findRenderObject() as RenderBox;
    setState(() {
      _wheelAnchor =
          box.globalToLocal(globalAnchor.topLeft) & globalAnchor.size;
      _flashAward = false;
      _clearNotice();
      path = [];
    });
  }

  void _closeWheel() {
    if (_wheelAnchor == null) return;
    setState(() {
      _wheelAnchor = null;
      path = [];
      _endPointer();
    });
    focus.requestFocus();
  }

  void _chooseArcana(DisplayCard card) {
    final tile = widget.earnedArcana.firstWhere(
      (tile) => _displayCard(tile) == card,
    );
    _closeWheel();
    if (resolving) return;
    final cell = widget.reserve!.placeRandomly(deal, tile);
    if (cell == null) return;
    widget.active?.place(tile, cell);
    _feedback.move();
    _playSound(BoardSound.place, layer: SoundLayer.lead);
    setState(() {
      _powerHighlights = {cell};
      _wheelLesson = null;
      _showSuggestions = false;
      _showNotice(
        AppLocalizations.of(context)!.reserveLanded(
          card.localizedTitle(context)!,
          deal.size.cellLabel(cell),
        ),
      );
    });
  }

  void _endPointer() {
    pointer = null;
    previousSample = null;
    _touches.clear();
    _restingTouches.clear();
    _otherTouch = null;
  }

  void _cancelPointer(String reason) {
    if (_wheelAnchor != null) {
      _closeWheel();
    } else if (pointer != null) {
      if (_touches[pointer] case final trace?) {
        widget.active?.cancelTouch(path, reason, trace.encode());
      }
      _feedback.update(null);
      setState(() {
        _endPointer();
        path = [];
      });
    }
  }

  @override
  void didChangeMetrics() => _cancelPointer('metrics');

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _foreground = state == AppLifecycleState.resumed;
    _syncClock();
    if (state != AppLifecycleState.resumed) _cancelPointer('lifecycle');
  }

  List<int>? _running;
  bool _wanderPending = false;
  bool get _escaping =>
      _running != null &&
      identical(_running, deal.wander) &&
      deal.escapeTile != null;
  bool get _leavingHome => _wanderPending && deal.escapeTile != null;
  List<int>? _arrived;
  bool get resolving =>
      _wanderPending ||
      _running != null ||
      firing != null ||
      spreading != null ||
      settling ||
      _cascadeChoiceCell != null;
  int get _phaseNumber => widget.catalog.puzzles.indexOf(widget.puzzle) + 1;
  ElementRefill? get currentRefill => firing?.resolutions[_wave].refillBefore;
  Duration _fallDuration(Map<int, int> falls) => deal.level.crossesHatch(falls)
      ? const Duration(milliseconds: 440)
      : normalFall;
  static const normalFall = Duration(milliseconds: 260);
  static const formationFall = Duration(milliseconds: 440);
  int _wave = 0;
  bool _falling = false;
  late final evaporation = AnimationController(vsync: this);

  BoardMetrics? get _metrics => widget.active?.metrics;
  bool _foreground = true;
  bool _visible = false;
  bool _ready = false;

  void _syncClock() {
    final clock = _metrics?.decision;
    if (clock == null) return;
    if (_visible &&
        _foreground &&
        _ready &&
        _cascadeChoiceCell == null &&
        !deal.finished) {
      clock.start();
    } else {
      clock.stop();
    }
  }

  void _startMetrics() {
    final metrics = _metrics;
    if (metrics == null) return;
    _feedback.report = metrics.count;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || metrics != _metrics) return;
      _ready = true;
      _syncClock();
    });
  }

  void _frameTimes(List<ui.FrameTiming> frames) {
    if (_visible && _foreground && !deal.finished) _metrics?.frames(frames);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _visible = ModalRoute.isCurrentOf(context) ?? true;
    _syncClock();
    _feedback.enabled = SettingsScope.maybeOf(context)?.hapticsEnabled ?? true;
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    if (_metrics != null) {
      WidgetsBinding.instance.addTimingsCallback(_frameTimes);
    }
    _startMetrics();
    _showSuggestions = _canSuggest;
    if (hasReserve) widget.helpProgress.reveal({HelpMechanic.arcanaReserve});
    _revealLesson();
  }

  Set<HelpMechanic> get _lessonTopics {
    final lesson = deal.tutorialStep;
    return HelpMechanic.elementLesson(
      deal,
      lesson == null ? null : deal.inspect(lesson),
    );
  }

  void _revealLesson() => widget.helpProgress.reveal(
    _lessonTopics..remove(HelpMechanic.elementCascade),
  );

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    if (_metrics != null) {
      WidgetsBinding.instance.removeTimingsCallback(_frameTimes);
    }
    _gaugeTimer?.cancel();
    _awardTimer?.cancel();
    _feedback.dispose();
    evaporation.dispose();
    focus.dispose();
    super.dispose();
  }

  Future<void> leave() async {
    if (_wheelAnchor != null) {
      _closeWheel();
      return;
    }
    if (leaving || resolving) return;
    _cancelPointer('leave');
    leaving = true;
    final s = AppLocalizations.of(context)!;
    final go =
        deal.finished ||
        await showDialog<bool>(
              context: context,
              builder: (c) => PaperDialog(
                level: _phaseNumber,
                title: s.leavePuzzleTitle,
                content: LifeDialogContent(
                  lives: widget.lives,
                  message: s.leavePuzzleWarning,
                ),
                actions: [
                  DialogAction(
                    label: s.keepPlaying,
                    onPressed: () => Navigator.pop(c, false),
                  ),
                  DialogAction(
                    label: s.returnToPath,
                    onPressed: () => Navigator.pop(c, true),
                  ),
                ],
              ),
            ) ==
            true;
    if (!mounted) return;
    if (!go) {
      leaving = false;
      return;
    }

    if (!deal.finished) {
      widget.active?.clear();
      widget.lives.loseLife();
    }
    setState(() => allowPop = true);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) Navigator.pop(context);
    });
  }

  Future<void> _travel({required bool arriving}) async {
    final steps = _running!.length - 1;
    final animal = deal.animal!;
    final escaping = _escaping;
    final duration = _CompanionTrail.duration(
      steps,
      arriving,
      animal,
      leaving: escaping,
    );
    final cues = CompanionSounds(animal, steps);
    evaporation.duration = GameMotion.durationOf(
      context,
      escaping
          ? duration * (1 / (1 - _CompanionTrail.walkOut.begin))
          : duration,
    );
    void play() {
      final t = escaping
          ? _CompanionTrail.walkOut.transform(evaporation.value)
          : evaporation.value;
      final fraction =
          t * duration.inMilliseconds / _CompanionTrail._walk(steps);
      if (cues.advance(fraction, arriving: arriving) case final note?) {
        widget.onSound?.call(note);
      }
    }

    evaporation.addListener(play);
    try {
      await evaporation.forward(from: 0).orCancel;
    } finally {
      evaporation.removeListener(play);
    }
  }

  Future<void> commit({
    Duration? releasedAt,
    Map<String, Object>? touch,
    int? decisionMs,
    Stopwatch? stopwatch,
  }) async {
    if (resolving) return;
    if (path.length == 1 && deal.board[path.first] == ElementTile.wheel) {
      final cell = path.first;
      final s = AppLocalizations.of(context)!;
      final chapter = ChapterTheme.of(context);
      final clockwise = await showDialog<bool>(
        context: context,
        barrierColor: const Color(0x22000000),
        builder: (context) => Center(
          child: Material(
            color: chapter.mist,
            elevation: 6,
            borderRadius: BorderRadius.circular(32),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final right in [false, true])
                  IconButton(
                    key: Key(right ? 'turn-right' : 'turn-left'),
                    iconSize: 38,
                    padding: const EdgeInsets.all(14),
                    color: chapter.ink,
                    tooltip: right ? s.turnRight : s.turnLeft,
                    icon: Icon(right ? Icons.rotate_right : Icons.rotate_left),
                    onPressed: () => Navigator.pop(context, right),
                  ),
              ],
            ),
          ),
        ),
      );
      if (!mounted) return;
      if (clockwise == null) {
        setState(() => path = []);
        return;
      }
      path = List.filled(clockwise ? 2 : 3, cell);
    }
    final metrics = _metrics;
    final elapsed = metrics == null
        ? null
        : stopwatch ?? (Stopwatch()..start());
    final timing = metrics == null
        ? null
        : <String, Object>{
            'decisionMs': decisionMs ?? metrics.decision.elapsedMilliseconds,
          };
    _ready = false;
    _syncClock();
    try {
      await _resolveMove(releasedAt, touch, timing, elapsed);
    } finally {
      if (timing != null) timing['resolutionMs'] = elapsed!.elapsedMilliseconds;
      if (mounted && metrics == _metrics) {
        _ready = true;
        metrics?.decision.reset();
        _syncClock();
      }
    }
  }

  Future<void> _resolveMove(
    Duration? releasedAt,
    Map<String, Object>? touch,
    Map<String, Object>? timing,
    Stopwatch? elapsed,
  ) async {
    final route = [...path];
    final animate = !MediaQuery.disableAnimationsOf(context);
    final action = deal.inspect(route);
    final guided = deal.lesson != null && !deal.level.optionalGuide;
    final accepted =
        !deal.finished && action != null && deal.followsLesson(action);
    if (timing != null) timing['inputUs'] = elapsed!.elapsedMicroseconds;
    late final List<WaveAudio> sounds;
    if (accepted) {
      _flashAward = false;
      if (_awards.isEmpty) _clearNotice();
      _powerHighlights = const {};
      _wheelLesson = null;
      if (_showSuggestions &&
          (deal.moves + 1 >= deal.level.suggestions.length ||
              !listEquals(route, deal.level.suggestions[deal.moves]))) {
        _showSuggestions = false;
      }
      sounds = _cascadeSounds.stroke(
        deal,
        action,
        widget.musicPosition?.call() ?? Duration.zero,
      );
      _playWave(
        animate || action.isShape || action.kind == ElementMove.advance
            ? sounds.first
            : sounds.last,
      );
      if (action.isShape) {
        _feedback.release(releasedAt, timing);
      } else {
        _feedback.move(timing);
      }
    } else if (!deal.finished && (route.length > 1 || action != null)) {
      _playSound(BoardSound.miss);
    }
    _feedback.update(null);
    final leading = accepted && deal.leadsCompanion(action);
    final arriving = leading && deal.isDestination(route.first, route.last);
    if (animate && leading) {
      setState(() => _running = route);
      try {
        await _travel(arriving: arriving);
      } on TickerCanceled {
        return;
      }
      if (!mounted) return;
      _arrived = route;
      _running = null;
    }
    if (animate && accepted && action.resolutions.isNotEmpty) {
      if (!await _animateResolutions(action, sounds) || !mounted) return;
    }
    final learned = HelpMechanic.elementLesson(deal, action);
    final askAboutSpeed =
        action != null &&
        action.cascades &&
        GameMotion.isFast(context) &&
        !widget.helpProgress.revealed.contains(HelpMechanic.elementCascade);
    if (!animate && arriving) {
      widget.onSound?.call(CompanionSounds.arrival(deal.animal!));
    }
    final leadRows = remainingLeadRows(deal);
    final played = deal.play(route, showSpread: animate);
    final landing = played ? leadLanding(deal, leadRows) : null;
    _arrived = null;
    _wanderPending = animate && played && deal.wander != null;
    if (played) {
      final rolled = _rollReserve(action!);
      if (!guided && !deal.finished && action.kind == ElementMove.transmute) {
        _powerHighlights = {
          for (final (i, tile) in deal.board.indexed)
            if (tile == ElementTile.wild) i,
        };
      }
      if (!rolled &&
          landing == null &&
          animate &&
          !deal.finished &&
          sounds.length == 1 &&
          sounds.first.detail == null &&
          deal.lastSpread == null) {
        if (settlementSound(deal) case final sound?) _playSound(sound);
      }
      if (deal.finished) {
        if (deal.won) {
          widget.helpProgress.reveal(
            HelpMechanic.completedElements(widget.puzzle),
          );
          widget.onClear(deal.stars);
        } else {
          widget.lives.loseLife();
        }
      }
      widget.active?.move(
        route,
        kind: action.kind.name,
        guided: guided,
        waves: action.resolutions.length,
        touch: touch,
        timing: timing,
      );
      widget.helpProgress.reveal(learned);
      _revealLesson();
    } else if (!deal.finished) {
      widget.active?.reject(
        route,
        guideMismatch: action != null,
        touch: touch,
        timing: timing,
      );
    }
    setState(() {
      firing = null;
      spreading = played ? deal.lastSpread : null;
      settlingBeforeSpread = spreading != null;
      settling = spreading == null && played && animate;
      shuffled = action?.kind == ElementMove.renew;
      path = [];
      pointer = null;
    });
    if (spreading != null) {
      evaporation.duration = GameMotion.durationOf(
        context,
        _fallDuration(spreading!.falls),
      );
      try {
        await evaporation.forward(from: 0).orCancel;
      } on TickerCanceled {
        return;
      }
      if (!mounted) return;
      setState(() => settlingBeforeSpread = false);
      if (_cascadeSounds.spread(
            spreading!,
            widget.musicPosition?.call() ?? Duration.zero,
          )
          case final note?) {
        widget.onSound?.call(note);
      }
      evaporation.duration = GameMotion.durationOf(
        context,
        const Duration(milliseconds: 440),
      );
      try {
        await evaporation.forward(from: 0).orCancel;
      } on TickerCanceled {
        return;
      }
      if (!mounted) return;
      setState(() {
        spreading = null;
        settling = deal.fallRows.values.any((rows) => rows > 0);
      });
    }
    if (settling) {
      try {
        final fall = deal.formedAt == null
            ? _fallDuration(deal.fallRows)
            : formationFall;
        final inSequence =
            action!.cascades ||
            action.burnouts.isNotEmpty ||
            action.kind == ElementMove.crackFire ||
            deal.lastSpread != null ||
            shuffled;
        evaporation.duration = inSequence
            ? GameMotion.durationOf(context, fall)
            : fall;
        await evaporation.forward(from: 0).orCancel;
      } on TickerCanceled {
        return;
      }
      if (!mounted) return;
      setState(() => settling = false);
    }
    if (landing != null) _playSound(landing, layer: SoundLayer.landing);
    if (_wanderPending) {
      setState(() {
        _wanderPending = false;
        _running = deal.wander!;
      });
      try {
        await _travel(arriving: false);
      } on TickerCanceled {
        return;
      }
      if (!mounted) return;
      setState(() => _running = null);
    }
    if (!played) return;
    var extraWaves = action!.resolutions.skip(1).length;
    if (deal.finishCascade() case final finale?) {
      shuffled = false;
      final sounds = _cascadeSounds.stroke(
        deal,
        finale,
        widget.musicPosition?.call() ?? Duration.zero,
      );
      if (animate) _feedback.pulse();
      extraWaves += finale.resolutions.length;
      _playWave(animate ? sounds.first : sounds.last);
      if (animate) {
        if (!await _animateResolutions(finale, sounds) || !mounted) return;
        setState(() {
          firing = null;
          settling = true;
        });
        evaporation.duration = GameMotion.durationOf(
          context,
          _fallDuration(deal.fallRows),
        );
        try {
          await evaporation.forward(from: 0).orCancel;
        } on TickerCanceled {
          return;
        }
        if (!mounted) return;
      }
      setState(() {
        settling = false;
        _rollReserve(finale, halfRate: true);
      });
    }
    if (!animate) _feedback.reducedMotionCascade(extraWaves);
    if (askAboutSpeed) {
      setState(() {
        _cascadeChoiceCell = action.resolutions.last.origin ?? route.first;
      });
    } else {
      _finishDeal();
    }
  }

  Future<bool> _animateResolutions(
    ElementStroke action,
    List<WaveAudio> sounds,
  ) async {
    final hitDuration = GameMotion.durationOf(
      context,
      Duration(
        milliseconds: switch (action.kind) {
          ElementMove.trace => 320,
          ElementMove.renew => 620,
          _ => 460,
        },
      ),
    );
    final refillDuration = GameMotion.durationOf(
      context,
      const Duration(milliseconds: 400),
    );
    setState(() {
      firing = action;
      path = [];
      pointer = null;
    });
    try {
      for (final (index, resolution) in action.resolutions.indexed) {
        if (resolution.refillBefore?.falls.isNotEmpty == true) {
          setState(() {
            _wave = index;
            _falling = true;
          });
          evaporation.duration = refillDuration;
          await evaporation.forward(from: 0).orCancel;
        }
        setState(() {
          _wave = index;
          _falling = false;
        });
        if (index > 0) {
          _feedback.pulse();
          _playWave(sounds[index]);
        }
        evaporation.duration = hitDuration;
        await evaporation.forward(from: 0).orCancel;
      }
    } on TickerCanceled {
      return false;
    }
    return true;
  }

  bool _rollReserve(ElementStroke action, {bool halfRate = false}) {
    if (!hasReserve) return false;
    final roll = widget.reserve!.resolve(
      action,
      widget.earnedArcana,
      halfRate: halfRate,
      firstFillLesson:
          !halfRate &&
          widget.puzzle.id == '023' &&
          deal.moves == 2 &&
          action.kind == ElementMove.tap,
    );
    if (roll == null) return false;
    _playSound(
      roll.card == null ? BoardSound.charge : BoardSound.award,
      layer: roll.card == null ? SoundLayer.motion : SoundLayer.detail,
    );
    if (halfRate &&
        roll.card == null &&
        (_notice != null || _wheelLesson != null)) {
      return true;
    }
    _gaugeTimer?.cancel();
    _wheelLesson = roll.teachWheel ? roll.card : null;
    _rolledChance = roll.card == null ? null : roll.chance;
    final s = AppLocalizations.of(context)!;
    if (!_explainedChance &&
        roll.card == null &&
        !deal.finished &&
        widget.puzzle.id == ArcanaReserve.debut) {
      _showNotice(s.reserveMiss);
    }
    _explainedChance = true;
    if (roll.card case final card?) {
      _flashAward = true;
      _awards.add(_displayCard(card));
      _showNotice(s.reserveEarned(_awards.last.localizedTitle(context)!));
      _gaugeTimer = Timer(const Duration(milliseconds: 1200), () {
        if (mounted) setState(() => _rolledChance = null);
      });
    }
    return true;
  }

  void _clearNotice() {
    _awardTimer?.cancel();
    if (_awardTooltip.isShowing) _awardTooltip.hide();
    _awards.clear();
    _notice = null;
  }

  void _showNotice(String message) {
    _notice = message;
    _awardTooltip.show();
    _awardTimer?.cancel();
    _awardTimer = null;
    if (_awards.isEmpty) _expireNotice(const Duration(milliseconds: 2400));
  }

  void _expireNotice(Duration duration) {
    _awardTimer = Timer(duration, () {
      if (mounted) setState(_clearNotice);
    });
  }

  void _answerSlowMode(bool slow) {
    if (slow) GameMotion.of(context).onFastModeChanged(false);
    setState(() => _cascadeChoiceCell = null);
    _syncClock();
    if (!deal.finished) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) focus.requestFocus();
      });
    }
    _finishDeal();
  }

  void _finishDeal() {
    final card = _wheelLesson;
    final showLesson =
        card != null &&
        (!ArcanaReserve.supports(deal, card) ||
            !deal.board.asMap().keys.any(deal.canPlaceArcana));
    if (!deal.finished && !showLesson) {
      if (_awards.isNotEmpty && _awardTimer == null) {
        _expireNotice(const Duration(seconds: 4));
      }
      return;
    }
    final awards = List.of(_awards);
    _clearNotice();
    if (!deal.finished) {
      if (card != null) {
        _wheelLesson = null;
        final s = AppLocalizations.of(context)!;
        showDialog<void>(
          context: context,
          builder: (_) => PaperDialog(
            level: _phaseNumber,
            title: s.reservePlacementTitle,
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final award in awards) _awardSummary(s, award),
                _awardLesson(s, card),
              ],
            ),
          ),
        );
      }
      return;
    }
    _feedback.finish(won: deal.won);
    widget.onSound?.call(
      _cascadeSounds.effect(
        deal.won ? BoardSound.clear : BoardSound.fail,
        widget.musicPosition?.call() ?? Duration.zero,
      ),
    );
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      final s = AppLocalizations.of(context)!;
      if (deal.won && widget.reward != null) await widget.reward!(context);
      if (!mounted) return;
      final chapter = ChapterTheme.of(context);
      final retry = await showDeckDialog<bool>(
        context: context,
        chapter: chapter,
        barrierDismissible: false,
        builder: (c) => PaperDialog(
          level: _phaseNumber,
          backdrop: DialogDeck(chapter, sideways: !deal.won),
          showCloseButton: false,
          title: deal.won
              ? puzzleWords(s, widget.puzzle.textKey).title
              : s.movesRemaining(0),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            spacing: 13,
            children: [
              if (deal.won) ResultStars(deal.stars, points: deal.points),
              if (deal.won && widget.puzzle.scene == PuzzleScene.archive075)
                Image.asset(
                  'assets/art/orchard-road.webp',
                  semanticLabel: s.archiveRoadFound,
                ),
              if (deal.won && widget.puzzle.scene == PuzzleScene.orchard100)
                Image.asset(
                  'assets/art/orchard-lamp.webp',
                  semanticLabel: s.orchardLampLit,
                ),
              if (deal.won && widget.puzzle.scene == PuzzleScene.foundry140)
                Image.asset(
                  'assets/art/foundry-bells.webp',
                  semanticLabel: s.foundryBells,
                ),
              if (deal.won && widget.puzzle.scene == PuzzleScene.bridge120)
                Image.asset(
                  'assets/art/bridge-crossing.webp',
                  semanticLabel: s.bridgeCartCrossed,
                ),
              if (deal.won) ?widget.fragmentReward,
              for (final award in awards) _awardSummary(s, award),
              if (_wheelLesson case final card?) _awardLesson(s, card),
              if (!deal.won) LifeStatus(lives: widget.lives, inDialog: true),
            ],
          ),
          actions: [
            ListenableBuilder(
              listenable: widget.lives,
              child: DialogAction(
                label: s.returnToPath,
                onPressed: () => Navigator.pop(c, false),
              ),
              builder: (context, back) {
                if (deal.won || widget.lives.remaining == 0) return back!;
                final retry = DialogAction(
                  label: s.retry,
                  onPressed: () => Navigator.pop(c, true),
                );
                return LayoutBuilder(
                  builder: (context, box) {
                    if (box.maxWidth <
                        MediaQuery.textScalerOf(context).scale(260)) {
                      return Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        spacing: 8,
                        children: [retry, back!],
                      );
                    }
                    return IntrinsicHeight(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        spacing: 8,
                        children: [
                          Expanded(child: retry),
                          Expanded(child: back!),
                        ],
                      ),
                    );
                  },
                );
              },
            ),
          ],
        ),
      );
      if (!mounted) return;
      if (retry == true) {
        _gaugeTimer?.cancel();
        _playSound(BoardSound.shuffle, layer: SoundLayer.lead);
        setState(() {
          widget.active?.restart();
          _startMetrics();
          _companionHintDismissed = false;
          deal = widget.active?.elements ?? ElementDeal(widget.puzzle);
          _flashAward = false;
          _wheelLesson = null;
          _clearNotice();
          _powerHighlights = const {};
          _rolledChance = null;
          _showSuggestions = _canSuggest;
        });
      } else {
        await leave();
      }
    });
  }

  Widget _awardSummary(AppLocalizations s, DisplayCard card) => Row(
    mainAxisAlignment: MainAxisAlignment.center,
    spacing: 8,
    children: [
      SizedBox.square(dimension: 36, child: ArcanaSymbol(card)),
      Flexible(child: Text(s.reserveEarned(card.localizedTitle(context)!))),
    ],
  );

  Widget _awardLesson(AppLocalizations s, ElementTile card) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      LessonMotion(
        active: true,
        child: _ReservePlacementDemo(widget.artwork, card: card),
      ),
      Text(s.reserveAward),
    ],
  );

  bool _visit(int cell, {Duration? sampledAt}) {
    if (deal.stains.contains(cell)) return false;
    if (path.isEmpty) {
      _companionHintDismissed = true;
      _feedback.update(null);
      path.add(cell);
      return true;
    }
    final first = deal.board[path.first];
    if (first == ElementTile.lovers || first.numbered) {
      final target = deal.board[cell];
      final matches = first.numbered
          ? target == ElementTile.lovers
          : target.numbered;
      if (matches && path.last != cell) _feedback.card();
      path = [path.first, if (matches) cell];
      return true;
    }
    if (path.length > 1 && path[path.length - 2] == cell) {
      _feedback.update(null);
      _playSound(BoardSound.undo);
      path.removeLast();
      return true;
    }
    if (deal.isDestination(path.first, path.last)) return false;
    if (deal.animal == Companion.magpie && deal.isAnimal(path.first)) {
      if (!deal.canExtendEscort([...path, cell])) return false;
      path.add(cell);
      return true;
    }
    final size = deal.size;
    if (path.length > 1 && path.last == path.first ||
        size.nextStrokeAxis(
              path,
              cell,
              allowsDiamonds: deal.puzzle.allowsDiamonds,
            ) ==
            null) {
      return false;
    }
    final segment = size.alignedSteps(path.last, cell).toList();
    final extended = [...path, ...segment];
    if (deal.isAnimal(path.first)) {
      if (!deal.canExtendEscort(extended)) return false;
    } else if (segment.any(deal.occupied)) {
      return false;
    }
    ElementStroke? closed;
    for (final next in segment) {
      if (!path.contains(next)) continue;
      if (next != cell || next != path.first) return false;
      closed = deal.inspect(extended);
      if (closed == null) return false;
    }
    if (closed == null && !deal.canContinueElementStroke(extended)) {
      return false;
    }
    for (final next in segment) {
      if (next != path.first && !deal.occupied(next)) _feedback.card();
    }
    path.addAll(segment);
    if (closed != null && closed.isShape && deal.followsLesson(closed)) {
      _feedback.update(
        closed.kind == ElementMove.diamond
            ? StrokeShape.diamond
            : StrokeShape.rectangle,
        at: sampledAt,
      );
    }
    return true;
  }

  void accessibleVisit(int i) {
    if (deal.finished || resolving || pointer != null) return;
    if (path.isNotEmpty && deal.isDestination(path.first, i)) {
      if (deal.canEnterHome(path)) {
        setState(() => _visit(i));
        commit();
      }
      return;
    }
    if (path.isEmpty &&
        (deal.board[i].numbered ||
            deal.board[i] == ElementTile.fool ||
            deal.board[i].popess ||
            deal.board[i] == ElementTile.empress ||
            deal.board[i] == ElementTile.justice ||
            deal.board[i] == ElementTile.hermit ||
            deal.board[i] == ElementTile.wheel ||
            deal.board[i] == ElementTile.antimony ||
            deal.board[i] == ElementTile.chariot ||
            deal.board[i] == ElementTile.emperor ||
            deal.board[i] == ElementTile.magician)) {
      setState(() => _visit(i));
      commit();
    } else if (path.isNotEmpty && i == path.last) {
      commit();
    } else {
      setState(() => _visit(i));
      if (path.length >= 5 && path.last == path.first ||
          path.length == 2 && deal.board[path.first] == ElementTile.lovers) {
        commit();
      }
    }
  }

  KeyEventResult key(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent ||
        deal.finished ||
        resolving ||
        pointer != null) {
      return KeyEventResult.ignored;
    }
    final pressed = event.logicalKey;
    final direction = {
      LogicalKeyboardKey.arrowUp: (0, -1),
      LogicalKeyboardKey.arrowDown: (0, 1),
      LogicalKeyboardKey.arrowLeft: (-1, 0),
      LogicalKeyboardKey.arrowRight: (1, 0),
    }[pressed];
    if (direction != null) {
      setState(
        () => keyboardCell =
            deal.size.cellAt(
              deal.size.columnOf(keyboardCell) + direction.$1,
              deal.size.rowOf(keyboardCell) + direction.$2,
            ) ??
            keyboardCell,
      );
    } else if (pressed == LogicalKeyboardKey.space) {
      accessibleVisit(keyboardCell);
    } else if (pressed == LogicalKeyboardKey.enter) {
      commit();
    } else if (pressed == LogicalKeyboardKey.escape) {
      setState(() {
        path = [];
      });
    } else {
      return KeyEventResult.ignored;
    }
    return KeyEventResult.handled;
  }

  String hint(
    AppLocalizations s,
    ElementStroke action,
  ) => switch (action.kind) {
    ElementMove.revolution => s.revolutionRule,
    _ when deal.puzzle.textKey == PuzzleTextKey.chariot176 => s.shieldHint,
    _ when deal.puzzle.textKey == PuzzleTextKey.hermit206 =>
      deal.moves == 0 ? s.cogwheelHint : s.cogwheelStrikeHint,
    _ when deal.board[action.path.first] == ElementTile.antimony =>
      s.antimonyHint,
    _ when widget.puzzle.id == '011' => [
      s.elementSaltHint,
      s.elementSaltAgeHint,
      s.elementSaltHalfHint,
      s.elementSaltClearCardHint,
      s.elementSaltCrystalHint,
      s.elementSaltSoftenCardHint,
      s.elementSaltEncloseHint,
    ][deal.moves],
    _ when deal.board[action.path.last].stamped => s.elementStampedHint,
    _ when deal.puzzle.textKey == PuzzleTextKey.archive051 =>
      deal.moves == 0 ? s.archiveMercuryHint : s.archiveMercuryTrace,
    _ when widget.puzzle.id == '056' =>
      deal.moves == 0 ? s.archiveIceRule : s.archiveIceCorner,
    _ when widget.puzzle.id == '061' => s.archiveFiveRule,
    _ when deal.puzzle.textKey == PuzzleTextKey.orchard076 =>
      s.orchardCopperHint,
    _ when widget.puzzle.id == '081' => s.orchardRootHint,
    _ when widget.puzzle.id == '086' => s.orchardSixRule,
    _ when deal.puzzle.textKey == PuzzleTextKey.foundry121 => s.foundryTinHint,
    _ when widget.puzzle.id == '131' => s.foundryRiteHint,
    _ when deal.puzzle.textKey == PuzzleTextKey.bridge101 =>
      deal.moves == 0 ? s.bridgeFirstHit : s.bridgeSecondHit,
    _ when widget.puzzle.id == '096' => s.orchardPressHint,
    _ when deal.puzzle.textKey == PuzzleTextKey.lovers141 => s.loversSilverHint,
    _ when widget.puzzle.id == "146" => s.justiceInkHint,
    _ when deal.puzzle.textKey == PuzzleTextKey.chariot161 => s.chariotLeadHint,
    _ when deal.puzzle.textKey == PuzzleTextKey.justice181 => s.justiceGoldHint,
    ElementMove.equalize => s.justiceEqualizeRule,
    _ when deal.puzzle.textKey == PuzzleTextKey.hermit201 => s.phosphorusHint,
    ElementMove.solitude => s.hermitSolitudeRule,
    ElementMove.advance => s.chariotAdvanceRule,
    ElementMove.attract => s.loversAttractionHint,
    ElementMove.order => s.emperorOrderHint,
    ElementMove.grow => s.orchardGrowHint,
    ElementMove.sweep => s.archivePopessRule,
    ElementMove.crackFire => s.archiveCrackedRule,
    ElementMove.transmute => s.elementMagicianHint,
    ElementMove.spark when deal.puzzle.textKey == PuzzleTextKey.firstEmber =>
      s.elementFirstSpark,
    ElementMove.trace when widget.puzzle.id == '004' => s.elementSlideHint,
    ElementMove.spark => s.elementSparkHint,
    ElementMove.make when widget.puzzle.id == '023' => s.elementMakeFour,
    ElementMove.tap when widget.puzzle.id == '023' => s.elementFour,
    ElementMove.diamond when widget.puzzle.id == '021' => s.elementSaltDiamond,
    ElementMove.tap
        when action.cells.any((i) => deal.board[i] == ElementTile.stone) =>
      s.elementStoneHint,
    ElementMove.trace when deal.board[action.path.first].isSulfur =>
      s.elementSulfurHint,
    ElementMove.trace when deal.puzzle.textKey == PuzzleTextKey.firstEmber =>
      switch (deal.moves) {
        1 => s.elementSulfurAgeHint,
        2 => s.elementSulfurKindledHint,
        _ => s.elementSulfurBurnoutHint,
      },
    ElementMove.rectangle when widget.puzzle.id == '005' =>
      deal.moves == 7 ? s.elementSquareCardHint : s.elementFireYourTwo,
    ElementMove.rectangle =>
      widget.puzzle.id == '002'
          ? s.elementWaterRule
          : widget.puzzle.id == '001' && deal.moves == 2
          ? s.elementLargeRectangle
          : s.elementSquare,
    ElementMove.diamond when widget.puzzle.id == '016' =>
      s.elementSmallDiamondHint,
    ElementMove.diamond => s.elementDiamond,
    ElementMove.trace =>
      widget.puzzle.id == '001' ? s.elementTraceIntoSquare : s.elementTrace,
    ElementMove.make when widget.puzzle.id == '005' && deal.moves == 5 =>
      s.elementFillForSquare,
    ElementMove.make =>
      widget.puzzle.id == '005'
          ? (action.path.length == 3
                ? (deal.moves == 2 ? s.elementPlaceTwo : s.elementFillTwo)
                : s.elementFillThree)
          : s.elementMake,
    ElementMove.renew => s.elementRenew,
    ElementMove.tap when widget.puzzle.id == '005' && deal.moves == 1 =>
      s.elementAbsorbHint,
    ElementMove.tap when action.cascades =>
      widget.puzzle.id == '005' ? s.elementCascadeHint : s.elementCardChainHint,
    ElementMove.tap => switch (deal.board[action.path.first].rank) {
      2 => s.elementTwo,
      3 => s.elementThree,
      5 => s.archiveFiveRule,
      6 => s.orchardSixRule,
      7 => s.foundrySevenRule,
      8 => s.loversEightRule,
      10 => s.justiceTenRule,
      9 => s.chariotNineRule,
      _ => s.elementFour,
    },
  };

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context)!;
    final puzzle = deal.puzzle.oriented(deal.level, deal.masked);
    final chapter =
        ChapterPainting.forLevel(int.parse(puzzle.id)) ?? ChapterPainting.fool;
    return PopScope(
      canPop: allowPop,
      onPopInvokedWithResult: (popped, _) {
        if (!popped) leave();
      },
      child: Stack(
        key: _surfaceKey,
        fit: StackFit.expand,
        children: [
          ExcludeSemantics(
            excluding: _wheelAnchor != null,
            child: ExcludeFocus(
              excluding: _wheelAnchor != null,
              child: IllustratedBoardLayout(
                puzzle: puzzle,
                phase: int.parse(puzzle.id),
                title: puzzleWords(s, puzzle.textKey).title,
                objective: elementObjective(s, puzzle),
                onBack: leave,
                onHelp: () => showElementHelp(
                  context,
                  {...widget.helpProgress.revealed, ..._lessonTopics},
                  widget.artwork,
                  widget.catalog,
                  deal.animal,
                  _metrics,
                  deal.legacySquirrel,
                ),
                remaining:
                    deal.remaining - (firing != null && !deal.finished ? 1 : 0),
                goals: (_) => ElementGoals(
                  puzzle,
                  widget.artwork,
                  companionHome: deal.companionHome || _leavingHome,
                  attachedFoals: deal.harnessed.values.toSet(),
                  escape: _escaping ? evaporation : null,
                  progress: currentRefill?.progress ?? deal.progress,
                ),
                control: hasReserve
                    ? _ReserveGaugeButton(
                        chapter: chapter,
                        chance: _rolledChance ?? widget.reserve!.chance,
                        awardTooltip: _awardTooltip,
                        ready: widget.earnedArcana.any(
                          (tile) => widget.reserve!.count(tile) > 0,
                        ),
                        flash: _flashAward,
                        award: _notice,
                        card: _awards.lastOrNull,
                        onOpen: (anchor) {
                          if (pointer == null && path.isEmpty) {
                            _openWheel(anchor);
                          }
                        },
                      )
                    : null,
                board: (width, _) {
                  final pitch = width / deal.size.columns;
                  return Stack(
                    children: [
                      Focus(
                        focusNode: focus,
                        canRequestFocus: _cascadeChoiceCell == null,
                        onKeyEvent: key,
                        child: firing?.kind == ElementMove.revolution
                            ? AnimatedBuilder(
                                animation: evaporation,
                                child: _board(pitch, s),
                                builder: (_, child) => _turnBoard(
                                  child!,
                                  deal.size,
                                  firing!.path,
                                  evaporation.value,
                                ),
                              )
                            : _board(pitch, s),
                      ),
                      if (_cascadeChoiceCell case final cell?) ...[
                        const Positioned.fill(
                          child: ModalBarrier(dismissible: false),
                        ),
                        if (!settling)
                          Positioned.fill(
                            child: GuideHint(
                              placement: (
                                x: deal.size.columnOf(cell) + .5,
                                y: deal.size.rowOf(cell) + .15,
                                tail: HintTail.bottom,
                              ),
                              pitch: pitch,
                              explanation: s.slowModeQuestion,
                              actions: [
                                DialogAction(
                                  label: s.fastSpeed,
                                  kind: DialogActionKind.secondary,
                                  onPressed: () => _answerSlowMode(false),
                                ),
                                DialogAction(
                                  label: s.slowSpeed,
                                  onPressed: () => _answerSlowMode(true),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ],
                  );
                },
              ),
            ),
          ),
          if (_wheelAnchor case final anchor?)
            Positioned.fill(
              child: CallbackShortcuts(
                bindings: {
                  const SingleActivator(LogicalKeyboardKey.escape): _closeWheel,
                },
                child: Focus(
                  autofocus: true,
                  child: ArcanaWheel(
                    anchor: anchor,
                    lessonCard: _wheelLesson == null
                        ? null
                        : _displayCard(_wheelLesson!),
                    stock: {
                      for (final tile in widget.earnedArcana)
                        _displayCard(tile): widget.reserve!.count(tile),
                    },
                    unavailable: {
                      for (final tile in widget.earnedArcana)
                        if (!ArcanaReserve.supports(deal, tile))
                          _displayCard(tile),
                    },
                    canPlace:
                        !resolving &&
                        deal.board.asMap().keys.any(deal.canPlaceArcana),
                    powerFor: (card) => switch (card) {
                      DisplayCard.fool => s.reserveFoolPower,
                      DisplayCard.magician => s.reserveMagicianPower,
                      DisplayCard.popess => s.reservePopessPower,
                      DisplayCard.justice => s.justiceEqualizeRule,
                      DisplayCard.hermit => s.hermitSolitudeRule,
                      DisplayCard.wheelOfFortune => s.revolutionRule,
                      DisplayCard.chariot => s.chariotAdvanceRule,
                      DisplayCard.lovers => s.loversAttractionRule,
                      DisplayCard.pope => s.foundryRiteRule,
                      DisplayCard.emperor => s.emperorOrderRule,
                      DisplayCard.empress => s.reserveEmpressPower,
                      _ => throw StateError(
                        'Missing reserve power for ${card.name}',
                      ),
                    },
                    onFocusCard: () => _playSound(BoardSound.select),
                    onChoose: _chooseArcana,
                    onCancel: _closeWheel,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  HintPlacement _hintPlacement(
    List<int> cells,
    double pitch, {
    double inset = .15,
    Iterable<int> sideCards = const [],
  }) {
    final xs = cells.map(deal.size.columnOf), ys = cells.map(deal.size.rowOf);
    final columns = xs.followedBy(sideCards.map(deal.size.columnOf));
    final right = columns.reduce(math.max) + 1.0 - inset;
    final left = columns.reduce(math.min) + inset;
    final y = (ys.reduce(math.min) + ys.reduce(math.max) + 1) / 2;
    final bottom = ys.reduce(math.max) + 1.0 - inset,
        top = ys.reduce(math.min) + inset;
    final spaceRight = deal.size.columns - right;
    final side = math.max(left, spaceRight);
    final vertical = math.max(top, deal.size.rows - bottom);
    if (side >= 2.6 && (side * pitch >= 220 || vertical < 2.6)) {
      return spaceRight >= left
          ? (x: right, y: y, tail: HintTail.left)
          : (x: left, y: y, tail: HintTail.right);
    }
    final below = deal.size.rows - bottom >= top;
    return (
      x: (xs.reduce(math.min) + xs.reduce(math.max) + 1) / 2,
      y: below ? bottom : top,
      tail: below ? HintTail.top : HintTail.bottom,
    );
  }

  Widget _firingGlyph(
    int cell,
    double pitch,
    ElementStroke action,
    int? queued,
  ) {
    final resolution = action.resolutions[_wave];
    if (_wave == 0 && (_arrived?.contains(cell) ?? false)) {
      return const SizedBox.shrink();
    }
    if (_wave == 0 &&
        action.kind == ElementMove.attract &&
        action.path.contains(cell)) {
      return const SizedBox.shrink();
    }
    final refill = resolution.refillBefore;
    final tile =
        _wave == 0 &&
            action.kind == ElementMove.crackFire &&
            cell == action.path.last
        ? deal.board[action.path.first].filledCard(action.path.length - 1)
        : (refill?.board ?? deal.board)[cell];
    final phase = evaporation;
    final armed = refill?.armed.indexOf(cell) ?? -1;
    final firingNow = !_falling && resolution.origin == cell;
    Widget glyph = ElementGlyph(
      tile,
      widget.artwork,
      facing: deal.facing[cell] ?? 0,
    );
    if (tile.numbered &&
        action.cascades &&
        (armed >= 0 || queued != null || firingNow)) {
      final initial = armed == 0 || firingNow
          ? 1.0
          : armed > 0
          ? .42
          : 0.0;
      final end = _falling
          ? initial
          : queued == 0
          ? 1.0
          : queued != null
          ? .42
          : 0.0;
      glyph = CustomPaint(
        key: ValueKey('charged-card-${deal.size.cellLabel(cell)}'),
        foregroundPainter: _CardCharge(phase, initial, end, firingNow),
        child: glyph,
      );
    }
    if (_falling) {
      final drop = refill!.falls[cell] ?? 0;
      return AnimatedBuilder(
        animation: phase,
        child: glyph,
        builder: (context, child) => fallingPiece(
          deal.level,
          cell,
          pitch,
          -BoardMotion.refillOffset(drop, phase.value / .85),
          child,
          key: armed >= 0
              ? ValueKey('armed-fall-${deal.size.cellLabel(cell)}')
              : null,
        ),
      );
    }
    if (_wave == action.resolutions.length - 1 &&
        action.burnouts.contains(cell)) {
      return AnimatedBuilder(
        key: ValueKey('sulfur-flame-${deal.size.cellLabel(cell)}'),
        animation: phase,
        builder: (_, _) => CustomPaint(painter: _SulfurFlame(phase.value)),
      );
    }
    if (action.kind == ElementMove.make && !tile.isPhosphorus) return glyph;
    final transformed =
        resolution.absorbed[cell] ??
        (action.kind != ElementMove.renew && resolution.targets.contains(cell)
            ? tile.nextPhosphorus
            : null) ??
        (action.kind == ElementMove.grow && action.cells.contains(cell)
            ? tile.grown
            : null);
    if (transformed != null) {
      return Stack(
        fit: StackFit.expand,
        children: [
          FadeTransition(opacity: ReverseAnimation(phase), child: glyph),
          FadeTransition(
            opacity: phase,
            child: ElementGlyph(transformed, widget.artwork),
          ),
        ],
      );
    }
    if (_wave == 0 &&
        action.kind == ElementMove.transmute &&
        resolution.targets.contains(cell) &&
        cell != action.path.first) {
      return AnimatedBuilder(
        animation: phase,
        child: ElementGlyph(ElementTile.wild, widget.artwork),
        builder: (_, ball) => Stack(
          fit: StackFit.expand,
          children: [
            Opacity(opacity: 1 - phase.value, child: glyph),
            FractionalTranslation(
              translation: Offset(
                0,
                -1.3 * (1 - Curves.easeOut.transform(phase.value)),
              ),
              child: Opacity(opacity: phase.value, child: ball),
            ),
          ],
        ),
      );
    }
    if (action.kind == ElementMove.renew &&
        cell != action.path.first &&
        resolution.targets.contains(cell)) {
      return FadeTransition(opacity: ReverseAnimation(phase), child: glyph);
    }
    if (tile.grain && resolution.targets.contains(cell)) {
      return _saltHit(
        cell,
        tile,
        phase,
        removed: resolution.disappearing.contains(cell),
      );
    }
    if (!resolution.disappearing.contains(cell)) return glyph;
    final card =
        tile.numbered ||
        tile == ElementTile.fool ||
        tile == ElementTile.empress ||
        tile == ElementTile.emperor ||
        tile == ElementTile.justice ||
        tile == ElementTile.hermit ||
        tile == ElementTile.wheel ||
        tile == ElementTile.antimony ||
        tile == ElementTile.chariot ||
        tile == ElementTile.lovers ||
        tile == ElementTile.pope ||
        tile.popess ||
        tile == ElementTile.magician;
    final dissolve = phase.drive(
      CurveTween(curve: Interval(card ? .26 : .36, .96)),
    );
    return FadeTransition(
      key: ValueKey('evaporate-${deal.size.cellLabel(cell)}'),
      opacity: ReverseAnimation(dissolve),
      child: AnimatedBuilder(
        animation: phase,
        child: glyph,
        builder: (context, child) {
          final t = phase.value, fade = dissolve.value;
          final lift = math.sin(math.pi * const Interval(0, .56).transform(t));
          final scale = 1 + (card ? .20 : .14) * lift - fade * .42;
          return FractionalTranslation(
            translation: Offset(0, -.07 * lift - fade * (card ? .38 : .24)),
            child: Transform.rotate(
              angle: card ? -.22 * fade : 0,
              child: Transform.scale(scale: scale, child: child),
            ),
          );
        },
      ),
    );
  }

  Widget _saltHit(
    int cell,
    ElementTile tile,
    Animation<double> phase, {
    required bool removed,
  }) {
    final dissolve = phase.drive(CurveTween(curve: const Interval(.18, .92)));
    return CustomPaint(
      key: ValueKey('salt-vapour-${deal.size.cellLabel(cell)}'),
      foregroundPainter: _SaltVapour(dissolve, cell),
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (!removed)
            FadeTransition(opacity: dissolve, child: _SaltGlyph(tile.hits - 1)),
          FadeTransition(
            key: ValueKey('evaporate-${deal.size.cellLabel(cell)}'),
            opacity: ReverseAnimation(dissolve),
            child: ElementGlyph(tile, widget.artwork),
          ),
        ],
      ),
    );
  }

  double get _normalFallEnd => deal.formedAt == null
      ? 1.0
      : _fallDuration(deal.fallRows).inMilliseconds /
            formationFall.inMilliseconds;

  Widget _settlingGlyph(int cell, double pitch, ElementTile tile) {
    final glyph = ElementGlyph(
      tile,
      widget.artwork,
      facing: deal.facing[cell] ?? 0,
    );
    if (settlingBeforeSpread) {
      final rows = spreading!.falls[cell] ?? 0;
      return AnimatedBuilder(
        animation: evaporation,
        child: glyph,
        builder: (_, child) => fallingPiece(
          deal.level,
          cell,
          pitch,
          -BoardMotion.refillOffset(rows, evaporation.value),
          child,
        ),
      );
    }
    if (settling && shuffled) {
      return FadeTransition(opacity: evaporation, child: glyph);
    }
    final formed = deal.formedAt == cell;
    final distance = deal.fallRows[cell] ?? 0;
    if (!settling || (!formed && distance == 0)) return glyph;
    return AnimatedBuilder(
      animation: evaporation,
      child: glyph,
      builder: (context, child) {
        final t = 1 - evaporation.value;
        return fallingPiece(
          deal.level,
          cell,
          pitch,
          -BoardMotion.refillOffset(
            distance,
            formed
                ? const Interval(.22, .88).transform(evaporation.value)
                : evaporation.value / _normalFallEnd,
          ),
          formed
              ? Transform.rotate(
                  angle: -.16 * t,
                  child: Transform.scale(
                    scale:
                        1 -
                        .28 * t +
                        .15 * math.sin(math.pi * evaporation.value),
                    child: child,
                  ),
                )
              : child,
        );
      },
    );
  }

  Widget _ironCell(int cell, List<ElementTile> tiles) {
    final label = deal.size.cellLabel(cell);
    Widget section(double bend) => CustomPaint(
      key: ValueKey('iron-barrier-$label'),
      painter: _IronBarrier.at(tiles, cell, deal.size, bend: bend),
      foregroundPainter: _ElementSign.forTile(context, tiles[cell]),
    );
    final wave = firing?.resolutions[_wave];
    if (_falling || wave == null || !wave.targets.contains(cell)) {
      return section(0);
    }
    final bending = AnimatedBuilder(
      animation: evaporation,
      builder: (_, _) =>
          section(const Interval(.1, .65).transform(evaporation.value)),
    );
    if (!wave.disappearing.contains(cell)) return bending;
    return FadeTransition(
      key: ValueKey('evaporate-$label'),
      opacity: ReverseAnimation(
        evaporation.drive(CurveTween(curve: const Interval(.36, .96))),
      ),
      child: bending,
    );
  }

  Widget _wallCell(int cell, List<ElementTile> tiles, int remaining) {
    final action = firing;
    Widget wall(double phase) => _wallFace(
      key: ValueKey('stone-wall-${deal.size.cellLabel(cell)}'),
      painter: _StoneWall.at(
        widget.artwork,
        tiles,
        cell,
        deal.size.columns,
        strength: deal.level.stones[cell]!,
        remaining: remaining,
        action: _falling ? null : action,
        wave: _wave,
        phase: phase,
      ),
    );
    if (action == null ||
        _falling ||
        !action.resolutions[_wave].targets.contains(cell)) {
      return wall(0);
    }
    return AnimatedBuilder(
      animation: evaporation,
      builder: (_, _) => wall(evaporation.value),
    );
  }

  Widget _board(double pitch, AppLocalizations s) {
    final size = deal.size;
    final tiles = spreading?.board ?? currentRefill?.board ?? deal.board;
    final w = pitch * size.columns, h = pitch * size.rows;
    _metrics?.data['cellDp'] = (pitch * 10).round() / 10;
    final tutorial = deal.tutorialStep;
    final guided = !resolving && path.isEmpty
        ? (tutorial == null ? _suggestion : deal.inspect(tutorial))
        : null;
    final preview = path.isEmpty ? null : deal.inspect(path);
    final displayed = guided ?? preview;
    final held = preview != null && deal.followsLesson(preview)
        ? preview
        : null;
    final start = (_running ?? _arrived ?? path).firstOrNull;
    final end = (_running ?? _arrived ?? path).lastOrNull;
    final home = _escaping
        ? deal.homeCell
        : deal.level.harnesses.contains(end)
        ? end
        : deal.destination(start);
    final traceOpacity = <int, Animation<double>>{};
    if (_running case final route? when deal.leadsCompanion(held)) {
      for (final (step, cell) in route.indexed.skip(1)) {
        if (cell == home || deal.isFlight(cell)) continue;
        traceOpacity[cell] = _CompanionTrail.traceOpacity(
          evaporation,
          step,
          route.length - 1,
          route.last == home,
          deal.animal!,
        );
      }
    }
    final animalCell = _leavingHome
        ? null
        : _wanderPending
        ? deal.wander!.first
        : _arrived != null
        ? (_arrived!.last == home ? null : _arrived!.last)
        : start != null && deal.isAnimal(start)
        ? start
        : deal.animalCell;
    bool refillCrosses(int cell) {
      final falls = _falling
          ? currentRefill?.falls
          : settlingBeforeSpread
          ? spreading?.falls
          : settling && !shuffled
          ? deal.fallRows
          : null;
      if (falls == null) return false;
      final row = size.rowOf(cell);
      return falls.entries.any((fall) {
        final end = size.rowOf(fall.key);
        return size.columnOf(fall.key) == size.columnOf(cell) &&
            end > row &&
            end - fall.value < row;
      });
    }

    final canEnter = deal.canEnterHome(path);
    bool canVisit(int cell) {
      if (deal.stains.contains(cell)) return false;
      return (deal.isFlight(cell) &&
              path.isNotEmpty &&
              deal.isAnimal(path.first)) ||
          (tiles[cell] != ElementTile.water ||
                  deal.isAnimal(cell) ||
                  canEnter && deal.isDestination(path.first, cell) ||
                  deal.level.harnesses.contains(cell) &&
                      path.isNotEmpty &&
                      deal.isAnimal(path.first) &&
                      deal.canExtendEscort([...path, cell])) &&
              tiles[cell] != ElementTile.stone &&
              !tiles[cell].isIron &&
              !tiles[cell].directional;
    }

    final areaPreview =
        path.length == 1 && tiles[path.first] == ElementTile.wheel
        ? {path.first}
        : held?.kind == ElementMove.renew
        ? held!.resolutions.first.disappearing.difference(held.burnouts)
        : held?.firstImpact ??
              (guided != null &&
                      guided.hasAreaEffect &&
                      deal.followsLesson(guided)
                  ? guided.firstImpact
                  : const <int>{});
    final saltSteps = <int, int>{};
    if (!resolving &&
        held?.kind == ElementMove.trace &&
        tiles[path.first].grain) {
      for (final (step, cell) in path.indexed) {
        saltSteps[cell] = step;
      }
    }
    final orderedCards = displayed?.kind == ElementMove.order
        ? [
            for (final (i, tile) in tiles.indexed)
              if (tile.numbered) i,
          ]
        : const <int>[];
    final laterWaves = <int, List<int>>{};
    final firingWaves = <int, List<int>>{};
    if (held != null) {
      for (final (index, wave) in held.resolutions.indexed.skip(1)) {
        for (final i in {
          ...held.waveImpact(index),
          ?wave.origin,
          ?wave.echoOrigin,
        }) {
          (laterWaves[i] ??= []).add(index + 1);
        }
        if ((wave.echoOrigin ?? wave.origin) case final cell?) {
          (firingWaves[cell] ??= []).add(index + 1);
        }
      }
    }
    final spread = held == null ? null : deal.previewSpread(held);
    final shuffle = held?.kind == ElementMove.renew
        ? {
            for (final i in held!.resolutions.first.targets)
              if (tiles[i] != ElementTile.burning) i,
          }
        : const <int>{};
    final reactions = <int>{...?spread?.converted, ...?spread?.ironHits};
    final firstHitColor = held == null
        ? const Color(0x45F6CC61)
        : const Color(0x86E8B040);
    final lift =
        held?.hasAreaEffect == true && !MediaQuery.disableAnimationsOf(context);
    final shot = firing?.resolutions[_wave];
    final origin = shot?.origin;
    final nextRefill = firing != null && _wave + 1 < firing!.resolutions.length
        ? firing!.resolutions[_wave + 1].refillBefore
        : null;
    final queued = <int, int>{
      if (nextRefill != null && !_falling)
        for (final (order, landed) in nextRefill.armed.indexed)
          deal.level.fallSource(landed, nextRefill.falls[landed] ?? 0): order,
    };
    final burst = switch (firing?.kind) {
      ElementMove.rectangle ||
      ElementMove.diamond ||
      ElementMove.attract ||
      ElementMove.advance ||
      ElementMove.order ||
      ElementMove.sweep ||
      ElementMove.crackFire ||
      ElementMove.tap => 'numbered-card-burst',
      ElementMove.renew => 'fool-shuffle-burst',
      ElementMove.spark => 'sulfur-sparks',
      ElementMove.transmute => 'magician-drop',
      ElementMove.equalize => 'justice-equalize',
      ElementMove.revolution => null,
      ElementMove.solitude => 'hermit-solitude',
      ElementMove.grow => 'empress-grow',
      ElementMove.trace || ElementMove.make || null => null,
    };
    final watchedSulfur =
        guided != null && deal.puzzle.textKey == PuzzleTextKey.firstEmber
        ? {
            ...guided.burnouts,
            for (final (cell, tile) in tiles.indexed)
              if (deal.moves == 1 && tile == ElementTile.kindling ||
                  deal.moves == 2 && tile == ElementTile.kindled)
                cell,
          }
        : const <int>{};
    final sideCards = guided?.kind == ElementMove.rectangle
        ? guided!.cells.where((i) => deal.board[i].numbered)
        : const <int>[];
    final guidePlacement = guided == null
        ? null
        : _hintPlacement(
            (guided.kind == ElementMove.tap ||
                    guided.kind == ElementMove.sweep ||
                    guided.kind == ElementMove.advance ||
                    guided.kind == ElementMove.order ||
                    guided.kind == ElementMove.grow)
                ? [
                    guided.path.first,
                    ...guided.resolutions.first.footprint,
                    ...guided.resolutions.first.targets.where(
                      (i) => deal.board[i].grain,
                    ),
                  ]
                : [
                    ...guided.path,
                    if (guided.kind == ElementMove.trace) ...guided.cells,
                    if (guided.kind == ElementMove.trace) ...deal.facing.keys,
                    if (guided.kind == ElementMove.trace &&
                        deal.board[guided.path.first].grain)
                      for (final cell in guided.path)
                        ...size
                            .neighbours(cell)
                            .where((i) => deal.board[i].grain),
                    ...?guided.resolutions.firstOrNull?.absorbed.keys,
                    ...watchedSulfur,
                  ],
            pitch,
            sideCards: sideCards,
          );
    Offset centerOf(int i) =>
        Offset((size.columnOf(i) + .5) * pitch, (size.rowOf(i) + .5) * pitch);
    final highlighted =
        !_falling &&
            (shot?.echoOrigin != null ||
                origin != null &&
                    (tiles[origin].numbered ||
                        tiles[origin] == ElementTile.antimony ||
                        tiles[origin].popess ||
                        firing?.kind == ElementMove.attract ||
                        firing?.kind == ElementMove.crackFire))
        ? shot!.footprint
        : deal.leadsCompanion(preview)
        ? areaPreview.difference(path.toSet())
        : held != null ||
              displayed?.hasAreaEffect == true ||
              path.length == 1 && tiles[path.first] == ElementTile.wheel
        ? areaPreview
        : preview?.cells ?? watchedSulfur;
    final filling =
        displayed?.kind == ElementMove.make ||
        displayed?.kind == ElementMove.crackFire;
    final aimed = filling || displayed?.kind == ElementMove.attract;
    final arrowEnds = aimed
        ? [displayed!.path.last]
        : preview?.kind == ElementMove.trace
        ? deal.cardDestinations(path).toList()
        : const <int>[];
    final fourGuide =
        guided?.kind == ElementMove.make && widget.puzzle.id == '023';
    final arrowStart = aimed
        ? displayed!.path[displayed.path.length - 2]
        : path.lastOrNull;
    Offset center(int i) =>
        Offset((size.columnOf(i) + .5) * pitch, (size.rowOf(i) + .5) * pitch);
    int wallStrengthAt(int i) =>
        currentRefill?.wallStrength[i] ?? deal.wallStrengthAt(i);
    ElementTile shapeAt(int i) =>
        tiles[i] == ElementTile.wild ? deal.inheritedTile(path, i) : tiles[i];
    final roots = currentRefill?.rooted ?? deal.rooted;
    final presses = currentRefill?.presses ?? deal.presses;
    ElementTile? growthAt(int i) =>
        held?.resolutions.firstOrNull?.absorbed[i] == ElementTile.nugget
        ? ElementTile.nugget
        : preview?.kind == ElementMove.equalize
        ? preview!.resolutions.first.absorbed[i]
        : preview?.kind == ElementMove.grow && preview!.cells.contains(i)
        ? tiles[i].grown
        : null;
    final tradition = DeckTradition.of(context);
    final warnings = deal.inkWarnings;
    String cellName(int i) {
      if (deal.facing[i] case final side?) {
        return s.labelWithDetail(
          elementName(s, tiles[i], tradition),
          [s.openingUp, s.openingRight, s.openingDown, s.openingLeft][side],
        );
      }
      if (deal.stains.contains(i)) return s.justiceInk;
      if (warnings.containsValue(i)) {
        return s.labelWithDetail(
          elementName(s, tiles[i], tradition),
          s.justiceWarning,
        );
      }
      if (deal.level.triangles[i] case final direction?) {
        return direction < 0 ? s.elementSlideLeft : s.elementSlideRight;
      }
      if (deal.animal == Companion.foals) {
        if (deal.isAnimal(i)) {
          return i == deal.secondFoal || deal.partnerMoved
              ? s.blackFoal
              : s.whiteFoal;
        }
        if (i == deal.homeCell) return s.chariotCard;
        if (deal.level.harnesses.contains(i)) {
          return deal.harnessed.containsKey(i)
              ? s.labelWithDetail(
                  s.foalsHome,
                  deal.harnessed[i]! ? s.blackFoal : s.whiteFoal,
                )
              : s.foalsHome;
        }
      }
      if (i == deal.homeCell) {
        final words = deal.animal!.words(s);
        return deal.companionHome
            ? s.labelWithDetail(words.home, words.name)
            : deal.isAnimal(i)
            ? words.name
            : words.home;
      }
      if (i == deal.animalCell) return deal.animal!.words(s).name;
      if (roots.contains(i)) {
        return s.labelWithDetail(
          s.orchardRoot,
          elementName(s, tiles[i], tradition),
        );
      }
      if (growthAt(i) case final promoted?) {
        if (promoted == ElementTile.nugget) {
          return s.labelWithDetail(
            elementName(s, tiles[i], tradition),
            s.justiceNugget,
          );
        }
        final growth = s.labelWithDetail(
          s.orchardGrow,
          elementName(s, promoted),
        );
        return presses.contains(i)
            ? s.labelWithDetail(s.orchardClamped, growth)
            : growth;
      }
      if (presses.contains(i)) {
        if (tiles[i].numbered) {
          return s.labelWithDetail(
            s.orchardClamped,
            elementName(s, tiles[i], tradition),
          );
        }
        return arrowEnds.contains(i)
            ? s.labelWithDetail(s.orchardPress, s.elementDestination)
            : s.orchardPress;
      }
      if (firing case final action?
          when !_falling &&
              _wave == action.resolutions.length - 1 &&
              action.burnouts.contains(i)) {
        return s.elementSulfurFlame;
      }
      if (aimed && arrowEnds.contains(i)) {
        return tiles[i].stamped
            ? s.labelWithDetail(
                elementName(s, tiles[i], tradition),
                s.elementDestination,
              )
            : s.elementDestination;
      }
      if (tiles[i] == ElementTile.stone) {
        return s.elementStoneRemaining(wallStrengthAt(i));
      }
      final shape = shapeAt(i);
      if (tiles[i] == ElementTile.wild && shape != ElementTile.wild) {
        return s.elementWildShape(elementName(s, shape, tradition));
      }
      return elementName(s, shape, tradition);
    }

    double tapSlop(int cell) {
      final tile = deal.board[cell];
      return math.min(
        kTouchSlop,
        pitch * (tile.pip || tile.traceableElement ? .2 : .5),
      );
    }

    void startTrace(int id, int cell, Offset start) {
      setState(() {
        pointer = id;
        path = [];
        previousSample = start;
        withinTapSlop = true;
        _visit(cell);
      });
    }

    int? settledSuit(int cell, Offset at, Offset end) {
      if (!deal.board[cell].pip ||
          deal.isAnimal(cell) ||
          cell == deal.homeCell) {
        return null;
      }
      final x = at.dx.floor(), y = at.dy.floor();
      final target = size.cellAt(x, y);
      if (target == null ||
          !size.neighbours(cell).contains(target) ||
          !deal.board[target].pip ||
          deal.board[cell] == deal.board[target] ||
          deal.isAnimal(target) ||
          target == deal.homeCell) {
        return null;
      }
      final dx = x - size.columnOf(cell), dy = y - size.rowOf(cell);
      final boundary = Offset(x + .5 - dx * .5, y + .5 - dy * .5);
      double depth(Offset point) =>
          (point.dx - boundary.dx) * dx + (point.dy - boundary.dy) * dy;
      return depth(at) >= .08 && depth(end) >= 0 ? target : null;
    }

    void recordDown(PointerEvent event) {
      if (event.kind != ui.PointerDeviceKind.touch ||
          widget.active?.recording != true) {
        return;
      }
      _touches[event.pointer] =
          TouchTrace(
              event.timeStamp,
              pitch,
              decisionMs: _metrics?.decision.elapsedMilliseconds,
            )
            ..multiple = pointer != null
            ..add(event.timeStamp, event.localPosition);
    }

    void sampleTo(PointerEvent event) {
      final end = event.localPosition;
      final other = event.pointer != pointer ? _otherTouch : null;
      if (event.pointer != pointer && event.pointer != other?.pointer) return;
      _touches[event.pointer]?.add(event.timeStamp, end);
      var start = other?.start ?? previousSample!;
      if (withinTapSlop) {
        final first = other?.cell ?? path.first;
        if ((end - start).distance <= tapSlop(first)) {
          if (event.kind == ui.PointerDeviceKind.touch) {
            _restingTouches[event.pointer] = end;
          }
          return;
        }
        final resting = _restingTouches[event.pointer];
        final adjusted = resting == null
            ? null
            : settledSuit(first, resting / pitch, end / pitch);
        if (adjusted != null) start = resting!;
        if (other != null || adjusted != null) {
          startTrace(event.pointer, adjusted ?? first, start);
        }
        withinTapSlop = false;
        _otherTouch = null;
        _restingTouches.clear();
      }
      previousSample = end;
      if (path.isNotEmpty &&
          (deal.board[path.first] == ElementTile.lovers ||
              deal.board[path.first].numbered)) {
        final cell = size.cellAt(
          (end.dx / pitch).floor(),
          (end.dy / pitch).floor(),
        );
        setState(() => _visit(cell ?? path.first));
        return;
      }
      final tip = end / pitch;
      bool grazesInvalidCard(int cell) {
        if (event.kind != ui.PointerDeviceKind.touch ||
            path.length < 2 ||
            !deal.board[path.first].pip ||
            path.contains(cell)) {
          return false;
        }
        final last = path.last;
        if ((tip.dx - size.columnOf(last) - .5).abs() > .68 ||
            (tip.dy - size.rowOf(last) - .5).abs() > .68) {
          return false;
        }
        final current = deal.inspect(path);
        if (current == null || !deal.followsLesson(current)) return false;
        final extended = deal.inspect([...path, cell]);
        return extended == null || !deal.followsLesson(extended);
      }

      if (sweepStroke(
        size,
        path,
        start / pitch,
        tip,
        mixedAxes:
            deal.animal == Companion.magpie &&
            path.isNotEmpty &&
            deal.isAnimal(path.first),
        allowsDiamonds: deal.puzzle.allowsDiamonds,
        visit: (cell) =>
            !grazesInvalidCard(cell) &&
            _visit(cell, sampledAt: event.timeStamp),
      )) {
        setState(() {});
      }
    }

    return Listener(
      key: const Key('element-board'),
      behavior: HitTestBehavior.opaque,
      onPointerDown: (e) {
        void ignored(String reason) {
          if (e.kind == ui.PointerDeviceKind.touch) {
            _metrics?.count('ignored', reason);
          }
        }

        if ((e.buttons & kPrimaryButton) == 0 || deal.finished || leaving) {
          return;
        }
        if (_wheelAnchor != null) return ignored('wheel');
        if (_running != null || _wanderPending) return ignored('companion');
        if (firing != null) return ignored('wave');
        if (spreading != null) return ignored('spread');
        if (_cascadeChoiceCell != null) return ignored('prompt');
        final at = e.localPosition;
        final cell = size.cellAt(
          (at.dx / pitch).floor(),
          (at.dy / pitch).floor(),
        );
        if (cell == null ||
            deal.stains.contains(cell) ||
            deal.board[cell] == ElementTile.water && !deal.isAnimal(cell)) {
          return ignored('blocked');
        }
        if (pointer != null) {
          if (e.kind == ui.PointerDeviceKind.touch) {
            _touches[pointer]?.multiple = true;
          }
          if (withinTapSlop &&
              e.kind == ui.PointerDeviceKind.touch &&
              _otherTouch == null) {
            recordDown(e);
            _otherTouch = (pointer: e.pointer, cell: cell, start: at);
          } else {
            ignored('otherFinger');
          }
          return;
        }
        if (settling) {
          final falling =
              (deal.fallRows[cell] ?? 0) != 0 &&
              evaporation.value < _normalFallEnd;
          if (deal.formedAt == cell || falling) return ignored('refill');
          evaporation.stop();
          settling = false;
        }
        focus.requestFocus();
        recordDown(e);
        startTrace(e.pointer, cell, at);
        final tile = deal.board[cell];
        if (!deal.occupied(cell) &&
            (tile.pip ||
                tile.traceableElement ||
                tile.blankCard ||
                tile == ElementTile.wild ||
                tile == ElementTile.justice ||
                tile == ElementTile.hermit ||
                tile == ElementTile.wheel ||
                tile == ElementTile.antimony ||
                tile == ElementTile.lovers)) {
          _feedback.card();
        }
      },
      onPointerMove: sampleTo,
      onPointerCancel: (e) {
        _restingTouches.remove(e.pointer);
        if (e.pointer == _otherTouch?.pointer) _otherTouch = null;
        if (e.pointer == pointer) _cancelPointer('pointer');
        _touches.remove(e.pointer);
      },
      onPointerUp: (e) {
        final elapsed = _metrics == null ? null : (Stopwatch()..start());
        final before = _touches.containsKey(e.pointer) && pointer == e.pointer
            ? [...path]
            : null;
        sampleTo(e);
        final trace = _touches.remove(e.pointer);
        _restingTouches.remove(e.pointer);
        if (e.pointer == _otherTouch?.pointer) _otherTouch = null;
        if (e.pointer != pointer) return;
        final touch = trace?.encode();
        if (!withinTapSlop && path.length == 1) {
          final at = e.localPosition / pitch;
          final x = at.dx.floor(), y = at.dy.floor();
          final cell = size.cellAt(x, y);
          if (cell != null &&
              (deal.isAnimal(path.first)
                      ? deal.flightSteps(path.first)
                      : size.neighbours(path.first))
                  .contains(cell) &&
              (at.dx - x - .5).abs() <= .4 &&
              (at.dy - y - .5).abs() <= .4) {
            _visit(cell, sampledAt: e.timeStamp);
          }
        }
        if (touch != null && before != null && !listEquals(before, path)) {
          touch['beforeUp'] = before.map(size.cellLabel).toList();
        }
        _endPointer();
        if (path.length == 1 &&
            (!withinTapSlop || deal.board[path.first] == ElementTile.lovers)) {
          if (touch != null) {
            widget.active?.cancelTouch(path, 'unsubmitted', touch);
          }
          setState(() => path = []);
          return;
        }
        commit(
          releasedAt: e.timeStamp,
          touch: touch,
          decisionMs: trace?.decisionMs,
          stopwatch: elapsed,
        );
      },
      child: SizedBox(
        width: w,
        height: h,
        child: ClipRect(
          child: Stack(
            children: [
              Positioned.fill(
                child: CustomPaint(
                  painter: BoardFootprintPainter(
                    puzzle: deal.puzzle.oriented(deal.level, deal.masked),
                    devicePixelRatio: MediaQuery.devicePixelRatioOf(context),
                  ),
                ),
              ),
              for (var i = 0; i < deal.board.length; i++)
                Positioned(
                  left: pitch * size.columnOf(i),
                  top: pitch * size.rowOf(i),
                  width: pitch,
                  height: pitch,
                  child: Semantics(
                    container:
                        tiles[i] == ElementTile.stone ||
                        tiles[i].isIron ||
                        tiles[i].directional,
                    selected:
                        orderedCards.contains(i) ||
                            areaPreview.contains(i) ||
                            laterWaves.containsKey(i) ||
                            shuffle.contains(i) ||
                            reactions.contains(i)
                        ? true
                        : null,
                    value: held == null
                        ? null
                        : [
                            if (areaPreview.contains(i)) s.previewFirstHit,
                            if (laterWaves[i] case final waves?)
                              s.previewLaterHit(waves.join(', ')),
                            if (orderedCards.contains(i))
                              s.previewFires('${orderedCards.indexOf(i) + 1}')
                            else if (firingWaves[i] case final waves?)
                              s.previewFires(waves.join(', ')),
                            if (shuffle.contains(i)) s.previewShuffle,
                            if (reactions.contains(i)) s.previewReaction,
                          ].join('. '),
                    button: canVisit(i),
                    label: s.labelWithDetail(size.cellLabel(i), cellName(i)),
                    hint:
                        guided != null &&
                            guided.kind == ElementMove.tap &&
                            guided.path.first == i &&
                            tiles[i].rank == 2 &&
                            deal.facing.isNotEmpty
                        ? hint(s, guided)
                        : null,
                    onTap: canVisit(i) ? () => accessibleVisit(i) : null,
                    child: DecoratedBox(
                      position: tiles[i] == ElementTile.stone || tiles[i].isIron
                          ? DecorationPosition.foreground
                          : DecorationPosition.background,
                      decoration: BoxDecoration(
                        color:
                            path.isEmpty &&
                                !resolving &&
                                _powerHighlights.contains(i)
                            ? paleGold
                            : highlighted.contains(i) ||
                                  watchedSulfur.contains(i)
                            ? areaPreview.contains(i) &&
                                      !watchedSulfur.contains(i)
                                  ? firstHitColor
                                  : const Color(0x70F6CC61)
                            : null,
                        border:
                            focus.hasFocus &&
                                FocusManager.instance.highlightMode ==
                                    FocusHighlightMode.traditional &&
                                keyboardCell == i
                            ? Border.all(color: rust, width: 2)
                            : null,
                      ),
                      child: deal.occupied(i)
                          ? const SizedBox.shrink()
                          : tiles[i] == ElementTile.stone
                          ? _wallCell(i, tiles, wallStrengthAt(i))
                          : tiles[i].isIron
                          ? _ironCell(i, tiles)
                          : CustomPaint(
                              foregroundPainter: _OrchardFastening.forCell(
                                i,
                                roots,
                                presses,
                              ),
                              child: Padding(
                                padding: EdgeInsets.all(pitch * .10),
                                child: firing != null
                                    ? _firingGlyph(i, pitch, firing!, queued[i])
                                    : traceOpacity[i] != null
                                    ? FadeTransition(
                                        key: ValueKey(
                                          'escort-${size.cellLabel(i)}',
                                        ),
                                        opacity: traceOpacity[i]!,
                                        child: ElementGlyph(
                                          shapeAt(i),
                                          widget.artwork,
                                          facing: deal.facing[i] ?? 0,
                                        ),
                                      )
                                    : orderedCards.contains(i)
                                    ? CustomPaint(
                                        key: ValueKey(
                                          'order-preview-${size.cellLabel(i)}',
                                        ),
                                        foregroundPainter: _CardCharge(
                                          const AlwaysStoppedAnimation(0),
                                          .85,
                                          .85,
                                          false,
                                        ),
                                        child: ElementGlyph(
                                          tiles[i],
                                          widget.artwork,
                                        ),
                                      )
                                    : growthAt(i) != null
                                    ? ElementGlyph(
                                        growthAt(i)!,
                                        widget.artwork,
                                        key: ValueKey(
                                          growthAt(i) == ElementTile.nugget
                                              ? 'nugget-preview-${size.cellLabel(i)}'
                                              : 'grow-preview-${size.cellLabel(i)}',
                                        ),
                                      )
                                    : lift && areaPreview.contains(i)
                                    ? TweenAnimationBuilder<double>(
                                        tween: Tween(begin: 1, end: 1.12),
                                        duration: GameMotion.durationOf(
                                          context,
                                          const Duration(milliseconds: 220),
                                        ),
                                        curve: Curves.easeOutCubic,
                                        builder: (_, scale, child) =>
                                            Transform.scale(
                                              scale: scale,
                                              child: child,
                                            ),
                                        child: ElementGlyph(
                                          shapeAt(i),
                                          widget.artwork,
                                          facing: deal.facing[i] ?? 0,
                                        ),
                                      )
                                    : _settlingGlyph(i, pitch, shapeAt(i)),
                              ),
                            ),
                    ),
                  ),
                ),
              for (final MapEntry(key: i, value: step) in saltSteps.entries)
                if (tiles[i].grain)
                  Positioned(
                    key: ValueKey('salt-ripple-${size.cellLabel(i)}'),
                    left: pitch * size.columnOf(i),
                    top: pitch * size.rowOf(i),
                    width: pitch,
                    height: pitch,
                    child: IgnorePointer(child: _SaltRipple(step)),
                  ),
              if (_running == null)
                Positioned.fill(
                  child: IgnorePointer(
                    child: CustomPaint(
                      painter: _InkPath(
                        [
                          for (final i
                              in guided?.kind == ElementMove.revolution
                                  ? guided!.path.take(1)
                                  : guided?.path ?? path)
                            centerOf(i),
                        ],
                        guidePlacement?.tail,
                        guidePlacement == null
                            ? const []
                            : {
                                ...?guided?.path,
                                ...?guided?.cells,
                                ...?guided?.resolutions.firstOrNull?.footprint,
                                ...?guided
                                    ?.resolutions
                                    .firstOrNull
                                    ?.absorbed
                                    .keys,
                                ...highlighted,
                                ...watchedSulfur,
                              }.map(centerOf).toList(),
                        aimed && !fourGuide,
                        pitch,
                        widget.artwork,
                      ),
                    ),
                  ),
                ),
              for (final i in {...laterWaves.keys, ...shuffle, ...reactions})
                Positioned(
                  left: pitch * size.columnOf(i),
                  top: pitch * size.rowOf(i),
                  width: pitch,
                  height: pitch,
                  child: IgnorePointer(
                    child: ExcludeSemantics(
                      child: _CascadeMark(
                        pitch: pitch,
                        laterHit:
                            laterWaves.containsKey(i) || shuffle.contains(i),
                        firingWaves: firingWaves[i] ?? const [],
                        reaction: reactions.contains(i),
                      ),
                    ),
                  ),
                ),
              if (spreading case final spread? when !settlingBeforeSpread)
                Positioned.fill(
                  child: IgnorePointer(
                    child: CustomPaint(
                      key: const Key('mercury-spread'),
                      painter: _MercuryReaction(
                        spread,
                        evaporation,
                        pitch,
                        size.columns,
                        _ElementSign.forTile(context, ElementTile.mercury),
                      ),
                    ),
                  ),
                ),
              if (firing case final action?
                  when _wave == 0 && action.kind == ElementMove.attract)
                Positioned.fill(
                  child: IgnorePointer(
                    child: AnimatedBuilder(
                      animation: evaporation,
                      child: ElementGlyph(
                        deal.board[action.attractedCard],
                        widget.artwork,
                      ),
                      builder: (_, child) {
                        final t = evaporation.value;
                        final at = Offset.lerp(
                          center(action.attractedCard),
                          center(action.attractionHeart),
                          const Interval(
                            0,
                            .25,
                            curve: Curves.easeOut,
                          ).transform(t),
                        )!;
                        return Stack(
                          children: [
                            Positioned.fromRect(
                              rect: Rect.fromCenter(
                                center: at,
                                width: pitch * .8,
                                height: pitch * .8,
                              ),
                              child: Opacity(
                                key: const Key('attracted-card'),
                                opacity:
                                    1 - const Interval(.46, .84).transform(t),
                                child: child,
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                ),
              Positioned.fill(child: TraceHalo(path, size, pitch)),
              if (firing case final action? when !_falling && burst != null)
                Positioned.fill(
                  child: IgnorePointer(
                    child: CustomPaint(
                      key: Key(burst),
                      painter: _CardBurst(
                        action,
                        _wave,
                        evaporation,
                        pitch,
                        size.columns,
                        tiles,
                      ),
                    ),
                  ),
                ),
              if (!_falling)
                for (final reflection
                    in (shot ?? displayed?.resolutions.firstOrNull)
                            ?.reflections
                            .entries ??
                        const <MapEntry<int, int>>[])
                  Positioned.fill(
                    child: IgnorePointer(
                      child: CustomPaint(
                        key: ValueKey(
                          'reflection-${size.cellLabel(reflection.key)}',
                        ),
                        painter: _Reflection(
                          center(reflection.key),
                          center(reflection.value),
                          pitch,
                          shot == null ? null : evaporation,
                        ),
                      ),
                    ),
                  ),
              if (deal.stains.isNotEmpty)
                Positioned.fill(
                  key: const ValueKey('board-ink'),
                  child: IgnorePointer(
                    child: FlowingInk(
                      InkPool(size, deal.stains, warnings),
                      pitch,
                    ),
                  ),
                ),
              if (!fourGuide && arrowStart != null)
                for (final end in arrowEnds)
                  Positioned.fill(
                    child: IgnorePointer(
                      child: CustomPaint(
                        key: ValueKey('card-arrow-${size.cellLabel(end)}'),
                        painter: _CardArrow(
                          center(arrowStart),
                          center(end),
                          pitch,
                        ),
                      ),
                    ),
                  ),
              if (deal.escapeTile case final tile?
                  when _wanderPending || _escaping)
                Positioned.fromRect(
                  rect: Rect.fromCenter(
                    center: centerOf(deal.animalCell!),
                    width: pitch * .8,
                    height: pitch * .8,
                  ),
                  child: IgnorePointer(
                    child: _wanderPending
                        ? _settlingGlyph(deal.animalCell!, pitch, tile)
                        : FadeTransition(
                            opacity: ReverseAnimation(
                              evaporation.drive(
                                CurveTween(curve: const Interval(.6, .9)),
                              ),
                            ),
                            child: ElementGlyph(tile, widget.artwork),
                          ),
                  ),
                ),
              if (deal.animal == Companion.foals) ...[
                Positioned.fromRect(
                  rect: Rect.fromCenter(
                    center: centerOf(deal.homeCell!),
                    width: pitch * .95,
                    height: pitch * .95,
                  ),
                  child: IgnorePointer(
                    child: CustomPaint(
                      painter: _CompanionGoal(
                        _CompanionSprite.carriage,
                        widget.artwork.image(Art.foalTeam),
                      ),
                    ),
                  ),
                ),
                Positioned.fill(
                  child: IgnorePointer(
                    child: CustomPaint(
                      painter: _TeamPainter(
                        widget.artwork.image(Art.foals),
                        pitch,
                        centerOf,
                        deal,
                        _running ?? path,
                        _running == null ? null : evaporation,
                      ),
                    ),
                  ),
                ),
              ] else if (home != null)
                Positioned.fill(
                  child: IgnorePointer(
                    child: CustomPaint(
                      key: animalCell == null
                          ? const Key('puppy-home')
                          : ValueKey('puppy-${size.cellLabel(animalCell)}'),
                      painter: _CompanionTrail(
                        widget.artwork.image(
                          deal.animal == Companion.magpie
                              ? Art.magpie
                              : Art.companions,
                        ),
                        widget.artwork.image(
                          deal.animal == Companion.magpie
                              ? Art.magpie
                              : Art.companionMotion,
                        ),
                        ChapterTheme.of(context),
                        pitch,
                        centerOf(home),
                        [
                          for (final i
                              in _running ??
                                  (animalCell == null
                                      ? <int>[]
                                      : path.firstOrNull == animalCell
                                      ? path
                                      : [animalCell]))
                            centerOf(i),
                        ],
                        _running == null ? null : evaporation,
                        animal: deal.animal!,
                        reverse: (home == deal.animalCell) != deal.partnerMoved,
                        canEnter: canEnter,
                        persistent: deal.persistentHome,
                        selected:
                            animalCell != null &&
                            _running == null &&
                            path.firstOrNull == animalCell,
                      ),
                    ),
                  ),
                ),
              if (home != null && _running == null && path.isEmpty)
                for (final (cell, key) in [
                  if (animalCell != null) (animalCell, 'puppy-halo'),
                  (home, 'kennel-halo'),
                ])
                  Positioned.fromRect(
                    rect: Rect.fromCenter(
                      center: centerOf(cell),
                      width: pitch,
                      height: pitch,
                    ),
                    child: IgnorePointer(
                      child: AnimatedOpacity(
                        key: Key(key),
                        opacity: refillCrosses(cell) ? 1 : 0,
                        duration: Duration(milliseconds: resolving ? 60 : 380),
                        curve: Curves.easeOut,
                        child: const CustomPaint(painter: _ProtectionHalo()),
                      ),
                    ),
                  ),
              if (deal.animalCell case final animalCell?
                  when !_companionHintDismissed &&
                      widget.helpProgress.introducesCompanion(widget.puzzle))
                Positioned.fill(
                  child: GuideHint(
                    pitch: pitch,
                    placement: _hintPlacement([animalCell], pitch, inset: 0),
                    explanation:
                        deal.animal == Companion.squirrel && deal.legacySquirrel
                        ? s.companionRule
                        : deal.animal!.words(s).hint,
                  ),
                ),
              if (guided != null)
                Positioned.fill(
                  child: GuideHint(
                    pitch: pitch,
                    placement: guidePlacement!,
                    centerTail: sideCards.isNotEmpty,
                    explanation:
                        _showSuggestions &&
                            widget.puzzle.id == ArcanaReserve.debut
                        ? (deal.moves == 0 ? s.reserveSetup : s.reserveCascade)
                        : hint(s, guided),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CascadeMark extends StatelessWidget {
  const _CascadeMark({
    required this.pitch,
    required this.laterHit,
    required this.firingWaves,
    required this.reaction,
  });

  final double pitch;
  final bool laterHit, reaction;
  final List<int> firingWaves;

  @override
  Widget build(BuildContext context) {
    const teal = Color(0xFF23636A);
    return Padding(
      padding: EdgeInsets.all(pitch * .06),
      child: Stack(
        children: [
          if (laterHit)
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  border: Border.all(color: teal, width: pitch * .044),
                  borderRadius: BorderRadius.circular(pitch * .14),
                ),
              ),
            ),
          if (firingWaves.isNotEmpty)
            Align(
              alignment: Alignment.topRight,
              child: Container(
                height: pitch * .35,
                constraints: BoxConstraints(minWidth: pitch * .35),
                padding: EdgeInsets.symmetric(horizontal: pitch * .05),
                decoration: BoxDecoration(
                  color: teal,
                  borderRadius: BorderRadius.circular(pitch * .09),
                ),
                child: FittedBox(
                  child: Text(
                    firingWaves.join('·'),
                    style: boardValueType(14, color: const Color(0xFFFFFAE9)),
                  ),
                ),
              ),
            ),
          if (reaction)
            Align(
              alignment: Alignment.bottomLeft,
              child: Transform.rotate(
                angle: math.pi / 4,
                child: Container(
                  width: pitch * .22,
                  height: pitch * .22,
                  decoration: BoxDecoration(
                    color: const Color(0xFF69476D),
                    border: Border.all(color: const Color(0xFFFFFAE9)),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class ElementGlyph extends StatelessWidget {
  const ElementGlyph(this.tile, this.artwork, {this.facing = 0, super.key});
  final int facing;
  final ElementTile tile;
  final Artwork artwork;
  @override
  Widget build(BuildContext context) {
    if (tile == ElementTile.water) return const SizedBox.shrink();
    if (tile.frozen) {
      return CustomPaint(
        foregroundPainter: const _ArchiveMark(ElementTile.frozenCup),
        child: Padding(
          padding: const EdgeInsets.all(3),
          child: ElementGlyph(tile.cardSuit!, artwork),
        ),
      );
    }
    if (tile.isPhosphorus) {
      return CustomPaint(
        painter: _PhosphorusMark(tile),
        foregroundPainter: _ElementSign.forTile(context, tile),
      );
    }
    if (tile == ElementTile.wheel) {
      return const ArcanaSymbol(DisplayCard.wheelOfFortune);
    }
    if (tile.directional) return wheelPiece(tile, facing: facing);
    if (tile == ElementTile.antimony) {
      return CustomPaint(
        foregroundPainter: _ElementSign.forTile(context, tile),
        child: wheelPiece(tile),
      );
    }
    if (tile == ElementTile.hermit) {
      return const ArcanaSymbol(DisplayCard.hermit);
    }
    if (tile == ElementTile.justice) {
      return const ArcanaSymbol(DisplayCard.justice);
    }
    if (tile == ElementTile.chariot) {
      return const ArcanaSymbol(DisplayCard.chariot);
    }
    if (tile == ElementTile.gold ||
        tile == ElementTile.nugget ||
        tile == ElementTile.lead ||
        tile == ElementTile.silver ||
        tile == ElementTile.tin) {
      return CustomPaint(
        foregroundPainter: _ElementSign.forTile(context, tile),
        child: FractionallySizedBox(
          widthFactor: tile == ElementTile.tin ? .92 : .79,
          heightFactor: tile == ElementTile.tin ? .92 : .79,
          alignment: const Alignment(-.9, .95),
          child: SvgPicture.asset(
            'assets/art/${tile.name}.svg',
            fit: BoxFit.contain,
          ),
        ),
      );
    }
    if (tile == ElementTile.lovers) {
      return const ArcanaSymbol(DisplayCard.lovers);
    }
    if (tile == ElementTile.pope) return const ArcanaSymbol(DisplayCard.pope);
    if (tile == ElementTile.emperor) {
      return const ArcanaSymbol(DisplayCard.emperor);
    }
    if (tile.isIron) {
      return CustomPaint(
        painter: _IronBarrier(tile),
        foregroundPainter: _ElementSign.forTile(context, tile),
      );
    }
    if (tile.isCopper || tile == ElementTile.empress) {
      return CustomPaint(
        painter: _OrchardMark(tile),
        foregroundPainter: _ElementSign.forTile(context, tile),
      );
    }
    if (tile == ElementTile.mercury ||
        tile == ElementTile.cracked ||
        tile.popess) {
      return CustomPaint(
        painter: _ArchiveMark(tile),
        foregroundPainter: _ElementSign.forTile(context, tile),
      );
    }
    if (tile.pip) {
      return CustomPaint(
        painter: SuitPainter(artwork, {Suit.read(tile.symbol)}),
      );
    }
    if (tile.grain) return _SaltGlyph(tile.hits);
    if (tile == ElementTile.stone) {
      return CustomPaint(
        painter: _StoneWall(artwork, strength: 1, remaining: 1),
      );
    }
    if (tile.isSulfur || tile == ElementTile.wild) {
      return CustomPaint(
        painter: _ElementMark(tile),
        foregroundPainter: _ElementSign.forTile(context, tile),
      );
    }
    if (tile == ElementTile.magician) {
      return Image.asset(
        Art.magician.path,
        fit: BoxFit.contain,
        excludeFromSemantics: true,
      );
    }
    if (tile == ElementTile.fool) {
      return Image.asset(
        AppAssets.foolBoard,
        fit: BoxFit.contain,
        excludeFromSemantics: true,
      );
    }
    final chapter = ChapterTheme.of(context);
    return Center(
      child: AspectRatio(
        aspectRatio: .73,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: Color.lerp(Colors.white, chapter.tint, .42),
            borderRadius: BorderRadius.circular(3),
            border: Border.all(
              color: Color.lerp(chapter.accent, rule, .55)!,
              width: 1.35,
            ),
          ),
          child: tile.stamped
              ? Center(
                  child: FractionallySizedBox(
                    widthFactor: .84,
                    heightFactor: .68,
                    child: Opacity(
                      opacity: .62,
                      child: ElementGlyph(tile.cardSuit!, artwork),
                    ),
                  ),
                )
              : tile.cardSuit != null
              ? Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 1),
                  child: CustomPaint(
                    painter: RankedPipsPainter(
                      artwork,
                      Suit.read(tile.cardSuit!.symbol),
                      tile.rank,
                    ),
                  ),
                )
              : tile.numbered
              ? Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 3,
                    vertical: 2,
                  ),
                  child: FittedBox(
                    child: Text(
                      tile.symbol,
                      style: boardValueType(28, color: chapter.ink),
                    ),
                  ),
                )
              : null,
        ),
      ),
    );
  }
}

class _ImpactLight {
  _ImpactLight(Color tint)
    : wash = Paint()
        ..shader = ui.Gradient.radial(
          Offset.zero,
          1,
          [const Color(0xFFFFF3CA), tint, tint.withValues(alpha: 0)],
          const [0, .48, 1],
        );

  final Paint wash;
  final Paint glint = Paint();
  static final star = Path()
    ..moveTo(0, -1)
    ..quadraticBezierTo(.09, -.12, .72, 0)
    ..quadraticBezierTo(.09, .12, 0, 1)
    ..quadraticBezierTo(-.09, .12, -.72, 0)
    ..quadraticBezierTo(-.09, -.12, 0, -1)
    ..close();

  void paint(Canvas canvas, Offset at, double pitch, double phase) {
    if (phase <= 0 || phase >= 1) return;
    final strength = math.sin(math.pi * phase);
    final radius = pitch * (.32 + .32 * phase);
    canvas.save();
    canvas.translate(at.dx, at.dy);
    canvas.save();
    canvas.scale(radius);
    wash.color = const Color(0xFFFFFFFF).withValues(alpha: .68 * strength);
    canvas.drawCircle(Offset.zero, 1, wash);
    canvas.restore();
    canvas.translate(pitch * .22, -pitch * .22);
    canvas.scale(pitch * .19 * strength);
    glint.color = const Color(0xFFFFF8DF).withValues(alpha: strength);
    canvas.drawPath(star, glint);
    canvas.restore();
  }
}

class _CardCharge extends CustomPainter {
  _CardCharge(this.phase, this.start, this.end, this.firing)
    : super(repaint: phase);

  final Animation<double> phase;
  final double start, end;
  final bool firing;

  @override
  void paint(Canvas canvas, Size size) {
    final t = phase.value;
    final change = firing
        ? const Interval(.22, .56).transform(t)
        : const Interval(.40, .78, curve: Curves.easeOut).transform(t);
    final light = ui.lerpDouble(start, end, change)!;
    if (light <= 0) return;
    final h = math.min(size.height, size.width / .73);
    final rim = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: size.center(Offset.zero),
        width: h * .73,
        height: h,
      ),
      Radius.circular(h * .08),
    );
    final brush = Paint()..style = PaintingStyle.stroke;
    canvas.drawRRect(
      rim,
      brush
        ..strokeWidth = h * (.08 + .05 * light)
        ..color = const Color(0xFF93531F).withValues(alpha: .85 * light),
    );
    canvas.drawRRect(
      rim,
      brush
        ..strokeWidth = h * .065
        ..color = const Color(0xFFFFE69A).withValues(alpha: light),
    );
  }

  @override
  bool shouldRepaint(_CardCharge old) =>
      old.phase != phase ||
      old.start != start ||
      old.end != end ||
      old.firing != firing;
}

class _CardBurst extends CustomPainter {
  final List<ElementTile> tiles;
  _CardBurst(
    this.action,
    this.index,
    this.progress,
    this.pitch,
    this.columns,
    this.tiles,
  ) : super(repaint: progress);
  final ElementStroke action;
  final int index;
  final Animation<double> progress;
  final double pitch;
  final int columns;

  Offset center(int cell) =>
      Offset((cell % columns + .5) * pitch, (cell ~/ columns + .5) * pitch);

  late final light = _ImpactLight(
    index.isEven ? const Color(0xFFF1BC58) : const Color(0xFF70CDBB),
  );

  @override
  void paint(Canvas canvas, Size size) {
    final t = progress.value;
    final wave = action.resolutions[index];
    for (final cell in wave.disappearing) {
      if (tiles[cell] != ElementTile.antimony) continue;
      final base = center(cell);
      var top = cell;
      while (top >= columns && wave.footprint.contains(top - columns)) {
        top -= columns;
      }
      final height = base.dy - center(top).dy + pitch * .36;
      final trail = Paint()
        ..color = const Color(0xffb7d4e5)
            .withValues(alpha: .78 * math.sin(t * math.pi))
        ..strokeWidth = pitch * .085
        ..strokeCap = StrokeCap.round;
      for (var target = cell - columns; target >= top; target -= columns) {
        final end = center(target);
        canvas.drawLine(end.translate(0, pitch * .34), end, trail);
      }
      final brush = Paint()
        ..strokeCap = StrokeCap.round
        ..style = PaintingStyle.stroke;
      for (var j = 0; j < 17; j++) {
        final phase = (t * 1.5 - j * .03).clamp(0.0, 1.0);
        final alpha = math.sin(phase * math.pi);
        final at =
            base +
            Offset(math.sin(j * 7) * pitch * .25 * alpha, -height * phase);
        final tip = at.translate(0, -pitch * .19 * alpha);
        brush.color = const Color(0xff7191aa).withValues(alpha: alpha);
        brush.strokeWidth = pitch * .065;
        final streak = Path()
          ..moveTo(at.dx, at.dy)
          ..lineTo(tip.dx, tip.dy);
        canvas.drawPath(streak, brush);
        brush.color = const Color(0xffffffff).withValues(alpha: alpha);
        brush.strokeWidth = pitch * .032;
        canvas.drawPath(streak, brush);
      }
    }
    if (index == 0 && tiles[action.path.first] == ElementTile.antimony) {
      final metal = Paint()
        ..strokeWidth = pitch * .046
        ..strokeCap = StrokeCap.round
        ..color = const Color(0xff80a7bd)
            .withValues(alpha: math.sin(t * math.pi));
      for (final source in wave.targets) {
        if (tiles[source] != ElementTile.tin) continue;
        for (final target in wave.footprint) {
          if (source % columns == target % columns ||
              source ~/ columns == target ~/ columns) {
            canvas.drawLine(center(source), center(target), metal);
          }
        }
      }
      for (final pair in wave.reflections.entries) {
        canvas.drawLine(center(pair.key), center(pair.value), metal);
      }
      return;
    }
    if (index == 0 && action.kind == ElementMove.spark) {
      _paintMixedFire(
        canvas,
        action.resolutions.first.footprint.map(center),
        pitch,
        t,
      );
      return;
    }
    final fade = 1 - const Interval(.66, 1).transform(t);
    final echo = action.resolutions[index].echoOrigin;
    final ink = echo != null
        ? const Color(0xFFB47C17)
        : index.isEven
        ? const Color(0xFFA24B20)
        : const Color(0xFF176B76);
    final core = echo != null || index.isEven
        ? const Color(0xFFFFE0A0)
        : const Color(0xFFB9F4E5);
    final brush = Paint()..strokeCap = StrokeCap.round;
    final resolution = action.resolutions[index];
    if (action.kind == ElementMove.advance && index == 0) {
      final y = size.height * t;
      final bounds = Rect.fromLTWH(0, y - pitch, size.width, pitch * 2);
      canvas.drawRect(
        bounds,
        Paint()
          ..shader = ui.Gradient.linear(
            bounds.topCenter,
            bounds.bottomCenter,
            const [Color(0x00ffce53), Color(0x99ffce53), Color(0x00ffce53)],
            const [0, .5, 1],
          ),
      );
      for (final i in resolution.targets) {
        final at = center(i);
        light.paint(canvas, at, pitch, (t - at.dy / size.height * .6) / .4);
      }
      return;
    }
    final source = echo ?? resolution.origin;
    final from = center(source ?? action.path.first);
    final reachCells = action.kind == ElementMove.renew
        ? resolution.targets
        : resolution.footprint;
    final furthest = reachCells.fold<double>(
      pitch,
      (reach, cell) => math.max(reach, (center(cell) - from).distance),
    );
    final cardBurst =
        source != null &&
        (index > 0 ||
            action.kind == ElementMove.attract ||
            action.kind == ElementMove.advance ||
            action.kind == ElementMove.order ||
            action.kind == ElementMove.tap ||
            action.kind == ElementMove.crackFire);
    for (final cell in resolution.targets) {
      final at = center(cell);
      final arrival = action.isShape && index == 0
          ? .10
          : cardBurst
          ? .46
          : .10 + .42 * (at - from).distance / furthest;
      light.paint(canvas, at, pitch, (t - arrival) / .46);
    }
    if (action.kind == ElementMove.transmute ||
        action.kind == ElementMove.equalize ||
        action.kind == ElementMove.solitude ||
        action.kind == ElementMove.grow) {
      return;
    }
    if (source == null) {
      final outline = Path()
        ..addPolygon(action.path.map(center).toList(), true);
      canvas.drawPath(
        outline,
        Paint()..color = ink.withValues(alpha: .20 * fade),
      );
      brush
        ..style = PaintingStyle.stroke
        ..strokeWidth = pitch * .065
        ..strokeJoin = StrokeJoin.round
        ..color = ink.withValues(alpha: fade);
      canvas.drawPath(outline, brush);
    }
    if (source case final origin?) {
      final from = center(origin);
      brush
        ..style = PaintingStyle.stroke
        ..strokeWidth = pitch * .045
        ..color = ink.withValues(alpha: .92 * fade);
      canvas.drawCircle(from, pitch * (.18 + .40 * t), brush);
      if (action.kind == ElementMove.renew) return;
      final advance = cardBurst
          ? const Interval(.22, .46).transform(t)
          : const Interval(.10, .52).transform(t);
      final front = furthest * advance;
      for (final cell in resolution.footprint) {
        final delta = center(cell) - from;
        final reach = cardBurst
            ? advance
            : delta.distance == 0
            ? 1.0
            : math.min(1.0, front / delta.distance);
        final tip = from + delta * reach;
        final tail = from + delta * (reach * t * .82);
        brush
          ..style = PaintingStyle.stroke
          ..strokeWidth = pitch * .105
          ..color = ink.withValues(alpha: .85 * fade);
        canvas.drawLine(tail, tip, brush);
        brush
          ..strokeWidth = pitch * .041
          ..color = core.withValues(alpha: fade);
        canvas.drawLine(tail, tip, brush);
      }
    }
  }

  @override
  bool shouldRepaint(_CardBurst old) =>
      old.action != action ||
      old.index != index ||
      old.pitch != pitch ||
      old.columns != columns ||
      old.progress != progress;
}

class _SaltRipple extends StatelessWidget {
  const _SaltRipple(this.step);
  final int step;

  @override
  Widget build(BuildContext context) {
    final reduced = MediaQuery.disableAnimationsOf(context);
    final delay = step * 140;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: reduced ? 1.0 : -delay / 600, end: 1),
      duration: reduced
          ? Duration.zero
          : GameMotion.durationOf(context, Duration(milliseconds: delay + 600)),
      builder: (_, progress, _) {
        final t = progress.clamp(0.0, 1.0);
        final pulse = math.sin(t * math.pi);
        final diameter = .84 + .14 * pulse;
        return FractionallySizedBox(
          widthFactor: diameter,
          heightFactor: diameter,
          child: DecoratedBox(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: gold.withValues(alpha: .55 + .45 * t),
                width: 1.6 + pulse * 1.8,
              ),
              boxShadow: [
                BoxShadow(
                  color: paleGold.withValues(alpha: .55 + .4 * pulse),
                  blurRadius: 4 + 5 * pulse,
                  blurStyle: BlurStyle.outer,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _SaltVapour extends CustomPainter {
  _SaltVapour(this.progress, this.cell) : super(repaint: progress);

  final Animation<double> progress;
  final int cell;

  @override
  void paint(Canvas canvas, Size size) {
    final t = progress.value;
    if (t <= 0 || t >= 1) return;
    final brush = Paint();
    final side = size.shortestSide;
    for (var i = 0; i < 8; i++) {
      final lift = ((t - (i % 3) * .08) / .84).clamp(0.0, 1.0);
      final opacity = math.sin(math.pi * lift);
      final drift = math.sin(cell + i * 2.4 + lift * 2);
      final point = Offset(
        size.width / 2 + side * ((i - 3.5) * .068 + drift * lift * .12),
        size.height / 2 + side * (.15 - lift * (.44 + (i % 3) * .08)),
      );
      final radius = side * (.022 + .02 * lift);
      brush.color = const Color(0xFF82796B).withValues(alpha: .7 * opacity);
      canvas.drawCircle(point, radius, brush);
      brush.color = const Color(0xFFFFFAEB).withValues(alpha: opacity);
      canvas.drawCircle(point, radius * .72, brush);
    }
  }

  @override
  bool shouldRepaint(_SaltVapour old) =>
      old.progress != progress || old.cell != cell;
}

class _ElementSign extends CustomPainter {
  const _ElementSign(this.tile);

  static _ElementSign? forTile(BuildContext context, ElementTile tile) {
    if (!(SettingsScope.maybeOf(context)?.showElementSymbols ?? true)) {
      return null;
    }
    if (tile.isIron) return const _ElementSign(ElementTile.iron);
    if (tile.traceableElement ||
        tile == ElementTile.antimony ||
        tile == ElementTile.tin ||
        tile == ElementTile.lead ||
        tile == ElementTile.gold ||
        tile == ElementTile.silver) {
      return _ElementSign(tile.base);
    }
    return null;
  }

  final ElementTile tile;

  @override
  void paint(Canvas canvas, Size size) {
    final side = size.shortestSide;
    canvas.save();
    canvas.translate(size.width / 2 + .33 * side, size.height / 2 - .31 * side);
    canvas.scale(side);
    final pen = Paint()
      ..color = const Color(0x998b9093)
      ..strokeWidth = .04
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;
    final sign = Path();
    switch (tile) {
      case ElementTile.antimony:
        sign
          ..moveTo(-.13, -.05)
          ..lineTo(.13, -.05)
          ..cubicTo(.13, .2, -.13, .2, -.13, -.05);
        for (final x in [-.13, -.13 / 3, .13 / 3]) {
          sign
            ..moveTo(x, -.05)
            ..cubicTo(x, -.15, x + .26 / 3, -.15, x + .26 / 3, -.05);
        }
      case ElementTile.iron:
        sign
          ..addOval(
            Rect.fromCircle(center: const Offset(-.04, .04), radius: .09),
          )
          ..moveTo(.024, -.024)
          ..lineTo(.13, -.13)
          ..lineTo(.025, -.13)
          ..moveTo(.13, -.13)
          ..lineTo(.13, -.025);
      case ElementTile.tin:
        sign
          ..moveTo(-.12, -.08)
          ..cubicTo(-.12, -.19, .1, -.14, -.12, .055)
          ..lineTo(.13, .055)
          ..moveTo(.065, -.14)
          ..lineTo(.065, .14);
      case ElementTile.gold:
      case ElementTile.nugget:
        sign
          ..addOval(Rect.fromCircle(center: Offset.zero, radius: .114))
          ..addOval(Rect.fromCircle(center: Offset.zero, radius: .018));
      case ElementTile.lead:
        sign
          ..moveTo(-.06, -.14)
          ..lineTo(-.06, .07)
          ..moveTo(-.13, -.08)
          ..lineTo(.015, -.08)
          ..moveTo(-.06, .035)
          ..cubicTo(.02, -.085, .135, -.02, .055, .08)
          ..quadraticBezierTo(.0, .17, .11, .12);
      case ElementTile.silver:
        sign
          ..moveTo(.065, -.135)
          ..cubicTo(-.17, -.135, -.17, .135, .065, .135)
          ..cubicTo(-.05, .07, -.05, -.07, .065, -.135)
          ..close();
      case ElementTile.salt:
        sign
          ..addOval(Rect.fromCircle(center: Offset.zero, radius: .115))
          ..moveTo(-.115, 0)
          ..lineTo(.115, 0);
      case ElementTile.phosphorus:
        sign
          ..moveTo(0, -.165)
          ..lineTo(-.10, -.03)
          ..lineTo(.10, -.03)
          ..close()
          ..moveTo(0, -.03)
          ..lineTo(0, .19)
          ..moveTo(-.084, .045)
          ..lineTo(.084, .045)
          ..moveTo(-.084, .13)
          ..lineTo(.084, .13);
      case ElementTile.sulfur:
        sign
          ..moveTo(0, -.155)
          ..lineTo(-.095, -.005)
          ..lineTo(.095, -.005)
          ..close()
          ..moveTo(0, -.005)
          ..lineTo(0, .155)
          ..moveTo(-.075, .085)
          ..lineTo(.075, .085);
      case ElementTile.copperOre:
      case ElementTile.mercury:
        final mercury = tile == ElementTile.mercury;
        if (mercury) {
          sign
            ..moveTo(-.09, -.16)
            ..cubicTo(-.09, -.06, .09, -.06, .09, -.16);
        }
        sign
          ..addOval(
            Rect.fromCircle(
              center: Offset(0, mercury ? 0 : -.06),
              radius: mercury ? .085 : .10,
            ),
          )
          ..moveTo(0, mercury ? .085 : .04)
          ..lineTo(0, .195)
          ..moveTo(-.075, .135)
          ..lineTo(.075, .135);
      default:
        break;
    }
    canvas.drawPath(sign, pen);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_ElementSign old) => old.tile != tile;
}

class _SaltGlyph extends StatelessWidget {
  const _SaltGlyph(this.hits);
  final int hits;

  @override
  Widget build(BuildContext context) => CustomPaint(
    foregroundPainter: _ElementSign.forTile(context, ElementTile.salt),
    child: FractionallySizedBox(
      alignment: const Alignment(-.6, .72),
      widthFactor: .82,
      heightFactor: .72,
      child: Image.asset(
        AppAssets.salt(hits),
        fit: BoxFit.contain,
        excludeFromSemantics: true,
      ),
    ),
  );
}

class _Reflection extends CustomPainter {
  _Reflection(this.from, this.to, this.pitch, this.progress)
    : super(repaint: progress);
  final Animation<double>? progress;
  final Offset from, to;
  final double pitch;
  @override
  void paint(Canvas canvas, Size size) {
    final pen = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    final direction = (to - from) / (to - from).distance;
    for (final (width, color) in [
      (.065, Colors.white),
      (.032, const Color(0xff516778)),
    ]) {
      pen
        ..color = color
        ..strokeWidth = pitch * width;
      canvas.drawLine(
        from + direction * pitch * .32,
        to - direction * pitch * .38,
        pen,
      );
      canvas.drawArc(
        Rect.fromCircle(center: to, radius: pitch * .39),
        math.pi * .27,
        math.pi * 1.46,
        false,
        pen,
      );
    }
    if (progress case final animation?) {
      final t = const Interval(.26, .82).transform(animation.value);
      if (t <= 0 || t >= 1) return;
      final at = Offset.lerp(from, to, t)!;
      final radius = pitch * .21 * math.sin(math.pi * t);
      canvas.save();
      canvas.translate(at.dx, at.dy);
      canvas.scale(radius);
      canvas.drawPath(
        _ImpactLight.star,
        pen
          ..strokeWidth = .20
          ..color = const Color(0xff516778),
      );
      canvas.drawPath(
        _ImpactLight.star,
        pen
          ..style = PaintingStyle.fill
          ..color = Colors.white,
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_Reflection old) =>
      old.from != from ||
      old.to != to ||
      old.pitch != pitch ||
      old.progress != progress;
}

class _CardArrow extends CustomPainter {
  const _CardArrow(this.start, this.end, this.pitch);
  final Offset start, end;
  final double pitch;
  @override
  void paint(Canvas canvas, Size size) {
    final direction = (end - start) / (end - start).distance;
    final across = Offset(-direction.dy, direction.dx);
    final tip = end;
    final neck = tip - direction * (pitch * .28);
    final tail = start + direction * (pitch * .30);
    final arrow = Path()
      ..addPolygon([
        tail - across * (pitch * .045),
        neck - across * (pitch * .045),
        neck - across * (pitch * .145),
        tip,
        neck + across * (pitch * .145),
        neck + across * (pitch * .045),
        tail + across * (pitch * .045),
      ], true);
    canvas.drawPath(
      arrow,
      Paint()
        ..color = paper
        ..style = PaintingStyle.stroke
        ..strokeJoin = StrokeJoin.round
        ..strokeWidth = pitch * .065,
    );
    canvas.drawPath(arrow, Paint()..color = rust);
  }

  @override
  bool shouldRepaint(_CardArrow old) =>
      start != old.start || end != old.end || pitch != old.pitch;
}

void _paintGuideHand(
  Canvas canvas,
  Size size,
  Artwork artwork,
  Offset target,
  double pitch,
  List<Offset> occupied, {
  HintTail? tail,
}) {
  const sides = {
    HintTail.top: Offset(0, 1),
    HintTail.left: Offset(1, 0),
    HintTail.right: Offset(-1, 0),
    HintTail.bottom: Offset(0, -1),
  };
  for (final side in sides.entries) {
    if (side.key == tail) continue;
    final direction = side.value;
    final center = target + direction * (pitch * .84);
    final vertical = direction.dx == 0;
    final bounds = Rect.fromCenter(
      center: center,
      width: pitch * (vertical ? .36 : .62),
      height: pitch * (vertical ? .62 : .36),
    );
    if (!(Offset.zero & size).contains(bounds.topLeft) ||
        !(Offset.zero & size).contains(bounds.bottomRight) ||
        occupied.any(
          (cell) => bounds.overlaps(
            Rect.fromCenter(center: cell, width: pitch, height: pitch),
          ),
        )) {
      continue;
    }
    final tip = target + direction * (pitch * .56);
    canvas.save();
    canvas.translate(tip.dx, tip.dy);
    canvas.rotate(direction.direction - math.pi / 2);
    artwork.paint(canvas, Art.hand, scale: pitch / 100);
    canvas.restore();
    return;
  }
}

class _InkPath extends CustomPainter {
  const _InkPath(
    this.points,
    this.tail,
    this.occupied,
    this.filling,
    this.pitch,
    this.artwork,
  );
  final List<Offset> points;
  final HintTail? tail;
  final List<Offset> occupied;
  bool get guide => tail != null;
  final bool filling;
  final Artwork artwork;
  final double pitch;
  @override
  void paint(Canvas c, Size s) {
    if (points.isEmpty) return;
    final pen = Paint()
      ..color = guide ? rust.withValues(alpha: .72) : ink
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = guide ? 2.8 : 4;
    if (points.length > 1) {
      final line = Path()..moveTo(points.first.dx, points.first.dy);
      for (var i = 1; i < points.length; i++) {
        final end = filling && i == points.length - 1
            ? Offset.lerp(points[i - 1], points[i], .36)!
            : points[i];
        line.lineTo(end.dx, end.dy);
      }
      c.drawPath(line, pen);
    }
    final guidedTap = guide && points.length == 1;
    c.drawCircle(points.first, pitch * (guidedTap ? .41 : .23), pen);
    if (guide) {
      _paintGuideHand(c, s, artwork, points.first, pitch, occupied, tail: tail);
    }
    if (guide && !filling && points.length > 1) {
      final a = points.first, b = points[1], delta = b - a;
      final dir = delta / delta.distance,
          mid = a + delta * .52,
          perp = Offset(-dir.dy, dir.dx);
      c.drawLine(mid, mid - dir * 9 + perp * 5, pen);
      c.drawLine(mid, mid - dir * 9 - perp * 5, pen);
    }
  }

  @override
  bool shouldRepaint(_InkPath old) => true;
}
