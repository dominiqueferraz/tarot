import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:tarot_squared/fool/puzzle_deal.dart';
import 'package:tarot_squared/fool/stroke.dart';
import 'package:tarot_squared/fool/stroke_checker.dart';

final catalog = PuzzleCatalog.parse(
  File(PuzzleCatalog.assetPath).readAsStringSync(),
);
final foolsStep = catalog.puzzles.first;
final lamplighter = catalog.puzzles[1];
final highWater = catalog.puzzles[2];
final mooring = catalog.puzzles[3];
final ferrymansFare = catalog.puzzles[4];
final marketDay = catalog.puzzles[5];
final fairSplit = catalog.puzzles[6];
final fromBehind = catalog.puzzles[7];
final keepMeAPartner = catalog.puzzles[8];
final nightFishing = catalog.puzzles[9];
final brokenRoad = catalog.puzzles[10];
final drawbridge = catalog.puzzles[11];
final landingLight = catalog.puzzles[12];
final acrossTheWeir = catalog.puzzles[13];
final farBank = catalog.puzzles[14];
final sharedBerth = catalog.puzzles[15];
const sharedBerthLeap = 'A2 A1 B1 C1 C2 E2';
const sharedBerthReplay = [
  ('F5 F4 E4 E3 E2', 0, 5, 0, 'F1', 'F2'),
  (sharedBerthLeap, 0, 5, 6, 'E1', 'F1'),
  ('E4 E3 E2', 0, 8, 6, 'E1', 'F2'),
  ('E4 E3 E2', 0, 11, 6, 'F1', 'F2'),
  ('B4 D4 D5 B5 B4', 7, 11, 6, 'E1', 'F1'),
  ('E3 E2', 7, 12, 6, 'E1', 'F1'),
];
const _sharedBerthOuterFirst = [
  ('F5 F4 E4 E3 E2', 0, 5, 0, 'F1', 'F2'),
  ('E5 D5', 2, 5, 0, 'E1', 'F1'),
  ('E4 E3 E2', 2, 8, 0, 'E1', 'F2'),
  ('E5 E4 E3 E2', 2, 12, 0, 'F1', 'F2'),
  (sharedBerthLeap, 2, 12, 6, 'E1', 'F1'),
  ('C3 D3 D5 C5 C3', 6, 12, 6, 'E1', 'F2'),
  ('B2 C2 C5 B5 B2', 7, 12, 6, 'E1', 'F2'),
];
const _sharedBerthRecoveryLeap = 'A2 B2 B3 C3 C2 E2';
const _sharedBerthRecovery = [
  ('E2 E3', 0, 0, 0, 'F1', 'F2'),
  ('B4 D4 D5 B5 B4', 7, 0, 0, 'E1', 'F1'),
  ('E6 F6', 7, 0, 0, 'E1', 'F2'),
  ('F6 F5 E5 E4 E3 E2', 7, 6, 0, 'F1', 'F2'),
  (_sharedBerthRecoveryLeap, 7, 6, 6, 'E1', 'F1'),
  ('C5 F5 F6 C6 C5', 7, 6, 6, 'E1', 'F2'),
  ('C4 C3 D3 E3 E2', 7, 11, 6, 'F1', 'F2'),
  ('E2 E1', 7, 11, 6, 'E1', 'F1'),
  ('E3 E2', 7, 12, 6, 'E1', 'F1'),
];
const _sharedBerthLastMoves = [
  ('E3 E4', 6, 12, 6, 'F1', 'F2'),
  ('E2 E3', 6, 12, 6, 'E1', 'F1'),
  ('E3 E4', 6, 12, 6, 'E1', 'F2'),
  ('E2 E3', 6, 12, 6, 'F1', 'F2'),
  ('A5 B5', 7, 12, 6, 'F1', 'F2'),
];
const farBankLeap = 'B1 B2 D2';
const farBankShelterSetup = [
  ('B4 C4 C6 B6 B4', 9, 0, 'E1'),
  ('B4 A4', 9, 0, 'E1'),
  ('F3 F2 F1', 9, 0, 'E1'),
  ('B1 F1 F6 B6 B1', 13, 0, 'E2'),
  ('A1 A2 B2', 13, 0, 'F2'),
  ('A1 F1 F4 A4 A1', 13, 0, 'F1'),
  ('B3 B2 B1 C1 D1 E1', 13, 6, 'E1'),
  ('D4 E4 E6 D6 D4', 13, 6, 'E2'),
];
const _farBankDirect = [
  ('B4 C4 C6 B6 B4', 9, 0, 'E1'),
  ('A4 C4 C6 A6 A4', 9, 0, 'E1'),
  ('A3 A4 B4 B5 B6', 9, 0, 'E1'),
  ('D6 D5', 9, 0, 'E1'),
  ('F1 F2 F3', 9, 0, 'E1'),
  ('A1 F1 F6 A6 A1', 13, 0, 'E2'),
  ('D1 E1', 13, 0, 'F2'),
  ('D2 E2', 13, 2, 'F1'),
  ('A2 B2 B1 C1 D1 E1', 13, 8, 'F1'),
];
const _farBankRecovery = [
  ('A1 B1 C1 D1', 0, 0, 'E1'),
  ('B4 C4 C6 B6 B4', 9, 0, 'E1'),
  ('A4 B4 B5', 9, 0, 'E1'),
  ('C4 B4 B5', 9, 0, 'E1'),
  ('A4 A5 B5', 12, 0, 'E1'),
  ('D5 D6', 12, 0, 'E1'),
  ('A4 E4 E6 A6 A4', 12, 0, 'E1'),
  ('A6 A5 B5', 13, 0, 'E2'),
  ('F5 E5 E6 D6 C6 B6 B5 B4 B3', 13, 0, 'F2'),
  ('A1 A2 B2', 13, 0, 'F1'),
  ('B5 B4 B3 B2 B1 C1 D1 E1', 13, 8, 'F1'),
];
const _farBankLastMove = [
  ('B4 C4 C6 B6 B4', 9, 0, 'E1'),
  ('A4 B4 B5', 9, 0, 'E1'),
  ('C4 E4 E6 C6 C4', 9, 0, 'E1'),
  ('F5 E5 D5 D4 E4', 9, 0, 'E1'),
  ('F3 F4', 9, 0, 'E1'),
  ('B4 B5', 9, 0, 'E1'),
  ('B4 A4 A5', 9, 0, 'E1'),
  ('B1 F1 F6 B6 B1', 13, 0, 'E2'),
  ('A3 A4 B4 B5 B6 A6', 13, 0, 'F2'),
  ('D2 E2', 13, 2, 'F1'),
  ('F5 E5 D5', 13, 2, 'E1'),
  ('B1 C1 D1', 13, 5, 'E2'),
  ('D2 F2 F4 D4 D2', 13, 5, 'F2'),
  ('E4 F4 F3', 13, 8, 'F2'),
];
const _farBankLoss = [
  ('B2 A2 A1 B1 C1', 13, 0, 'F2'),
  ('C4 E4 E5 C5 C4', 13, 0, 'F1'),
  ('E2 D2', 13, 0, 'E1'),
  ('B5 E5 E6 B6 B5', 13, 0, 'E2'),
  ('E1 F1', 13, 0, 'F2'),
  ('D4 E4 E6 D6 D4', 13, 0, 'F1'),
  ('D5 E5 E4', 13, 0, 'E1'),
  ('F3 F2', 13, 0, 'E2'),
  ('B2 B1 C1', 13, 0, 'F2'),
  ('A1 B1 B5 A5 A1', 13, 0, 'F1'),
];
const weirLeap = 'B1 B2 D2';
const weirLeapReplay = [
  ('D4 E4', 0),
  ('B4 B5 C5 C6 C7 C8 D8 D7 D6', 9),
  ('D8 D7', 11),
  ('F3 E3 E4 D4 C4 C5', 17),
  ('A4 B4', 17),
  ('B4 G4 G8 B8 B4', 17),
  ('B3 C3 C4', 20),
  ('G5 F5 E5', 23),
];
const landingLightOpening = 'B2 B1 C1 D1';
const landingLightLeap = 'D1 C1 B1 B2 D2';
const landingLightLeapReplay = [
  landingLightOpening,
  'B1 C1',
  'B1 C1',
  'B1 C1',
  landingLightOpening,
];
const drawbridgeLeap = 'A2 A1 B1 D1';
const openingSize = BoardSize(6, 6);
const lampSize = BoardSize(5, 6);
const highWaterSize = BoardSize(6, 7);
const dockSize = BoardSize(7, 6);
const marketSize = BoardSize(8, 8);

const brokenRoadReplay = [('A5 B5 C5 C6 D6 E6 E5', 7), ('C6 D6 E6 E5', 11)];

const nightFishingReplay = [
  ('B1 C1', 0, 0),
  ('B2 C2', 0, 0),
  ('C2 F2 F5 C5 C2', 5, 0),
  ('H5 G5', 7, 2),
  ('A8 B8 B7 C7 C6', 12, 7),
  ('D2 F2 F8 D8 D2', 12, 19),
  ('D2 G2 G6 D6 D2', 12, 29),
  ('C1 G1 G5 C5 C1', 20, 29),
];

const partnerReplay = [
  ('B6 C6', 0),
  ('B7 C7', 0),
  ('A7 B7 C7', 3),
  ('F7 G7', 3),
  ('D2 F2 F7 D7 D2', 13),
  ('D1 F1 F7 D7 D1', 26),
  ('G6 G7 F7 E7', 30),
];

const fromBehindReplay = [
  ('B5 B6', 0),
  ('F3 F4 E4 E3 D3 C3 B3 B4 C4', 9),
  ('C4 C5', 9),
  ('B4 C4', 11),
  ('A4 D4 D6 A6 A4', 11),
  ('C3 B3 B4 C4', 15),
  ('B2 F2 F5 B5 B2', 15),
  ('C5 C6 B6 B5 B4 C4', 21),
  ('B5 C5', 21),
  ('D3 C3 B3 B4 C4', 26),
  ('B4 E4 E6 B6 B4', 26),
  ('C3 B3 B4 C4', 30),
  ('B6 C6', 30),
  ('B4 C4', 32),
];

const _fromBehindRectangleSetup = [
  ('D3 E3 E4', 0),
  ('A2 E2 E5 A5 A2', 0),
  ('B4 C4', 2),
  ('B4 E4 E6 B6 B4', 2),
  ('F4 F3 E3 D3 C3 B3 B4 C4', 10),
  ('B2 F2 F5 B5 B2', 10),
  ('C5 C6 B6 B5 B4 C4', 16),
  ('A5 D5 D6 A6 A5', 16),
  ('E5 D5 C5 B5 B4 C4', 22),
  ('A4 F4 F6 A6 A4', 22),
  ('C5 B5 B4 C4', 26),
  ('A3 B3', 26),
  ('C1 C2 B2 B3 B4 C4', 32),
];

const _fromBehindRecovery = [
  ('F4 E4', 0),
  ('D3 C3 C4', 0),
  ('B3 E3 E6 B6 B3', 0),
  ('C6 B6 B5 B4 C4', 5),
  ('A4 B4', 5),
  ('C3 B3 B4 C4', 9),
  ('B4 D4 D6 B6 B4', 9),
  ('D3 C3 B3 B4 C4', 14),
  ('B3 C3 C6 B6 B3', 14),
  ('C5 B5 B4 C4', 18),
  ('B4 C4', 20),
  ('A2 E2 E6 A6 A2', 20),
  ('A1 D1 D4 A4 A1', 20),
  ('C5 B5 B4 C4', 24),
  ('B3 B4 C4', 27),
  ('A3 C3 C6 A6 A3', 27),
  ('B5 B4 C4', 30),
  ('B4 C4', 32),
];

const westFareReplay = [
  ('E4 D4', 2, 0),
  ('A3 H3 H7 A7 A3', 21, 19),
  ('C4 G4 G6 C6 C4', 27, 29),
  ('C1 F1 F4 C4 C1', 32, 34),
  ('E3 H3 H8 E8 E3', 32, 45),
  ('A2 H2 H7 A7 A2', 40, 48),
];

const eastFareReplay = [
  ('D4 E4', 0, 2),
  ('A3 H3 H7 A7 A3', 19, 21),
  ('C4 G4 G6 C6 C4', 25, 31),
  ('C1 F1 F4 C4 C1', 30, 36),
  ('E3 H3 H8 E8 E3', 30, 47),
  ('A2 H2 H7 A7 A2', 40, 48),
];

const _fareRecovery = [
  ('A2 A3', 0, 0),
  ('E4 D4', 2, 0),
  ('C3 H3 H8 C8 C3', 19, 17),
  ('B4 F4 F5 B5 B4', 28, 22),
  ('E3 F3 F6 E6 E3', 28, 22),
  ('B2 F2 F5 B5 B2', 40, 34),
  ('B2 G2 G8 B8 B2', 40, 34),
  ('C3 G3 G8 C8 C3', 40, 48),
];

const guidedRoutes = [
  'C1 C2',
  'D1 F1 F3 D3 D1',
  'A2 D2 D4 A4 A2',
  'D2 F2 F5 D5 D2',
  'E2 E3',
  'E3 F3 F4 E4 E3',
];

const parReplay = [
  ('A5 A6', 13),
  ('B4 C4', 13),
  ('C4 D4 D3 C3 C2 B2 B1 C1 D1 D2 E2 E3', 25),
  ('D2 E2 E5 D5 D2', 30),
];

const lampReplay = [
  ('B2 D2 D4 B4 B2', 9),
  ('B1 C1', 8),
  ('C1 B1 B2 A2 A3 B3', 14),
  ('E2 E3 D3', 17),
  ('B3 C3 C6 B6 B3', 21),
  ('D2 E2 E1 D1 C1 C2', 27),
  ('B1 C1 C3 B3 B1', 31),
  ('A2 D2 D3 A3 A2', 30),
  ('B1 D1 D4 B4 B1', 41),
  ('C1 D1 D3 C3 C1', 44),
];

