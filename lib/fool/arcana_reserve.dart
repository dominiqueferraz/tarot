import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'element_deal.dart';
import 'element_level.dart';

class ArcanaReserve {
  ArcanaReserve({List<String>? saved, this.save, Random? random})
    : _random = random ?? Random() {
    if (saved != null && saved.length >= 3) {
      _restoreBalance(saved);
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
    ElementTile.chariot,
    ElementTile.justice,
    ElementTile.hermit,
    ElementTile.wheel,
    ElementTile.strength,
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

  static const shapeGain = 2.25;
  static const threeWaveGain = 4 * shapeGain;

  static double gain(ElementStroke stroke) {
    final waves = stroke.resolutions;
    if (waves.length < 2) return stroke.isShape ? shapeGain : 0;
    final hits = waves.fold(0, (sum, wave) => sum + wave.targets.length);
    if (waves.length >= 4 || hits >= 24) return 5 * shapeGain;
    if (waves.length >= 3 || hits >= 12) return threeWaveGain;
    return 2 * shapeGain;
  }

  ({double chance, ElementTile? card, bool teachWheel})? resolve(
    ElementStroke stroke,
    List<ElementTile> earned, {
    bool halfRate = false,
    bool firstFillLesson = false,
  }) {
    final increase = firstFillLesson && !_fourLesson
        ? 100.0
        : gain(stroke) * (halfRate ? .5 : 1.0);
    if (increase == 0 || earned.isEmpty) return null;
    if (firstFillLesson) _fourLesson = true;
    final chance = min(100.0, _chance + increase);
    final scale = chance % 1 == 0 ? 1 : 8;
    ElementTile? card;
    var teachWheel = false;
    if (chance == 100 || _random.nextInt(100 * scale) < chance * scale) {
      card = drawCard(earned, _random);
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
  static T drawCard<T extends Object>(List<T> earned, Random random) {
    final cards = earned.toSet().toList();
    return cards.length == 1
        ? cards.single
        : cards[random.nextInt(cards.length)];
  }

  static bool supports(ElementDeal deal, ElementTile card) {
    final level = deal.level;
    return switch (card) {
      ElementTile.justice => level.maxRank > 0,
      ElementTile.chariot =>
        level.hasTin ||
            level.hasSilver ||
            level.hasPhosphorus ||
            level.hasAntimony ||
            level.hasZinc ||
            level.hasLead ||
            !deal.legacyInteractions && level.hasGold ||
            level.saltEvery > 0 ||
            level.sulfurEvery > 0 ||
            level.copperEvery > 0 ||
            level.opening.any((t) => t.traceableElement || t.isIron),
      _ => true,
    };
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
    if (count(card) == 0 ||
        !supports(deal, card) ||
        !deal.canPlaceArcana(cell)) {
      return false;
    }
    deal.board[cell] = card;
    _counts[card] = count(card) - 1;
    _persist();
    return true;
  }

  List<String>? _opening;

  List<String> get balance => [
    _chance % 1 == 0 ? _chance.toInt().toString() : _chance.toString(),
    for (final card in cards) '${count(card)}',
  ];

  void _restoreBalance(List<String> values) {
    _chance = (double.tryParse(values.first) ?? 0).clamp(0, 99.875);
    _counts.clear();
    for (final (index, value) in values.skip(1).take(cards.length).indexed) {
      _counts[cards[index]] = max(0, int.tryParse(value) ?? 0);
    }
  }

  void beginDeal({List<String>? resumed}) {
    _opening ??= balance;
    if (resumed != null && resumed.length == cards.length + 1) {
      _restoreBalance(resumed);
    }
  }

  void endDeal({required bool won}) {
    final opening = _opening;
    if (opening == null) return;
    _opening = null;
    if (won) {
      _persist();
    } else {
      _restoreBalance(opening);
    }
  }

  void reset() {
    _opening = null;
    _counts.clear();
    _fourLesson = false;
    _wheelAwards = 0;
    _chance = 0;
  }

  void _persist() {
    final snapshot = [
      ...(_opening ?? balance),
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
