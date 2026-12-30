import 'dart:math' as math;
import 'dart:ui' show Tangent;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'artwork.dart';
import 'chapter_icon.dart';
import 'fool/chapter_painting.dart';
import 'fool/puzzle_definition.dart';
import 'l10n/generated/app_localizations.dart';
import 'visuals.dart';

export 'chapter_icon.dart';

enum StoryLandscape {
  titleScreen('home-stairway'),
  journey('fool-campaign');

  const StoryLandscape(this.asset);

  final String asset;
}

class IllustratedWorld extends StatelessWidget {
  const IllustratedWorld({
    required this.landscape,
    required this.child,
    this.alignment = Alignment.topCenter,
    this.fit = BoxFit.cover,
    this.horizonInViewport,
    this.horizonAnimation,
    super.key,
  });

  final StoryLandscape landscape;
  final Widget child;
  final Alignment alignment;
  final BoxFit fit;

  final double Function(Size)? horizonInViewport;
  final Listenable? horizonAnimation;

  @override
  Widget build(BuildContext context) {
    final location = 'assets/art/${landscape.asset}.webp';
    final horizon = horizonInViewport;
    final chapter = ChapterTheme.maybeOf(context);
    if (landscape == StoryLandscape.journey && chapter != null) {
      return AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.dark,
        child: Stack(
          fit: StackFit.expand,
          children: [
            _PathLandscape(chapter, ChapterTheme.themeOf(context)?.blend),
            child,
          ],
        ),
      );
    }
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: horizon == null
          ? DecoratedBox(
              decoration: BoxDecoration(
                color: ChapterPainting.fool.tint,
                image: DecorationImage(
                  image: AssetImage(location),
                  fit: fit,
                  alignment: alignment,
                ),
              ),
              child: child,
            )
          : Stack(
              fit: StackFit.expand,
              children: [
                ExcludeSemantics(
                  child: Flow(
                    delegate: _ValleyHorizon(horizon, horizonAnimation),
                    children: [Image.asset(location, fit: BoxFit.fill)],
                  ),
                ),
                child,
              ],
            ),
    );
  }
}

class _PathLandscape extends StatelessWidget {
  const _PathLandscape(this.chapter, this.blend);

  final ChapterPainting chapter;
  final PathBlend? blend;

  @override
  Widget build(BuildContext context) {
    final base = blend?.from ?? chapter;
    return ColoredBox(
      color: blend?.mist ?? chapter.mist,
      child: Stack(
        fit: StackFit.expand,
        children: [
          for (final scene in ChapterPainting.values)
            if ((scene.index - chapter.index).abs() <= 1 ||
                scene == base ||
                scene == blend?.to)
              Opacity(
                key: ValueKey(scene),
                opacity: scene == base
                    ? 1
                    : scene == blend?.to
                    ? blend!.amount
                    : 0,
                child: Image.asset(
                  scene.pathAsset,
                  fit: BoxFit.cover,
                  alignment: const Alignment(0, -.66),
                  filterQuality: FilterQuality.medium,
                  excludeFromSemantics: true,
                ),
              ),
        ],
      ),
    );
  }
}

class _ValleyHorizon extends FlowDelegate {
  const _ValleyHorizon(this.horizonInViewport, Listenable? animation)
    : super(repaint: animation);

  final double Function(Size) horizonInViewport;
  static const imageSize = Size(941, 1672);
  static const skyline = 451.0;

  @override
  BoxConstraints getConstraintsForChild(
    int index,
    BoxConstraints constraints,
  ) => BoxConstraints.tight(imageSize);

  @override
  void paintChildren(FlowPaintingContext context) {
    final size = context.size;
    final horizon = horizonInViewport(size);
    final scale = [
      size.width / imageSize.width,
      horizon / skyline,
      (size.height - horizon) / (imageSize.height - skyline),
    ].reduce(math.max);
    final transform = Matrix4.identity()
      ..translateByDouble(
        (size.width - imageSize.width * scale) / 2,
        horizon - skyline * scale,
        0,
        1,
      )
      ..scaleByDouble(scale, scale, 1, 1);
    context.paintChild(0, transform: transform);
  }

