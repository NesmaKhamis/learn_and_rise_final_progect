import '../imports/common_imports.dart';
import '../routing/app_routes.dart';

class CustomAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final VoidCallback? onBackPressed;
  final List<Widget>? actions;

  const CustomAppBar({
    super.key,
    required this.title,
    this.onBackPressed,
    this.actions,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(20.w, 20.h, 20.w, 10.h),
      decoration: const BoxDecoration(color: Colors.transparent),
      child: Row(
        children: [
          if (actions != null) ...actions! else const Spacer(),
          Expanded(
            flex: 4,
            child: PrimaryText(
              title,
              textAlign: TextAlign.center,
              fontSize: 22.sp,
              fontWeight: FontWeight.w900,
              color: AppColors.black,
            ),
          ),
          GestureDetector(
            onTap: () {
              if (onBackPressed != null) {
                onBackPressed!();
              }
              else if (Navigator.of(context).canPop()) {
                Navigator.of(context).pop();
              }
              else {
                Navigator.pushNamedAndRemoveUntil(
                  context,
                  AppRoutes.homeShell,
                      (route) => false,
                );
              }
            },
            child: Container(
              height: 50.h,
              width: 50.w,
              decoration: BoxDecoration(
                color: AppColors.white,
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.archColor, width: 2.w),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 10.r,
                    offset: Offset(0, 4.h),
                  )
                ],
              ),
              child: Icon(
                Icons.arrow_forward_ios_rounded,
                color: AppColors.orange,
                size: 20.sp,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Size get preferredSize => Size.fromHeight(100.h);
}