import '../../../../core/imports/common_imports.dart';
import '../../../../core/theme/app_spacing.dart';

/// A single elevated row inside the profile menu.
///
/// The tile keeps a fixed height so every option lines up perfectly, uses a
/// colourful icon badge for personality, and a soft shadow instead of a hard
/// border so the list feels light and friendly.
class MenuTile extends StatelessWidget {
  final String title;
  final IconData icon;
  final VoidCallback onTap;
  final Color accentColor;

  const MenuTile({
    super.key,
    required this.title,
    required this.icon,
    required this.onTap,
    this.accentColor = AppColors.orange8,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMedium),
        child: Container(
          height: 62,
          padding: EdgeInsets.symmetric(horizontal: 14.w),
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(AppSpacing.radiusMedium),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFFB08968).withValues(alpha: 0.12),
                blurRadius: 18,
                offset: const Offset(0, 7),
              ),
            ],
          ),
          child: Row(
            children: [
              // Colourful rounded icon badge.
              Container(
                width: 38.w,
                height: 38.w,
                decoration: BoxDecoration(
                  color: accentColor.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(AppSpacing.radiusSmall),
                ),
                child: Center(
                  child: Icon(icon, color: accentColor, size: 21.sp),
                ),
              ),
              SizedBox(width: AppSpacing.elementSpacing.w),
              Expanded(
                child: PrimaryText(
                  title,
                  fontSize: 15.sp,
                  fontWeight: FontWeight.w800,
                  color: AppColors.gray3,
                ),
              ),
              // Trailing arrow follows the active reading direction.
              AppArrowIcon(
                direction: AppArrowDirection.forward,
                size: AppArrowSizes.sm.sp,
                color: AppColors.gray5,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
