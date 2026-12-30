part of 'element_page.dart';

class SaltStages extends StatelessWidget {
  const SaltStages({super.key});

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context)!;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final tile in [
          ElementTile.salt,
          ElementTile.semi,
          ElementTile.crystal,
        ])
          Expanded(
            child: Column(
              children: [
                SizedBox.square(dimension: 36, child: _SaltGlyph(tile.hits)),
                Text(
                  elementName(s, tile, DeckTradition.of(context)),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class SulfurStages extends StatelessWidget {
  const SulfurStages(this.artwork, {super.key});
  final Artwork artwork;

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context)!;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final (name, icon) in [
          (s.elementSulfurFresh, ElementGlyph(ElementTile.sulfur, artwork)),
          (s.elementSulfurKindled, ElementGlyph(ElementTile.kindled, artwork)),
          (s.elementSulfurFlame, const CustomPaint(painter: _SulfurFlame(.5))),
        ])
          Expanded(
            child: Column(
              children: [
                SizedBox.square(dimension: 36, child: icon),
                Text(name, textAlign: TextAlign.center),
              ],
            ),
          ),
      ],
    );
  }
}

String elementGoalHint(AppLocalizations s, ElementTile tile) {
  if (tile.pip) return s.goalSuitHint(elementGoalName(s, tile));
  return switch (tile.base) {
    ElementTile.salt => s.goalSaltHint,
    ElementTile.sulfur => s.goalSulfurHint,
    ElementTile.copperOre => s.goalCopperHint,
    ElementTile.mercury => s.goalMercuryHint,
    ElementTile.tin => s.goalTinHint,
    ElementTile.silver => s.goalSilverHint,
    ElementTile.lead => s.goalLeadHint,
    ElementTile.nugget || ElementTile.gold => s.goalNuggetHint,
    ElementTile.phosphorus => s.goalPhosphorusHint,
    ElementTile.antimony => s.goalAntimonyHint,
    ElementTile.zinc => s.goalZincHint,
    ElementTile.stone => s.goalStoneHint,
    ElementTile.iron || ElementTile.warpedIron => s.goalIronHint,
    ElementTile.bell => s.goalBellHint,
    ElementTile.vine => s.goalVineHint,
    ElementTile.ink => s.goalInkHint,
    ElementTile.shield => s.shieldHint,
    ElementTile.mirror => s.mirrorHint,
    ElementTile.cogwheel => s.goalCogwheelHint,
    ElementTile.elastic => s.goalElasticHint,
    ElementTile.scroll => s.goalScrollHint,
    ElementTile.gilding => s.goalGildingHint,
    ElementTile.canal => s.goalCanalHint,
    ElementTile.shutter => s.shutterHint,
    ElementTile.flower => s.goalFlowerHint,
    _ => s.elementGoalRule,
  };
}

class _GoalTip extends StatelessWidget {
  const _GoalTip(this.message, this.child);
  final String message;
  final Widget child;

  @override
  Widget build(BuildContext context) =>
      HintBubble.tooltip(tap: true, message: message, child: child);
}

