import 'dart:math' as math;
import 'dart:ui' show Tangent;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'artwork.dart';
import 'l10n/generated/app_localizations.dart';
import 'visuals.dart';

enum StoryLandscape {
  titleScreen('title-world'),
  journey('fool-campaign');

  const StoryLandscape(this.asset);

  final String asset;
}

class IllustratedWorld extends StatelessWidget {
  const IllustratedWorld({
    required this.landscape,
    required this.child,
    this.alignment = Alignment.topCenter,
    this.horizonInViewport,
    this.horizonAnimation,
    super.key,
  });

  final StoryLandscape landscape;
  final Widget child;
  final Alignment alignment;

  final double Function(Size)? horizonInViewport;
  final Listenable? horizonAnimation;

  @override
  Widget build(BuildContext context) {
    final location = 'assets/art/${landscape.asset}.webp';
    final horizon = horizonInViewport;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: horizon == null
          ? DecoratedBox(
              decoration: BoxDecoration(
                color: const Color(0xFF66988C),
                image: DecorationImage(
                  image: AssetImage(location),
                  fit: BoxFit.cover,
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
  const FoolSprite({required this.width, super.key});

  final double width;

  @override
  Widget build(BuildContext context) => CustomPaint(
    painter: const PathFootingPainter(Art.fool),
    child: Image.asset(
      Art.fool.path,
      width: width,
      height: width / Art.fool.rasterSize.aspectRatio,
      fit: BoxFit.contain,
      filterQuality: FilterQuality.medium,
      excludeFromSemantics: true,
    ),
  );
}

enum TrailArt {
  currentSeal('seal-current'),
  openSeal('seal-open'),
  lockedSeal('seal-locked'),
  home('home'),
  cards('cards'),
  help('help'),
  life('life'),
  spentLife('spent-life'),
  lock('lock'),
  star('star'),
  emptyStar('empty-star');

  const TrailArt(this.file);
  final String file;
  String get path => 'assets/art/trail-$file.webp';
}

class PaintedIcon extends StatelessWidget {
  const PaintedIcon(
    this.art, {
    required this.size,
    this.fit = BoxFit.contain,
    super.key,
  });

  final TrailArt art;
  final double size;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) => Image.asset(
    art.path,
    width: size,
    height: size,
    fit: fit,
    filterQuality: FilterQuality.medium,
    excludeFromSemantics: true,
  );
}

class ResultStars extends StatelessWidget {
  const ResultStars(this.stars, {this.followedByFragment = false, super.key});
  final bool followedByFragment;
  final int stars;

  @override
  Widget build(BuildContext context) => Semantics(
    label: AppLocalizations.of(context)!.starRating(stars),
    excludeSemantics: true,
    child: Padding(
      padding: EdgeInsets.only(
        top: followedByFragment ? 13 : 10,
        bottom: followedByFragment ? 7 : 10,
      ),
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
  );
}

class StagePin extends StatelessWidget {
  const StagePin({
    required this.number,
    this.label,
    this.diameter = CampaignStyle.medallion,
    this.locked = false,
    this.current = false,
    this.onPath = false,
    super.key,
  });

  final String number;
  final String? label;
  final double diameter;
  final bool locked;
  final bool current;
  final bool onPath;

  @override
  Widget build(BuildContext context) {
    const outline = Color(0xFF4C3528);
    final face = Padding(
      padding: EdgeInsets.symmetric(horizontal: diameter * .22, vertical: 5),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Flexible(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                number,
                semanticsLabel: label,
                maxLines: 1,
                softWrap: false,
                style:
                    displayType(
                      diameter *
                          CampaignStyle.phaseNumberSize /
                          CampaignStyle.medallion,
                    ).copyWith(
                      color: current ? paper : outline,
                      fontWeight: FontWeight.w700,
                    ),
              ),
            ),
          ),
          if (locked)
            onPath
                ? const Icon(Icons.lock_rounded, size: 14, color: outline)
                : const PaintedIcon(TrailArt.lock, size: 14),
        ],
      ),
    );
    return SizedBox(
      width: diameter * CampaignStyle.medallionAspectRatio,
      height: diameter,
      child: onPath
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
                PaintedIcon(
                  current
                      ? TrailArt.currentSeal
                      : locked
                      ? TrailArt.lockedSeal
                      : TrailArt.openSeal,
                  size: diameter,
                  fit: BoxFit.fill,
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
    this.singleLine = false,
    this.horizontalPadding = 15,
    super.key,
  });

  final String title;
  final String? subtitle;
  final TextStyle? subtitleStyle;
  final Widget? leading;
  final double titleSize;
  final bool singleLine;
  final double horizontalPadding;

  @override
  Widget build(BuildContext context) {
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
      displayType(titleSize).copyWith(
        color: const Color(0xFF412720),
        fontWeight: FontWeight.w700,
        height: 1,
      ),
    );
    final content = Column(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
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
        if (subtitle case final text?) ...[
          const SizedBox(height: 5),
          line(
            text,
            subtitleStyle ??
                labelType.copyWith(
                  color: const Color(0xFF6A4930),
                  letterSpacing: .1,
                ),
          ),
        ],
      ],
    );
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

class StoryPaper extends StatelessWidget {
  const StoryPaper({required this.child, this.padding, super.key});