  @override
  bool shouldRepaint(_ValleyHorizon oldDelegate) =>
      horizonInViewport != oldDelegate.horizonInViewport;
}

class FoolSprite extends StatelessWidget {
  const FoolSprite({required this.width, required this.art, super.key});
  final Art art;

  final double width;

  @override
  Widget build(BuildContext context) => CustomPaint(
    painter: PathFootingPainter(art),
    child: Image.asset(
      art.path,
      width: width,
      height: width / art.rasterSize.aspectRatio,
      fit: BoxFit.contain,
      filterQuality: FilterQuality.medium,
      excludeFromSemantics: true,
    ),
  );
}

class CampaignStars extends StatelessWidget {
  const CampaignStars(this.stars, this.chapter, {super.key});
  static const _iconSize = 22.0;
  static const _inset = 2.0;
  static const height = _iconSize + 2 * _inset;
  final ChapterPainting? chapter;

  final int stars;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: chapter?.mist ?? ricePaper,
      borderRadius: BorderRadius.circular(13),
      border: Border.all(color: chapter?.accent ?? mutedInk),
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: _inset),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 3,
        children: [
          for (var index = 0; index < 3; index++)
            PaintedIcon(
              index < stars ? TrailArt.star : TrailArt.emptyStar,
              size: _iconSize,
            ),
        ],
      ),
    ),
  );
}

class ResultStars extends StatelessWidget {
  const ResultStars(this.stars, {required this.points, super.key});
  final int stars;
  final int points;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final chapter = ChapterTheme.of(context);
    final reduced = MediaQuery.disableAnimationsOf(context);
    final numbers = MaterialLocalizations.of(context);
    final rule = Flexible(
      child: SizedBox(
        width: 54,
        child: Divider(
          thickness: .75,
          color: chapter.accent.withValues(alpha: .48),
        ),
      ),
    );
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Semantics(
          label: strings.starRating(stars),
          excludeSemantics: true,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              spacing: 8,
              children: [
                for (var i = 0; i < 3; i++)
                  PaintedIcon(
                    i < stars ? TrailArt.star : TrailArt.emptyStar,
                    size: 44,
                  ),
              ],
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Semantics(
            container: true,
            label: strings.resultScore,
            value: numbers.formatDecimal(points),
            excludeSemantics: true,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              spacing: 10,
              children: [
                rule,
                TweenAnimationBuilder<int>(
                  tween: IntTween(begin: 0, end: points),
                  duration: reduced || points == 0
                      ? Duration.zero
                      : GameMotion.durationOf(
                          context,
                          const Duration(milliseconds: 1600),
                        ),
                  curve: Curves.easeOut,
                  builder: (_, count, _) => Text(
                    numbers.formatDecimal(count),
                    key: const Key('result-score'),
                    style: boardValueType(26, color: chapter.ink),
                  ),
                ),
                rule,
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class ChapterMedallion extends StatelessWidget {
  const ChapterMedallion({
    required this.chapter,
    required this.child,
    this.difficulty = PuzzleDifficulty.normal,
    this.current = true,
    this.locked = false,
    super.key,
  });

  final ChapterPainting chapter;
  final Widget child;
  final bool current, locked;
  final PuzzleDifficulty difficulty;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: ShapeDecoration(
      shape: OvalBorder(
        side: BorderSide(
          color: current ? chapter.ink : chapter.accent,
          width: current ? 1.3 : .9,
        ),
      ),
      gradient: current
          ? LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color.lerp(chapter.mist, chapter.accent, .56)!,
                chapter.accent,
                chapter.ink,
              ],
            )
          : null,
      color: current
          ? null
          : locked
          ? chapter.mist
          : Colors.white,
      shadows: const [
        BoxShadow(
          color: Color(0x26000000),
          blurRadius: 2,
          offset: Offset(0, 1),
        ),
      ],
    ),
    child: Padding(
      padding: const EdgeInsets.all(3.5),
      child: DecoratedBox(
        decoration: ShapeDecoration(
          shape: OvalBorder(
            side: BorderSide(
              color: difficulty != PuzzleDifficulty.normal
                  ? (current ? paleGold : gold)
                  : current
                  ? const Color(0x9AFFFFFF)
                  : chapter.accent.withValues(alpha: .34),
              width: difficulty == PuzzleDifficulty.normal ? .8 : 1.3,
            ),
          ),
        ),
        child: difficulty == PuzzleDifficulty.normal
            ? child
            : CustomPaint(
                foregroundPainter: _DifficultyCrest(difficulty, chapter.ink),
                child: child,
              ),
      ),
    ),
  );
}

class _DifficultyCrest extends CustomPainter {
  const _DifficultyCrest(this.difficulty, this.outline);