Rect _goalBounds(Enum piece) => switch (piece) {
  Companion.puppy => const Rect.fromLTWH(.02, .00, .95, 1.00),
  ElementTile.semi => const Rect.fromLTWH(.10, .20, .80, .66),
  ElementTile.crystal => const Rect.fromLTWH(.10, .16, .78, .73),
  ElementTile.moltenCopper => const Rect.fromLTWH(.04, .37, .91, .42),
  ElementTile.copperIngot => const Rect.fromLTWH(.06, .18, .87, .63),
  ElementTile.warpedIron => const Rect.fromLTWH(.205, .30, .58, .43),
  ElementTile.gold => const Rect.fromLTWH(.04, .14, .88, .68),
  ElementTile.phosphorusRed => const Rect.fromLTWH(.20, .02, .60, .94),
  ElementTile.phosphorusViolet => const Rect.fromLTWH(.23, .05, .55, .86),
  ElementTile.phosphorus ||
  ElementTile.phosphorusBlack => const Rect.fromLTWH(.25, .05, .52, .86),
  ElementTile.salt => const Rect.fromLTWH(.10, .33, .80, .53),
  ElementTile.scroll => const Rect.fromLTWH(.072, .332, .84, .336),
  ElementTile.gilding => const Rect.fromLTWH(.12, .10, .75, .79),
  Companion.kitten => const Rect.fromLTWH(.06, .00, .88, 1.00),
  ElementTile.sulfur => const Rect.fromLTWH(.07, .37, .87, .41),
  ElementTile.stone => const Rect.fromLTWH(.00, .00, 1.00, 1.00),
  Companion.owlet => const Rect.fromLTWH(.06, .00, .88, 1.00),
  ElementTile.mercury => const Rect.fromLTWH(.11, .18, .75, .73),
  ElementTile.shutter => const Rect.fromLTWH(.07, .07, .85, .87),
  ElementTile.canal => const Rect.fromLTWH(.01, .10, .99, .84),
  Companion.eaglet => const Rect.fromLTWH(.07, .00, .87, 1.00),
  ElementTile.copperOre => const Rect.fromLTWH(.03, .12, .87, .75),
  ElementTile.vine => const Rect.fromLTWH(.01, .03, .98, .93),
  Companion.ram => const Rect.fromLTWH(.02, .00, .97, 1.00),
  ElementTile.iron => const Rect.fromLTWH(.01, .17, .95, .67),
  Companion.elephant => const Rect.fromLTWH(.00, .01, 1.00, .97),
  ElementTile.tin => const Rect.fromLTWH(.05, .20, .90, .59),
  ElementTile.bell => const Rect.fromLTWH(.14, .08, .75, .82),
  Companion.serpents => const Rect.fromLTWH(.00, .03, 1.00, .95),
  ElementTile.silver => const Rect.fromLTWH(.09, .13, .80, .76),
  ElementTile.ink => const Rect.fromLTWH(.01, .03, .98, .98),
  Companion.foals => const Rect.fromLTWH(.03, .02, .93, .96),
  ElementTile.lead => const Rect.fromLTWH(.08, .09, .84, .81),
  ElementTile.shield => const Rect.fromLTWH(.04, .02, .89, .95),
  Companion.magpie => const Rect.fromLTWH(.00, .12, .99, .75),
  ElementTile.nugget => const Rect.fromLTWH(.07, .12, .86, .70),
  ElementTile.mirror => const Rect.fromLTWH(.07, .07, .87, .87),
  Companion.moth => const Rect.fromLTWH(.00, .14, 1.00, .82),
  ElementTile.flower => const Rect.fromLTWH(.02, .03, .95, .91),
  Companion.squirrel => const Rect.fromLTWH(.03, .06, .95, .86),
  ElementTile.antimony => const Rect.fromLTWH(.13, .03, .71, .86),
  ElementTile.cogwheel => const Rect.fromLTWH(.08, .02, .85, .90),
  Companion.lion => const Rect.fromLTWH(.05, .22, .90, .66),
  ElementTile.zinc => const Rect.fromLTWH(.09, .03, .83, .96),
  ElementTile.elastic => const Rect.fromLTWH(.06, .00, .88, .99),
  ElementTile.cup ||
  ElementTile.sword ||
  ElementTile.wand ||
  ElementTile.coin => const Rect.fromLTWH(.10, .10, .80, .80),
  _ => const Rect.fromLTWH(0, 0, 1, 1),
};

Widget _fitGoal(Rect bounds, double scale, Widget child) {
  return Transform.scale(
    scale: scale / bounds.height,
    child: FractionalTranslation(
      translation: const Offset(.5, .5) - bounds.center,
      child: child,
    ),
  );
}

class ElementGoals extends BoardGoals {
  const ElementGoals(
    this.puzzle,
    this.artwork, {
    this.progress,
    this.companionHome = false,
    this.attachedFoals = const {},
    this.escape,
    this.preview = false,
    super.key,
  });

  double get _iconSize => preview ? 34 : BoardStyle.goalIconSize;

  final bool companionHome;
  final Set<bool> attachedFoals;
  final Animation<double>? escape;
  final bool preview;

  final PuzzleDefinition puzzle;
  final Artwork artwork;
  final Map<ElementTile, int>? progress;

