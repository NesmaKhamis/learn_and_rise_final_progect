import '../../../../core/imports/common_imports.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';

class CategoryCard extends StatelessWidget {
  final String title;
  final String? subtitle;
  final String imagePath;
  final VoidCallback? onTap;
  final bool isDisabled;
  final Color activeColor;

  const CategoryCard({
    super.key,
    required this.title,
    this.subtitle,
    required this.imagePath,
    this.onTap,
    this.isDisabled = false,
    this.activeColor = AppColors.orange,
  });

  @override
  Widget build(BuildContext context) {
    final Color accent = isDisabled ? AppColors.gray7 : activeColor;
    final Color surface = Color.alphaBlend(
      accent.withValues(alpha: 0.10),
      ChildColors.cardWhite,
    );

    return Opacity(
      opacity: isDisabled ? 0.62 : 1,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: isDisabled ? null : onTap,
          borderRadius: BorderRadius.circular(AppSpacing.radiusLarge),
          child: Ink(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topRight,
                end: Alignment.bottomLeft,
                colors: <Color>[surface, ChildColors.cardWhite],
              ),
              borderRadius: BorderRadius.circular(AppSpacing.radiusLarge),
              border: Border.all(
                color: accent.withValues(alpha: 0.16),
                width: 1.2,
              ),
              boxShadow: [
                BoxShadow(
                  color: accent.withValues(alpha: 0.16),
                  blurRadius: 20,
                  offset: const Offset(0, 9),
                ),
              ],
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Expanded(child: Image.asset(imagePath, fit: BoxFit.contain)),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w900,
                      color: ChildColors.textDark,
                    ),
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      subtitle!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 11.sp,
                        fontWeight: FontWeight.w600,
                        color: ChildColors.textMuted,
                      ),
                    ),
                  ],
                  const SizedBox(height: 6),
                  Container(
                    width: 30,
                    height: 4,
                    decoration: BoxDecoration(
                      color: accent,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
