import '../../../../core/imports/common_imports.dart';

class PathNode extends StatefulWidget {
  final String? label;
  final bool isLocked;
  final bool isCompleted;
  final Color color;
  final Color? ringColor;
  final bool isActive;

  const PathNode({
    super.key,
    this.label,
    this.isLocked = false,
    this.isCompleted = false,
    required this.color,
    this.ringColor,
    this.isActive = false,
  });

  @override
  State<PathNode> createState() => _PathNodeState();
}

class _PathNodeState extends State<PathNode>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);

    _animation = Tween<double>(
      begin: 1.0,
      end: 1.08,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ScaleTransition(
      scale: widget.isActive ? _animation : const AlwaysStoppedAnimation(1.0),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            width: 95.w,
            height: 95.h,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: widget.color,
              border: Border.all(
                color: widget.isActive
                    ? (widget.ringColor ?? AppColors.white)
                    : AppColors.white.withValues(alpha: 0.65),
                width: 8.w,
              ),
              boxShadow: [
                if (widget.isActive)
                  BoxShadow(
                    color: widget.color.withValues(alpha: 0.30),
                    blurRadius: 15.r,
                    spreadRadius: 2.r,
                  ),
              ],
            ),
            child: Center(
              child: widget.isLocked
                  ? const Icon(
                      Icons.lock_rounded,
                      color: AppColors.white,
                      size: 40,
                    )
                  : PrimaryText(
                      widget.label ?? '',
                      color: AppColors.white,
                      fontSize: 34.sp,
                      fontWeight: FontWeight.bold,
                    ),
            ),
          ),
          if (widget.isCompleted)
            Positioned(
              top: -2,
              right: -2,
              child: Container(
                padding: const EdgeInsets.all(2),
                decoration: const BoxDecoration(
                  color: AppColors.white,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.check_circle_rounded,
                  color: AppColors.green5,
                  size: 26.sp,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
