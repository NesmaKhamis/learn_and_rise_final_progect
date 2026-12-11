import '../../../../core/imports/common_imports.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';

class StatCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final bool isMedal;
  final Color accentColor;

  const StatCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.isMedal,
    this.accentColor = ChildColors.sunnyYellow,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: 150),
      padding: const EdgeInsets.symmetric(
        vertical: AppSpacing.cardSpacing,
        horizontal: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: ChildColors.cardWhite,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLarge),
        border: Border.all(
          color: accentColor.withValues(alpha: 0.16),
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: accentColor.withValues(alpha: 0.12),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _buildLeadingIcon(),
          const SizedBox(height: AppSpacing.xs),
          Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 20.sp,
              fontWeight: FontWeight.w900,
              color: ChildColors.textDark,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            subtitle,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 11.sp,
              fontWeight: FontWeight.w600,
              color: ChildColors.textMuted,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLeadingIcon() {
    if (isMedal) {
      return Image.asset(
        AppImagesConstants.medal,
        width: 58.w,
        height: 58.w,
        fit: BoxFit.contain,
      );
    }

    return Container(
      width: 52.w,
      height: 52.w,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: [accentColor, accentColor.withValues(alpha: 0.72)],
        ),
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: accentColor.withValues(alpha: 0.30),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Center(
        child: Icon(
          Icons.star_rounded,
          color: ChildColors.cardWhite,
          size: 30.sp,
        ),
      ),
    );
  }
}
