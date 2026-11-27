part of 'painted_puzzle_scene.dart';

const _gameplayCompositions = {
  PuzzleScene.ridge: GameplayComposition(Rect.fromLTRB(.14, .276, .81, .503), {
    TargetLabel.trailMarker: Rect.fromLTWH(.661, .312, .077, .061),
  }),
  PuzzleScene.quay: GameplayComposition(Rect.fromLTRB(.125, .264, .817, .513), {
    TargetLabel.quayLamp: Rect.fromLTWH(.659, .329, .077, .072),
  }),
  PuzzleScene.mill: GameplayComposition(Rect.fromLTRB(.06, .329, .977, .571), {
    TargetLabel.millInlet: Rect.fromLTWH(.371, .466, .208, .061),
  }),
  PuzzleScene.dock: GameplayComposition(Rect.fromLTRB(.035, .299, .976, .557), {
    TargetLabel.bowCord: Rect.fromLTWH(.336, .450, .101, .048),
    TargetLabel.sternCord: Rect.fromLTWH(.835, .452, .076, .040),
  }),
  PuzzleScene.breadStall: GameplayComposition(
    Rect.fromLTRB(.021, .299, .987, .555),
    {
      TargetLabel.marketLamp: Rect.fromLTWH(.263, .402, .039, .047),
      TargetLabel.landingLamp: Rect.fromLTWH(.263, .402, .039, .047),
      TargetLabel.marketInlet: Rect.fromLTWH(.805, .474, .127, .028),
      TargetLabel.paymentPan: Rect.fromLTWH(.654, .449, .090, .029),
    },
  ),
  PuzzleScene.fishingLanding: GameplayComposition(
    Rect.fromLTRB(.129, .291, .897, .521),
    {TargetLabel.landingBasin: Rect.fromLTWH(.493, .351, .355, .053)},
  ),
  PuzzleScene.nightFishing: GameplayComposition(
    Rect.fromLTRB(.061, .304, .976, .510),
    {
      TargetLabel.harbourLamp: Rect.fromLTWH(.333, .369, .067, .054),
      TargetLabel.mooringCord: Rect.fromLTWH(.481, .437, .164, .027),
    },
    zoomPortrait: true,
  ),
  PuzzleScene.lampPath: GameplayComposition(
    Rect.fromLTRB(.09, .236, .896, .528),
    {TargetLabel.westFacingLamp: Rect.fromLTWH(.629, .342, .108, .074)},
  ),
  PuzzleScene.landingLight: GameplayComposition(
    Rect.fromLTRB(.047, .276, .962, .511),
    {TargetLabel.floatingLantern: Rect.fromLTWH(.780, .389, .108, .064)},
  ),
  PuzzleScene.acrossTheWeir: GameplayComposition(
    Rect.fromLTRB(.067, .278, .949, .531),
    {
      TargetLabel.weirCord: Rect.fromLTWH(.781, .355, .110, .131),
      TargetLabel.floatingBarrel: Rect.fromLTWH(.509, .377, .174, .103),
    },
  ),
  PuzzleScene.sharedBerth: GameplayComposition(
    Rect.fromLTRB(.048, .360, .953, .594),
    {
      TargetLabel.passageCord: Rect.fromLTRB(.245, .505, .411, .540),
      TargetLabel.outerTender: Rect.fromLTRB(.660, .411, .934, .486),
      TargetLabel.innerTender: Rect.fromLTRB(.393, .449, .573, .515),
    },
    zoomPortrait: true,
  ),
  PuzzleScene.farBank: GameplayComposition(
    Rect.fromLTRB(.085, .319, .925, .552),
    {
      TargetLabel.landingLamp: Rect.fromLTWH(.297, .366, .062, .039),
      TargetLabel.harbourLamp: Rect.fromLTWH(.297, .366, .062, .039),
      TargetLabel.mooringCord: Rect.fromLTWH(.450, .474, .117, .035),
      TargetLabel.skiffFare: Rect.fromLTWH(.372, .412, .092, .052),
    },
    zoomPortrait: true,
  ),
  PuzzleScene.market: GameplayComposition(
    Rect.fromLTRB(.054, .308, .956, .539),
    {
      TargetLabel.westPan: Rect.fromLTWH(.355, .443, .155, .037),
      TargetLabel.eastPan: Rect.fromLTWH(.748, .443, .159, .037),
      TargetLabel.paymentPan: Rect.fromLTWH(.355, .443, .155, .037),
    },
  ),
  PuzzleScene.sluice: GameplayComposition(
    Rect.fromLTRB(.021, .296, .968, .518),
    {
      TargetLabel.westFloat: Rect.fromLTWH(.292, .417, .178, .037),
      TargetLabel.eastFloat: Rect.fromLTWH(.722, .416, .179, .040),
    },
  ),
  PuzzleScene.brokenRoad: GameplayComposition(
    Rect.fromLTRB(.054, .289, .963, .545),
    {TargetLabel.farBankBell: Rect.fromLTWH(.674, .344, .178, .090)},
  ),
  PuzzleScene.drawbridge: GameplayComposition(
    Rect.fromLTRB(.036, .307, .969, .545),
    {TargetLabel.drawbridgeInlet: Rect.fromLTWH(.758, .417, .151, .035)},
  ),
};
