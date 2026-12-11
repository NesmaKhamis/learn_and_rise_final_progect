import 'package:learn_and_rise_final_progect/core/imports/common_imports.dart';
import 'package:learn_and_rise_final_progect/core/theme/app_colors.dart';
import 'package:learn_and_rise_final_progect/core/theme/app_spacing.dart';

/// Large, friendly role card used on the user selection screen.
class UserCard extends StatelessWidget {
  const UserCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.iconAsset,
    required this.arrowColor,
    required this.borderColor,
    required this.backgroundColor,
    this.onTap,
  });

  final String title;
  final String subtitle;
  final String iconAsset;
  final Color arrowColor;
  final Color borderColor;
  final Color backgroundColor;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      constraints: const BoxConstraints(minHeight: 176),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: <Color>[backgroundColor, ChildColors.cardWhite],
        ),
        borderRadius: BorderRadius.circular(AppSpacing.radiusLarge),
        border: Border.all(
          color: borderColor.withValues(alpha: 0.45),
          width: 1.5,
        ),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: borderColor.withValues(alpha: 0.18),
            blurRadius: 22,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLarge),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppSpacing.radiusLarge),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.cardSpacing),
            child: Row(
              children: <Widget>[
                Container(
                  width: 104,
                  height: 104,
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: arrowColor.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Image.asset(
                    iconAsset,
                    fit: BoxFit.contain,
                    errorBuilder: (context, error, stackTrace) {
                      return Icon(
                        Icons.person_rounded,
                        size: 56,
                        color: arrowColor,
                      );
                    },
                  ),
                ),
                const SizedBox(width: AppSpacing.elementSpacing),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        title,
                        style: TextStyle(
                          fontSize: 23.sp,
                          fontWeight: FontWeight.w800,
                          color: ChildColors.textDark,
                          height: 1.2,
                        ),
                      ),
                      const SizedBox(height: 7),
                      Text(
                        subtitle,
                        style: TextStyle(
                          fontSize: 13.sp,
                          fontWeight: FontWeight.w500,
                          color: ChildColors.textMuted,
                          height: 1.45,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.elementSpacing),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          Text(
                            'ابدأ الآن',
                            style: TextStyle(
                              fontSize: 12.sp,
                              fontWeight: FontWeight.w800,
                              color: arrowColor,
                            ),
                          ),
                          const SizedBox(width: 4),
                          AppArrowIcon(
                            direction: AppArrowDirection.forward,
                            size: AppArrowSizes.sm,
                            color: arrowColor,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: arrowColor,
                    shape: BoxShape.circle,
                    boxShadow: <BoxShadow>[
                      BoxShadow(
                        color: arrowColor.withValues(alpha: 0.3),
                        blurRadius: 12,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),
                  child: const AppArrowIcon(
                    direction: AppArrowDirection.forward,
                    color: Colors.white,
                    size: AppArrowSizes.lg,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
