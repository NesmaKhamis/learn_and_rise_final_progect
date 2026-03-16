import '../../../../core/imports/common_imports.dart';

class PathNode extends StatelessWidget {
  final String? label;
  final bool isLocked;
  final Color color;
  final Color? ringColor;
  final bool isActive;

  const PathNode({
    super.key,
    this.label,
    this.isLocked = false,
    required this.color,
    this.ringColor,
    this.isActive = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 95.w,
      height: 95.h,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color,
        border: Border.all(
          color: isActive ? (ringColor ?? AppColors.white) : AppColors.white.withValues(alpha: 0.6),
          width: 8.w,
        ),
        boxShadow: [
          if (isActive)
            BoxShadow(
              color: color.withValues(alpha: 0.3),
              blurRadius: 15.r,
              spreadRadius: 2.r,
            ),
        ],
      ),
      child: Center(
        child: isLocked
            ? const Icon(Icons.lock_rounded, color: AppColors.white, size: 40)
            : PrimaryText(
          label ?? '',
          color: AppColors.white,
          fontSize: 34.sp,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}