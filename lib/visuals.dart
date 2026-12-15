import 'package:material_ui/material_ui.dart';

import 'artwork.dart';
import 'chapter_icon.dart';
import 'design_tokens.dart';

export 'design_tokens.dart';

const appSerif = 'Baskerville';
const serifFallbacks = ['Noto Serif', 'serif'];

TextStyle displayType(double size) => TextStyle(
  fontFamily: appSerif,
  fontFamilyFallback: serifFallbacks,
  color: ink,
  fontSize: size,
  fontWeight: FontWeight.w700,
  height: .94,
  letterSpacing: -.032 * size,
);

const labelType = TextStyle(
  fontFamily: appSerif,
  fontFamilyFallback: serifFallbacks,
  color: ink,
  fontSize: 13,
  fontWeight: FontWeight.w600,
  letterSpacing: .45,
);

TextStyle headingType(double size, {Color color = ink}) =>
    displayType(size).copyWith(color: color, height: 1.12);

final bodyType = labelType.copyWith(
  fontSize: 15,
  height: 1.32,
  letterSpacing: .15,
);

TextStyle controlType(double size, {Color color = ink}) => labelType.copyWith(
  color: color,
  fontSize: size,
  height: 1.06,
  fontWeight: FontWeight.w700,
  letterSpacing: .08,
);

TextStyle buttonType(BuildContext context, double size) =>
    Theme.of(context).textTheme.labelLarge!.merge(controlType(size));

TextStyle boardValueType(double size, {Color color = ink}) => controlType(
  size,
  color: color,
).copyWith(fontFeatures: const [FontFeature.tabularFigures()]);

class PaperSurface extends StatelessWidget {
  const PaperSurface({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: paper,
        image: DecorationImage(
          image: AssetImage(AppAssets.paper),
          fit: BoxFit.cover,
          opacity: .075,
        ),
      ),
      child: child,
    );
  }
}

class PlayAction extends StatelessWidget {
  const PlayAction({required this.label, required this.onPressed, super.key});

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => FilledButton(
    onPressed: onPressed,
    style: FilledButton.styleFrom(
      minimumSize: const Size(0, 56),
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
      shape: const RoundedRectangleBorder(),
      textStyle: buttonType(context, 18),
      backgroundColor: ink,
      foregroundColor: paper,
    ),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Flexible(child: Text(label)),
        PaintedIcon(onPressed == null ? TrailArt.lock : TrailArt.forward),
      ],
    ),
  );
}
