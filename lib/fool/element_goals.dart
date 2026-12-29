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

class ElementGoals extends StatelessWidget {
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

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context)!;
    final chapter = ChapterTheme.of(context);
    final goals = puzzle.elements.goals;
    final animal = puzzle.elements.companion;
    final icon = animal == Companion.foals
        ? const Size(44, 40)
        : animal?.goal.fit(40);
    final extra = icon == null ? 0.0 : icon.width - _iconSize;
    return ConstrainedBox(
      constraints: BoxConstraints(
        maxWidth:
            (goals.length + (animal != null ? 1 : 0)) *
                (preview ? 88.0 : BoardStyle.readoutHeight) +
            extra,
      ),
      child: SizedBox(
        height: preview ? 60 : BoardStyle.readoutHeight,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final available = constraints.maxWidth - goals.length;
            final slot = preview
                ? (available - extra) / (goals.length + 1)
                : math.max(
                    math.min(29.0, (available - _iconSize) / goals.length),
                    (available - (icon?.width ?? 0) + _iconSize / 2) /
                        (goals.length + .5),
                  );
            return Row(
              children: [
                if (animal != null && icon != null)
                  SizedBox(
                    width: math.max(0, available - slot * goals.length),
                    child: Semantics(
                      label: animal.words(s).name,
                      checked: companionHome,
                      child: Align(
                        alignment: preview
                            ? Alignment.center
                            : Alignment.centerLeft,
                        child: _companionIcon(animal.goal, icon),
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
                  Expanded(child: _goal(s, chapter, goal.key, goal.value)),
                ],
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _companionIcon(_CompanionSprite sprite, Size size) {
    if (sprite == _CompanionSprite.foalPair) {
      final portrait = CustomPaint(
        size: Size.square(size.height),
        painter: _CompanionGoal(sprite, artwork.image(Art.foalTeam)),
      );
      return SizedBox.fromSize(
        key: const Key('companion-goal'),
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
      key: const Key('companion-goal'),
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

  Widget _goal(
    AppLocalizations s,
    ChapterPainting chapter,
    ElementTile tile,
    int quota,
  ) {
    final earned = preview && tile == ElementTile.gilding
        ? (puzzle.elements.hasCompanion ? 2 : 1)
        : progress?[tile] ?? 0;
    final remaining = math.max(0, quota - earned);
    final name = elementGoalName(s, tile);
    final rule = switch (tile) {
      ElementTile.scroll => s.scrollRule,
      ElementTile.shutter => s.shutterRule,
      ElementTile.canal => s.canalRule,
      ElementTile.gilding => s.gildingRule,
      ElementTile.flower => s.flowerRule,
      _ => null,
    };
    final goal = Semantics(
      hint: rule,
      label: tile.numbered
          ? s.elementRankGoalRemaining(name, remaining)
          : s.elementGoalRemaining(name, remaining),
      excludeSemantics: true,
      child: Column(
        children: [
          SizedBox.square(
            key: ValueKey('goal-icon-${tile.symbol}'),
            dimension: _iconSize,
            child: tile.pip
                ? CustomPaint(
                    painter: ScoringSuitPainter(
                      artwork,
                      Suit.read(tile.symbol),
                    ),
                  )
                : tile == ElementTile.shield
                ? boardIcon(tile)
                : ElementGlyph(
                    tile.isPhosphorus ? ElementTile.phosphorusBlack : tile,
                    artwork,
                  ),
          ),
          Expanded(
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
    );
    return rule == null
        ? goal
        : Tooltip(
            message: rule,
            triggerMode: TooltipTriggerMode.tap,
            child: goal,
          );
  }
}
