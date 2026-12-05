import 'dart:math' as math;

import 'puzzle_definition.dart';
import 'puzzle_refill.dart';
import 'stroke_checker.dart';

export 'puzzle_definition.dart';
export 'puzzle_refill.dart' show Fall;
export 'stroke_checker.dart' show Stroke, TargetLink;

class Turn {
  const Turn(
    this.stroke,
    this.before,
    this.falls,
    this.progressBefore,
    this.linkBefore,
    this.markersBefore,
    this.markerSwaps, {
    this.valuesBefore = const {},
    this.powersBefore = const {},
  });

  final Stroke stroke;
  final List<Suit?> before;
  final List<Fall> falls;
  final Map<int, int> progressBefore;
  final TargetLink? linkBefore;
  final Map<int, int> markersBefore;
  final List<MarkerSwap> markerSwaps;
  final Map<int, int> valuesBefore;
  final Map<int, BoardPower> powersBefore;
}

typedef MarkerSwap = ({int target, int from, int to});

class PuzzleDeal {
  PuzzleDeal(this.puzzle) : _board = puzzle.opening {
    if (!_checker.hasLegalStroke(_board, values: values, powers: powers)) {
      throw FormatException(
        'Puzzle ${puzzle.id} needs a legal opening stroke.',
      );
    }
  }

  final PuzzleDefinition puzzle;
  List<Suit?> _board;
  late Map<int, int> _values = puzzle.openingValues;
  late Map<int, BoardPower> _powers = puzzle.openingPowers;
  late final _checker = StrokeChecker(puzzle);
  late final _refill = PuzzleRefill(puzzle, _checker);
  int _moves = 0;
  Map<int, int> _progress = const {};
  Map<int, int> _faded = const {};
  TargetLink? _link;
  int? _spilledCell;
  bool _linkSpent = false;
  late Map<int, int> _markerCells = Map.unmodifiable({
    for (final start in puzzle.movingMarkers.keys) start: start,
  });
  late final _eddyVisit = math.Random(
    puzzle.movingMarkers.values.whereType<MarkerDrift>().single.seed,
  ).nextInt(3);
  final _markerVisits = <int, Map<int, int>>{};
  int _shelterVisits = 0;
  bool _eddyUsed = false;

  Map<int, int> get markerCells => _markerCells;

  bool _markerReleased(MovingMarker marker, Map<int, int> progress) =>
      switch (marker) {
        MarkerCircuit(gate: final gate?) =>
          (progress[gate] ?? 0) >= puzzle.targets[gate]!.quota,
        _ => true,
      };

  int _nextMarkerCell(MovingMarker marker) {
    final current = markerCells[marker.start]!;
    return switch (marker) {
      MarkerCircuit(:final cells) =>
        cells[(cells.indexOf(current) + 1) % cells.length],
      MarkerDrift(:final shelter, :final eddy, :final start) =>
        current != shelter
            ? shelter
            : !_eddyUsed && _shelterVisits == _eddyVisit
            ? eddy
            : start,
    };
  }

  List<Suit?> get board => _board;
  Map<int, int> get values => _values;
  Map<int, BoardPower> get powers => _powers;
  int valueAt(int cell) => _values[cell] ?? 1;
  TargetLink? get link => _link;
  int get moves => _moves;
  int get movesLeft => puzzle.limit - moves;
  int progressAt(int cell) => _progress[cell] ?? 0;
  Map<int, int> get faded => _faded;
  bool get won => puzzle.targets.entries.every(
    (target) => progressAt(target.key) >= target.value.quota,
  );
  bool get lost => !won && movesLeft == 0;
  int? get spilledCell => _spilledCell;
  bool get finished => won || lost;
  GuideMove? get guide => moves < guideLength ? puzzle.guide[moves] : null;
  int get guideLength => puzzle.guide.length;
  int get stars => !won
      ? 0
      : (moves <= puzzle.par
            ? 3
            : (moves <= (puzzle.par + puzzle.limit + 1) ~/ 2 ? 2 : 1));

  bool get linkAvailable => puzzle.linkHand != null && !_linkSpent && !finished;

  Map<int, int> aimableMarkerCells({
    Map<int, int>? progress,
    Map<int, int>? positions,
  }) => {
    for (final marker in puzzle.movingMarkers.values)
      if (_markerReleased(marker, progress ?? _progress))
        (positions ?? markerCells)[marker.start]!: marker.start,
  };

