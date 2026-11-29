import '../imports/common_imports.dart';

class SecondaryButton extends StatelessWidget {
  final String text;
  final IconData icon;

  const SecondaryButton({super.key, required this.text, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 80.h,
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(40.r),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          PrimaryText(
            text,
              color: AppColors.black,
              fontSize: 20.sp,
              fontWeight: FontWeight.bold,
          ),
          AppSizes.w10,
          Icon(icon, color: AppColors.black, size: 28.sp),
        ],
      ),
    );
  }
}