  final PuzzleDifficulty difficulty;
  final Color outline;

  @override
  void paint(Canvas canvas, Size size) {
    final radius = size.height * .095;
    final center = Offset(size.width / 2, .8);
    final border = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = outline;
    final fill = Paint()..color = paleGold;
    final count = difficulty == PuzzleDifficulty.superHard ? 2 : 1;
    for (var i = 0; i < count; i++) {
      final x = center.dx + (i - (count - 1) / 2) * radius * 2.3;
      final diamond = Path()
        ..moveTo(x, center.dy - radius)
        ..lineTo(x + radius, center.dy)
        ..lineTo(x, center.dy + radius)
        ..lineTo(x - radius, center.dy)
        ..close();
      canvas.drawPath(diamond, fill);
      canvas.drawPath(diamond, border);
    }
  }

  @override
  bool shouldRepaint(_DifficultyCrest old) =>
      difficulty != old.difficulty || outline != old.outline;
}

class StagePin extends StatelessWidget {
  const StagePin({
    required this.number,
    this.difficulty = PuzzleDifficulty.normal,
    this.label,
    this.diameter = CampaignStyle.medallion,
    this.locked = false,
    this.current = false,
    this.onPath = false,
    this.chapter,
    super.key,
  });

  final String number;
  final PuzzleDifficulty difficulty;
  final String? label;
  final double diameter;
  final bool locked;
  final bool current;
  final bool onPath;
  final ChapterPainting? chapter;

  @override
  Widget build(BuildContext context) {
    final palette = chapter ?? ChapterTheme.maybeOf(context);
    final outline = palette?.ink ?? const Color(0xFF4C3528);
    final face = Padding(
      padding: EdgeInsets.symmetric(horizontal: diameter * .22, vertical: 5),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          number,
          semanticsLabel: label,
          maxLines: 1,
          softWrap: false,
          style: displayType(
            diameter * CampaignStyle.phaseNumberSize / CampaignStyle.medallion,
          ).copyWith(color: current ? paper : outline),
        ),
      ),
    );
    return SizedBox(
      width: diameter * CampaignStyle.medallionAspectRatio,
      height: diameter,
      child: palette != null
          ? ChapterMedallion(
              chapter: palette,
              difficulty: difficulty,
              current: current,
              locked: locked,
              child: face,
            )
          : onPath
          ? DecoratedBox(
              decoration: ShapeDecoration(
                color: current
                    ? const Color(0xFFC54F2F)
                    : locked
                    ? const Color(0xFFF6E6BF)
                    : paleGold,
                shape: OvalBorder(
                  side: BorderSide(
                    color: current ? const Color(0xFFF2BC53) : outline,
                    width: current ? 3 : 2,
                  ),
                ),
                shadows: const [
                  BoxShadow(color: Color(0x804C3528), offset: Offset(0, 2.5)),
                ],
              ),
              child: face,
            )
          : Stack(
              fit: StackFit.expand,
              children: [
                Image.asset(
                  current
                      ? 'assets/art/trail-seal-current.webp'
                      : locked
                      ? 'assets/art/trail-seal-locked.webp'
                      : 'assets/art/trail-seal-open.webp',
                  fit: BoxFit.fill,
                  filterQuality: FilterQuality.medium,
                  excludeFromSemantics: true,
                ),
                face,
              ],
            ),
    );
  }
}

