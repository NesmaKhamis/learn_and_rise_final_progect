import '../imports/common_imports.dart';

class ScatteredDotsBackground extends StatelessWidget {
  final Widget child;

  const ScatteredDotsBackground({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: double.infinity,
      child: Stack(
        children: [
          Positioned(
              top: 80.h, left: 55.w, child: _dot(const Color(0xFFE9B47B), 12)),
          Positioned(
              top: 45.h, right: 45.w, child: _dot(const Color(0xFFA6C2EE), 12)),
          Positioned(
              top: 275.h, left: 20.w, child: _dot(const Color(0xFF90EBB6), 12)),
          Positioned(
              top: 175.h, right: 75.w, child: _square(const Color(0xFFF3A6C1))),
          Positioned(
              top: 250.h, left: 195.w, child: _square(const Color(0xFFFDE79A))),

          child,
        ],
      ),
    );
  }

  Widget _dot(Color color, double size) =>
      Container(
        width: size.r,
        height: size.r,
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      );

  Widget _square(Color color) =>
      Transform.rotate(
        angle: 0.5,
        child: Container(
          width: 12.r,
          height: 12.r,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(2.r),
          ),
        ),
      );
}