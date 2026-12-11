import '../../../../core/imports/common_imports.dart';
import '../../../../core/widgets/student_avatar.dart';

/// Circular avatar used on profile screens.
///
/// Delegates to [StudentAvatar] so the selected character is reactive
/// everywhere: the session selection wins live, [imagePath] (typically the
/// Firestore profile avatar) is the fallback, and a clean face icon shows
/// when no character has been chosen yet.
class ProfileAvatar extends StatelessWidget {
  const ProfileAvatar({super.key, this.imagePath = '', this.radius = 58});

  final String imagePath;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(4.w),
      decoration: BoxDecoration(
        color: AppColors.orange8,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: AppColors.orange8.withValues(alpha: 0.22),
            blurRadius: 20.r,
            offset: Offset(0, 10.h),
          ),
        ],
      ),
      child: StudentAvatar(size: radius * 2, fallbackPath: imagePath),
    );
  }
}
