import '../../../../core/imports/common_imports.dart';

class MenuTile extends StatelessWidget {
  final String title;
  final IconData icon;
  final VoidCallback onTap;

  const MenuTile({
    super.key,
    required this.title,
    required this.icon, required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
      leading: Icon(
        icon,
        color: AppColors.orange,
        size: 30,
      ),
      title: PrimaryText(
        title,
        fontSize: 18.sp,
        fontWeight: FontWeight.bold,
        color: AppColors.black,

      ),
      trailing: Container(
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: AppColors.gray2, width: 1.5),
          color: AppColors.gray2.withValues(alpha: 0.1)
        ),
        child: const Icon(
          Icons.arrow_forward_ios_rounded,
          size: 14,
          color: AppColors.gray2,
        ),
      ),
      onTap:onTap,
    );
  }
}