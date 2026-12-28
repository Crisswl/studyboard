import 'package:material_ui/material_ui.dart';

import '../extensions/build_context_x.dart';

/// Original StudyBoard symbol: a 2×2 board with one lavender tile and one
/// checked tile, inside a rounded blue-to-violet square.
class StudyBoardMark extends StatelessWidget {
  const StudyBoardMark({super.key, this.size = 38});

  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: _StudyBoardMarkPainter()),
    );
  }
}

class _StudyBoardMarkPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width;
    final rect = Offset.zero & size;
    final outer = RRect.fromRectAndRadius(rect, Radius.circular(s * 0.28));
    final background = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFF4774F0), Color(0xFF3662E3), Color(0xFF6658DB)],
        stops: [0.0, 0.45, 1.0],
      ).createShader(rect);
    canvas.drawRRect(outer, background);

    final border = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = Colors.white.withValues(alpha: 0.18);
    canvas.drawRRect(outer, border);

    final pad = s * 0.21;
    final gap = s * 0.085;
    final tile = (s - pad * 2 - gap) / 2;
    final radius = Radius.circular(s * 0.085);

    RRect tileAt(double x, double y) =>
        RRect.fromRectAndRadius(Rect.fromLTWH(x, y, tile, tile), radius);

    final topLeft = Offset(pad, pad);
    final topRight = Offset(pad + tile + gap, pad);
    final bottomLeft = Offset(pad, pad + tile + gap);
    final bottomRight = Offset(pad + tile + gap, pad + tile + gap);

    canvas.drawRRect(
      tileAt(topLeft.dx, topLeft.dy),
      Paint()..color = Colors.white.withValues(alpha: 0.94),
    );
    canvas.drawRRect(
      tileAt(topRight.dx, topRight.dy),
      Paint()..color = const Color(0xFFCCBDFA),
    );
    canvas.drawRRect(
      tileAt(bottomLeft.dx, bottomLeft.dy),
      Paint()..color = Colors.white.withValues(alpha: 0.30),
    );
    canvas.drawRRect(
      tileAt(bottomRight.dx, bottomRight.dy),
      Paint()..color = Colors.white.withValues(alpha: 0.94),
    );

    // Check mark inside the bottom-right tile.
    final check = Paint()
      ..color = const Color(0xFF1D2E7A)
      ..style = PaintingStyle.stroke
      ..strokeWidth = s * 0.065
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final cx = bottomRight.dx + tile / 2;
    final cy = bottomRight.dy + tile / 2;
    final path = Path()
      ..moveTo(cx - tile * 0.20, cy + tile * 0.01)
      ..lineTo(cx - tile * 0.04, cy + tile * 0.17)
      ..lineTo(cx + tile * 0.22, cy - tile * 0.16);
    canvas.drawPath(path, check);
  }

  @override
  bool shouldRepaint(covariant _StudyBoardMarkPainter oldDelegate) => false;
}

/// StudyBoard wordmark. "Study" uses the main text color and "Board" uses the
/// lavender accent in dark mode (cobalt in light mode).
class StudyBoardWordmark extends StatelessWidget {
  const StudyBoardWordmark({super.key, this.fontSize = 20});

  final double fontSize;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Text.rich(
      TextSpan(
        children: [
          TextSpan(
            text: 'Study',
            style: TextStyle(color: c.text),
          ),
          TextSpan(
            text: 'Board',
            style: TextStyle(
              color: context.isDark ? c.accent : const Color(0xFF2F5BDB),
            ),
          ),
        ],
      ),
      maxLines: 1,
      overflow: TextOverflow.fade,
      softWrap: false,
      style: TextStyle(
        fontFamily: 'PlusJakartaSans',
        fontSize: fontSize,
        fontWeight: FontWeight.w800,
        letterSpacing: -0.5,
        height: 1.1,
      ),
    );
  }
}