const millReplay = [
  ('C6 C7', 0),
  ('A4 C4 C7 A7 A4', 11),
  ('B1 F1 F6 B6 B1', 24),
  ('B2 E2 E5 B5 B2', 32),
];

const dockReplay = [
  ('C3 E3 E5 C5 C3', 5, 5),
  ('C1 C2', 7, 7),
  ('G5 F5', 9, 9),
  ('B2 E2 E5 B5 B2', 23, 19),
  ('C3 F3 F6 C6 C3', 32, 33),
  ('C1 E1 E6 C6 C1', 32, 47),
];

List<(String, bool)> openingReplay(PuzzleDefinition puzzle) => [
  for (final trace in switch (puzzle.textKey) {
    PuzzleTextKey.foolsStep => [
      ...guidedRoutes,
      ...parReplay.map((step) => step.$1),
    ],
    PuzzleTextKey.lamplighter => lampReplay.map((step) => step.$1),
    PuzzleTextKey.highWater => millReplay.map((step) => step.$1),
    PuzzleTextKey.mooring => dockReplay.map((step) => step.$1),
    PuzzleTextKey.ferrymansFare => westFareReplay.map((step) => step.$1),
    PuzzleTextKey.marketDay => marketDayReplay.map((step) => step.$1),
    PuzzleTextKey.fairSplit => fairSplitReplay.map((step) => step.$1),
    PuzzleTextKey.fromBehind => fromBehindReplay.map((step) => step.$1),
    PuzzleTextKey.keepMeAPartner => partnerReplay.map((step) => step.$1),
    PuzzleTextKey.nightFishing => nightFishingReplay.map((step) => step.$1),
    PuzzleTextKey.brokenRoad => brokenRoadReplay.map((step) => step.$1),
    PuzzleTextKey.drawbridge => ['C1 D1', drawbridgeLeap],
    PuzzleTextKey.landingLight => [
      landingLightOpening,
      landingLightLeap,
      ...landingLightLeapReplay,
    ],
    PuzzleTextKey.acrossTheWeir => [
      weirLeap,
      ...weirLeapReplay.map((step) => step.$1),
    ],
    PuzzleTextKey.sharedBerth => sharedBerthReplay.map((step) => step.$1),
    PuzzleTextKey.farBank => [
      ...farBankShelterSetup.map((step) => step.$1),
      farBankLeap,
    ],
  })
    (
      trace,
      trace == drawbridgeLeap ||
          trace == landingLightLeap ||
          trace == weirLeap ||
          trace == sharedBerthLeap,
    ),
];

({int matched, int lower, int checkers, int isolatedWindows}) openingMatches(
  List<Suit?> board,
  BoardSize size,
) {
  final matchingCells = {
    for (var cell = 0; cell < board.length; cell++)
      if (board[cell] != null &&
          size.neighbours(cell).any((other) => board[cell] == board[other]))
        cell,
  };
  var checkers = 0;
  var isolatedWindows = 0;
  for (var row = 0; row < size.rows - 1; row++) {
    for (var column = 0; column < size.columns - 1; column++) {
      final topLeft = size.cellAt(column, row)!;
      final a = board[topLeft];
      final b = board[topLeft + 1];
      if (a != null &&
          b != null &&
          a != b &&
          board[topLeft + size.columns] == b &&
          board[topLeft + size.columns + 1] == a) {
        checkers++;
      }
      if (column + 2 >= size.columns || row + 2 >= size.rows) continue;
      final pieces = [
        for (var y = row; y < row + 3; y++)
          for (var x = column; x < column + 3; x++)
            if (board[size.cellAt(x, y)!] != null) size.cellAt(x, y)!,
      ];
      if (pieces.length >= 6 && !pieces.any(matchingCells.contains)) {
        isolatedWindows++;
      }
    }
  }
  return (
    matched: matchingCells.length,
    lower: matchingCells
        .where((cell) => size.rowOf(cell) >= size.rows ~/ 2)
        .length,
    checkers: checkers,
    isolatedWindows: isolatedWindows,
  );
}

List<int> cells(String route, {BoardSize size = openingSize}) =>
    route.split(' ').map(size.parseCell).toList();

PuzzleCatalog rectangularCatalog(
  List<String> board,
  String targetCell, {
  List<String>? ribbons,
}) {
  final data = jsonDecode(
    File(PuzzleCatalog.assetPath).readAsStringSync(),
  ) as Map<String, Object?>;
  final lamp = (data['puzzles'] as List<Object?>)[1] as Map<String, Object?>;
  lamp.remove('openingVariants');
  data['puzzles'] = [
    {
      ...lamp,
      'board': board,
      'moves': 25,
      if (ribbons != null) 'refill': {'type': 'ribbons', 'columns': ribbons},
      'target': {
        'cell': targetCell,
        'suit': 'C',
        'light': 44,
        'fade': 1,
        'label': 'quayLamp',
      },
    },
  ];
  return PuzzleCatalog.parse(jsonEncode(data));
}

const tallBoard = [
  'WSOCSO',
  'CCWCCW',
  'CCSSCO',
  'OCOCSC',
  'CWCCWC',
  'SCCOWC',
  'CCCCCL',
];
final tallCatalog = rectangularCatalog(tallBoard, 'F7');

final wideCatalog = rectangularCatalog([
  'WSOCCCCL',
  'CCWCCWCC',
  'CCSSCOCW',
  'OCOCSCCC',
], 'H1');

const marketDaySize = BoardSize(7, 7);

const marketDayReplay = [
  ('E3 D3', 2, 0, 0),
  ('D3 E3', 2, 2, 0),
  ('C1 E1 E6 C6 C1', 2, 2, 11),
  ('B1 E1 E6 B6 B1', 13, 2, 11),
  ('B3 G3 G6 B6 B3', 13, 16, 11),
  ('C1 G1 G5 C5 C1', 13, 23, 11),
  ('C3 E3 E5 C5 C3', 16, 23, 11),
  ('C3 F3 F5 C5 C3', 16, 23, 12),
  ('A2 F2 F6 A6 A2', 16, 23, 24),
  ('A4 C4 C5 A5 A4', 16, 23, 28),
];

const marketDayLinkedReplay = [
  'C1 F1 F5 C5 C1',
  'C3 E3 E5 C5 C3',
  'A2 E2 E6 A6 A2',
  'A1 B1 C1 C2',
  'B1 G1 G4 B4 B1',
  'B3 F3 F6 B6 B3',
  'A3 G3 G5 A5 A3',
  'D2 G2 G6 D6 D2',
  'A5 A6',
  'A3 C3 C5 A5 A3',
];

const marketDayLoss = [
  'E3 D3',
  'D3 E3',
  'C1 E1 E6 C6 C1',
  'B1 E1 E6 B6 B1',
  'B3 G3 G6 B6 B3',
  'B1 G1 G4 B4 B1',
  'B1 E1 E5 B5 B1',
  'A1 F1 F3 A3 A1',
  'A1 C1 C5 A5 A1',
  'C2 G2 G5 C5 C2',
  'G4 F4 F5 G5',
  'C1 G1 G5 C5 C1',
  'A1 F1 F3 A3 A1',
  'B2 G2 G3 B3 B2',
  'A3 F3 F4 A4 A3',
  'A1 F1 F3 A3 A1',
  'C3 E3 E5 C5 C3',
  'F1 G1 G3 F3 F1',
];

const _marketDayRecovery = [
  'D2 E2',
  'C1 E1 E6 C6 C1',
  'A2 E2 E6 A6 A2',
  'A2 G2 G5 A5 A2',
  'C3 F3 F5 C5 C3',
  'D1 G1 G6 D6 D1',
  'D3 G3 G6 D6 D3',
  'C3 F3 F6 C6 C3',
  'C1 F1 F4 C4 C1',
];

final _marketDayLastMove = [
  ..._marketDayRecovery.take(7),
  'A3 B3',
  'A3 C3 C5 A5 A3',
  'C1 F1 F6 C6 C1',
  'C2 D2 D3',
  'D5 D4 D3 D2 C2 B2 B1',
  'B6 C6 D6 E6',
  'E7 D7',
  'E1 E2 D2 D1',
  'F1 E1 E2 E3 E4 E5 D5',
  'D7 C7',
  'C1 D1 D5 C5 C1',
];

const _fareLinkedReplay = [
  'C4 F4 F7 C7 C4',
  'A6 B6',
  'A4 B4',
  'A2 H2 H7 A7 A2',
  'D2 G2 G6 D6 D2',
  'C1 F1 F4 C4 C1',
  'C2 C3',
  'A2 C2 C7 A7 A2',
  'C1 F1 F4 C4 C1',
];

const fairSplitReplay = [
  ('B2 E2 E6 B6 B2', 11, 7),
  ('B1 E1 E6 B6 B1', 25, 17),
  ('C1 E1 E6 C6 C1', 25, 27),
  ('C3 F3 F6 C6 C3', 25, 36),
  ('C3 E3 E6 C6 C3', 25, 41),
  ('A4 B4 C4 D4 D3 C3', 31, 41),
  ('C1 E1 E6 C6 C1', 31, 50),
  ('F1 F2 E2 E3 D3 C3', 37, 50),
  ('B3 G3 G7 B7 B3', 37, 50),
  ('B3 F3 F7 B7 B3', 45, 57),
  ('B3 E3 E6 B6 B3', 50, 58),
];

const _fairSplitLinkedReplay = [
  'B2 E2 E6 B6 B2',
  'B3 E3 E6 B6 B3',
  'G6 F6 F5 E5 E4 D4 D3 C3',
  'F2 E2 E3 D3 C3',
  'B2 E2 E3 B3 B2',
  'B1 F1 F5 B5 B1',
  'F4 E4 D4 D3 C3',
  'B4 C4 C6 B6 B4',
  'B2 E2 E6 B6 B2',
  'B3 E3 E6 B6 B3',
  'B3 E3 E6 B6 B3',
  'B1 E1 E6 B6 B1',
  'D2 C2 C1 D1 E1 E2 E3 E4 E5',
];

const _fairSplitEastReplay = [
  'G6 F6',
  'B2 E2 E6 B6 B2',
  'B3 E3 E6 B6 B3',
  'F4 E4 D4 D5 C5 C6 B6 B5 B4',
  'B1 E1 E6 B6 B1',
  'B3 E3 E6 B6 B3',
  'E1 E2 D2 D3 C3',
  'B2 G2 G6 B6 B2',
  'B2 G2 G5 B5 B2',
  'B1 D1 D3 B3 B1',
  'B1 E1 E6 B6 B1',
  'B2 E2 E6 B6 B2',
];

PuzzleCatalog marketDayVariant(String source, {int suitCount = 3}) {
  final data = jsonDecode(source) as Map<String, Object?>;
  final entries = (data['puzzles'] as List<Object?>)
      .cast<Map<String, Object?>>();
  final market = entries.singleWhere((puzzle) => puzzle['id'] == '006');
  market.remove('openingVariants');
  final board = (market['board'] as List<Object?>).cast<String>();
  final targets = (market['targets'] as List<Object?>)
      .cast<Map<String, Object?>>();
  data['puzzles'] = [
    {
      ...market,
      'board': [
        ...board.take(4),
        switch (suitCount) {
          2 => 'WCOCSOW',
          4 => 'WCLCSOL',
          _ => board[4],
        },
        ...board.skip(5),
      ],
      'targets': [
        ...targets.take(suitCount),
        if (suitCount == 4)
          {
            'cell': 'G5',
            'suit': 'S',
            'quota': 6,
            'label': 'bowCord',
            'kind': 'cord',
          },
      ],
    },
  ];
  return PuzzleCatalog.parse(jsonEncode(data));
}

PuzzleDefinition threeMarkerLinkPuzzle(String source) {
  final data = jsonDecode(source) as Map<String, dynamic>;
  final market = data['puzzles'][5] as Map<String, dynamic>;
  market.remove('openingVariants');
  market['board'][4] = 'WCOCSOW';
  market['board'][5] = 'OWLOOWC';
  market['targets'][2]['cell'] = 'C6';
  return PuzzleCatalog.parse(jsonEncode(data)).puzzles[5];
}

String layout(PuzzleDeal deal) => [
  for (final suit in deal.board)
    switch (suit) {
      Suit.wand => 'W',
      Suit.cup => 'C',
      Suit.sword => 'S',
      Suit.coin => 'O',
      null => 'L',
    },
].join();

