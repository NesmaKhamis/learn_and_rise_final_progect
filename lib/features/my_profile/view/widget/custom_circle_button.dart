import '../../../../core/imports/common_imports.dart';

class CustomCircleButton extends StatelessWidget {
  final IconData icon;
  final bool isOutline;
  final VoidCallback onTap;

  const CustomCircleButton({
    super.key,
    required this.icon,
    required this.isOutline,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        width: 52.w,
        height: 52.w,
        decoration: BoxDecoration(
          color: AppColors.white,
          shape: BoxShape.circle,
          border: isOutline
              ? Border.all(color: AppColors.archColor1, width: 2)
              : null,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.08),
              blurRadius: 10.r,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Center(
          child: Icon(
            icon,
            color: isOutline ? AppColors.orange : AppColors.black,
            size: 24.sp,
          ),
        ),
      ),
    );
  }
}
