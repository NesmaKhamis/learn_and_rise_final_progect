import 'dart:math';
import '../../../../core/imports/common_imports.dart';

Widget buildDecorations() {
  return Stack(
    children: [
      Positioned(
        top: 10.h,
        left: 60.w,
        child: const _AnimatedDecoration(
          isFloating: true,
          child: Icon(Icons.cloud_rounded, size: 75, color: AppColors.yellow2),
        ),
      ),

      Positioned(
        bottom: 40.h,
        left: 30.w,
        child: Transform.rotate(
          angle: -0.2,
          child: const _AnimatedDecoration(
            isFloating: true,
            child: Icon(Icons.extension_rounded, size: 55, color: AppColors.yellow2),
          ),
        ),
      ),

      Positioned(
        top: 100,
        right: 30,
        child: _AnimatedDecoration(
          isFloating: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              const Icon(Icons.star_rounded, color: AppColors.yellow2, size: 55),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.star_rounded, color: AppColors.yellow2, size: 24),
                  AppSizes.w5,
                  const Icon(Icons.star_rounded, color: AppColors.yellow2, size: 28),
                ],
              ),
            ],
          ),
        ),
      ),
    ],
  );
}

class _AnimatedDecoration extends StatefulWidget {
  final Widget child;
  final bool isFloating;

  const _AnimatedDecoration({required this.child, required this.isFloating});

  @override
  State<_AnimatedDecoration> createState() => _AnimatedDecorationState();
}

class _AnimatedDecorationState extends State<_AnimatedDecoration> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: Duration(seconds: widget.isFloating ? 3 : 2),
    )..repeat(reverse: true);

    _animation = Tween<double>(begin: -1.0, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        if (widget.isFloating) {
          return Transform.translate(
            offset: Offset(_animation.value * 15, 0),
            child: child,
          );
        } else {
          return Transform.scale(
            scale: 1.0 + (_animation.value.abs() * 0.15),
            child: child,
          );
        }
      },
      child: widget.child,
    );
  }
}