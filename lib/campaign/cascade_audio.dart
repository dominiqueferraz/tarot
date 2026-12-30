import 'dart:math' show pow;

String? campaignCue(int phase) => campaignMusic(phase)?.$1;

(String, CascadeKey)? campaignMusic(
  int phase, [
  Duration position = Duration.zero,
]) {
  final second = position.inSeconds % 30;
  return switch (phase) {
    >= 1 && <= 5 => ('the-fools-step', CascadeKey.g),
    >= 6 && <= 10 => ('quay-at-dusk', CascadeKey.g),
    >= 11 && <= 15 => ('cast-off', CascadeKey.d),
    >= 16 && <= 20 => ('the-counterweight', CascadeKey.dm),
    >= 21 && <= 24 => ('far-bank', CascadeKey.g),
    >= 25 && <= 29 => ('sleight-of-hand', CascadeKey.am),
    >= 30 && <= 34 => ('the-hidden-passage', CascadeKey.bb),
    >= 35 && <= 39 => (
      'pilot-light',
      second >= 15 && second < 19 ? CascadeKey.g : CascadeKey.e,
    ),
    >= 40 && <= 44 => ('missed-cue', CascadeKey.db),
    >= 45 && <= 50 => ('before-the-sign-is-lit', CascadeKey.d),
    >= 51 && <= 55 => ('silver-in-the-margins', CascadeKey.dm),
    >= 56 && <= 60 => (
      'frost-on-the-pane',
      second >= 25 ? CascadeKey.e : CascadeKey.em,
    ),
    >= 61 && <= 65 => (
      'brass-dividers',
      second >= 24 ? CascadeKey.g : CascadeKey.gm,
    ),
    >= 66 && <= 70 => ('the-facing-page', CascadeKey.am),
    >= 71 && <= 75 => (
      'ink-becomes-a-road',
      switch (second) {
        >= 25 => CascadeKey.g,
        >= 20 => CascadeKey.c,
        >= 10 && < 15 => CascadeKey.gm,
        >= 5 && < 10 => CascadeKey.f,
        _ => CascadeKey.dm,
      },
    ),
    >= 76 && <= 80 => ('through-the-pear-gate', CascadeKey.g),
    >= 81 && <= 85 => ('water-at-the-roots', CascadeKey.d),
    >= 86 && <= 90 => ('wind-in-the-grafts', CascadeKey.d),
    >= 91 && <= 95 => ('a-basket-for-the-crown', CascadeKey.f),
    >= 96 && <= 100 => ('lamp-under-the-mother-tree', CascadeKey.g),
    >= 101 && <= 105 => ('iron-at-the-gate', CascadeKey.dm),
    >= 106 && <= 110 => ('weight-on-the-arch', CascadeKey.dm),
    >= 111 && <= 115 => ('at-his-word', CascadeKey.dm),
    >= 116 && <= 120 => (
      'the-span-holds',
      second < 13 ? CascadeKey.dm : CascadeKey.d,
    ),
    >= 121 && <= 125 => ('tin-and-copper', CascadeKey.dm),
    >= 126 && <= 130 => ('seven-measures', CascadeKey.dm),
    >= 131 && <= 135 => ('the-rite', CascadeKey.dm),
    >= 136 && <= 140 => ('the-first-peal', CascadeKey.f),
    >= 141 && <= 145 => ('silver-on-the-water', CascadeKey.f),
    >= 146 && <= 150 => ('two-shores', CascadeKey.dm),
    >= 151 && <= 155 => ('the-invitation', CascadeKey.am),
    >= 156 && <= 160 => (
      'where-the-rivers-meet',
      second < 12 ? CascadeKey.dm : CascadeKey.f,
    ),
    >= 161 && <= 165 => ('cargo-at-dawn', CascadeKey.am),
    >= 166 && <= 170 => ('two-sets-of-hooves', CascadeKey.dm),
    >= 171 && <= 175 => ('the-star-canopy', CascadeKey.am),
    >= 176 && <= 180 => ('harbour-dance', CascadeKey.d),
    >= 181 && <= 185 => ('light-change', CascadeKey.dm),
    >= 186 && <= 190 => ('touchstone', CascadeKey.dm),
    >= 191 && <= 195 => ('rolling-gold', CascadeKey.dm),
    >= 196 && <= 200 => ('the-keepers-seal', CascadeKey.dm),
    >= 201 && <= 205 => ('no-answer', CascadeKey.em),
    >= 206 && <= 210 => ('silver-thread', CascadeKey.em),
    >= 211 && <= 215 => ('the-spare-key', CascadeKey.em),
    >= 216 && <= 220 => ('beacon-turning', CascadeKey.em),
    >= 221 && <= 225 => ('high-tide', CascadeKey.g),
    >= 226 && <= 230 => ('brass-guard', CascadeKey.g),
    >= 231 && <= 235 => ('escapement', CascadeKey.g),
    >= 236 && <= 240 => ('sun-hand', CascadeKey.g),
    >= 241 && <= 245 => ('petals-on-the-road', CascadeKey.d),
    >= 246 && <= 250 => ('the-crooked-path', CascadeKey.em),
    >= 251 && <= 255 => ('under-a-white-mane', CascadeKey.bb),
    >= 256 && <= 260 => (
      'the-valley-opens',
      second < 15 ? CascadeKey.dm : CascadeKey.d,
    ),
    _ => null,
  };
}

