part of 'element_page.dart';

void showElementHelp(
  BuildContext context,
  Set<HelpMechanic> revealed,
  Artwork artwork,
  PuzzleCatalog catalog, [
  Companion? companion,
  BoardMetrics? metrics,
  bool legacySquirrel = false,
]) {
  final pages = elementHelpPages(
    context,
    revealed,
    artwork,
    catalog,
    companion,
    metrics,
    legacySquirrel,
  );
  showDeckDialog<void>(context: context, builder: (_) => pages);
}

MechanicPages elementHelpPages(
  BuildContext context,
  Set<HelpMechanic> revealed,
  Artwork artwork,
  PuzzleCatalog catalog, [
  Companion? companion,
  BoardMetrics? metrics,
  bool legacySquirrel = false,
]) {
  final s = AppLocalizations.of(context)!;
  final hasCorners = revealed.any(HelpMechanic.traceable.contains);
  final hasMaterials = revealed.any(HelpMechanic.materials.contains);
  final chains = revealed.contains(HelpMechanic.elementCascade);
  final rules = <(HelpMechanic?, String, String)>[
    (null, s.helpTraceTab, s.elementTrace),
    if (revealed.contains(HelpMechanic.elementShapes))
      (
        HelpMechanic.elementShapes,
        s.helpRectanglesTitle,
        hasCorners ? s.elementShapeHits : s.elementRectangleRule,
      ),
    if (revealed.contains(HelpMechanic.elementWater))
      (HelpMechanic.elementWater, s.elementWater, s.elementWaterRule),
    if (revealed.contains(HelpMechanic.elementSlide))
      (HelpMechanic.elementSlide, s.elementSlide, s.elementSlideRule),
    if (revealed.contains(HelpMechanic.elementBlank) &&
        revealed.contains(HelpMechanic.elementTwo))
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
        '${s.diamondOutline} ${s.elementStrokeDirection}',
      ),
    if (revealed.contains(HelpMechanic.elementSalt))
      (HelpMechanic.elementSalt, s.elementSalt, s.elementSaltRule),
    if (revealed.contains(HelpMechanic.elementScroll))
      (HelpMechanic.elementScroll, s.boardScroll, s.scrollRule),
    if (revealed.contains(HelpMechanic.elementFool))
      (HelpMechanic.elementFool, s.foolChapter, s.elementRenew),
    if (revealed.contains(HelpMechanic.arcanaReserve))
      (
        HelpMechanic.arcanaReserve,
        s.reserveTitle,
        chains ? s.reserveRule : s.reserveShapeRule,
      ),
    if (revealed.contains(HelpMechanic.elementGilding))
      (HelpMechanic.elementGilding, s.boardGilding, s.gildingRule),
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
    if (revealed.contains(HelpMechanic.elementShield))
      (HelpMechanic.elementShield, s.shield, s.shieldRule),
    if (revealed.contains(HelpMechanic.elementShutter))
      (HelpMechanic.elementShutter, s.boardShutter, s.shutterRule),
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
    if (revealed.contains(HelpMechanic.elementVine))
      (HelpMechanic.elementVine, s.orchardVine, s.orchardVineRule),
    if (revealed.contains(HelpMechanic.elementSix))
      (HelpMechanic.elementSix, s.orchardSix, s.orchardSixRule),
    if (revealed.contains(HelpMechanic.elementEmpress))
      (HelpMechanic.elementEmpress, s.empressCard, s.orchardGrowRule),
    if (revealed.contains(HelpMechanic.elementPress))
      (HelpMechanic.elementPress, s.orchardPress, s.orchardPressRule),
    if (revealed.contains(HelpMechanic.elementIron))
      (HelpMechanic.elementIron, s.bridgeIron, s.bridgeIronRule),
    if (revealed.contains(HelpMechanic.elementEmperor))
      (HelpMechanic.elementEmperor, s.emperorOrder, s.emperorOrderRule),
    if (revealed.contains(HelpMechanic.elementTin))
      (HelpMechanic.elementTin, s.foundryTin, s.foundryTinRule),
    if (revealed.contains(HelpMechanic.elementSeven))
      (HelpMechanic.elementSeven, s.foundrySeven, s.foundrySevenRule),
    if (revealed.contains(HelpMechanic.elementPope))
      (HelpMechanic.elementPope, s.foundryRite, s.foundryRiteRule),
    if (revealed.contains(HelpMechanic.elementBell))
      (HelpMechanic.elementBell, s.foundryBell, s.foundryBellRule),
    if (revealed.contains(HelpMechanic.elementSilver))
      (HelpMechanic.elementSilver, s.loversSilver, s.loversSilverRule),
    if (revealed.contains(HelpMechanic.elementCanal))
      (HelpMechanic.elementCanal, s.boardCanal, s.canalRule),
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
      (
        HelpMechanic.elementAdvance,
        s.chariotAdvance,
        revealed.contains(HelpMechanic.elementLead)
            ? s.chariotAdvanceRule
            : s.guideAdvance,
      ),
    if (revealed.contains(HelpMechanic.elementMirror))
      (HelpMechanic.elementMirror, s.mirror, s.mirrorRule),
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
    if (revealed.contains(HelpMechanic.elementFlower))
      (HelpMechanic.elementFlower, s.boardFlower, s.flowerRule),
    if (revealed.contains(HelpMechanic.elementSolitude))
      (HelpMechanic.elementSolitude, s.hermitSolitude, s.hermitSolitudeRule),
    if (revealed.contains(HelpMechanic.elementAntimony))
      (HelpMechanic.elementAntimony, s.antimony, s.antimonyRule),
    if (revealed.contains(HelpMechanic.elementRevolution))
      (HelpMechanic.elementRevolution, s.revolution, s.guideRevolution),
    if (revealed.contains(HelpMechanic.elementZinc))
      (HelpMechanic.elementZinc, s.zinc, s.zincRule),
    if (revealed.contains(HelpMechanic.elementElastic))
      (HelpMechanic.elementElastic, s.elasticBand, s.elasticRule),
    if (revealed.contains(HelpMechanic.elementWhirlwind))
      (HelpMechanic.elementWhirlwind, s.whirlwind, s.whirlwindRule),
  ];
  final examples = _HelpMove.examples(catalog, revealed);
  final topics = [
    for (final rule in rules) ...[
      rule.$1?.name ?? 'trace',
      if (rule.$1 == HelpMechanic.arcanaReserve) 'reservePlacement',
    ],
  ];
  return MechanicPages([
    for (final (topic, title, caption) in rules) ...[
      (
        title,
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 12,
          children: [
            if (examples[topic]?.firstOrNull case final example?)
              if (topic == HelpMechanic.arcanaReserve)
                _ReserveCascadeDemo(
                  chains
                      ? example
                      : examples[HelpMechanic.elementShapes]?.firstOrNull ??
                            example,
                  artwork,
                  revealed,
                )
              else
                _ElementDemo(example, artwork, revealed),
            Text(caption),
            if ((topic == HelpMechanic.elementBell ||
                    topic == HelpMechanic.elementFlower) &&
                revealed.contains(HelpMechanic.elementBell) &&
                revealed.contains(HelpMechanic.elementFlower))
              Text(s.compoundEchoRule),
            if (HelpMechanic.materials.contains(topic) &&
                topic != HelpMechanic.elementSalt &&
                topic != HelpMechanic.elementIron)
              Text(s.elementTraceHit),
            for (final example in (examples[topic] ?? const <_HelpMove>[]).skip(
              1,
            ))
              _ElementDemo(example, artwork, revealed),
            if (topic == null) ...[
              if (hasMaterials) Text(s.elementTraceStop),
              if (companion != null) ...[
                if (companion == Companion.puppy ||
                    companion == Companion.squirrel && legacySquirrel ||
                    const {
                      Companion.kitten,
                      Companion.owlet,
                      Companion.ram,
                      Companion.elephant,
                    }.contains(companion))
                  Text(s.companionRule),
                if (companion != Companion.puppy &&
                    !(companion == Companion.squirrel && legacySquirrel))
                  Text(companion.words(s).hint),
                if (companion == Companion.ram &&
                    revealed.contains(HelpMechanic.elementIron))
                  Text(s.ramIronRule),
                if (companion == Companion.lion) Text(s.lionLandingRule),
                if (companion == Companion.serpents)
                  Text(s.serpentsEscapeRule)
                else if (companion == Companion.eaglet ||
                    companion == Companion.magpie ||
                    companion == Companion.moth ||
                    companion == Companion.lion ||
                    companion == Companion.squirrel && !legacySquirrel)
                  Text(s.companionEscapeRule),
              ],
              Text(s.elementGoalRule),
              Text(s.resultScoreRule),
              if (revealed.contains(HelpMechanic.elementShapes))
                Text(s.shapeScoreRule),
            ],
            if (topic == HelpMechanic.elementDiamond && hasMaterials)
              Text(s.diamondPurification),
            if (topic == HelpMechanic.elementPress &&
                revealed.contains(HelpMechanic.elementEmpress))
              Text(s.pressGrowRule),
            if (topic == HelpMechanic.elementGold &&
                revealed.contains(HelpMechanic.elementTen))
              Text(s.goldRanks),
            if (topic == HelpMechanic.elementBlank) ...[
              if (revealed.contains(HelpMechanic.elementBlastBlank)) ...[
                if (examples[HelpMechanic.elementBlastBlank]?.firstOrNull
                    case final demo?)
                  _ElementDemo(demo, artwork, revealed),
                Text(s.elementBlastAbsorption),
              ],
            ],
            if (topic == HelpMechanic.elementShapes) Text(s.shapeSweep),
            if (topic == HelpMechanic.elementShapes && hasCorners) ...[
              Text(s.shapeElementSweep),
              if (revealed.contains(HelpMechanic.elementBlank) &&
                  revealed.contains(HelpMechanic.elementTwo))
                Text(s.elementShapeBlank),
            ],
            if (topic == HelpMechanic.elementShapes &&
                revealed.contains(HelpMechanic.elementBlank) &&
                revealed.contains(HelpMechanic.elementTwo))
              Text(s.shapeCardsRule),
            if (topic == HelpMechanic.elementShapes &&
                revealed.any(
                  const {
                    HelpMechanic.elementShield,
                    HelpMechanic.elementCogwheel,
                    HelpMechanic.elementMirror,
                  }.contains,
                ))
              Text(s.shapeDefense),
            if (topic == HelpMechanic.arcanaReserve) Text(s.reserveDrawRule),
            if (topic == HelpMechanic.elementMagician)
              Text(hasCorners ? s.elementWildcardRule : s.guideWildcard),
            if (topic == HelpMechanic.elementRevolution &&
                revealed.contains(HelpMechanic.elementShield) &&
                revealed.contains(HelpMechanic.elementMirror) &&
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
            if (topic == HelpMechanic.elementPhosphorus &&
                revealed.contains(HelpMechanic.elementDiamond))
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
  ], onRead: (i) => metrics?.count('help', topics[i]));
}
