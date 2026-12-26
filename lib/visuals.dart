import 'package:material_ui/material_ui.dart';

import 'artwork.dart';
import 'design_tokens.dart';
import 'fool/chapter_painting.dart';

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

final tooltipType = bodyType.copyWith(fontSize: 16, height: 1.35);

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

  static const height = 62.0;
  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final chapter = ChapterTheme.of(context);
    return FilledButton(
      onPressed: onPressed,
      style: FilledButton.styleFrom(
        padding: const EdgeInsets.all(5),
        backgroundColor: chapter.ink,
        foregroundColor: Colors.white,
        disabledBackgroundColor: chapter.mist,
        disabledForegroundColor: chapter.ink.withValues(alpha: .68),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: chapter.accent),
        ),
        textStyle: buttonType(context, 26),
      ),
      child: Container(
        height: height - 10,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(11),
          border: Border.all(
            color: onPressed == null
                ? chapter.accent.withValues(alpha: .35)
                : chapter.tint.withValues(alpha: .65),
            width: .8,
          ),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        child: FittedBox(fit: BoxFit.scaleDown, child: Text(label)),
      ),
    );
  }
}
