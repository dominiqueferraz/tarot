part of 'element_page.dart';

Widget _ironSection(
  BuildContext context,
  Artwork artwork,
  List<ElementTile> board,
  int cell,
  BoardSize size, {
  Key? key,
  double bend = 0,
  int lostLinks = 0,
  double remaining = 0,
}) {
  final tile = board[cell];
  final warp = tile == ElementTile.warpedIron ? 1.0 : bend;
  final mask = connectionMask(size, cell, (i) => board[i].isIron);
  final phase = 16 * (3 * warp).round();
  final sign = _ElementSign.forTile(context, tile, frame: .8);

  return CustomPaint(
    key: key,
    painter: ConnectedSprite(
      artwork.image(Art.connectedIron),
      (mask & ~lostLinks) + phase,
      previous: lostLinks == 0 ? null : mask + phase,
      remaining: remaining,
    ),
    foregroundPainter: sign,
  );
}