class StoryPlaque extends StatelessWidget {
  const StoryPlaque({
    required this.title,
    this.subtitle,
    this.subtitleStyle,
    this.leading,
    this.titleSize = 30,
    this.titleColor,
    this.borderColor,
    this.singleLine = false,
    this.adaptiveHeading = false,
    this.horizontalPadding = 15,
    this.topPadding = 13,
    this.titleLift = 0,
    this.bottomPadding = 10,
    this.animateTitle = false,
    super.key,
  }) : assert(
         !adaptiveHeading ||
             (subtitle != null && subtitleStyle != null && titleColor != null),
       );

  final String title;
  final String? subtitle;
  final TextStyle? subtitleStyle;
  final Widget? leading;
  final double titleSize;
  final Color? titleColor, borderColor;
  final bool singleLine;
  final bool adaptiveHeading;
  final double horizontalPadding;
  final double topPadding;
  final double titleLift;
  final double bottomPadding;
  final bool animateTitle;

  Widget _gameHeading() => LayoutBuilder(
    builder: (context, box) {
      final objective = subtitle!;
      final caption = subtitleStyle!;
      var heading = headingType(
        titleSize,
        color: titleColor!,
      ).copyWith(height: 1.05);
      final scaler = MediaQuery.textScalerOf(context);
      TextPainter measure(String text, TextStyle style) => TextPainter(
        text: TextSpan(
          text: text,
          style: DefaultTextStyle.of(context).style.merge(style),
        ),
        textDirection: Directionality.of(context),
        textScaler: scaler,
        locale: Localizations.maybeLocaleOf(context),
      )..layout();

      var titleMetrics = measure(title, heading);
      final objectiveMetrics = measure(objective, caption);
      var spacing = 3.0;
      const inset = 8.0;
      final together =
          titleMetrics.width.ceil() +
              2 * inset +
              1 +
              objectiveMetrics.width.ceil() <=
          box.maxWidth;
      var layoutWidth = box.maxWidth;
      if (!together) {
        final larger = headingType(
          titleSize + 2,
          color: titleColor!,
        ).copyWith(height: 1.05);
        final metrics = measure(title, larger);
        final extra = metrics.height - titleMetrics.height;
        objectiveMetrics.layout(maxWidth: layoutWidth);
        if (metrics.width <= layoutWidth &&
            (extra <= titleLift ||
                metrics.height + spacing + objectiveMetrics.height <=
                    box.maxHeight)) {
          heading = larger;
          titleMetrics.dispose();
          titleMetrics = metrics;
          spacing += math.max(0.0, titleLift - extra);
        } else {
          metrics.dispose();
        }
        for (var step = 0; step < 10; step++) {
          objectiveMetrics.layout(maxWidth: layoutWidth);
          final titleHeight =
              titleMetrics.height *
              math.min(1.0, layoutWidth / titleMetrics.width);
          final height = titleHeight + spacing + objectiveMetrics.height;
          if (height * box.maxWidth <= box.maxHeight * layoutWidth) break;
          layoutWidth *= 1.08;
        }
      }
      titleMetrics.dispose();
      objectiveMetrics.dispose();
      final name = Semantics(
        header: true,
        child: Text(title, style: heading, maxLines: 1, softWrap: false),
      );
      final errand = Text(
        objective,
        style: caption,
        textAlign: TextAlign.center,
      );
      if (together) {
        return Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            name,
            Container(
              width: 1,
              height: caption.fontSize,
              margin: const EdgeInsets.symmetric(horizontal: inset),
              color: borderColor,
            ),
            errand,
          ],
        );
      }
      return Center(
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: SizedBox(
            width: layoutWidth,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              spacing: spacing,
              children: [
                FittedBox(fit: BoxFit.scaleDown, child: name),
                errand,
              ],
            ),
          ),
        ),
      );
    },
  );

  Widget _standardHeading() {
    Widget line(String text, TextStyle style) {
      final label = Text(
        text,
        textAlign: singleLine ? TextAlign.start : TextAlign.center,
        style: style,
        maxLines: singleLine ? 1 : null,
        softWrap: singleLine ? false : null,
      );
      return singleLine
          ? FittedBox(fit: BoxFit.scaleDown, child: label)
          : label;
    }

    final heading = line(
      title,
      headingType(
        titleSize,
        color: titleColor ?? const Color(0xFF412720),
      ).copyWith(height: 1),
    );
    Widget fitLine(Widget child, int flex) => singleLine && subtitle != null
        ? Flexible(flex: flex, child: child)
        : child;

    return Column(
      key: animateTitle ? ValueKey(title) : null,
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        fitLine(
          Semantics(
            header: true,
            child: leading == null
                ? heading
                : Row(
                    mainAxisSize: MainAxisSize.min,
                    spacing: 6,
                    children: [
                      leading!,
                      Flexible(child: heading),
                    ],
                  ),
          ),
          3,
        ),
        if (subtitle case final text?) ...[
          const SizedBox(height: 5),
          fitLine(
            line(
              text,
              subtitleStyle ??
                  labelType.copyWith(
                    color: const Color(0xFF6A4930),
                    letterSpacing: .1,
                  ),
            ),
            2,
          ),
        ],
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final content = adaptiveHeading ? _gameHeading() : _standardHeading();
    if (borderColor case final color?) {
      return Container(
        decoration: BoxDecoration(
          color: const Color(0xFFFFFFFF),
          border: Border.all(color: color),
          borderRadius: BorderRadius.circular(12),
        ),
        padding: const EdgeInsets.all(4),
        child: DecoratedBox(
          decoration: BoxDecoration(
            border: Border.all(color: color.withValues(alpha: .36), width: .75),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              horizontalPadding,
              topPadding - titleLift,
              horizontalPadding,
              bottomPadding,
            ),
            child: animateTitle && !MediaQuery.disableAnimationsOf(context)
                ? AnimatedSwitcher(
                    duration: const Duration(milliseconds: 160),
                    switchInCurve: const Interval(.42, 1),
                    switchOutCurve: const Interval(.42, 1),
                    child: content,
                  )
                : content,
          ),
        ),
      );
    }
    return CustomPaint(
      painter: const _PlaquePainter(),
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: horizontalPadding,
          vertical: 15,
        ),
        child: content,
      ),
    );
  }
}

