import 'package:tarot_squared/fool/puzzle_definition.dart';

PuzzleDefinition openMechanicsBoard() => PuzzleDefinition.fromSavedBoard({
  'id': '022',
  'scene': 'acrossTheWeir',
  'textKey': 'acrossTheWeir',
  'board': List.generate(6, (i) => i.isEven ? 'CSOWCSO' : 'OWCSOWC'),
  'goals': <String, dynamic>{'a': 9},
  'moves': 36,
  'lesson': <String>[],
  'seed': 1,
  'maxRank': 3,
  'saltEvery': 5,
  'foolArrival': 0,
}, allowsDiamonds: true);