  List<int>? traceCells(List<int> path) => _checker.trail(
    board,
    values,
    path,
    markers: aimableMarkerCells(),
    powers: powers,
    progress: _progress,
  );

  bool canJumpPast(List<int> path, int cell) => _checker.canJumpPast(
    board,
    values,
    path,
    cell,
    markers: aimableMarkerCells(),
    powers: powers,
    progress: _progress,
  );

  Stroke? inspect(
    List<int> path, {
    bool armLink = false,
    bool rankUp = false,
  }) => _checker.inspect(
    board,
    path,
    link: link,
    aimableMarkers: aimableMarkerCells(),
    armLink: armLink && linkAvailable,
    rankUp: rankUp,
    values: values,
    progress: _progress,
    powers: powers,
    move: moves,
  );

  bool _matchesGuide(Stroke stroke, GuideMove guide) {
    if (guide.cue.createsLink && stroke.linkedTargets.isEmpty) {
      return false;
    }
    if (guide.cue == GuideCue.linkedAim &&
        (link == null || stroke.isShape || stroke.gains.length < 2)) {
      return false;
    }
    if (guide.cue == GuideCue.merge && stroke.merge == null ||
        guide.cue == GuideCue.exactAim &&
            (stroke.isShape ||
                stroke.delivery == null && stroke.deliveries.isEmpty) ||
        guide.cue == GuideCue.suitAim &&
            puzzle.targets[stroke.delivery?.target]?.switchesSuit != true ||
        (guide.cue == GuideCue.power || guide.cue == GuideCue.moving) &&
            stroke.delivery == null ||
        guide.cue == GuideCue.exactSquare &&
            (!stroke.isRectangle || stroke.deliveries.isEmpty)) {
      return false;
    }
    if (stroke.isShape) {
      if (stroke.isDiamond != guide.cue.isDiamond) return false;
      if (guide.path.first != guide.path.last) return false;
      final taught = guide.path.toSet();
      final attempted = stroke.path.toSet();
      return attempted.length == taught.length && attempted.containsAll(taught);
    }
    if (stroke.path.length != guide.path.length) return false;
    if (stroke.path.indexed.every((step) => step.$2 == guide.path[step.$1])) {
      return true;
    }
    return puzzle.rankLimit == null &&
        guide.cue != GuideCue.aim &&
        guide.cue != GuideCue.merge &&
        guide.cue != GuideCue.exactAim &&
        guide.cue != GuideCue.linkedAim &&
        guide.cue != GuideCue.waterRoute &&
        stroke.path.indexed.every(
          (step) => step.$2 == guide.path[guide.path.length - 1 - step.$1],
        );
  }

  bool followsGuide(Stroke stroke) {
    final lesson = guide;
    return lesson == null || _matchesGuide(stroke, lesson);
  }

