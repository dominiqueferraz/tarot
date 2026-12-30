part of 'element_page.dart';

class _PhosphorusGlow extends CustomPainter {
  const _PhosphorusGlow(this.tile);
  final ElementTile tile;

  @override
  void paint(Canvas canvas, Size size) {
    final side = size.shortestSide;
    final intensity = (4 - tile.hits) / 3;
    final center = Offset(.5, .48) * side;
    final radius = side * (.16 + .30 * intensity);
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(-.40);
    canvas.scale(1, .56 + .16 * intensity);
    canvas.drawCircle(
      Offset.zero,
      radius,
      Paint()
        ..shader = ui.Gradient.radial(
          Offset.zero,
          radius,
          [
            const Color(0xfffffce0).withValues(alpha: .25 + .49 * intensity),
            const Color(0xffffbd46).withValues(alpha: .10 + .50 * intensity),
            const Color(0x00ffae29),
          ],
          const [0, .44, 1],
        ),
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_PhosphorusGlow old) => old.tile != tile;
}
