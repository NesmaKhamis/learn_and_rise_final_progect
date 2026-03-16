import '../../../../core/imports/common_imports.dart';

class SubjectCard extends StatelessWidget {
  final String title;
  final String imagePath;
  final Color shadowColor;
  final VoidCallback onTap;
  const SubjectCard(this.onTap, {
    super.key,
    required this.title,
    required this.imagePath,
    required this.shadowColor,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap:onTap ,
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(38.r),
          boxShadow: [
            BoxShadow(
              color: shadowColor.withValues(alpha: 0.35),
              blurRadius: 20.r,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              flex: 7,
              child: Image.asset(
                imagePath,
                fit: BoxFit.cover,
              ),
            ),
            Expanded(
              flex: 2,
              child: PrimaryText(
                title,
                textAlign: TextAlign.center,
                fontSize: 24.sp,
                fontWeight: FontWeight.w800,
                color: AppColors.black,

              ),
            ),
          ],
        ),
      ),
    );
  }
}