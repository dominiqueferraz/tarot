import 'package:flutter_test/flutter_test.dart';
import 'package:tarot_squared/campaign/cascade_audio.dart';
import 'package:tarot_squared/fool/element_audio.dart';
import 'package:tarot_squared/fool/element_deal.dart';
import 'package:tarot_squared/fool/element_level.dart';
import 'package:tarot_squared/fool/puzzle_definition.dart';

void _playWithLead(ElementDeal deal, List<int> path, bool showSpread) {
  final before = [
    for (final (i, tile) in deal.board.indexed)
      if (tile == ElementTile.lead) i,
  ];
  final leadRows = remainingLeadRows(deal);
  expect(deal.play(path, showSpread: showSpread), isTrue);
  final moved =
      before.any((i) => deal.board[i] != ElementTile.lead) ||
      deal.board.indexed.any(
        (e) =>
            e.$2.delivery &&
            deal.size.rowOf(e.$1) > 0 &&
            !before.contains(e.$1),
      );
  expect(
    leadLanding(deal, leadRows),
    moved ? BoardSound.leadDrop : null,
    reason: '${deal.puzzle.id} move ${deal.moves}',
  );
}

class CampaignAudioCoverage {
  final heard = <BoardSound>{};
  final moves = <ElementMove>{};

  void Function(List<int>) forDeal(ElementDeal deal, {bool checkLead = false}) {
    final player = CascadeSounds(int.parse(deal.puzzle.id));
    final quiet = checkLead
        ? ElementDeal(deal.puzzle, refillSeed: deal.refillSeed)
        : null;
    return (path) {
      final move = deal.inspect(path);
      if (move == null) {
        fail(
          'Invalid audio stroke on ${deal.puzzle.id} at move ${deal.moves + 1}',
        );
      }
      moves.add(move.kind);
      final waves = player.stroke(deal, move, Duration.zero);
      if (move.isShape) {
        expect(
          waves.first.lead.sound,
          move.kind == ElementMove.diamond
              ? BoardSound.diamond
              : BoardSound.shape,
        );
      }
      expect(
        waves.length,
        move.resolutions.isEmpty ? 1 : move.resolutions.length,
      );
      expect(
        waves
            .where(
              (wave) => wave.detail != null && wave.detail?.sound.rings != true,
            )
            .length,
        lessThanOrEqualTo(1),
      );
      for (final (index, wave) in waves.indexed) {
        if (move.resolutions.isNotEmpty) {
          final resolution = move.resolutions[index];
          final board = resolution.refillBefore?.board ?? deal.board;
          expect(
            wave.detail?.sound.rings == true,
            resolution.targets.any((i) => board[i] == ElementTile.bell),
          );
        }
        expect(wave.lead.layer, SoundLayer.lead);
        heard.add(wave.lead.sound);
        if (wave.detail case final detail?) {
          expect(detail.layer, SoundLayer.detail);
          expect(detail.sound, isNot(wave.lead.sound));
          heard.add(detail.sound);
        }
      }
      if (move.kind == ElementMove.advance) {
        expect(waves.first.lead.sound, BoardSound.advance);
        expect(waves.first.lead.speed, 1);
      }
      final compact = reducedWave(waves);
      expect(compact.detail, waves.map((w) => w.detail).nonNulls.firstOrNull);
      final opening = waves.first.lead.sound;
      expect(
        compact.lead,
        opening == BoardSound.ceramic || opening == BoardSound.bubble
            ? waves.last.lead
            : waves.first.lead,
      );
      final leadRows = remainingLeadRows(deal);
      final ink = inkBeforeFall(deal, move);
      if (quiet != null) {
        _playWithLead(deal, path, true);
        _playWithLead(quiet, path, false);
        expect(quiet.won, deal.won, reason: deal.puzzle.id);
      } else {
        expect(
          deal.play(path, showSpread: true),
          isTrue,
          reason: deal.puzzle.id,
        );
      }
      if (inkSound(ink, deal.stains) case final sound?) heard.add(sound);
      if (leadLanding(deal, leadRows) case final sound?) heard.add(sound);
      if (settlementSound(deal) case final sound?) heard.add(sound);
      if (deal.lastSpread case final spread?) {
        heard.add(player.spread(spread, Duration.zero)!.sound);
      }
    };
  }

  void verify(List<PuzzleDefinition> puzzles) {
    final archive = ElementDeal(puzzles[55]);
    final book = archive.board.indexWhere((tile) => tile.pip);
    archive.board[book] = ElementTile.popessRow;
    final sweep = CascadeSounds(56)
        .stroke(archive, archive.inspect([book])!, Duration.zero);
    expect(sweep.first.lead.sound, BoardSound.sweepRow);
    heard.add(sweep.first.lead.sound);
    final blast = CascadeSounds(52).spread((
      board: archive.board,
      scrolls: {},
      halfOpenScrolls: {},
      inscriptions: {},
      falls: {},
      converted: {},
      evaporated: null,
      flames: {},
      explosions: {book},
      ironHits: {},
    ), Duration.zero);
    expect(blast?.sound, BoardSound.explosion);
    heard.add(blast!.sound);
    final quarry = ElementDeal(puzzles[35]);
    final column = quarry.size.parseCell('C1');
    quarry.board[column] = ElementTile.popessColumn;
    final hit = CascadeSounds(31)
        .stroke(quarry, quarry.inspect([column])!, Duration.zero);
    expect(hit.first.detail?.sound, BoardSound.stone);
    heard.add(hit.first.detail!.sound);
    expect(moves, containsAll(ElementMove.values));
    for (final animal in Companion.values) {
      final cues = CompanionSounds(animal, 2);
      heard.add(cues.advance(.45, arriving: true)!.sound);
      heard.add(cues.advance(1, arriving: true)!.sound);
    }
    expect(BoardSound.values.toSet().difference(heard), {
      BoardSound.charge,
      BoardSound.clear,
      BoardSound.fail,
      BoardSound.wheel,
      BoardSound.select,
      BoardSound.place,
      BoardSound.award,
      BoardSound.undo,
      BoardSound.miss,
      BoardSound.squareClose,
      BoardSound.diamondClose,
    });
  }
}