  final Widget child;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: const BoxDecoration(
      image: DecorationImage(
        image: AssetImage('assets/art/board-tray.webp'),
        scale: 2,
        fit: BoxFit.fill,
        centerSlice: Rect.fromLTRB(16, 16, 356, 474),
      ),
    ),
    child: Padding(padding: padding ?? EdgeInsets.zero, child: child),
  );
}

class StoryReadout extends StatelessWidget {
  const StoryReadout({
    required this.child,
    this.padding = const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
    super.key,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: const Color(0xFFF3F0E5),
      border: Border.all(color: rule, width: .8),
      borderRadius: BorderRadius.circular(9),
    ),
    child: Padding(padding: padding, child: child),
  );
}

class BoardReadout extends StatelessWidget {
  const BoardReadout({
    required this.child,
    this.padding = const EdgeInsets.symmetric(horizontal: 9),
    this.urgent = false,
    this.readoutHeight = height,
    super.key,
  });

  static const height = 32.0;
  static const paperColor = Color(0xFFFAF7EF);

  final double readoutHeight;
  final bool urgent;
  final EdgeInsetsGeometry padding;
  final Widget child;

  @override
  Widget build(BuildContext context) => DecoratedBox(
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
      child: SizedBox(
        height: readoutHeight,
        child: Padding(
          padding: padding,
          child: Center(widthFactor: 1, child: child),
        ),
      ),
    ),
  );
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
        decoration: const BoxDecoration(
          shape: BoxShape.circle,
          color: Color(0xFFDBCA9F),
        ),
        child: Center(child: child),
      ),
    ),
  );
}

class StoryEdgeControl extends StatelessWidget {
  const StoryEdgeControl({
    required this.leading,
    required this.bleed,
    required this.child,
    this.padding,
    this.paperPanel = false,
    super.key,
  });

  final bool leading;
  final bool paperPanel;
  final double bleed;
  final Widget child;
  final EdgeInsetsGeometry? padding;

  static double insetOf(BuildContext context, {required bool leading}) {
    final safe = MediaQuery.paddingOf(context);
    final onLeft = leading == (Directionality.of(context) == TextDirection.ltr);
    return (onLeft ? safe.left : safe.right).clamp(7.0, double.infinity);
  }

  @override
  Widget build(BuildContext context) {
    const edge = Radius.circular(15);
    final innerStart = leading ? Radius.zero : edge;
    final innerEnd = leading ? edge : Radius.zero;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        PositionedDirectional(
          start: leading ? -bleed : 0,
          end: leading ? 0 : -bleed,
          top: 0,
          bottom: 0,
          child: IgnorePointer(
            key: const Key('header-edge-fill'),
            child: paperPanel
                ? const CustomPaint(painter: _PlaquePainter())
                : DecoratedBox(
                    decoration: BoxDecoration(
                      color: const Color(0xFF274B43),
                      borderRadius: BorderRadiusDirectional.only(
                        topStart: innerStart,
                        bottomStart: innerStart,
                        topEnd: innerEnd,
                        bottomEnd: innerEnd,
                      ),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x4D28362C),
                          offset: Offset(0, 3),
                          blurRadius: 4,
                        ),
                      ],
                    ),
                  ),
          ),
        ),
        Padding(
          padding:
              padding ??
              EdgeInsetsDirectional.fromSTEB(
                leading ? 1 : 5,
                3,
                leading ? 5 : 1,
                3,
              ),
          child: child,
        ),
      ],
    );
  }
}

class TrailButton extends StatelessWidget {
  const TrailButton({
    required this.tooltip,
    required this.onPressed,
    required this.icon,
    this.diameter,
    super.key,
  });

  final String tooltip;
  final VoidCallback? onPressed;
  final Widget icon;
  final double? diameter;

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: tooltip,
    onPressed: onPressed,
    style: IconButton.styleFrom(
      fixedSize: Size.square(
        diameter == null ? kMinInteractiveDimension : diameter! + 6,
      ),
      padding: EdgeInsets.zero,
      foregroundColor: const Color(0xFF493024),
    ),
    icon: SizedBox.square(
      dimension: diameter ?? 38,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: const Color(0xFFE6B765),
          shape: BoxShape.circle,
          border: Border.all(color: const Color(0xFF68492C), width: 1.5),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF8C5C38),
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Center(child: icon),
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
    child: Image.asset(
      (help ? TrailArt.help : TrailArt.cards).path,
      color: selected ? const Color(0x55EDB956) : null,
      colorBlendMode: BlendMode.srcATop,
      filterQuality: FilterQuality.medium,
      excludeFromSemantics: true,
    ),
  );
}