  static const _scale = .82;
  double get _groupWidth {
    final level = puzzle.elements;
    final count = level.goals.length + (level.hasCompanion ? 1 : 0);
    return count * (preview ? 76.0 : 52.0) + count - 1;
  }

  double get _countHeight =>
      preview ? 26 : BoardStyle.readoutHeight - _iconSize;

  double _span(ElementTile tile, bool signs) {
    final face = tile.isPhosphorus ? ElementTile.phosphorusBlack : tile;
    return _goalBounds(face).size.aspectRatio +
        (signs && tile.material ? .66 : 0);
  }

  ({double size, double portrait, double portraitScale}) _layout(
    BuildContext context,
    double width,
  ) {
    final goals = puzzle.elements.goals;
    final animal = puzzle.elements.companion;
    final signs = SettingsScope.maybeOf(context)?.showElementSymbols ?? true;
    final portraitScale = animal == null
        ? 1.0
        : math.min(1.0, 1 / _goalBounds(animal).size.aspectRatio);
    final widest = goals.keys
        .map((tile) => _span(tile, signs))
        .reduce(math.max);
    final count = goals.length + (animal == null ? 0 : 1);
    final available = math.max(0.0, width - (count - 1));
    final column = available / count;
    final inset = math.min(6.0, column * .15);
    final usable = column - 2 * inset;

    final size = math.min(
      _iconSize,
      math.min(column, usable / (_scale * widest)),
    );
    final portrait = animal == null
        ? 0.0
        : math.min((preview ? 46.0 : 36.0) / portraitScale, usable);
    return (size: size, portrait: portrait, portraitScale: portraitScale);
  }

  @override
  double contentHeight(BuildContext context, double width) {
    final layout = _layout(context, math.min(width, _groupWidth));
    return math.max(
      layout.size + _countHeight,
      layout.portrait * layout.portraitScale,
    );
  }

