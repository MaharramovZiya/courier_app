import 'package:flutter/material.dart';

/// Crisp zero-asset isometric 3D parcel box painted with [CustomPainter].
class ParcelIllustration extends StatelessWidget {
  const ParcelIllustration({super.key, required this.color, this.size = 56});

  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _IsometricParcelPainter(baseColor: color, isDark: isDark),
      ),
    );
  }
}

class _IsometricParcelPainter extends CustomPainter {
  const _IsometricParcelPainter({
    required this.baseColor,
    required this.isDark,
  });

  final Color baseColor;
  final bool isDark;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final hsl = HSLColor.fromColor(baseColor);
    final topColor = hsl
        .withLightness(
          (hsl.lightness + (isDark ? 0.14 : 0.16)).clamp(0.25, 0.85),
        )
        .toColor();
    final leftColor = hsl
        .withLightness(
          (hsl.lightness + (isDark ? 0.02 : 0.04)).clamp(0.20, 0.78),
        )
        .toColor();
    final rightColor = hsl
        .withLightness((hsl.lightness - 0.10).clamp(0.15, 0.68))
        .toColor();
    final tapeColor = isDark
        ? const Color(0xFF141722).withValues(alpha: 0.72)
        : const Color(0xFF1E2230).withValues(alpha: 0.75);

    // Subtle ground shadow
    final shadowPaint = Paint()
      ..color = Colors.black.withValues(alpha: isDark ? 0.28 : 0.10)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(w * 0.50, h * 0.88),
        width: w * 0.66,
        height: h * 0.14,
      ),
      shadowPaint,
    );

    // Isometric cube vertices
    final top = Offset(w * 0.50, h * 0.10);
    final rightTop = Offset(w * 0.86, h * 0.28);
    final center = Offset(w * 0.50, h * 0.46);
    final leftTop = Offset(w * 0.14, h * 0.28);
    final leftBottom = Offset(w * 0.14, h * 0.68);
    final bottom = Offset(w * 0.50, h * 0.86);
    final rightBottom = Offset(w * 0.86, h * 0.68);

    // Top face
    final topPath = Path()
      ..moveTo(top.dx, top.dy)
      ..lineTo(rightTop.dx, rightTop.dy)
      ..lineTo(center.dx, center.dy)
      ..lineTo(leftTop.dx, leftTop.dy)
      ..close();
    canvas.drawPath(topPath, Paint()..color = topColor);

    // Left face
    final leftPath = Path()
      ..moveTo(leftTop.dx, leftTop.dy)
      ..lineTo(center.dx, center.dy)
      ..lineTo(bottom.dx, bottom.dy)
      ..lineTo(leftBottom.dx, leftBottom.dy)
      ..close();
    canvas.drawPath(leftPath, Paint()..color = leftColor);

    // Right face
    final rightPath = Path()
      ..moveTo(center.dx, center.dy)
      ..lineTo(rightTop.dx, rightTop.dy)
      ..lineTo(rightBottom.dx, rightBottom.dy)
      ..lineTo(bottom.dx, bottom.dy)
      ..close();
    canvas.drawPath(rightPath, Paint()..color = rightColor);

    // Packing tape across top face (from upper-left edge to lower-right edge)
    final tapeTopPath = Path()
      ..moveTo(w * 0.28, h * 0.21)
      ..lineTo(w * 0.37, h * 0.165)
      ..lineTo(w * 0.73, h * 0.345)
      ..lineTo(w * 0.64, h * 0.39)
      ..close();
    canvas.drawPath(tapeTopPath, Paint()..color = tapeColor);

    // Packing tape fold down right face
    final tapeRightPath = Path()
      ..moveTo(w * 0.64, h * 0.39)
      ..lineTo(w * 0.73, h * 0.345)
      ..lineTo(w * 0.73, h * 0.50)
      ..lineTo(w * 0.64, h * 0.545)
      ..close();
    canvas.drawPath(tapeRightPath, Paint()..color = tapeColor);

    // Small crisp white shipping label on left face
    final labelPath = Path()
      ..moveTo(w * 0.21, h * 0.51)
      ..lineTo(w * 0.37, h * 0.59)
      ..lineTo(w * 0.37, h * 0.69)
      ..lineTo(w * 0.21, h * 0.61)
      ..close();
    canvas.drawPath(
      labelPath,
      Paint()..color = Colors.white.withValues(alpha: isDark ? 0.65 : 0.82),
    );

    // Subtle crisp edge highlight
    final edgePaint = Paint()
      ..color = Colors.white.withValues(alpha: isDark ? 0.14 : 0.35)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;
    canvas.drawLine(leftTop, center, edgePaint);
    canvas.drawLine(rightTop, center, edgePaint);
    canvas.drawLine(center, bottom, edgePaint);
  }

  @override
  bool shouldRepaint(covariant _IsometricParcelPainter oldDelegate) {
    return oldDelegate.baseColor != baseColor || oldDelegate.isDark != isDark;
  }
}
