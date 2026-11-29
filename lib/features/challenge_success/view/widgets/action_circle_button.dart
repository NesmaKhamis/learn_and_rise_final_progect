import '../../../../core/imports/common_imports.dart';

class ActionCircleButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onTap;

  const ActionCircleButton({
    super.key,
    required this.icon,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(35.r),
      child: Container(
        height: 56.h,
        width: 85.w,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(35.r),
          border: Border.all(color: const Color(0xFF4D4D4D), width: 1.2.w),
        ),
        child: Icon(icon, size: 35.sp, color: const Color(0xFF1A1A1A)),
      ),
    );
  }
}
