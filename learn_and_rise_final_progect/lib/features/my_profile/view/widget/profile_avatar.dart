import '../../../../core/imports/common_imports.dart';

class ProfileAvatar extends StatelessWidget {
  const ProfileAvatar({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(3.w),
      decoration:  BoxDecoration(
        color: AppColors.orange8,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: AppColors.black.withValues(alpha: 0.08),
            blurRadius: 20.r,
            offset: Offset(0, 10.h),
            spreadRadius: 0,
          ),
        ],
      ),
      child: CircleAvatar(
        radius: 65.r,
        backgroundColor: AppColors.white,
        backgroundImage:  AssetImage(AppImagesConstants.profileImage),
      ),
    );
  }
}