void main() {
  for (final puzzle in catalog.puzzles) {
    test(
      '${puzzle.id} variants preserve opening matches, lessons and clears',
      () {
        expect(puzzle.openings.length, 4);
        final base = openingMatches(puzzle.opening, puzzle.size);
        final replay = openingReplay(puzzle);
        final original = PuzzleDeal(puzzle);
        final variants = [
          for (var i = 1; i < puzzle.openings.length; i++)
            PuzzleDeal(puzzle, openingIndex: i),
        ];
        for (final deal in variants) {
          final matches = openingMatches(deal.board, puzzle.size);
          final reason = 'opening ${deal.openingIndex}';
          expect(
            matches.matched,
            greaterThanOrEqualTo(base.matched),
            reason: reason,
          );
          expect(
            matches.lower,
            greaterThanOrEqualTo(base.lower),
            reason: reason,
          );
          expect(
            matches.checkers,
            lessThanOrEqualTo(base.checkers),
            reason: reason,
          );
          expect(
            matches.isolatedWindows,
            lessThanOrEqualTo(base.isolatedWindows),
            reason: reason,
          );
          for (final suit in Suit.values) {
            expect(
              deal.board.where((piece) => piece == suit).length,
              puzzle.opening.where((piece) => piece == suit).length,
              reason: reason,
            );
          }
        }
        for (final (route, leap) in replay) {
          final path = cells(route, size: puzzle.size);
          final isGuided = original.guide != null;
          final referenceTurn = original.play(path, leap: leap)!;
          final reference = referenceTurn.stroke;
          for (final deal in variants) {
            final reason = 'opening ${deal.openingIndex}: $route';
            final turn = deal.play(path, leap: leap);
            expect(turn, isNotNull, reason: reason);
            if (isGuided || reference.gains.isNotEmpty) {
              expect(turn!.stroke.suit, reference.suit, reason: reason);
            }
            if (isGuided) {
              expect(
                turn!.stroke.cleared.map((cell) => turn.before[cell]).toSet(),
                reference.cleared
                    .map((cell) => referenceTurn.before[cell])
                    .toSet(),
                reason: reason,
              );
            }
            expect(turn!.stroke.gains, reference.gains, reason: reason);
            expect(
              turn.stroke.linkedTargets,
              reference.linkedTargets,
              reason: reason,
            );
            expect(
              turn.stroke.skippedCell,
              reference.skippedCell,
              reason: reason,
            );
            expect(deal.markerCells, original.markerCells, reason: reason);
            expect(
              deal.link?.movesLeft,
              original.link?.movesLeft,
              reason: reason,
            );
            expect(deal.spilledCell, original.spilledCell, reason: reason);
            expect(deal.won, original.won, reason: reason);
            for (final target in puzzle.targets.keys) {
              expect(
                deal.progressAt(target),
                original.progressAt(target),
                reason: reason,
              );
            }
          }
        }
        expect(original.won, isTrue);
        for (final deal in variants) {
          expect(deal.stars, original.stars);
          expect(deal.moves, original.moves);
        }
      },
    );
  }

  test(
    'the lamp, inlet and cords recover after a different unscored stroke',
    () {
      for (final (puzzle, after, miss, skip) in [
        (lamplighter, 1, 'B1 B2', 1),
        (highWater, 3, 'A1 B1', 0),
        (mooring, 4, 'B2 B3', 0),
      ]) {
        final replay = openingReplay(puzzle);
        for (final (openingIndex, _) in puzzle.openings.indexed) {
          final deal = PuzzleDeal(puzzle, openingIndex: openingIndex);
          for (final (step, (trace, leap)) in [
            ...replay.take(after),
            (miss, false),
            ...replay.skip(after + skip),
          ].indexed) {
            final turn = deal.play(cells(trace, size: puzzle.size), leap: leap);
            final reason = '${puzzle.id} opening $openingIndex: $trace';
            expect(turn, isNotNull, reason: reason);
            if (step == after) {
              expect(turn!.stroke.gains, isEmpty, reason: reason);
            }
          }
          expect(deal.won, isTrue);
          expect(deal.moves, replay.length + 1 - skip);
        }
      }
    },
  );

  test('guided refill opens a scoring square and a lower-row match', () {
    final source = jsonDecode(
      File(PuzzleCatalog.assetPath).readAsStringSync(),
    ) as Map<String, Object?>;
    final fixture = (source['puzzles'] as List)[1] as Map<String, Object?>;
    fixture.remove('openingVariants');
    fixture['board'] = ['WSCSS', 'OCCSS', 'OWLWS', 'SSSSS', 'WOCSC'];
    fixture['refill'] = {
      'type': 'guided',
      'seed': 1898,
      'weights': {'C': 2, 'S': 1, 'O': 1},
    };
    source['puzzles'] = [fixture];
    final puzzle = PuzzleCatalog.parse(jsonEncode(source)).puzzles.single;
    final size = puzzle.size;
    final deal = PuzzleDeal(puzzle);
    final clear = cells('D1 E1 E4 D4 D1', size: size);
    final square = cells('C3 E3 E5 C5 C3', size: size);

    expect(deal.inspect(square), isNull);
    final turn = deal.play(clear)!;
    expect(deal.inspect(square)?.totalGain, greaterThan(0));
    expect(deal.inspect(cells('E4 E5', size: size)), isNotNull);
    final arrivals = turn.falls.where((fall) => fall.fromRow < 0);
    expect(arrivals.map((fall) => fall.suit).toSet(), {
      Suit.cup,
      Suit.sword,
      Suit.coin,
    });
    for (final fall in turn.falls.where((fall) => fall.fromRow >= 0)) {
      expect(fall.suit, turn.before[size.cellAt(fall.column, fall.fromRow)!]);
    }
    final retry = PuzzleDeal(puzzle)..play(clear);
    expect(retry.board, deal.board);
  });

  test('a sparse guided refill can restore a square using its own supply', () {
    final source = jsonDecode(
      File(PuzzleCatalog.assetPath).readAsStringSync(),
    ) as Map<String, Object?>;
    (source['rules'] as Map)['refillSamples'] = 1;
    final fixture = (source['puzzles'] as List)[1] as Map<String, Object?>;
    fixture.remove('target');
    fixture.remove('openingVariants');
    fixture['board'] = ['WL', 'LW'];
    fixture['targets'] = [
      {'cell': 'B1', 'suit': 'C', 'quota': 44, 'label': 'quayLamp'},
      {'cell': 'A2', 'suit': 'C', 'quota': 44, 'label': 'quayLamp'},
    ];
    fixture['refill'] = {
      'type': 'guided',
      'seed': 1,
      'weights': {'C': 1, 'S': 1},
    };
    source['puzzles'] = [fixture];
    final puzzle = PuzzleCatalog.parse(jsonEncode(source)).puzzles.single;
    final square = cells('A1 B1 B2 A2 A1', size: puzzle.size);
    final deal = PuzzleDeal(puzzle);

    expect(deal.play(square)?.stroke.suit, Suit.wand);
    expect(deal.inspect(square)?.suit, Suit.cup);
    expect(deal.play(square)?.stroke.totalGain, 4);
  });

  test('refill keeps a jammed ribbon board playable until moves run out', () {
    final puzzle = rectangularCatalog(
      ['WWL'],
      'C1',
      ribbons: ['C', 'S', 'O'],
    ).puzzles.single;
    final deal = PuzzleDeal(puzzle);
    final stroke = cells('A1 B1', size: puzzle.size);
    for (var move = 1; move <= puzzle.limit; move++) {
      final turn = deal.play(stroke);
      expect(turn, isNotNull, reason: 'Move $move');
      expect(deal.finished, move == puzzle.limit);
      for (final fall in turn!.falls) {
        final cell = fall.toRow * puzzle.size.columns + fall.column;
        expect(deal.board[cell], fall.suit);
      }
    }
    expect(deal.lost, isTrue);
  });

  test('a blocked outline does not count toward opening playability', () {
    final puzzle = rectangularCatalog(
      ['W.L', '...', 'W.W'],
      'C1',
      ribbons: ['CO', 'W', 'S'],
    ).puzzles.single;
    expect(() => PuzzleDeal(puzzle), throwsFormatException);
  });

  test('closed shapes can surround blockers with a clear perimeter', () {
    final puzzle = rectangularCatalog([
      'WWCW',
      'CLSC',
      'W.CW',
      'WWCW',
    ], 'B2').puzzles.single;
    final deal = PuzzleDeal(puzzle);
    final blocker = puzzle.size.parseCell('B3');
    final original = deal.board;

    for (final route in [
      'A3 D3 D4 A4 A3',
      'B1 D1 D4 B4 B1',
      'D3 A3 A4 D4 D3',
      'C3 D3 D4 A4 A3 C3',
      'A1 C1 C4 D4 D2 B2 B1 A1',
    ]) {
      final path = cells(route, size: puzzle.size);
      expect(deal.inspect(path), isNull, reason: route);
      expect(deal.play(path), isNull, reason: route);
    }
    expect(deal.moves, 0);
    expect(deal.board, original);

    final route = cells('B1 D1 D4 A4 A1 B1', size: puzzle.size);
    final clear = deal.play(route)!.stroke;
    expect(clear.isRectangle, isTrue);
    expect(clear.cleared, hasLength(14));
    expect(clear.cleared, isNot(contains(blocker)));
    expect(deal.board[blocker], isNull);
    expect(deal.moves, 1);
  });

  test('every campaign opening reaches the limit on a losing replay', () {
    for (final puzzle in catalog.puzzles) {
      final deal = PuzzleDeal(puzzle);
      final size = puzzle.size;
      final replay = <(List<int>, bool)>[];
      if (puzzle == farBank) {
        for (final (trace, _, _, _) in [
          ...farBankShelterSetup.take(4),
          ..._farBankLoss,
        ]) {
          final path = cells(trace, size: size);
          replay.add((path, false));
          expect(deal.play(path), isNotNull, reason: trace);
        }
      }
      if (puzzle == sharedBerth) {
        for (final trace in [
          ..._sharedBerthOuterFirst.take(6).map((step) => step.$1),
          ..._sharedBerthLastMoves.take(4).map((step) => step.$1),
          'A1 B1',
        ]) {
          final path = cells(trace, size: size);
          final leap = trace == sharedBerthLeap;
          replay.add((path, leap));
          expect(deal.play(path, leap: leap), isNotNull, reason: trace);
        }
      }
      while (!deal.finished) {
        final guide = deal.guide;
        if (guide != null) {
          replay.add((guide.path, false));
          expect(deal.play(guide.path), isNotNull, reason: puzzle.id);
          continue;
        }
        final strokes = [
          for (var cell = 0; cell < size.cellCount; cell++)
            for (final next in size.neighbours(cell))
              ?deal.inspect([cell, next]),
        ];
        expect(
          strokes,
          isNotEmpty,
          reason: '${puzzle.id} at move ${deal.moves}',
        );
        strokes.sort((a, b) => a.totalGain.compareTo(b.totalGain));
        replay.add((strokes.first.path, false));
        expect(deal.play(strokes.first.path), isNotNull, reason: puzzle.id);
      }
      expect(deal.lost, isTrue, reason: puzzle.id);
      expect(deal.moves, puzzle.limit, reason: puzzle.id);
      for (var i = 1; i < puzzle.openings.length; i++) {
        final variant = PuzzleDeal(puzzle, openingIndex: i);
        for (final (path, leap) in replay) {
          expect(
            variant.play(path, leap: leap),
            isNotNull,
            reason: '${puzzle.id} opening $i: ${path.map(size.cellLabel)}',
          );
        }
        expect(variant.lost, isTrue, reason: '${puzzle.id} opening $i');
        expect(variant.moves, puzzle.limit, reason: '${puzzle.id} opening $i');
      }
    }
  });

  test('the five linked deals advance multiple targets and clear at par', () {
    final replays = {
      mooring: dockReplay.map((move) => move.$1),
      ferrymansFare: _fareLinkedReplay,
      marketDay: marketDayLinkedReplay,
      fairSplit: _fairSplitLinkedReplay,
      nightFishing: nightFishingReplay.map((move) => move.$1),
    };
    for (final entry in replays.entries) {
      final puzzle = entry.key;
      final deal = PuzzleDeal(puzzle);
      final quotas = puzzle.targets.values.map((target) => target.quota);
      expect(quotas.toSet(), hasLength(quotas.length), reason: puzzle.id);
      var sharedProgress = false;
      for (final path in entry.value) {
        final turn = deal.play(cells(path, size: puzzle.size));
        expect(turn, isNotNull, reason: '${puzzle.id}: $path');
        if (!turn!.stroke.isRectangle &&
            turn.stroke.gains.keys.where((cell) {
                  return deal.progressAt(cell) >
                      (turn.progressBefore[cell] ?? 0);
                }).length >=
                2) {
          sharedProgress = true;
        }
      }
      expect(sharedProgress, isTrue, reason: puzzle.id);
      expect(deal.stars, 3, reason: puzzle.id);
    }
  });

  test('The Fair Split recovers from a spill and fills both on one stroke', () {
    final deal = PuzzleDeal(fairSplit);
    final west = fairSplit.size.parseCell('B3');
    final east = fairSplit.size.parseCell('E6');
    for (final (path, westAmount, eastAmount) in fairSplitReplay) {
      expect(deal.finished, isFalse, reason: path);
      final turn = deal.play(cells(path, size: fairSplit.size));
      expect(turn, isNotNull, reason: path);
      expect(
        [deal.progressAt(west), deal.progressAt(east)],
        [westAmount, eastAmount],
        reason: path,
      );
      if (deal.moves == 10) {
        expect(turn!.stroke.gains, {west: 8, east: 12});
        expect(deal.spilledCell, east);
        expect(deal.movesLeft, 14);
        expect(deal.board, isNot(turn.before));
        expect(deal.won, isFalse);
        expect(deal.lost, isFalse);
      }
    }
    expect(deal.spilledCell, isNull);
    expect(deal.won, isTrue);
    expect(deal.stars, 3);
  });

  test('The Fair Split supports a linked finish and an east-first route', () {
    for (final replay in [_fairSplitLinkedReplay, _fairSplitEastReplay]) {
      final deal = PuzzleDeal(fairSplit);
      for (final path in replay.take(replay.length - 1)) {
        expect(deal.play(cells(path, size: fairSplit.size)), isNotNull);
      }
      expect(deal.won, isFalse);
      final link = deal.link;
      final finish = deal.play(cells(replay.last, size: fairSplit.size))!;
      expect(finish.stroke.gains.keys, unorderedEquals(fairSplit.targets.keys));
      expect(finish.stroke.isRectangle, replay == _fairSplitEastReplay);
      if (replay == _fairSplitLinkedReplay) {
        expect(link?.movesLeft, 1);
      }
      expect(deal.won, isTrue);
    }
  });

  test('The Fair Split cannot bank the two final fills separately', () {
    final config = jsonDecode(
      File(PuzzleCatalog.assetPath).readAsStringSync(),
    ) as Map<String, Object?>;
    final entry = (config['puzzles'] as List).cast<Map>().singleWhere(
      (puzzle) => puzzle['id'] == fairSplit.id,
    );
    for (final target in entry['targets'] as List) {
      (target as Map)['quota'] = 2;
    }
    entry['moves'] = 2;
    entry['par'] = 2;
    final puzzle = PuzzleCatalog.parse(jsonEncode(config)).puzzles
        .singleWhere((definition) => definition.id == fairSplit.id);
    final deal = PuzzleDeal(puzzle);
    final west = puzzle.size.parseCell('B3');
    final east = puzzle.size.parseCell('E6');
    expect(deal.play(cells('B1 B2', size: puzzle.size))?.stroke.gains, {
      west: 2,
    });
    expect(deal.spilledCell, west);
    expect(deal.progressAt(west), 1);
    expect(deal.lost, isFalse);
    expect(deal.play(cells('G6 F6', size: puzzle.size))?.stroke.gains, {
      east: 2,
    });
    expect(deal.spilledCell, east);
    expect(deal.progressAt(east), 1);
    expect(deal.progressAt(west), 1);
    expect(deal.lost, isTrue);
  });

  test('The Fair Split uses all 24 moves on a losing attempt', () {
    final deal = PuzzleDeal(fairSplit);
    final size = fairSplit.size;
    final pairs = [
      for (var cell = 0; cell < size.cellCount; cell++)
        for (final next in size.neighbours(cell)) [cell, next],
    ];
    for (var left = 24; left > 0; left--) {
      expect(deal.finished, isFalse);
      expect(deal.movesLeft, left);
      final miss = pairs.firstWhere(
        (pair) => deal.inspect(pair)?.gains.isEmpty ?? false,
      );
      expect(deal.play(miss), isNotNull);
    }
    expect(deal.movesLeft, 0);
    expect(deal.won, isFalse);
    expect(deal.lost, isTrue);
  });

  test('Market Day requires setup before linking the lamp and pan', () {
    final deal = PuzzleDeal(marketDay);
    final lamp = marketDaySize.parseCell('C3');
    final inlet = marketDaySize.parseCell('F3');
    final pan = marketDaySize.parseCell('C5');
    List<int> route(String path) => cells(path, size: marketDaySize);
    final square = route(marketDayLinkedReplay[1]);

    expect(marketDay.scoringSuits, {Suit.wand, Suit.cup, Suit.coin});
    expect(deal.inspect(square), isNull);
    expect(deal.inspect(route('C3 F3 F6 C6 C3'))?.linkedTargets, isNull);
    expect(deal.play(route(marketDayLinkedReplay[0])), isNotNull);
    expect(deal.play(square)?.stroke.linkedTargets, {lamp, pan});
    expect(deal.link?.movesLeft, 2);

    final repeat = PuzzleDeal(marketDay);
    repeat.play(route(marketDayLinkedReplay[0]));
    expect(repeat.play(square), isNotNull);
    expect(repeat.play(square), isNotNull);
    expect(repeat.inspect(square), isNull);

    expect(deal.play(route(marketDayLinkedReplay[2]))?.stroke.gains, {pan: 13});
    expect(deal.link?.movesLeft, 1);
    expect(deal.play(route(marketDayLinkedReplay[3]))?.stroke.gains, {
      lamp: 4,
      pan: 4,
    });
    expect(deal.progressAt(inlet), 0);
    expect(deal.progressAt(pan), 27);
    expect(deal.link, isNull);
    var panWithoutSharedHit = 23;
    for (final path in marketDayLinkedReplay.skip(4)) {
      final turn = deal.play(route(path));
      expect(turn, isNotNull);
      panWithoutSharedHit += turn!.stroke.gains[pan] ?? 0;
    }
    expect(deal.moves, 10);
    expect(deal.won, isTrue);
    expect(deal.progressAt(pan), 28);
    expect(panWithoutSharedHit, 26);
  });

  test('a three-marker square shares aimed progress for three paid moves', () {
    final deal = PuzzleDeal(
      threeMarkerLinkPuzzle(File(PuzzleCatalog.assetPath).readAsStringSync()),
    );
    final lamp = marketDaySize.parseCell('C3');
    final inlet = marketDaySize.parseCell('F3');
    final pan = marketDaySize.parseCell('C6');
    List<int> route(String path) => cells(path, size: marketDaySize);

    final square = deal.play(route('C3 F3 F6 C6 C3'))!.stroke;
    expect(square.gains, {lamp: 4});
    expect(deal.link?.cells, {lamp, inlet, pan});
    expect(deal.link?.movesLeft, 3);
    expect(square.cleared.intersection({lamp, inlet, pan}), isEmpty);
    expect(deal.play(route('D3')), isNull);
    expect(deal.link?.movesLeft, 3);
    expect(deal.play(route('D3 E3'))?.stroke.gains, isEmpty);
    expect(deal.link?.movesLeft, 2);
    expect(deal.play(route('E1 F1'))?.stroke.gains, isEmpty);
    expect(deal.link?.movesLeft, 1);
    final sharedGain = {lamp: 2, inlet: 2, pan: 2};
    expect(deal.inspect(route('E3 D3'))?.gains, sharedGain);
    expect(deal.play(route('F1 F2'))?.stroke.gains, sharedGain);
    expect(deal.link, isNull);
    expect(deal.inspect(route('E3 D3'))?.gains, {lamp: 2});
  });

  test('Market Day can score for each target independently', () {
    final lamp = marketDaySize.parseCell('C3');
    final inlet = marketDaySize.parseCell('F3');
    final pan = marketDaySize.parseCell('C5');
    final deal = PuzzleDeal(marketDay);
    for (final (path, light, water, coins) in marketDayReplay) {
      expect(deal.won, isFalse);
      expect(
        deal.play(cells(path, size: marketDaySize)),
        isNotNull,
        reason: path,
      );
      expect(
        [deal.progressAt(lamp), deal.progressAt(inlet), deal.progressAt(pan)],
        [light, water, coins],
        reason: path,
      );
    }
    expect(deal.won, isTrue);
  });

  test('Market Day can recover at par, win on the last move, or lose', () {
    for (final (replay, won) in [
      (_marketDayRecovery, true),
      (_marketDayLastMove, true),
      (marketDayLoss, false),
    ]) {
      final deal = PuzzleDeal(marketDay);
      for (final route in replay) {
        expect(deal.finished, isFalse);
        expect(
          deal.play(cells(route, size: marketDaySize)),
          isNotNull,
          reason: route,
        );
      }
      expect(deal.won, won);
      expect(deal.lost, !won);
      expect(deal.moves, replay.length);
      expect(deal.movesLeft, marketDay.limit - replay.length);
      expect(marketDay.targets.keys.map(deal.progressAt), [
        16,
        23,
        won ? 28 : 11,
      ]);
      expect(
        deal.stars,
        !won
            ? 0
            : deal.movesLeft == 0
            ? 1
            : 3,
      );
    }
  });

  test('rectangular deals use both edges for aim, rectangles and refill', () {
    final puzzle = tallCatalog.puzzles.single;
    final deal = PuzzleDeal(puzzle);
    final size = puzzle.size;
    expect((size.columns, size.rows), (6, 7));
    List<int> route(String value) => cells(value, size: size);

    expect(deal.inspect(route('D7 E7'))?.totalGain, 2);
    expect(deal.inspect(route('F6 A7')), isNull);
    expect(() => size.parseCell('G7'), throwsFormatException);
    expect(() => size.parseCell('F8'), throwsFormatException);
    final turn = deal.play(route('C5 F5 F7 C7 C5'))!;
    expect(turn.stroke.isRectangle, isTrue);
    expect(turn.stroke.cleared, hasLength(11));
    expect(deal.progressAt(deal.puzzle.targets.keys.single), 8);
    expect(deal.board.where((suit) => suit == null), hasLength(1));
    expect(deal.board[puzzle.targets.keys.single], isNull);
    expect(
      turn.falls.where((fall) => fall.fromRow < 0).map((fall) => fall.column),
      unorderedEquals([2, 2, 2, 3, 3, 3, 4, 4, 4, 5, 5]),
    );

    final wide = PuzzleDeal(wideCatalog.puzzles.single);
    expect((wide.puzzle.size.columns, wide.puzzle.size.rows), (8, 4));
    expect(
      wide.inspect(cells('G4 H4', size: wide.puzzle.size))?.cleared,
      hasLength(2),
    );
  });

  test('board coordinates can use multiple letters and digits', () {
    final wide = 'C' * 27;
    final catalog = rectangularCatalog([
      ...List.filled(9, wide),
      '${'C' * 26}L',
    ], 'AA10');
    final puzzle = catalog.puzzles.single;
    expect(puzzle.targets.keys.single, 269);
    expect(puzzle.size.cellLabel(puzzle.targets.keys.single), 'AA10');
    expect(
      PuzzleDeal(puzzle)
          .inspect(cells('Y10 Z10', size: puzzle.size))
          ?.totalGain,
      2,
    );

    expect(() => rectangularCatalog([], 'A1'), throwsFormatException);
    expect(() => rectangularCatalog(['LC', 'C'], 'A1'), throwsFormatException);
    expect(() => rectangularCatalog(['LC'], 'C1'), throwsFormatException);
  });

  test('From Behind only scores eastbound hits and advances each ribbon', () {
    final deal = PuzzleDeal(fromBehind);
    final lamp = openingSize.parseCell('D4');
    final wrongWay = deal.inspect(cells('F4 E4'))!;
    expect(wrongWay.suit, Suit.wand);
    expect(openingSize.aimOf(wrongWay.path), lamp);
    expect(wrongWay.totalGain, 0);
    final rectangle = deal.inspect(cells('C3 E3 E4 C4 C3'))!;
    expect(rectangle.isRectangle, isTrue);
    expect(rectangle.totalGain, 0);
    final setup = deal.play(cells('B5 B6'))!;
    expect(
      setup.falls
          .where((fall) => fall.fromRow < 0)
          .map((fall) => (fall.column, fall.toRow, fall.suit)),
      [(1, 1, Suit.wand), (1, 0, Suit.sword)],
    );
    expect(deal.inspect(cells(fromBehindReplay[1].$1))?.gains, {lamp: 9});
  });

  test('From Behind clears by two setups and recovers on the last move', () {
    final lamp = openingSize.parseCell('D4');
    for (final route in [
      fromBehindReplay,
      _fromBehindRectangleSetup,
      _fromBehindRecovery,
    ]) {
      final deal = PuzzleDeal(fromBehind);
      for (final (trace, light) in route) {
        expect(deal.play(cells(trace)), isNotNull, reason: trace);
        expect(deal.progressAt(lamp), light, reason: trace);
      }
      expect(deal.won, isTrue);
      expect(deal.movesLeft, fromBehind.limit - route.length);
    }
  });

  test('From Behind variants recover from an early unscored move', () {
    for (var i = 1; i < fromBehind.openings.length; i++) {
      final deal = PuzzleDeal(fromBehind, openingIndex: i);
      final replay = i == 1
          ? _fromBehindRecovery.map((step) => step.$1)
          : ['A1 A2', ...fromBehindReplay.map((step) => step.$1)];
      for (final (step, trace) in replay.indexed) {
        final turn = deal.play(cells(trace, size: fromBehind.size));
        expect(turn, isNotNull, reason: 'opening $i: $trace');
        if (step == 0) expect(turn!.stroke.gains, isEmpty);
      }
      expect(deal.won, isTrue);
      expect(deal.moves, i == 1 ? 18 : 15);
    }
  });

  test('From Behind loses after spending all moves on poor setup', () {
    final deal = PuzzleDeal(fromBehind);
    const route = [
      'B1 B2',
      'A3 B3',
      'B3 C3',
      'C2 D2',
      'C1 D1',
      'C1 C2',
      'D1 E1',
      'D1 D2',
      'E1 F1',
      'F1 F2',
      'D2 D3',
      'E2 F2',
      'E2 E3',
      'E1 F1',
      'C3 D3',
      'C1 C2',
      'D2 E2',
      'C1 D1',
    ];
    for (final trace in route) {
      expect(deal.play(cells(trace))?.stroke.totalGain, 0, reason: trace);
    }
    expect(deal.movesLeft, 0);
    expect(deal.lost, isTrue);
  });

  test(
    'Keep Me a Partner fills the basin from either side and after a miss',
    () {
      final size = keepMeAPartner.size;
      final basin = size.parseCell('D7');
      for (final route in [
        partnerReplay,
        const [
          ('E7 F7', 0),
          ('F7 E7', 2),
          ('D4 F4 F7 D7 D4', 8),
          ('D3 F3 F7 D7 D3', 13),
          ('B5 C5 D5 D6', 17),
          ('D1 E1 E7 D7 D1', 27),
          ('D4 D5 D6', 30),
        ],
        const [
          ('A1 B1', 0),
          ('B6 C6', 0),
          ('B7 C7', 0),
          ('A7 B7 C7', 3),
          ('E7 F7 G7', 3),
          ('D2 F2 F7 D7 D2', 13),
          ('D2 F2 F7 D7 D2', 24),
          ('D3 G3 G7 D7 D3', 30),
        ],
      ]) {
        final deal = PuzzleDeal(keepMeAPartner);
        var receivedCups = false;
        for (final (path, water) in route) {
          final turn = deal.play(cells(path, size: size));
          expect(turn, isNotNull, reason: path);
          expect(deal.progressAt(basin), water, reason: path);
          receivedCups |= turn!.falls.any(
            (fall) => fall.suit == Suit.cup && fall.fromRow < 0,
          );
        }
        expect(receivedCups, isTrue);
        expect(deal.won, isTrue);
        expect(deal.board[basin], isNull);
        expect(deal.board, contains(Suit.cup));
      }
    },
  );

  test('Keep Me a Partner loses when the basin is short at the limit', () {
    final deal = PuzzleDeal(keepMeAPartner);
    final size = keepMeAPartner.size;
    const route = [
      'E7 F7',
      'F7 E7',
      'A1 B1',
      'B1 C1',
      'A1 B1',
      'A1 B1',
      'A1 B1',
      'A1 B1',
      'A1 A2',
      'A1 B1',
      'A1 B1',
      'A1 A2',
      'A1 B1',
      'A1 A2',
    ];
    for (final trace in route) {
      expect(deal.play(cells(trace, size: size)), isNotNull, reason: trace);
    }
    while (!deal.finished) {
      final miss = [
        for (var cell = 0; cell < size.cellCount; cell++)
          for (final next in size.neighbours(cell)) ?deal.inspect([cell, next]),
      ].firstWhere((stroke) => stroke.gains.isEmpty);
      expect(deal.play(miss.path), isNotNull);
    }
    expect(deal.progressAt(size.parseCell('D7')), 2);
    expect(deal.movesLeft, 0);
    expect(deal.lost, isTrue);
  });

  test('Night Fishing drops Swords into the Wand line', () {
    final deal = PuzzleDeal(nightFishing);
    final size = nightFishing.size;
    final lamp = size.parseCell('C5');
    final cord = size.parseCell('F5');
    final cuttingLine = cells('D5 E5', size: size);
    expect(
      nightFishing.masked,
      unorderedEquals(cells('A3 H3 A6 H6', size: size)),
    );
    expect(deal.inspect(cuttingLine)?.suit, Suit.wand);
    expect(deal.inspect(cuttingLine)?.gains, isEmpty);
    expect(deal.play(cells('E5 D5', size: size))?.stroke.gains, {lamp: 2});
    expect(cuttingLine.map((cell) => deal.board[cell]), [
      Suit.sword,
      Suit.sword,
    ]);
    expect(deal.play(cuttingLine)?.stroke.gains, {cord: 2});
    expect(deal.won, isFalse);
  });

  test('Night Fishing clears from either opening and after a missed spark', () {
    final size = nightFishing.size;
    final lamp = size.parseCell('C5');
    final cord = size.parseCell('F5');
    for (final route in [
      nightFishingReplay,
      const [
        ('E5 D5', 2, 0),
        ('D5 E5', 2, 2),
        ('H5 G5', 2, 4),
        ('B8 C8 C7 C6', 6, 4),
        ('D2 G2 G6 D6 D2', 6, 13),
        ('C2 F2 F5 C5 C2', 14, 13),
        ('E1 D1 C1 C2 C3 C4', 20, 19),
        ('D1 F1 F8 D8 D1', 20, 29),
      ],
      const [
        ('H5 G5', 0, 2),
        ('C7 C6', 2, 2),
        ('C2 F2 F5 C5 C2', 7, 2),
        ('D1 F1 F4 D4 D1', 7, 2),
        ('D4 F4 F8 D8 D4', 7, 12),
        ('D6 D5 E5', 7, 15),
        ('E2 G2 G6 E6 E2', 7, 24),
        ('C3 G3 G8 C8 C3', 20, 24),
        ('D3 G3 G8 D8 D3', 20, 29),
      ],
      const [
        ('D5 E5', 0, 0),
        ('D5 E5', 0, 2),
        ('F8 E8 D8', 0, 2),
        ('D8 C8 B8 B7 C7 C6', 6, 2),
        ('H5 G5', 6, 4),
        ('B4 E4 E8 B8 B4', 6, 4),
        ('B1 F1 F6 B6 B1', 20, 4),
        ('B1 G1 G6 B6 B1', 20, 22),
        ('A7 B7 C7 C6 D6 D5 E5', 20, 29),
      ],
    ]) {
      final deal = PuzzleDeal(nightFishing);
      for (final (path, light, cut) in route) {
        expect(deal.play(cells(path, size: size)), isNotNull, reason: path);
        expect(deal.progressAt(lamp), light, reason: path);
        expect(deal.progressAt(cord), cut, reason: path);
        expect(deal.won, light == 20 && cut == 29);
      }
      expect(deal.won, isTrue);
    }
  });

  test('Night Fishing loses at the move limit without feeding the cord', () {
    final deal = PuzzleDeal(nightFishing);
    final size = nightFishing.size;
    for (final trace in ['E5 D5', 'B8 C8 C7 C6']) {
      expect(deal.play(cells(trace, size: size)), isNotNull, reason: trace);
    }
    while (!deal.finished) {
      final miss = [
        for (var cell = 0; cell < size.cellCount; cell++)
          for (final next in size.neighbours(cell))
            if (deal.inspect([cell, next])?.totalGain == 0) [cell, next],
      ].first;
      expect(deal.play(miss), isNotNull);
    }
    expect(deal.movesLeft, 0);
    expect(deal.lost, isTrue);
    expect(deal.progressAt(size.parseCell('C5')), 6);
    expect(deal.progressAt(size.parseCell('F5')), 0);
  });

  test('The Broken Road detours around water to score at the bell', () {
    final deal = PuzzleDeal(brokenRoad);
    final size = brokenRoad.size;
    final bell = size.parseCell('E4');
    final water = {for (var row = 1; row <= 4; row++) size.parseCell('C$row')};

    expect(brokenRoad.masked, water);
    expect(deal.inspect(cells('B1 C1 D1')), isNull);
    expect(deal.inspect(cells('B1 C1 C5 B5 B1')), isNull);
    expect(deal.play(cells('B1 E1 E4 B4 B1')), isNull);
    expect(deal.moves, 0);
    expect(deal.inspect(cells('E5 E6'))?.gains, isEmpty);

    var previous = 0;
    for (final (trace, total) in brokenRoadReplay) {
      final turn = deal.play(cells(trace))!;
      expect(turn.stroke.gains, {bell: total - previous});
      expect(deal.progressAt(bell), total);
      expect(water.map((cell) => deal.board[cell]), everyElement(isNull));
      previous = total;
    }
    expect(deal.won, isTrue);
    expect(deal.stars, 3);
  });

  test('The Broken Road supports a rectangle and recovery after a miss', () {
    final bell = brokenRoad.size.parseCell('E4');
    final deal = PuzzleDeal(brokenRoad);
    for (final (trace, total) in [
      ('A1 A2', 0),
      brokenRoadReplay.first,
      ('D1 E1 E4 D4 D1', 11),
    ]) {
      expect(deal.won, isFalse);
      expect(deal.play(cells(trace)), isNotNull, reason: trace);
      expect(deal.progressAt(bell), total);
    }
    expect(deal.won, isTrue);
    expect(deal.stars, 3);
  });

  test(
    'The Broken Road has no opening clear and can end with a silent bell',
    () {
      final size = brokenRoad.size;
      final opening = PuzzleDeal(brokenRoad);
      for (var top = 0; top < size.rows - 1; top++) {
        for (var bottom = top + 1; bottom < size.rows; bottom++) {
          for (var left = 0; left < size.columns - 1; left++) {
            for (var right = left + 1; right < size.columns; right++) {
              final start = size.cellAt(left, top)!;
              final route = [
                start,
                size.cellAt(right, top)!,
                size.cellAt(right, bottom)!,
                size.cellAt(left, bottom)!,
                start,
              ];
              if (opening.inspect(route) != null) {
                final deal = PuzzleDeal(brokenRoad)..play(route);
                expect(
                  deal.won,
                  isFalse,
                  reason: route.map(size.cellLabel).join(' '),
                );
              }
            }
          }
        }
      }

      expect(opening.play(cells('A5 B5 C5 D5 E5'))?.stroke.gains, isEmpty);
      final pairs = [
        for (var cell = 0; cell < size.cellCount; cell++)
          for (final next in size.neighbours(cell)) [cell, next],
      ];
      while (!opening.finished) {
        final miss = pairs.firstWhere(
          (pair) => opening.inspect(pair)?.gains.isEmpty ?? false,
        );
        expect(opening.play(miss), isNotNull);
      }
      expect(opening.lost, isTrue);
      expect(opening.progressAt(size.parseCell('E4')), 0);
    },
  );

  test('the drawbridge reserves the last pour for one scoring Leap', () {
    final deal = PuzzleDeal(drawbridge);
    final size = drawbridge.size;
    final inlet = size.parseCell('E1');
    final skip = size.parseCell('C1');
    List<int> route(String trace) => cells(trace, size: size);
    final opening = route('A2 A1 B1 C1 D1');
    final jump = route(drawbridgeLeap);

    expect(deal.leapHint, isNull);
    expect(deal.inspect(jump, leap: true), isNull);
    final first = deal.play(opening)!;
    expect(first.stroke.gains, {inlet: 2});
    expect(deal.progressAt(inlet), 2);
    expect(deal.board[skip], Suit.sword);
    expect(deal.leapHint?.path, jump);
    expect(deal.leapHint?.gains, {inlet: 4});
    expect(deal.play(jump), isNull);
    expect(deal.play(route('B1 D1'), leap: true), isNull);
    expect(deal.play(route('A1 B1'))?.stroke.gains, isEmpty);
    expect(deal.play(route('C1 C2'))?.stroke.gains, isEmpty);
    expect(deal.leapHint?.path, jump);
    final last = deal.play(jump, leap: true)!;
    expect(last.stroke.skippedCell, skip);
    expect(last.stroke.cleared, isNot(contains(skip)));
    expect(deal.won, isTrue);
    expect(deal.leapAvailable, isFalse);
    expect(deal.progressAt(inlet), 6);
  });

  test('ordinary routes keep the final pour available after activation', () {
    final size = drawbridge.size;
    final inlet = size.parseCell('E1');
    final skip = size.parseCell('C1');
    final random = Random(12);
    final rectangles = [
      for (var top = 0; top < size.rows - 1; top++)
        for (var bottom = top + 1; bottom < size.rows; bottom++)
          for (var left = 0; left < size.columns - 1; left++)
            for (var right = left + 1; right < size.columns; right++)
              [
                size.cellAt(left, top)!,
                size.cellAt(right, top)!,
                size.cellAt(right, bottom)!,
                size.cellAt(left, bottom)!,
                size.cellAt(left, top)!,
              ],
    ];
    final pairs = [
      for (var cell = 0; cell < size.cellCount; cell++)
        for (final next in size.neighbours(cell)) [cell, next],
    ];
    for (var trial = 0; trial < drawbridge.openings.length * 7; trial++) {
      final openingIndex = trial ~/ 7;
      final delay = trial % 7;
      final deal = PuzzleDeal(drawbridge, openingIndex: openingIndex);
      void wander() {
        final choices = [
          ...rectangles,
          ...pairs,
        ].where((path) => deal.inspect(path)?.totalGain == 0).toList();
        expect(deal.play(choices[random.nextInt(choices.length)]), isNotNull);
      }

      for (var i = 0; i < delay; i++) {
        wander();
        expect(deal.leapHint, isNull);
      }
      expect(deal.play(cells('C1 D1', size: size))?.stroke.gains, {inlet: 2});
      while (deal.movesLeft > 1) {
        wander();
        expect(deal.board[skip], Suit.sword);
        expect(deal.leapHint?.gains, {inlet: 4});
      }
      expect(deal.play(deal.leapHint!.path, leap: true), isNotNull);
      expect(deal.won, isTrue);
    }
  });

  test('a Leap finish composes with guided supply and a different suit', () {
    final data = jsonDecode(
      File(PuzzleCatalog.assetPath).readAsStringSync(),
    ) as Map<String, Object?>;
    final definition = (data['puzzles'] as List<Object?>)
        .cast<Map<String, Object?>>()
        .singleWhere((puzzle) => puzzle['id'] == '012');
    definition['board'] = [
      for (final row in (definition['board'] as List<Object?>).cast<String>())
        row.replaceAll('C', 'O'),
    ];
    (definition['target'] as Map<String, Object?>)['suit'] = 'O';
    definition['refill'] = {
      'type': 'guided',
      'seed': 12,
      'weights': {'W': 1},
    };
    data['puzzles'] = [definition];

    final puzzle = PuzzleCatalog.parse(jsonEncode(data)).puzzles.single;
    final deal = PuzzleDeal(puzzle);
    final inlet = puzzle.size.parseCell('E1');
    final opening = cells('A2 A1 B1 C1 D1', size: puzzle.size);
    expect(deal.play(opening)?.stroke.gains, {inlet: 2});
    expect(deal.leapHint?.suit, Suit.coin);
    expect(deal.leapHint?.gains, {inlet: 4});
    expect(deal.board[puzzle.size.parseCell('C1')], Suit.sword);
    expect(deal.play(deal.leapHint!.path, leap: true), isNotNull);
    expect(deal.won, isTrue);
  });

  test('validates and replays every authored guide', () {
    expect(catalog.next(foolsStep), lamplighter);
    expect(catalog.next(lamplighter), highWater);
    expect(catalog.next(highWater), mooring);
    expect(catalog.next(mooring), ferrymansFare);
    expect(catalog.next(ferrymansFare), marketDay);
    expect(catalog.next(marketDay), fairSplit);
    expect(catalog.next(fairSplit), fromBehind);
    expect(catalog.next(fromBehind), keepMeAPartner);
    expect(catalog.next(keepMeAPartner), nightFishing);
    expect(catalog.next(nightFishing), brokenRoad);
    expect(catalog.next(brokenRoad), drawbridge);
    expect(catalog.next(drawbridge), landingLight);
    expect(catalog.next(landingLight), acrossTheWeir);
    expect(catalog.next(acrossTheWeir), farBank);
    expect(catalog.next(farBank), sharedBerth);
    expect(catalog.next(sharedBerth), isNull);
    expect(catalog.progressAfter(drawbridge), '013');
    expect(catalog.progressAfter(landingLight), '014');
    expect(catalog.progressAfter(acrossTheWeir), '015');
    expect(catalog.progressAfter(farBank), '016');
    expect(catalog.progressAfter(sharedBerth), 'cleared:016');
    expect(catalog.unlockedIndex('cleared:014'), 14);
    expect(catalog.unlockedIndex('cleared:015'), 15);
    expect(catalog.unlockedIndex('016'), 15);
    expect(catalog.unlockedIndex('cleared:016'), catalog.puzzles.length);
    expect(catalog.unlockedIndex('cleared:013'), 13);
    expect(catalog.unlockedIndex('cleared:012'), 12);
    expect(catalog.unlockedIndex('013'), 12);
    expect(catalog.unlockedIndex('cleared:011'), 11);
    expect(catalog.unlockedIndex('002'), 1);
    expect(catalog.unlockedIndex('003'), 2);
    expect(catalog.unlockedIndex('004'), 3);
    expect(catalog.unlockedIndex('005'), 4);
    expect(catalog.unlockedIndex('006'), 5);
    expect(catalog.unlockedIndex('007'), 6);
    expect(catalog.unlockedIndex('008'), 7);
    expect(catalog.unlockedIndex('009'), 8);
    expect(catalog.unlockedIndex('010'), 9);
    expect(catalog.unlockedIndex('011'), 10);
    expect(catalog.unlockedIndex('cleared:010'), 10);
    expect(catalog.puzzles.map((puzzle) => puzzle.limit), [
      25,
      22,
      18,
      26,
      25,
      18,
      24,
      18,
      18,
      20,
      18,
      18,
      12,
      13,
      14,
      11,
    ]);
    expect(landingLight.difficulty, PuzzleDifficulty.hard);
    expect(acrossTheWeir.difficulty, PuzzleDifficulty.hard);
    expect(
      catalog.puzzles.map((puzzle) => (puzzle.size.columns, puzzle.size.rows)),
      [
        (6, 6),
        (5, 6),
        (6, 7),
        (7, 6),
        (8, 8),
        (7, 7),
        (7, 7),
        (6, 6),
        (7, 7),
        (8, 8),
        (6, 6),
        (5, 5),
        (6, 6),
        (7, 8),
        (6, 6),
        (6, 6),
      ],
    );
    expect(catalog.unlockedIndex('missing'), 0);
    for (final puzzle in catalog.puzzles) {
      final deal = PuzzleDeal(puzzle);
      for (final step in puzzle.guide) {
        final turn = deal.play(step.path);
        expect(turn, isNotNull, reason: 'Puzzle ${puzzle.id}: ${step.path}');
        for (var column = 0; column < puzzle.size.columns; column++) {
          final arrivals = turn!.falls.where(
            (tile) => tile.column == column && tile.fromRow < 0,
          );
          expect(
            arrivals.map((tile) => tile.suit),
            orderedEquals(step.arrivals[column]),
          );
        }
      }
    }
  });

  test('The Landing Light uses Leap to finish at par in the open', () {
    final deal = PuzzleDeal(landingLight);
    final size = landingLight.size;
    final open = size.parseCell('E1');
    final shelter = size.parseCell('E2');
    final jump = cells(landingLightLeap);

    expect(
      deal.nextMarkerCell(deal.puzzle.movingMarkers.values.single),
      shelter,
    );
    expect(deal.board[open], isNull);
    expect(deal.board[shelter], Suit.sword);
    expect(deal.leapHint, isNull);
    expect(deal.play(cells(landingLightOpening))!.stroke.gains, {open: 4});
    expect(deal.markerCells.values.single, shelter);
    expect(deal.board[shelter], isNull);
    expect(deal.board[open], Suit.sword);
    expect(deal.leapHint?.path, jump);
    expect(deal.play(jump), isNull);

    expect(deal.play(jump, leap: true)!.stroke.gains, {open: 5});
    expect(deal.progressAt(open), 9);
    expect(deal.markerCells.values.single, open);
    expect(deal.leapAvailable, isFalse);
    expect(deal.play(jump, leap: true), isNull);
    for (final trace in landingLightLeapReplay) {
      expect(deal.won, isFalse);
      expect(deal.play(cells(trace)), isNotNull, reason: trace);
    }
    expect(deal.markerCells.values.single, open);
    expect(deal.progressAt(open), 17);
    expect(deal.won, isTrue);
    expect(
      deal.nextMarkerCell(deal.puzzle.movingMarkers.values.single),
      isNull,
    );
    expect(deal.moves, landingLight.par);
    expect(deal.stars, 3);
  });

  test('the lantern can finish on the first scoring stroke', () {
    final data = jsonDecode(
      File(PuzzleCatalog.assetPath).readAsStringSync(),
    ) as Map<String, Object?>;
    final definition = (data['puzzles'] as List<Object?>)
        .cast<Map<String, Object?>>()
        .singleWhere((puzzle) => puzzle['id'] == '013');
    (definition['target'] as Map<String, Object?>)['quota'] = 4;
    final puzzle = PuzzleCatalog.parse(jsonEncode(data)).puzzles[12];
    final deal = PuzzleDeal(puzzle);
    final start = puzzle.movingMarkers.values.single.start;
    expect(deal.play(cells(landingLightOpening)), isNotNull);
    expect(deal.won, isTrue);
    expect(deal.markerCells.values.single, start);
    expect(deal.moves, 1);
  });

  test('the lantern swaps with the newly refilled piece at its next cell', () {
    final data = jsonDecode(
      File(PuzzleCatalog.assetPath).readAsStringSync(),
    ) as Map<String, Object?>;
    final definition = (data['puzzles'] as List<Object?>)
        .cast<Map<String, Object?>>()
        .singleWhere((puzzle) => puzzle['id'] == '013');
    (definition['board'] as List<Object?>)[1] = 'OW.WSS';
    final deal = PuzzleDeal(PuzzleCatalog.parse(jsonEncode(data)).puzzles[12]);
    final drift = deal.puzzle.movingMarkers.values.single as MarkerDrift;
    final turn = deal.play(cells('E2 F2'))!;
    expect(turn.stroke.gains, isEmpty);
    expect(deal.markerCells.values.single, drift.shelter);
    expect(deal.board[drift.start], Suit.cup);
    expect(deal.board[drift.shelter], isNull);
    expect(deal.board[drift.eddy], Suit.cup);
    expect(deal.board.whereType<Suit>(), hasLength(31));
  });

  for (final (openingIndex, _) in landingLight.openings.indexed) {
    test(
      'The Landing Light can finish in shelter or without Leap (opening $openingIndex)',
      () {
        const approach = [
          landingLightOpening,
          'B1 C1',
          landingLightOpening,
          'B1 C1',
          'B1 C1',
          'B1 C1',
          landingLightOpening,
        ];
        final drift = landingLight.movingMarkers.values.single as MarkerDrift;
        for (final withLeap in [false, true]) {
          final deal = PuzzleDeal(landingLight, openingIndex: openingIndex);
          final route = [
            ...approach,
            if (withLeap)
              landingLightLeap
            else ...[
              'B1 C1',
              landingLightOpening,
              'B1 C1',
              landingLightOpening,
            ],
          ];
          for (final (index, trace) in route.indexed) {
            expect(
              deal.play(cells(trace), leap: trace == landingLightLeap),
              isNotNull,
            );
            if (index == 3) expect(deal.markerCells.values.single, drift.eddy);
            expect(deal.won, index == route.length - 1);
          }
          expect(
            deal.markerCells.values.single,
            withLeap ? drift.shelter : drift.start,
          );
          expect(deal.progressAt(drift.start), 17);
          expect(deal.moves, withLeap ? 8 : 11);
        }
      },
    );
  }

  for (final (openingIndex, _) in landingLight.openings.indexed) {
    test(
      'Leap can recover a missed opening shot at the lantern (opening $openingIndex)',
      () {
        final deal = PuzzleDeal(landingLight, openingIndex: openingIndex);
        final start = landingLight.movingMarkers.values.single.start;
        final route = [
          'A3 A4',
          landingLightLeap,
          ...landingLightLeapReplay,
          'B1 C1',
          landingLightOpening,
        ];
        for (final (index, trace) in route.indexed) {
          expect(
            deal.play(cells(trace), leap: trace == landingLightLeap),
            isNotNull,
          );
          expect(deal.won, index == route.length - 1);
        }
        expect(deal.progressAt(start), 17);
        expect(deal.moves, 9);
      },
    );
  }

  test(
    'an enclosing rectangle advances the drift without lighting the lantern',
    () {
      final data = jsonDecode(
        File(PuzzleCatalog.assetPath).readAsStringSync(),
      ) as Map<String, Object?>;
      final definition = (data['puzzles'] as List<Object?>)
          .cast<Map<String, Object?>>()
          .singleWhere((puzzle) => puzzle['id'] == '013');
      definition.remove('openingVariants');
      final board = definition['board'] as List<Object?>;
      board[0] = 'CWWWLW';
      board[2] = 'S.COCC';
      board[3] = 'SOSWSW';
      final deal = PuzzleDeal(
        PuzzleCatalog.parse(jsonEncode(data)).puzzles[12],
      );
      final lantern = deal.puzzle.movingMarkers.values.single as MarkerDrift;
      final turn = deal.play(cells('D1 F1 F4 D4 D1'))!;
      expect(turn.stroke.isRectangle, isTrue);
      expect(turn.stroke.gains, isEmpty);
      expect(deal.markerCells.values.single, lantern.shelter);
      expect(deal.progressAt(lantern.start), 0);
    },
  );

  final berthSize = sharedBerth.size;
  final cord = berthSize.parseCell('C5');
  final outer = berthSize.parseCell('E1');
  final inner = berthSize.parseCell('F2');
  final shared = berthSize.parseCell('F1');

  void playSharedBerth(
    PuzzleDeal deal,
    Iterable<(String, int, int, int, String, String)> replay,
  ) {
    for (final (trace, cut, outerFare, innerFare, outerBerth, innerBerth)
        in replay) {
      final path = cells(trace);
      final leap =
          trace == sharedBerthLeap || trace == _sharedBerthRecoveryLeap;
      final turn = deal.play(path, leap: leap);
      expect(turn, isNotNull, reason: trace);
      expect(turn!.stroke.skippedCell, leap ? berthSize.parseCell('D2') : null);
      expect(deal.progressAt(cord), cut, reason: trace);
      expect(deal.progressAt(outer), outerFare, reason: trace);
      expect(deal.progressAt(inner), innerFare, reason: trace);
      expect(deal.markerCells, {
        outer: berthSize.parseCell(outerBerth),
        inner: berthSize.parseCell(innerBerth),
      }, reason: trace);
      expect(
        deal.board.indexed
            .where((slot) => slot.$2 == null)
            .map((slot) => slot.$1)
            .toSet(),
        {cord, ...sharedBerth.masked, ...deal.markerCells.values},
        reason: trace,
      );
    }
  }

  for (final (opening, _) in sharedBerth.openings.indexed) {
    test('Shared berth: both payment orders fit opening ${opening + 1}', () {
      final innerFirst = PuzzleDeal(sharedBerth, openingIndex: opening);
      playSharedBerth(innerFirst, sharedBerthReplay.take(1));
      final leap = cells(sharedBerthLeap);
      expect(innerFirst.inspect(leap), isNull);
      expect(innerFirst.leapHint?.path, leap);
      expect(innerFirst.leapHint?.gains, {inner: 6});
      playSharedBerth(innerFirst, sharedBerthReplay.skip(1));
      expect(innerFirst.won, isTrue);
      expect(innerFirst.stars, 3);
      expect(innerFirst.moves, 6);

      final outerFirst = PuzzleDeal(sharedBerth, openingIndex: opening);
      playSharedBerth(outerFirst, _sharedBerthOuterFirst);
      expect(outerFirst.won, isTrue);
      expect(outerFirst.stars, 3);
      expect(outerFirst.moves, 7);
    });

    test(
      'Shared berth: recovers from a missed fare in opening ${opening + 1}',
      () {
        final deal = PuzzleDeal(sharedBerth, openingIndex: opening);
        playSharedBerth(deal, _sharedBerthRecovery);
        expect(deal.won, isTrue);
        expect(deal.moves, 9);
        expect(deal.stars, 2);
      },
    );

    test(
      'Shared berth: cutting the cord on the last move wins opening ${opening + 1}',
      () {
        final winning = PuzzleDeal(sharedBerth, openingIndex: opening);
        final losing = PuzzleDeal(sharedBerth, openingIndex: opening);
        for (final deal in [winning, losing]) {
          playSharedBerth(deal, _sharedBerthOuterFirst.take(6));
          playSharedBerth(deal, _sharedBerthLastMoves.take(4));
          expect(deal.movesLeft, 1);
          expect(deal.finished, isFalse);
          expect(deal.leapAvailable, isFalse);
        }
        playSharedBerth(winning, [_sharedBerthLastMoves.last]);
        expect(winning.won, isTrue);
        expect(winning.movesLeft, 0);
        expect(winning.stars, 1);

        expect(losing.play(cells('A1 B1')), isNotNull);
        expect(losing.progressAt(cord), 6);
        expect(losing.lost, isTrue);
        expect(losing.play(cells(_sharedBerthLastMoves.last.$1)), isNull);
        expect(
          PuzzleDeal(sharedBerth, openingIndex: opening).board,
          sharedBerth.openings[opening],
        );
      },
    );
  }

  test(
    'Shared berth: boats take fares and share the berth with the cord intact',
    () {
      final deal = PuzzleDeal(sharedBerth);
      final first = deal.play(cells(sharedBerthReplay[0].$1))!;
      expect(first.stroke.gains, {outer: 5});
      expect(deal.progressAt(cord), 0);
      expect(first.markerSwaps, [(target: outer, from: outer, to: shared)]);
      final next = deal.play(cells(sharedBerthLeap), leap: true)!;
      expect(next.stroke.gains, {inner: 6});
      expect(deal.progressAt(cord), 0);
      expect(next.markerSwaps, [
        (target: outer, from: shared, to: outer),
        (target: inner, from: inner, to: shared),
      ]);
      final wouldRefillAtOuterBerth = next.falls
          .singleWhere(
            (fall) => berthSize.cellAt(fall.column, fall.toRow) == outer,
          )
          .suit;
      expect(deal.board[inner], wouldRefillAtOuterBerth);
      final yield = deal.play(cells(sharedBerthReplay[2].$1))!;
      expect(yield.stroke.gains, {outer: 3});
      expect(deal.progressAt(cord), 0);
      expect(yield.markerSwaps, [(target: inner, from: shared, to: inner)]);
    },
  );

  test(
    'Shared berth: no ordinary aim, rectangle or link can pay the inner boat',
    () {
      final checker = StrokeChecker(sharedBerth);
      final outerCircuit = sharedBerth.movingMarkers[outer]! as MarkerCircuit;
      final innerCircuit = sharedBerth.movingMarkers[inner]! as MarkerCircuit;
      for (final outerCell in outerCircuit.cells) {
        for (final innerCell in innerCircuit.cells) {
          if (outerCell == innerCell) continue;
          final occupied = {outerCell, innerCell};
          final filled = List<Suit?>.generate(
            berthSize.cellCount,
            (cell) => sharedBerth.holdsPiece(cell, occupied) ? Suit.coin : null,
          );
          final aimedAt = {outerCell: outer, innerCell: inner};
          for (var first = 0; first < filled.length; first++) {
            for (final end in berthSize.neighbours(first)) {
              final stroke = checker.inspect(filled, [
                first,
                end,
              ], aimableMarkers: aimedAt);
              expect(stroke?.gains.containsKey(inner), isNot(true));
            }
          }
          for (final corners in checker.rectangleOutlines()) {
            final stroke = checker.inspect(filled, [...corners, corners.first]);
            expect(stroke?.gains.containsKey(inner), isNot(true));
            expect(stroke?.linkedTargets.contains(inner), isNot(true));
          }
        }
      }
    },
  );

  void playFarBank(
    PuzzleDeal deal,
    Iterable<(String, int, int, String)> replay,
  ) {
    final lamp = deal.puzzle.size.parseCell('C5');
    final fare = deal.puzzle.size.parseCell('E1');
    for (final (trace, light, paid, berth) in replay) {
      final turn = deal.play(cells(trace));
      expect(turn, isNotNull, reason: trace);
      expect(deal.progressAt(lamp), light, reason: trace);
      expect(deal.progressAt(fare), paid, reason: trace);
      expect(
        deal.markerCells.values.single,
        deal.puzzle.size.parseCell(berth),
        reason: trace,
      );
    }
  }

  for (final (opening, _) in farBank.openings.indexed) {
    test(
      'Far Bank can pay at another berth without Leap (opening $opening)',
      () {
        final deal = PuzzleDeal(farBank, openingIndex: opening);
        playFarBank(deal, _farBankDirect);
        expect(deal.won, isTrue);
        expect(deal.moves, 9);
        expect(deal.stars, 3);
      },
    );

    test('Far Bank can use Leap or wait one stroke (opening $opening)', () {
      final leap = PuzzleDeal(farBank, openingIndex: opening);
      final wait = PuzzleDeal(farBank, openingIndex: opening);
      final fare = farBank.size.parseCell('E1');
      final shelter = farBank.size.parseCell('E2');
      playFarBank(leap, farBankShelterSetup);
      playFarBank(wait, farBankShelterSetup);
      expect(leap.markerCells.values.single, shelter);
      expect(
        leap.nextMarkerCell(leap.puzzle.movingMarkers.values.single),
        farBank.size.parseCell('F2'),
      );
      expect(leap.leapHint?.path, cells(farBankLeap));
      expect(leap.inspect(cells(farBankLeap)), isNull);
      expect(
        leap.play(cells(farBankLeap), leap: true)?.stroke.skippedCell,
        farBank.size.parseCell('C2'),
      );
      expect(leap.progressAt(fare), 8);
      expect(leap.markerCells.values.single, shelter);
      expect(
        leap.nextMarkerCell(leap.puzzle.movingMarkers.values.single),
        isNull,
      );
      expect(leap.won, isTrue);
      expect(leap.moves, 9);
      expect(leap.stars, 3);

      playFarBank(wait, [
        ('C4 F4 F6 C6 C4', 13, 6, 'F2'),
        ('D2 E2', 13, 8, 'F2'),
      ]);
      expect(wait.won, isTrue);
      expect(wait.moves, 10);
      expect(wait.stars, 3);
    });
  }

  test('Far Bank recovers from paying before the lamp is lit', () {
    final deal = PuzzleDeal(farBank);
    expect(
      deal.nextMarkerCell(deal.puzzle.movingMarkers.values.single),
      isNull,
    );
    expect(deal.leapHint, isNull);
    expect(deal.inspect(cells('A1 B1 C1 D1'))?.gains, isEmpty);
    playFarBank(deal, _farBankRecovery);
    expect(deal.won, isTrue);
    expect(deal.moves, 11);
    expect(deal.stars, 2);
  });

  test('Far Bank resolves the final stroke before checking the limit', () {
    final winning = PuzzleDeal(farBank);
    playFarBank(winning, _farBankLastMove.take(farBank.limit - 1));
    expect(winning.movesLeft, 1);
    expect(winning.finished, isFalse);
    playFarBank(winning, _farBankLastMove.skip(farBank.limit - 1));
    expect(winning.won, isTrue);
    expect(winning.lost, isFalse);
    expect(winning.movesLeft, 0);
    expect(winning.stars, 1);

    final losing = PuzzleDeal(farBank);
    playFarBank(losing, farBankShelterSetup.take(4));
    playFarBank(losing, _farBankLoss);
    expect(losing.lost, isTrue);
    expect(losing.won, isFalse);
    expect(losing.movesLeft, 0);
    expect(losing.play(cells('F1 F2')), isNull);
  });

  test('Across the Weir finishes at the current cell on the final pour', () {
    final circuit = acrossTheWeir.movingMarkers.values.single as MarkerCircuit;
    final size = acrossTheWeir.size;
    List<int> route(String trace) => cells(trace, size: size);
    final deal = PuzzleDeal(acrossTheWeir);
    expect(deal.markerCells.values.single, circuit.start);
    expect(
      deal.nextMarkerCell(deal.puzzle.movingMarkers.values.single),
      isNull,
    );
    expect(deal.inspect(route('D5 C5'))!.gains, isEmpty);
    expect(deal.inspect(route(weirLeap)), isNull);
    expect(deal.leapHint?.path, route(weirLeap));
    final cut = deal.play(route(weirLeap), leap: true)!;
    expect(cut.stroke.gains, {circuit.gate: 3});
    expect(deal.markerCells.values.single, size.parseCell('C5'));
    expect(deal.board[circuit.start], Suit.cup);
    expect(deal.leapAvailable, isFalse);
    for (final (trace, water) in weirLeapReplay) {
      final markerBefore = deal.markerCells.values.single;
      expect(deal.play(route(trace)), isNotNull, reason: trace);
      expect(deal.progressAt(circuit.start), water);
      expect(deal.won, water == 23);
      if (deal.won) expect(deal.markerCells.values.single, markerBefore);
    }
    expect(deal.markerCells.values.single, size.parseCell('D5'));
    expect(deal.moves, acrossTheWeir.par);
  });

  for (final (openingIndex, _) in acrossTheWeir.openings.indexed) {
    test(
      'Across the Weir has a clear without Leap on the final move (opening $openingIndex)',
      () {
        final circuit =
            acrossTheWeir.movingMarkers.values.single as MarkerCircuit;
        final size = acrossTheWeir.size;
        final deal = PuzzleDeal(acrossTheWeir, openingIndex: openingIndex);
        const route = [
          'E3 F3',
          'E3 F3',
          'E3 F3',
          'D4 E4 E3',
          'D6 D7 D8 C8 C7 C6',
          'C3 C4 B4 B5 C5',
          'E4 D4 D5',
          'E7 F7',
          'C5 E5 E6 C6 C5',
          'C4 D4 D5 C5',
          'A5 B5 B6',
          'A4 E4 E8 A8 A4',
          'B7 C7 C8 D8 D7',
        ];
        for (final (index, trace) in route.indexed) {
          expect(deal.play(cells(trace, size: size)), isNotNull, reason: trace);
          if (index < 3) expect(deal.markerCells.values.single, circuit.start);
          expect(deal.won, index == route.length - 1);
          expect(deal.lost, isFalse);
        }
        expect(deal.markerCells.values.single, size.parseCell('D6'));
        expect(deal.progressAt(circuit.gate!), 3);
        expect(deal.progressAt(circuit.start), 23);
        expect(deal.moves, acrossTheWeir.limit);
      },
    );
  }

  test('a square cannot link a fixed target to a vacated marker cell', () {
    final data = jsonDecode(
      File(PuzzleCatalog.assetPath).readAsStringSync(),
    ) as Map<String, Object?>;
    final definition = (data['puzzles'] as List<Object?>)
        .cast<Map<String, Object?>>()
        .singleWhere((puzzle) => puzzle['id'] == '014');
    definition.remove('openingVariants');
    (definition['board'] as List<Object?>)[1] = 'OSCSL#C';
    final puzzle = PuzzleCatalog.parse(jsonEncode(data)).puzzles
        .singleWhere((puzzle) => puzzle.id == '014');
    final size = puzzle.size;
    final deal = PuzzleDeal(puzzle);
    expect(deal.play(cells(weirLeap, size: size), leap: true), isNotNull);
    expect(deal.markerCells.values.single, size.parseCell('C5'));
    final board = List<Suit?>.of(deal.board);
    board[size.parseCell('B2')] = Suit.cup;
    board[size.parseCell('E5')] = Suit.cup;

    final stroke = StrokeChecker(puzzle)
        .inspect(board, cells('B2 E2 E5 B5 B2', size: size));
    expect(stroke?.isRectangle, isTrue);
    expect(stroke?.cleared, contains(size.parseCell('B5')));
    expect(stroke?.linkedTargets, isEmpty);
    expect(stroke?.gains, isEmpty);
  });

  for (final (openingIndex, _) in acrossTheWeir.openings.indexed) {
    test(
      'Leap leaves room to recover a missed first pour at the weir (opening $openingIndex)',
      () {
        final deal = PuzzleDeal(acrossTheWeir, openingIndex: openingIndex);
        final circuit =
            acrossTheWeir.movingMarkers.values.single as MarkerCircuit;
        final size = acrossTheWeir.size;
        expect(deal.play(cells(weirLeap, size: size), leap: true), isNotNull);
        expect(deal.play(cells('A7 A8', size: size))?.stroke.gains, isEmpty);
        expect(deal.markerCells.values.single, size.parseCell('D5'));
        for (final trace in [
          'B4 B5 C5 C6 C7 D7 D6',
          'C5 E5 E7 C7 C5',
          'F5 E5 E6 D6 D7 D8 C8 C7',
          'C1 D1',
          'F3 F4 E4 D4 D5 C5',
          'D7 E7 E8',
          'B5 C5',
        ]) {
          expect(deal.won, isFalse);
          expect(deal.play(cells(trace, size: size)), isNotNull, reason: trace);
        }
        expect(deal.progressAt(circuit.start), 23);
        expect(deal.won, isTrue);
        expect(deal.moves, acrossTheWeir.par);
      },
    );
  }

  test('High Water builds the inlet rectangle from visible Cups', () {
    final deal = PuzzleDeal(highWater);
    final size = highWater.size;
    List<int> route(String value) => cells(value, size: size);

    expect((size.columns, size.rows), (6, 7));
    expect(size.cellLabel(highWater.targets.keys.single), 'B5');
    expect(highWater.limit, 18);
    expect(deal.guide, isNull);
    expect(deal.inspect(route('A6 A7 B7 B6'))?.totalGain, 4);
    expect(deal.inspect(route('D4 D5 C5'))?.totalGain, 3);
    expect(deal.inspect(route(millReplay[1].$1)), isNull);

    final setup = deal.play(route(millReplay[0].$1))!;
    expect(deal.progressAt(deal.puzzle.targets.keys.single), 0);
    expect(
      setup.falls
          .where(
            (fall) =>
                fall.column == 2 && fall.fromRow >= 0 && fall.suit == Suit.cup,
          )
          .map((fall) => (fall.fromRow, fall.toRow)),
      unorderedEquals([(1, 3), (4, 6)]),
    );
    final expectedClear = deal.inspect(route(millReplay[1].$1))!;
    expect(expectedClear.cleared, hasLength(11));
    expect(expectedClear.totalGain, 11);
    for (final (trace, water) in millReplay.skip(1)) {
      expect(deal.play(route(trace)), isNotNull, reason: trace);
      expect(
        deal.progressAt(deal.puzzle.targets.keys.single),
        water,
        reason: trace,
      );
      expect(deal.board[highWater.targets.keys.single], isNull);
    }
    expect(deal.won, isTrue);
    expect(deal.stars, 3);

    final missed = PuzzleDeal(highWater);
    expect(missed.play(route('B6 B7'))?.stroke.totalGain, 0);
    while (!missed.finished) {
      final misses = [
        for (var cell = 0; cell < size.cellCount; cell++)
          for (final next in size.neighbours(cell))
            if (missed.inspect([cell, next])?.totalGain == 0) [cell, next],
      ];
      final move = misses.firstWhere(
        (path) => missed.board[path.first] == Suit.cup,
        orElse: () => misses.first,
      );
      missed.play(move);
    }
    expect(missed.lost, isTrue);
    expect(missed.movesLeft, 0);
  });

  test('The Mooring links scoring corners and spends two paid turns', () {
    final deal = PuzzleDeal(mooring);
    final bow = dockSize.parseCell('C3');
    final stern = dockSize.parseCell('E5');
    final masked = cells('A1 G1 A6 G6', size: dockSize);
    List<int> route(String trace) => cells(trace, size: dockSize);

    expect(mooring.targets.keys, [bow, stern]);
    expect(mooring.masked, unorderedEquals(masked));
    expect(deal.inspect(route('E3 D3'))?.gains, {bow: 2});
    expect(deal.inspect(route('G5 F5'))?.gains, {stern: 2});
    expect(deal.inspect(route('B2 E2 E5 B5 B2'))!.linkedTargets, isEmpty);
    expect(deal.inspect(route(dockReplay.first.$1))!.linkedTargets, {
      bow,
      stern,
    });

    for (final (trace, bowCut, sternCut) in dockReplay) {
      expect(deal.won, isFalse);
      final turn = deal.play(route(trace))!;
      expect(deal.progressAt(bow), bowCut, reason: trace);
      expect(deal.progressAt(stern), sternCut, reason: trace);
      if (deal.moves == 1) {
        expect(deal.link?.cells, {bow, stern});
        expect(deal.link?.movesLeft, 2);
        expect(deal.play(route('C2 C1')), isNull);
        expect(deal.link?.movesLeft, 2);
        final maskedCorner = route('A1 C1 C4 A4 A1');
        expect(
          maskedCorner.skip(1).take(3).map((cell) => deal.board[cell]),
          everyElement(Suit.sword),
        );
        expect(deal.inspect(maskedCorner), isNull);
      }
      if (deal.moves == 2) {
        expect(deal.link?.movesLeft, 1);
        expect(turn.stroke.gains, {bow: 2, stern: 2});
        expect(deal.guide, isNull);
      }
      if (deal.moves == 3) {
        expect(deal.link, isNull);
        expect(turn.stroke.gains, {bow: 2, stern: 2});
        expect(deal.inspect(route('G5 F5'))?.gains, {stern: 2});
      }
      for (final cell in [...masked, bow, stern]) {
        expect(deal.board[cell], isNull);
        expect(
          turn.falls.any(
            (fall) => dockSize.cellAt(fall.column, fall.toRow) == cell,
          ),
          isFalse,
        );
      }
    }
    expect(deal.won, isTrue);
  });

  test('both pans can lead and a missed opening leaves room to recover', () {
    final west = marketSize.parseCell('C4');
    final east = marketSize.parseCell('F4');
    final masked = cells('B1 G1', size: marketSize);
    expect(ferrymansFare.targets.keys, [west, east]);
    expect(ferrymansFare.masked, unorderedEquals(masked));

    for (final (replay, stars) in [
      (westFareReplay, 3),
      (eastFareReplay, 3),
      (_fareRecovery, 3),
    ]) {
      final deal = PuzzleDeal(ferrymansFare);
      expect(deal.guide, isNull);
      for (final (trace, westCoins, eastCoins) in replay) {
        expect(deal.won, isFalse);
        expect(
          deal.play(cells(trace, size: marketSize)),
          isNotNull,
          reason: trace,
        );
        expect(deal.progressAt(west), westCoins, reason: trace);
        expect(deal.progressAt(east), eastCoins, reason: trace);
        for (final cell in [...masked, west, east]) {
          expect(deal.board[cell], isNull);
        }
      }
      expect(deal.won, isTrue);
      expect(deal.stars, stars);
    }
  });

  test('a Coin square can pay both pans in one move', () {
    final deal = PuzzleDeal(ferrymansFare);
    final west = marketSize.parseCell('C4');
    final east = marketSize.parseCell('F4');
    expect(deal.play(cells('D4 E4', size: marketSize)), isNotNull);
    final square = deal.play(cells('C3 H3 H8 C8 C3', size: marketSize))!;
    expect(square.stroke.gains, {west: 17, east: 17});
    expect(deal.link, isNull);
    expect(deal.play(cells('C2 H2 H4 C4 C2', size: marketSize)), isNotNull);
    expect(deal.progressAt(west), 24);
    expect(deal.progressAt(east), 30);
    expect(deal.won, isFalse);
  });

  test('a Cup square can link both Coin pans for an aimed deposit', () {
    final deal = PuzzleDeal(ferrymansFare);
    final west = marketSize.parseCell('C4');
    final east = marketSize.parseCell('F4');
    List<int> route(String path) => cells(path, size: marketSize);

    final square = deal.play(route('C4 F4 F7 C7 C4'))!.stroke;
    expect(square.suit, Suit.cup);
    expect(square.gains, isEmpty);
    expect(deal.link?.cells, {west, east});
    expect(deal.link?.movesLeft, 2);
    expect(deal.play(route('A6 B6'))?.stroke.gains, isEmpty);
    expect(deal.play(route('A4 B4'))?.stroke.gains, {west: 2, east: 2});
    expect(deal.link, isNull);
  });

  test('a full west pan does not cover an unpaid east pan', () {
    final deal = PuzzleDeal(ferrymansFare);
    final west = marketSize.parseCell('C4');
    final east = marketSize.parseCell('F4');
    for (final (trace, _, _) in _fareRecovery.take(6)) {
      expect(deal.play(cells(trace, size: marketSize)), isNotNull);
    }
    final pairs = [
      for (var cell = 0; cell < marketSize.cellCount; cell++)
        for (final neighbour in marketSize.neighbours(cell)) [cell, neighbour],
    ];
    while (!deal.finished) {
      final miss = pairs.firstWhere(
        (path) => deal.inspect(path)?.gains.isEmpty ?? false,
      );
      expect(deal.play(miss), isNotNull);
    }
    expect(deal.progressAt(west), 40);
    expect(deal.progressAt(east), 34);
    expect(deal.movesLeft, 0);
    expect(deal.lost, isTrue);
  });

  test('an ordinary miss spends the last turn of a link', () {
    final deal = PuzzleDeal(mooring);
    List<int> route(String trace) => cells(trace, size: dockSize);
    for (final (trace, _, _) in dockReplay.take(2)) {
      expect(deal.play(route(trace)), isNotNull);
    }
    expect(deal.link?.movesLeft, 1);
    final turn = deal.play(route('A4 B4'))!;
    expect(turn.stroke.gains, isEmpty);
    expect(deal.link, isNull);
    expect(deal.progressAt(dockSize.parseCell('E5')), 7);
  });

  test('Lamplighter uses shared scoring and fades only on paid misses', () {
    final route = PuzzleDeal(lamplighter);
    final repeat = PuzzleDeal(lamplighter);
    final unlit = PuzzleDeal(lamplighter);
    expect(foolsStep.scoringSuits.single, Suit.wand);
    expect(lamplighter.scoringSuits.single, Suit.cup);
    expect(route.board[cells('A3', size: lampSize).single], Suit.cup);
    expect(route.inspect(cells('A3 B3', size: lampSize))?.totalGain, 2);
    expect(route.inspect(cells('B3 A3', size: lampSize))?.totalGain, 0);
    final enclosure = route.inspect(
      cells(lampReplay.first.$1, size: lampSize),
    )!;
    expect(enclosure.totalGain, 9);
    expect(
      enclosure.cleared.map((cell) => route.board[cell]).toSet(),
      unorderedEquals(Suit.values),
    );
    expect(unlit.play(cells('D1 D2', size: lampSize)), isNotNull);
    expect(unlit.progressAt(unlit.puzzle.targets.keys.single), 0);
    expect(unlit.faded, isEmpty);
    expect(route.guide, isNull);
    for (final (trace, light) in lampReplay) {
      final before = route.progressAt(route.puzzle.targets.keys.single);
      final turn = route.play(cells(trace, size: lampSize));
      expect(turn, isNotNull, reason: trace);
      expect(
        route.progressAt(route.puzzle.targets.keys.single),
        light,
        reason: trace,
      );
      expect(
        route.faded[lamplighter.targets.keys.single] ?? 0,
        before > light ? 1 : 0,
        reason: trace,
      );
      if (!turn!.stroke.isRectangle && turn.stroke.totalGain > 0) {
        expect(turn.stroke.totalGain, turn.stroke.path.length);
      }
      expect(route.board[lamplighter.targets.keys.single], isNull);
      expect(repeat.play(cells(trace, size: lampSize)), isNotNull);
      expect(repeat.board, route.board);
      expect(
        repeat.progressAt(repeat.puzzle.targets.keys.single),
        route.progressAt(route.puzzle.targets.keys.single),
      );
    }
    expect(route.won, isTrue);
    expect(route.stars, 3);
    expect(route.moves, lampReplay.length);
  });

  test('keeps E4 fixed from the start and matches the authored handoff', () {
    final deal = PuzzleDeal(foolsStep);
    expect(deal.board[foolsStep.targets.keys.single], isNull);
    expect(deal.progressAt(deal.puzzle.targets.keys.single), 0);
    expect(deal.play(cells('D1 C1')), isNull);
    expect(deal.movesLeft, 25);
    expect(deal.play(cells('C2 C1')), isNotNull);
    final square = deal.play(cells(guidedRoutes[1]))!.stroke;
    expect(square.isRectangle, isTrue);
    expect(square.totalGain, 0);
    expect(square.cleared, hasLength(9));
    expect(deal.board[foolsStep.targets.keys.single], isNull);
    final cup = cells('C3').single;
    expect(deal.board[cup], Suit.cup);
    final cupTurn = deal.play(cells('B2 A2 A3 A4 D4 D2 C2 B2'))!;
    final clear = cupTurn.stroke;
    expect(clear.isRectangle, isTrue);
    expect(clear.path, isNot(contains(cup)));
    expect(
      clear.cleared,
      unorderedEquals(cells('A2 B2 C2 D2 A3 B3 C3 D3 A4 B4 C4 D4')),
    );
    expect(
      clear.cleared.map((cell) => cupTurn.before[cell]).toSet(),
      unorderedEquals(Suit.values),
    );
    expect(deal.board[foolsStep.targets.keys.single], isNull);
    expect(
      layout(deal),
      'WWWWWO CCWWWW SCWSWO SSSSLO WSSWWW WWSSCC'.replaceAll(' ', ''),
    );
    final enclosure = deal.play(cells(guidedRoutes[3]))!;
    expect(
      enclosure.stroke.cleared,
      unorderedEquals(cells('D2 E2 F2 D3 E3 F3 D4 F4 D5 E5 F5')),
    );
    expect(enclosure.before[cells('F3').single], Suit.coin);
    expect(enclosure.before[cells('D4').single], Suit.sword);
    expect(enclosure.falls.where((tile) => tile.fromRow < 0), hasLength(11));
    expect(enclosure.stroke.totalGain, 11);
    expect(deal.progressAt(deal.puzzle.targets.keys.single), 11);
    expect(deal.play(cells('E3 E2')), isNull);
    expect(deal.play(cells(guidedRoutes[4]))?.stroke.totalGain, 2);
    expect(deal.progressAt(deal.puzzle.targets.keys.single), 13);
    expect(deal.guide?.cue, GuideCue.wildcard);
    final wildcard = deal.play(cells(guidedRoutes[5]))!.stroke;
    expect(wildcard.isRectangle, isTrue);
    expect(wildcard.path, contains(foolsStep.targets.keys.single));
    expect(wildcard.cleared, unorderedEquals(cells('E3 F3 F4')));
    expect(wildcard.totalGain, 0);
    expect(deal.guide, isNull);
    expect(deal.movesLeft, 19);
    expect(deal.progressAt(deal.puzzle.targets.keys.single), 13);
    expect(
      layout(deal),
      'WWWWW OCCWWWO SCWWWO SSSWLO WSSWWO WWSSCC'.replaceAll(' ', ''),
    );
  });

  test('free play can finish with an edge rectangle or an aimed trace', () {
    final par = PuzzleDeal(foolsStep);
    final other = PuzzleDeal(foolsStep);
    for (final route in guidedRoutes) {
      expect(par.play(cells(route)), isNotNull);
      expect(other.play(cells(route)), isNotNull);
    }
    const otherReplay = [
      ('E5 D5 D4 D3 D2 D1 E1 E2 E3', 22),
      ('D5 D4 D3 C3 C2 C1 D1 D2 E2 E3', 30),
    ];
    for (final (deal, replay) in [(par, parReplay), (other, otherReplay)]) {
      for (final (route, light) in replay) {
        expect(deal.play(cells(route)), isNotNull, reason: route);
        expect(
          deal.progressAt(deal.puzzle.targets.keys.single),
          light,
          reason: route,
        );
        expect(deal.board[foolsStep.targets.keys.single], isNull);
      }
      expect(deal.won, isTrue);
      expect(deal.demonstration, isNull);
    }
    expect(par.moves, 10);
    expect(other.moves, 8);
    expect(par.stars, 3);
    expect(other.stars, 3);
  });

  test('rectangle scoring keeps the target fixed and respects its suit', () {
    final deal = PuzzleDeal(foolsStep);
    for (final route in guidedRoutes) {
      deal.play(cells(route));
    }
    final wandSquare = deal.inspect(cells('C1 D1 E1 E2 E3 D3 C3 C2 C1'))!;
    expect(wandSquare.isRectangle, isTrue);
    expect(wandSquare.cleared, hasLength(9));
    expect(wandSquare.totalGain, 0);
    final edge = deal.inspect(cells('D1 E1 E5 D5 D1'))!;
    expect(edge.totalGain, 13);
    final corner = deal.inspect(cells('D1 E1 E4 D4 D1'))!;
    expect(corner.totalGain, 7);
    expect(corner.cleared, isNot(contains(foolsStep.targets.keys.single)));
    expect(deal.play(cells('D1 E1')), isNotNull);
    final coin = deal.inspect(cells('E1 F1 F4 E4 E1'))!;
    expect(coin.totalGain, 0);
    expect(coin.cleared, containsAll(cells('F3 F4')));
    expect(coin.cleared, isNot(contains(foolsStep.targets.keys.single)));
    expect(deal.inspect(cells('C1 E3 C5 A3 C1')), isNull);
    expect(deal.inspect(cells('E4 F3 F5 E4')), isNull);
    expect(deal.inspect(cells('E1 F1 E2 F2 E1')), isNull);
  });
}
