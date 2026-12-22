import 'package:flutter/widgets.dart';

import 'stroke.dart';

class TraceHalo extends StatelessWidget {
  const TraceHalo(this.path, this.board, this.pitch, {super.key});

  final List<int> path;
  final BoardSize board;
  final double pitch;

  @override
  Widget build(BuildContext context) {
    if (path.isEmpty || MediaQuery.disableAnimationsOf(context)) {
      return const SizedBox.shrink();
    }
    return IgnorePointer(
      child: Stack(
        children: [
          for (final (index, cell) in path.indexed)
            Positioned(
              key: ValueKey((index, cell)),
              left: board.columnOf(cell) * pitch,
              top: board.rowOf(cell) * pitch,
              width: pitch,
              height: pitch,
              child: TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: 1),
                duration: const Duration(milliseconds: 230),
                builder: (_, t, _) {
                  if (t == 1) return const SizedBox.shrink();
                  const glow = Color(0xFFFFFDF0);
                  final light = glow.withValues(alpha: .9 * (1 - t));
                  return Padding(
                    padding: EdgeInsets.all(
                      pitch * (.13 - .11 * Curves.easeOut.transform(t)),
                    ),
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: light, width: pitch * .025),
                        gradient: RadialGradient(
                          colors: [
                            light.withAlpha(0),
                            glow.withValues(alpha: .5 * (1 - t)),
                            light.withAlpha(0),
                          ],
                          stops: const [.65, .91, 1],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}