  Turn? play(List<int> path, {bool armLink = false, bool rankUp = false}) {
    if (finished) return null;
    final stroke = inspect(path, armLink: armLink, rankUp: rankUp);
    final lesson = guide;
    if (stroke == null || !followsGuide(stroke)) return null;
    final before = board;
    final valuesBefore = values;
    final powersBefore = powers;
    final progressBefore = _progress;
    final linkBefore = _link;
    final markersBefore = markerCells;
    _moves++;
    if (stroke.linkedTargets.isNotEmpty) {
      _linkSpent = true;
      _link = TargetLink(stroke.linkedTargets, stroke.linkedTargets.length);
    } else if (linkBefore != null) {
      _link = linkBefore.movesLeft > 1
          ? TargetLink(linkBefore.cells, linkBefore.movesLeft - 1)
          : null;
    }
    _faded = Map.unmodifiable({
      for (final entry in puzzle.targets.entries)
        if (!stroke.gains.containsKey(entry.key) &&
            entry.value.fading > 0 &&
            progressAt(entry.key) > 0)
          entry.key: math.min(progressAt(entry.key), entry.value.fading),
    });
    final progress = {
      for (final entry in puzzle.targets.entries)
        entry.key: math.min(
          entry.value.quota,
          progressAt(entry.key) +
              (stroke.gains[entry.key] ?? 0) -
              (_faded[entry.key] ?? 0),
        ),
    };
    _spilledCell = null;
    if (puzzle.fillTogether) {
      final filled = puzzle.targets.entries
          .where((entry) => progress[entry.key] == entry.value.quota)
          .toList();
      if (filled.length == 1) {
        final target = filled.single;
        progress[target.key] = target.value.quota - 1;
        _spilledCell = target.key;
      }
    }
    _progress = Map.unmodifiable(progress);
    final swaps = markerStepsAfter(_progress, guided: lesson != null);
    final settled = _refill.settle(
      before,
      stroke,
      lesson: lesson,
      keepPlayable: guide == null && !finished,
      occupied: markersBefore.values.toSet(),
      valuesBefore: valuesBefore,
      powersBefore: powersBefore,
      progress: _progress,
      markerSteps: swaps,
      markerCells: markersBefore,
    );
    _board = settled.board;
    _values = settled.values;
    _powers = settled.powers;
    if (swaps.isNotEmpty) {
      final positions = Map<int, int>.of(markersBefore);
      final swapped = List<Suit?>.of(_board);
      final swappedValues = Map<int, int>.of(_values);
      final swappedPowers = Map<int, BoardPower>.of(_powers);
      for (final (:target, from: source, to: destination) in swaps) {
        swapped[source] = swapped[destination];
        swapped[destination] = null;
        final power = swappedPowers.remove(destination);
        if (power != null) swappedPowers[source] = power;
        final value = swappedValues.remove(destination);
        if (value != null) swappedValues[source] = value;
        positions[target] = destination;
        if (puzzle.rankLimit != null) {
          final visits = _markerVisits.putIfAbsent(target, () => {target: 0});
          visits[destination] = moves;
        }
        if (puzzle.movingMarkers[target] case MarkerDrift(
          :final start,
          :final shelter,
          :final eddy,
        )) {
          if (destination == eddy) _eddyUsed = true;
          if (source == start && destination == shelter) _shelterVisits++;
        }
      }
      _board = List.unmodifiable(swapped);
      _values = Map.unmodifiable(swappedValues);
      _powers = Map.unmodifiable(swappedPowers);
      _markerCells = Map.unmodifiable(positions);
    }
    return Turn(
      stroke,
      before,
      settled.falls,
      progressBefore,
      linkBefore,
      markersBefore,
      List.unmodifiable(swaps),
      valuesBefore: valuesBefore,
      powersBefore: powersBefore,
    );
  }

  List<MarkerSwap> markerStepsAfter(
    Map<int, int> progress, {
    bool guided = false,
  }) {
    if (puzzle.targets.entries.every(
      (target) => (progress[target.key] ?? 0) >= target.value.quota,
    )) {
      return [];
    }
    final positions = Map<int, int>.of(markerCells);
    final steps = <MarkerSwap>[];
    for (final marker in puzzle.movingMarkers.values) {
      if (!_markerReleased(marker, progress)) continue;
      final source = positions[marker.start]!;
      int? destination = _nextMarkerCell(marker);
      if (puzzle.rankLimit != null && !guided && marker is MarkerCircuit) {
        final visits = _markerVisits[marker.start];
        final neighbours = puzzle.size.neighbours(source).toSet();
        final choices = marker.cells
            .where(
              (cell) =>
                  neighbours.contains(cell) && !positions.containsValue(cell),
            )
            .toList();
        final preferred = destination;
        choices.sort((a, b) {
          final age = (visits?[a] ?? -1).compareTo(visits?[b] ?? -1);
          if (age != 0) return age;
          if (a == preferred) return -1;
          if (b == preferred) return 1;
          return marker.cells.indexOf(a).compareTo(marker.cells.indexOf(b));
        });
        destination = choices.firstOrNull;
      }
      if (destination == null || positions.containsValue(destination)) continue;
      positions[marker.start] = destination;
      steps.add((target: marker.start, from: source, to: destination));
    }
    return steps;
  }

  Stroke? get demonstration {
    final lesson = guide;
    return lesson == null
        ? null
        : inspect(
            lesson.path,
            armLink: lesson.cue.createsLink,
            rankUp: puzzle.rankLimit != null && lesson.cue == GuideCue.merge,
          );
  }
}