enum CascadeKey {
  c([-7, -5, -2, 0, 2]),
  g([0, 2, 5, 7, 9]),
  d([-5, -3, 0, 2, 4]),
  dm([-5, -2, 0, 3, 5]),
  am([-10, -7, -5, -2, 0]),
  bb([-9, -7, -4, -2, 0]),
  e([-3, -1, 2, 4, 6]),
  em([-3, 0, 2, 5, 7]),
  db([-6, -4, -1, 1, 3]),
  gm([0, 3, 5, 8, 10]),
  f([-2, 0, 3, 5, 7]);

  const CascadeKey(this.semitones);
  final List<int> semitones;
}

enum SoundLayer {
  lead(2, 1, 100),
  detail(1, .30, 135),
  motion(1, .16, 175),
  closure(2, .55, 85),
  gait(2, .24, 95),
  animalCall(1, .82, 120),
  landing(1, .55, 100);

  const SoundLayer(this.limit, this.gain, this.spacing);
  final int limit, spacing;
  final double gain;
}

enum BoardSound {
  trace('trace-complete', recorded: true),
  card('card'),
  shape('shape'),
  clear('deal-clear'),
  fail('deal-fail'),
  ceramic('ceramic-pop'),
  bubble('bubble-pop'),
  ceramicEnd('ceramic-end'),
  bubbleEnd('bubble-end'),
  diamond('diamond'),
  fill('fill'),
  crack('crack'),
  press('press'),
  absorb('absorb'),
  shuffle('shuffle'),
  transmute('transmute'),
  sweepRow('sweepRow'),
  sweepColumn('sweepColumn'),
  grow('grow'),
  order('order'),
  rite('rite'),
  bell('bell'),
  wild('wild'),
  salt('salt'),
  crystal('crystal'),
  chip('chip'),
  sulfur('sulfur'),
  spark('spark'),
  kindle('kindle'),
  burn('burn'),
  mercury('mercury'),
  spread('spread'),
  explosion('explosion'),
  copper('copper'),
  melt('melt'),
  ingot('ingot'),
  mint('mint'),
  tin('tin'),
  stone('stone'),
  breakStone('breakStone'),
  root('root'),
  bend('bend'),
  breakIron('breakIron'),
  turn('turn'),
  refill('refill'),
  wheel('wheel'),
  select('select'),
  place('place'),
  award('award'),
  charge('charge'),
  undo('undo'),
  miss('miss'),
  squareClose('square-close'),
  silver('silver'),
  attraction('attraction'),
  diamondClose('diamond-close'),
  pawStep('paw-step'),
  hoofStep('hoof-step'),
  heavyStep('heavy-step'),
  wingBeat('wing-beat'),
  slither('slither'),
  puppyBark('puppy-bark'),
  kittenMeow('kitten-meow'),
  owlHoot('owl-hoot'),
  magpieCall('magpie-call'),
  mothArrival('moth-arrival'),
  eagleCall('eagle-call'),
  ramBleat('ram-bleat'),
  elephantTrumpet('elephant-trumpet'),
  serpentHiss('serpent-hiss'),
  leadDrop('lead-drop', recorded: true),
  foalSteps('foal-steps', recorded: true),
  foalArrival('foal-arrival', recorded: true),
  advance('advance', recorded: true),
  stamp('stamp'),
  slide('hatch-slide'),
  block('block'),
  shield('shield'),
  reflect('reflect'),
  shatter('shatter'),
  cogwheel('cogwheel'),
  ratchet('ratchet'),
  wash('ink-wash'),
  ink('ink-flow'),
  gold('gold'),
  nugget('nugget'),
  equalize('equalize'),
  phosphorus('phosphorus'),
  flash('phosphorus-flash'),
  solitude('solitude'),
  antimony('antimony'),
  revolution('revolution'),
  squirrelChirp('squirrel-chirp'),
  lionRoar('lion-roar'),
  zincArc('zinc-arc'),
  elastic('elastic'),
  whirlwind('whirlwind'),
  crackedBell('cracked-bell'),
  brokenBell('broken-bell');