void _dryInk(Canvas canvas, Path path, double weight, Color color) {
  final pen = Paint()..strokeCap = StrokeCap.round;
  for (final edge in path.computeMetrics()) {
    for (var d = 0.0; d < edge.length; d += 2) {
      final end = math.min(d + 2, edge.length);
      final a = edge.getTangentForOffset(d)!;
      final b = edge.getTangentForOffset(end)!;
      Offset point(Tangent t, double distance) =>
          t.position +
          Offset(-t.vector.dy, t.vector.dx) *
              (.29 * math.sin(distance * .37) + .19 * math.sin(distance * .83));
      final density = .53 + .22 * math.sin(d * .23) + .21 * math.cos(d * .61);
      pen
        ..color = color.withValues(alpha: density)
        ..strokeWidth = weight * (.68 + .43 * density);
      canvas.drawLine(point(a, d), point(b, end), pen);
    }
  }
}

class _PlaquePainter extends CustomPainter {
  const _PlaquePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final area = (Offset.zero & size).deflate(1.5);
    final path = Path()
      ..addRRect(RRect.fromRectAndRadius(area, const Radius.circular(8)));
    canvas.drawPath(path, Paint()..color = const Color(0xFFF5ECDC));
    _dryInk(canvas, path, 1.65, ink);
    canvas.drawRRect(
      RRect.fromRectAndRadius(area.deflate(5), const Radius.circular(5)),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = .65
        ..color = const Color(0xFFB2A798),
    );
  }

  @override
  bool shouldRepaint(_PlaquePainter oldDelegate) => false;
}

