import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'element_deal.dart';
import 'element_level.dart';

class ArcanaReserve {
  ArcanaReserve({List<String>? saved, this.save, Random? random})
    : _random = random ?? Random() {
    if (saved != null && saved.length >= 3) {
      _chance = (int.tryParse(saved.first) ?? 0).clamp(0, 99);
      for (final (index, value) in saved.skip(1).take(_cards.length).indexed) {
        _counts[_cards[index]] = max(0, int.tryParse(value) ?? 0);
      }
    }
  }

  static const _cards = [
    ElementTile.fool,
    ElementTile.magician,
    ElementTile.priestessRow,
    ElementTile.empress,
  ];

  static const debut = '041';
  final Future<void> Function(List<String>)? save;
  final Random _random;
  final _counts = <ElementTile, int>{};
  int _chance = 0;
  int get chance => _chance;
  int count(ElementTile card) => _counts[card] ?? 0;
  Future<void> pendingSave = Future.value();

  static int gain(ElementStroke stroke) {
    final waves = stroke.resolutions;
    if (waves.length < 2) return 0;
    final hits = waves.fold(0, (sum, wave) => sum + wave.targets.length);
    if (waves.length >= 4 || hits >= 24) return 50;
    if (waves.length >= 3 || hits >= 12) return 35;
    return 20;
  }

  ({int chance, ElementTile? card})? resolve(
    ElementStroke stroke,
    List<ElementTile> earned, {
    required ElementTile? chapterCard,
  }) {
    final increase = gain(stroke);
    if (increase == 0 || earned.isEmpty) return null;
    final chance = min(100, _chance + increase);
    ElementTile? card;
    if (chance == 100 || _random.nextInt(100) < chance) {
      card = drawCard(earned, chapterCard, _random);
      _counts[card] = count(card) + 1;
    }
    _chance = card == null ? chance : 0;
    _persist();
    return (chance: chance, card: card);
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

  bool place(ElementDeal deal, int cell, ElementTile card) {
    if (count(card) == 0 || !deal.canPlaceArcana(cell)) return false;
    deal.board[cell] = card;
    _counts[card] = count(card) - 1;
    _persist();
    return true;
  }

  void reset() {
    _counts.clear();
    _chance = 0;
  }

  void _persist() {
    final snapshot = ['$_chance', for (final card in _cards) '${count(card)}'];
    pendingSave = pendingSave.then((_) async {
      try {
        await save?.call(snapshot);
      } on PlatformException catch (error) {
        debugPrint('Could not save the Arcana reserve: ${error.code}');
      }
    });
  }
}
