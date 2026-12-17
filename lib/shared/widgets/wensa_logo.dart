import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';

/// شعار ونسة: دائرة بحد ذهبي وفيها فقاعتا محادثة متداخلتان.
class WensaLogo extends StatelessWidget {
  const WensaLogo({super.key, this.size = 124});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'شعار ونسة',
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: const RadialGradient(
            center: Alignment(-0.3, -0.45),
            radius: 1.0,
            colors: [Color(0xFF2A2B40), AppColors.card, Color(0xFF10111C)],
            stops: [0.0, 0.6, 1.0],
          ),
          border: Border.all(color: AppColors.gold, width: 2),
          boxShadow: const [
            BoxShadow(color: Color(0x1FC9A34A), spreadRadius: 6),
            BoxShadow(color: Color(0x8C7139D8), blurRadius: 48),
          ],
        ),
        child: Center(
          child: CustomPaint(
            size: Size.square(size * 84 / 124),
            painter: _BubblesPainter(),
          ),
        ),
      ),
    );
  }
}

class _BubblesPainter extends CustomPainter {
  Path _bubble(RRect body, List<Offset> tail) {
    final tailPath = Path()..addPolygon(tail, true);
    return Path.combine(
        PathOperation.union, Path()..addRRect(body), tailPath);
  }

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 84);

    // الفقاعة البنفسجية
    final violet = _bubble(
      RRect.fromLTRBR(16, 14, 72, 52, const Radius.circular(14)),
      const [Offset(55, 51), Offset(55, 64), Offset(41, 51)],
    );
    canvas.drawPath(
      violet,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF9B6BF2), Color(0xFF5A25B8)],
        ).createShader(const Rect.fromLTWH(16, 14, 56, 50)),
    );

    // الفقاعة الذهبية
    canvas.save();
    canvas.translate(-2, -6);
    canvas.scale(0.92);
    final gold = _bubble(
      RRect.fromLTRBR(4, 36, 58, 72, const Radius.circular(14)),
      const [Offset(37, 71), Offset(23, 83), Offset(23, 71)],
    );
    canvas.drawPath(
      gold,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFF7E4A1), Color(0xFFC9A34A), Color(0xFF8F6B20)],
        ).createShader(const Rect.fromLTWH(4, 36, 54, 47)),
    );
    canvas.drawPath(
      gold,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5
        ..color = const Color(0xFF10111C),
    );
    canvas.restore();

    // النقاط الثلاث
    final dot = Paint()..color = const Color(0xFF10111C);
    for (final x in [26.0, 36.0, 46.0]) {
      canvas.drawCircle(Offset(x, 57), 3, dot);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