class StoryReadout extends StatelessWidget {
  const StoryReadout({
    required this.child,
    this.padding = const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
    this.background,
    super.key,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color? background;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: background ?? ChapterTheme.of(context).mist,
      border: Border.all(color: ChapterTheme.of(context).accent, width: .8),
      borderRadius: BorderRadius.circular(9),
    ),
    child: Padding(padding: padding, child: child),
  );
}

class BoardControlFace extends StatelessWidget {
  const BoardControlFace({
    required this.chapter,
    required this.child,
    super.key,
  });

  static const width = 30.0;
  final ChapterPainting chapter;
  final Widget child;

  @override
  Widget build(BuildContext context) => Container(
    width: width,
    height: BoardStyle.readoutHeight,
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(13),
      border: Border.all(color: chapter.accent, width: .85),
    ),
    padding: const EdgeInsets.all(1.5),
    child: ClipRRect(borderRadius: BorderRadius.circular(11), child: child),
  );
}

class BoardReadout extends StatelessWidget {
  const BoardReadout({
    required this.child,
    this.padding = const EdgeInsets.symmetric(horizontal: 9),
    this.urgent = false,
    this.readoutHeight = height,
    this.borderColor,
    super.key,
  });

  static const height = 32.0;
  static const paperColor = Color(0xFFFAF7EF);

  final double readoutHeight;
  final Color? borderColor;
  final bool urgent;
  final EdgeInsetsGeometry padding;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final content = SizedBox(
      height: readoutHeight,
      child: Padding(
        padding: padding,
        child: Center(widthFactor: 1, child: child),
      ),
    );
    if (borderColor case final color?) {
      return DecoratedBox(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(readoutHeight / 2),
          border: Border.all(color: urgent ? rust : color, width: .85),
        ),
        child: content,
      );
    }
    return DecoratedBox(
      decoration: BoxDecoration(
        color: paperColor,
        borderRadius: BorderRadius.circular(height / 2),
      ),
      child: DecoratedBox(
        position: DecorationPosition.foreground,
        decoration: BoxDecoration(
          image: DecorationImage(
            image: const AssetImage('assets/art/board-readout-ink.webp'),
            colorFilter: urgent
                ? const ColorFilter.mode(rust, BlendMode.srcIn)
                : null,
            scale: 2.5,
            fit: BoxFit.fill,
            centerSlice: const Rect.fromLTRB(15, 14, 33, 16),
          ),
        ),
        child: content,
      ),
    );
  }
}

class StoryEmblem extends StatelessWidget {
  const StoryEmblem({required this.child, this.diameter = 25, super.key});

  final Widget child;
  final double diameter;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: SizedBox.square(
      dimension: diameter,
      child: DecoratedBox(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: ChapterTheme.of(context).tint,
        ),
        child: Center(child: child),
      ),
    ),
  );
}

class StoryCards extends StatelessWidget {
  const StoryCards({
    this.help = false,
    this.selected = false,
    this.scale = 1,
    super.key,
  });

  final bool help;
  final bool selected;
  final double scale;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 36 * scale,
    height: 40 * scale,
    child: ChapterTheme.maybeOf(context) != null && !selected
        ? Center(
            child: PaintedIcon(
              help ? TrailArt.help : TrailArt.cards,
              size: 30 * scale,
            ),
          )
        : Image.asset(
            help ? 'assets/art/trail-help.webp' : 'assets/art/trail-cards.webp',
            color: selected ? const Color(0x55EDB956) : null,
            colorBlendMode: BlendMode.srcATop,
            filterQuality: FilterQuality.medium,
            excludeFromSemantics: true,
          ),
  );
}