  double _leadingWidth(
    BuildContext context,
    double size,
    double portraitHeight,
  ) {
    final level = puzzle.elements;
    if (level.companion case final animal?) {
      return portraitHeight * _goalBounds(animal).size.aspectRatio;
    }
    final first = level.goals.entries.first;
    final face = first.key.isPhosphorus
        ? ElementTile.phosphorusBlack
        : first.key;
    final drawing = size * _scale * _goalBounds(face).size.aspectRatio;
    final count = TextPainter(
      text: TextSpan(
        text: AppLocalizations.of(context)!.puzzleIndex(first.value),
        style: boardValueType(18).copyWith(height: 1),
      ),
      textScaler: MediaQuery.textScalerOf(context),
      textDirection: Directionality.of(context),
    )..layout();
    final width = count.width * math.min(1.0, _countHeight / count.height);
    count.dispose();
    return math.max(drawing, width);
  }

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context)!;
    final chapter = ChapterTheme.of(context);
    final goals = puzzle.elements.goals;
    final animal = puzzle.elements.companion;
    return SizedBox(
      width: _groupWidth,
      height: preview ? 60 : BoardStyle.readoutHeight,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final (:size, :portrait, :portraitScale) = _layout(
            context,
            constraints.maxWidth,
          );
          final count = goals.length + (animal == null ? 0 : 1);
          final column = (constraints.maxWidth - count + 1) / count;
          final signs =
              SettingsScope.maybeOf(context)?.showElementSymbols ?? true;
          double goalWidth(ElementTile tile) {
            if (preview || goals[tile]! >= 100) return column;
            final span = size * _scale * _span(tile, signs);
            return math.min(column, math.max(36.0, span + 12));
          }

          final row = Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (animal != null)
                SizedBox(
                  width: column,
                  child: _GoalTip(
                    animal.words(s).hint,
                    Semantics(
                      hint: animal.words(s).hint,
                      label: animal.words(s).name,
                      checked: companionHome,
                      child: Center(
                        child: SizedBox.square(
                          dimension: portrait,
                          key: const Key('companion-goal'),
                          child: _fitGoal(
                            _goalBounds(animal),
                            portraitScale,
                            _companionIcon(animal.goal, portrait),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              for (final (index, goal) in goals.entries.indexed) ...[
                if (index > 0 || animal != null)
                  VerticalDivider(
                    width: 1,
                    thickness: .75,
                    indent: preview ? 5 : 10,
                    endIndent: preview ? 5 : 10,
                    color: chapter.accent.withValues(
                      alpha: preview ? .55 : .43,
                    ),
                  ),
                SizedBox(
                  width: goalWidth(goal.key),
                  child: _goal(s, chapter, goal.key, goal.value, size, _scale),
                ),
              ],
            ],
          );
          if (preview) return row;
          final firstWidth = animal == null
              ? goalWidth(goals.keys.first)
              : column;
          final leading = _leadingWidth(
            context,
            size,
            portrait * portraitScale,
          );
          return Align(
            alignment: Alignment.centerLeft,
            child: Transform.translate(
              offset: Offset(math.min(0.0, (leading - firstWidth) / 2), 0),
              child: row,
            ),
          );
        },
      ),
    );
  }

  Widget _companionIcon(_CompanionSprite sprite, double extent) {
    final size = Size.square(extent);
    if (sprite == _CompanionSprite.foalPair) {
      final portrait = CustomPaint(
        size: size,
        painter: _CompanionGoal(sprite, artwork.image(Art.foalTeam)),
      );
      return SizedBox.fromSize(
        size: size,
        child: Stack(
          alignment: Alignment.center,
          children: [
            for (final dark in [false, true])
              Opacity(
                opacity: attachedFoals.contains(dark) ? .34 : 1,
                child: ClipPath(clipper: _FoalProfile(dark), child: portrait),
              ),
          ],
        ),
      );
    }
    Widget icon(bool home) => Opacity(
      opacity: home ? .34 : 1,
      child: CustomPaint(
        size: size,
        painter: _CompanionGoal(
          sprite,
          artwork.image(switch (sprite) {
            _CompanionSprite.lion => Art.lion,
            _CompanionSprite.magpieNestFull => Art.magpie,
            _ => Art.companions,
          }),
        ),
      ),
    );
    final animation = escape;
    if (animation == null) return icon(companionHome);
    return AnimatedBuilder(
      animation: animation,
      builder: (_, _) {
        final progress = _CompanionTrail.walkOut.transform(animation.value);
        final light = math.sin(progress * math.pi);
        return DecoratedBox(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: paleGold.withValues(alpha: light),
                blurRadius: 7,
                spreadRadius: 3,
              ),
            ],
          ),
          child: icon(progress == 0),
        );
      },
    );
  }

  Widget _goalIcon(ElementTile tile, double scale) {
    final face = tile.isPhosphorus ? ElementTile.phosphorusBlack : tile;
    if (tile.material) {
      return ElementGlyph(face, artwork, goalScale: scale);
    }
    final glyph = tile.pip
        ? CustomPaint(
            painter: ScoringSuitPainter(artwork, Suit.read(tile.symbol)),
          )
        : tile == ElementTile.shield
        ? boardIcon(tile)
        : ElementGlyph(face, artwork);
    return _fitGoal(_goalBounds(face), scale, glyph);
  }

  Widget _goal(
    AppLocalizations s,
    ChapterPainting chapter,
    ElementTile tile,
    int quota,
    double size,
    double scale,
  ) {
    final earned = preview && tile == ElementTile.gilding
        ? (puzzle.elements.hasCompanion ? 2 : 1)
        : progress?[tile] ?? 0;
    final remaining = math.max(0, quota - earned);
    final name = elementGoalName(s, tile);
    final rule = elementGoalHint(s, tile);
    final goal = Semantics(
      hint: rule,
      label: s.elementGoalRemaining(name, remaining),
      excludeSemantics: true,
      child: Transform.translate(
        offset: Offset(0, preview ? 0 : 1.5),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SizedBox.square(
              key: ValueKey('goal-icon-${tile.symbol}'),
              dimension: size,
              child: _goalIcon(tile, scale),
            ),
            SizedBox(
              height: _countHeight,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  s.puzzleIndex(remaining),
                  key: ValueKey('goal-remaining-${tile.symbol}'),
                  style: boardValueType(
                    preview ? 22 : 18,
                    color: chapter.ink,
                  ).copyWith(height: 1),
                  maxLines: 1,
                ),
              ),
            ),
          ],
        ),
      ),
    );
    return _GoalTip(rule, goal);
  }
}
