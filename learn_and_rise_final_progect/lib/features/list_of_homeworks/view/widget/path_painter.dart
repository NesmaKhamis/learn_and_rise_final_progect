import 'dart:ui';

import '../../../../core/imports/common_imports.dart';

class PathPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.orange5.withValues(alpha: 0.9)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6
      ..strokeCap = StrokeCap.round;

    final path = Path();
    path.moveTo(size.width * 0.65, size.height * 0.88);
    path.quadraticBezierTo(size.width * 0.25, size.height * 0.85, size.width * 0.45, size.height * 0.72);
    path.quadraticBezierTo(size.width * 0.95, size.height * 0.62, size.width * 0.78, size.height * 0.52);
    path.quadraticBezierTo(size.width * 0.15, size.height * 0.42, size.width * 0.32, size.height * 0.32);
    path.quadraticBezierTo(size.width * 0.65, size.height * 0.22, size.width * 0.42, size.height * 0.12);

    _drawDashedPath(canvas, path, paint);
  }

  void _drawDashedPath(Canvas canvas, Path path, Paint paint) {
     double dashWidth = 14.0.w;
     double dashSpace = 10.0.h;
    double distance = 0.0;

    for (final PathMetric metric in path.computeMetrics()) {
      while (distance < metric.length) {
        canvas.drawPath(
          metric.extractPath(distance, distance + dashWidth),
          paint,
        );
        distance += dashWidth + dashSpace;
      }
      distance = 0.0;
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}