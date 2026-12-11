import 'dart:ui';

import '../../../../core/imports/common_imports.dart';

/// Draws the dashed learning path that connects the homework stage nodes.
///
/// The painter receives the real node centres (in canvas coordinates) so the
/// line always threads through the numbered nodes, regardless of how many
/// homeworks a subject has.
class PathPainter extends CustomPainter {
  PathPainter({required this.centers, this.color = AppColors.orange5});

  final List<Offset> centers;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    if (centers.length < 2) return;

    final Path path = Path()..moveTo(centers.first.dx, centers.first.dy);
    for (int i = 1; i < centers.length; i++) {
      final Offset previous = centers[i - 1];
      final Offset current = centers[i];
      final double middleY = (previous.dy + current.dy) / 2;
      path.cubicTo(
        previous.dx,
        middleY,
        current.dx,
        middleY,
        current.dx,
        current.dy,
      );
    }

    // Soft light underlay so the dashed line stays readable on any background.
    final Paint underlay = Paint()
      ..color = AppColors.white.withValues(alpha: 0.85)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 13
      ..strokeCap = StrokeCap.round;
    canvas.drawPath(path, underlay);

    final Paint paint = Paint()
      ..color = color.withValues(alpha: 0.85)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6
      ..strokeCap = StrokeCap.round;

    _drawDashedPath(canvas, path, paint);
  }

  void _drawDashedPath(Canvas canvas, Path path, Paint paint) {
    final double dashWidth = 14.0.w;
    final double dashSpace = 10.0.h;

    for (final PathMetric metric in path.computeMetrics()) {
      double distance = 0.0;
      while (distance < metric.length) {
        canvas.drawPath(
          metric.extractPath(distance, distance + dashWidth),
          paint,
        );
        distance += dashWidth + dashSpace;
      }
    }
  }

  @override
  bool shouldRepaint(covariant PathPainter oldDelegate) {
    return oldDelegate.centers != centers || oldDelegate.color != color;
  }
}