  bool get rings => this == bell || this == crackedBell || this == brokenBell;

  const BoardSound(this.asset, {this.recorded = false});
  final bool recorded;
  final String asset;
}

class BoardNote {
  const BoardNote(
    this.sound, {
    this.semitones = 0,
    this.gain = 1,
    this.layer = SoundLayer.lead,
  });
  final BoardSound sound;
  final SoundLayer layer;
  final int semitones;
  final double gain;

  double get speed => pow(2, semitones / 12).toDouble();
}

class CascadeSounds {
  CascadeSounds(this.phase);
  final int phase;
  int _turn = 0;

  static const _calls = [
    [0, 1, 2, 1],
    [2, 4, 3, 1],
    [3, 2, 0, 1],
  ];

  static const _answers = [
    [0, 2, 3, 2],
    [3, 1, 0, 2],
    [0, 3, 4, 2],
  ];

  BoardNote effect(
    BoardSound sound,
    Duration position, {
    SoundLayer layer = SoundLayer.lead,
    int degree = 2,
    int octave = 0,
    double gain = 1,
  }) {
    if (sound.recorded) return BoardNote(sound, layer: layer, gain: gain);
    final key = campaignMusic(phase, position)?.$2 ?? CascadeKey.d;
    return BoardNote(
      sound,
      semitones: key.semitones[degree] + octave * 12,
      layer: layer,
      gain: gain,
    );
  }

  List<BoardNote> phrase(int length, [Duration position = Duration.zero]) {
    final key = campaignMusic(phase, position)?.$2 ?? CascadeKey.d;
    final turn = _turn++;
    final degrees = <int>[];
    while (length - degrees.length > 4) {
      final call = _calls[(turn + degrees.length ~/ 4) % _calls.length];
      degrees.addAll(call);
    }
    final answer = _answers[turn % _answers.length];
    degrees.addAll(answer.skip(4 - (length - degrees.length)));
    return List.generate(length, (i) {
      final last = i == length - 1;
      final bubble = (turn + i + i ~/ 4).isOdd;
      final sound = switch ((bubble, last)) {
        (true, true) => BoardSound.bubbleEnd,
        (true, false) => BoardSound.bubble,
        (false, true) => BoardSound.ceramicEnd,
        (false, false) => BoardSound.ceramic,
      };
      return BoardNote(
        sound,
        semitones: key.semitones[degrees[i]],
        gain: last ? .9 : const [.95, .68, 1.0, .62][i % 4],
      );
    });
  }
}
