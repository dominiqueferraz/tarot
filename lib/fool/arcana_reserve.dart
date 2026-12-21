import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'element_deal.dart';
import 'element_level.dart';

class ArcanaReserve {
  ArcanaReserve({List<String>? saved, this.save, Random? random})
    : _random = random ?? Random() {
    if (saved != null && saved.length >= 3) {
      _chance = (double.tryParse(saved.first) ?? 0).clamp(0, 99.5);
      for (final (index, value) in saved.skip(1).take(cards.length).indexed) {
        _counts[cards[index]] = max(0, int.tryParse(value) ?? 0);
      }
      _fourLesson = saved.contains('fourLesson');
      final marker = saved.last;
      _wheelAwards =
          (marker.startsWith('wheel=')
              ? int.tryParse(marker.substring(6))
              : null) ??
          _counts.values.fold<int>(0, (total, count) => total + count);
      _wheelAwards = _wheelAwards.clamp(0, 2);
    }
  }

  static const cards = [
    ElementTile.fool,
    ElementTile.magician,
    ElementTile.popessRow,
    ElementTile.empress,
    ElementTile.emperor,
    ElementTile.pope,
    ElementTile.lovers,
  ];

  static const debut = '022';
  final Future<void> Function(List<String>)? save;
  final Random _random;
  final _counts = <ElementTile, int>{};
  bool _fourLesson = false;
  int _wheelAwards = 0;
  double _chance = 0;
  double get chance => _chance;
  int count(ElementTile card) => _counts[card] ?? 0;
  Future<void> pendingSave = Future.value();

  static int gain(ElementStroke stroke) {
    final waves = stroke.resolutions;
    if (waves.length < 2) return stroke.isShape ? 5 : 0;
    final hits = waves.fold(0, (sum, wave) => sum + wave.targets.length);
    if (waves.length >= 4 || hits >= 24) return 25;
    if (waves.length >= 3 || hits >= 12) return 20;
    return 10;
  }

  ({double chance, ElementTile? card, bool teachWheel})? resolve(
    ElementStroke stroke,
    List<ElementTile> earned, {
    required ElementTile? chapterCard,
    bool halfRate = false,
    bool firstFillLesson = false,
  }) {
    final increase = firstFillLesson && !_fourLesson
        ? 100.0
        : gain(stroke) * (halfRate ? .5 : 1.0);
    if (increase == 0 || earned.isEmpty) return null;
    if (firstFillLesson) _fourLesson = true;
    final chance = min(100.0, _chance + increase);
    final scale = chance == chance.truncate() ? 1 : 2;
    ElementTile? card;
    var teachWheel = false;
    if (chance == 100 || _random.nextInt(100 * scale) < chance * scale) {
      card = drawCard(earned, chapterCard, _random);
      _counts[card] = count(card) + 1;
      if (_wheelAwards < 2) {
        _wheelAwards++;
        teachWheel = true;
      }
    }
    _chance = card == null ? chance : 0;
    _persist();
    return (chance: chance, card: card, teachWheel: teachWheel);
  }

  @visibleForTesting
  static T drawCard<T extends Object>(
    List<T> earned,
    T? chapterCard,
    Random random,
  ) {
    if (earned.length == 1) return earned.single;
    if (chapterCard == null || !earned.contains(chapterCard)) {
      return earned[random.nextInt(earned.length)];
    }
    if (random.nextBool()) return chapterCard;
    final others = earned.where((card) => card != chapterCard).toList();
    return others[random.nextInt(others.length)];
  }

  int? placeRandomly(ElementDeal deal, ElementTile card) {
    if (count(card) == 0) return null;
    final cells = deal.board.asMap().keys.where(deal.canPlaceArcana).toList();
    if (cells.isEmpty) return null;
    final cell = cells[_random.nextInt(cells.length)];
    return place(deal, cell, card) ? cell : null;
  }

  @visibleForTesting
  bool place(ElementDeal deal, int cell, ElementTile card) {
    if (count(card) == 0 || !deal.canPlaceArcana(cell)) return false;
    deal.board[cell] = card;
    _counts[card] = count(card) - 1;
    _persist();
    return true;
  }

  void reset() {
    _counts.clear();
    _fourLesson = false;
    _wheelAwards = 0;
    _chance = 0;
  }

  void _persist() {
    final snapshot = [
      _chance.toStringAsFixed(_chance == _chance.truncate() ? 0 : 1),
      for (final card in cards) '${count(card)}',
      if (_fourLesson) 'fourLesson',
      'wheel=$_wheelAwards',
    ];
    pendingSave = pendingSave.then((_) async {
      try {
        await save?.call(snapshot);
      } on PlatformException catch (error) {
        debugPrint('Could not save the Arcana reserve: ${error.code}');
      }
    });
  }
}
