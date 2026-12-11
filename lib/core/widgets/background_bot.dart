import 'dart:math';
import '../imports/common_imports.dart';

class ScatteredDotsBackground extends StatefulWidget {
  final Widget child;

  const ScatteredDotsBackground({super.key, required this.child});

  @override
  State<ScatteredDotsBackground> createState() =>
      _ScatteredDotsBackgroundState();
}

class _ScatteredDotsBackgroundState extends State<ScatteredDotsBackground>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: double.infinity,
      child: Stack(
        children: [
          _animatedPositioned(
            80.h,
            55.w,
            null,
            null,
            _dot(const Color(0xFFE9B47B), 12),
            1.2,
          ),
          _animatedPositioned(
            45.h,
            null,
            45.w,
            null,
            _dot(const Color(0xFFA6C2EE), 12),
            1.5,
          ),
          _animatedPositioned(
            275.h,
            20.w,
            null,
            null,
            _dot(const Color(0xFF90EBB6), 12),
            0.8,
          ),
          _animatedPositioned(
            175.h,
            null,
            75.w,
            null,
            _square(const Color(0xFFF3A6C1)),
            1.3,
          ),
          _animatedPositioned(
            250.h,
            195.w,
            null,
            null,
            _square(const Color(0xFFFDE79A)),
            1.1,
          ),

          _animatedPositioned(
            150.h,
            30.w,
            null,
            null,
            _dot(const Color(0xFFFFD1A4), 10),
            1.7,
          ), // دائرة أورنج فاتح
          _animatedPositioned(
            350.h,
            null,
            40.w,
            null,
            _dot(const Color(0xFFC1D5F6), 14),
            0.9,
          ), // دائرة زرقاء كبيرة شوي
          _animatedPositioned(
            420.h,
            100.w,
            null,
            null,
            _square(const Color(0xFFA8E6CF)),
            1.4,
          ), // مربع أخضر
          _animatedPositioned(
            600.h,
            50.w,
            null,
            null,
            _dot(const Color(0xFFFFB7B2), 11),
            1.1,
          ), // دائرة وردية بالأسفل
          _animatedPositioned(
            550.h,
            null,
            60.w,
            null,
            _square(const Color(0xFFFFE1AF)),
            1.6,
          ), // مربع بيج ذهبي

          widget.child,
        ],
      ),
    );
  }

  Widget _animatedPositioned(
    double? top,
    double? left,
    double? right,
    double? bottom,
    Widget child,
    double offset,
  ) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        return Positioned(
          top: top != null
              ? top + (sin(_controller.value * 2 * pi) * 12 * offset)
              : null,
          left: left,
          right: right,
          bottom: bottom,
          child: child,
        );
      },
    );
  }

  Widget _dot(Color color, double size) => Container(
    width: size.r,
    height: size.r,
    decoration: BoxDecoration(
      color: color.withValues(alpha: 0.7),
      shape: BoxShape.circle,
    ),
  );

  Widget _square(Color color) => Transform.rotate(
    angle: 0.5,
    child: Container(
      width: 11.r,
      height: 11.r,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.7),
        borderRadius: BorderRadius.circular(3.r),
      ),
    ),
  );
}
