import '../../../../core/imports/common_imports.dart';

enum HomeworkButtonState { idle, correct, wrong }

// دالة التحويل (توضع هنا لضمان عملها بشكل مستقل)
String _toArabic(String input) {
  const eng = ['0', '1', '2', '3', '4', '5', '6', '7', '8', '9'];
  const ara = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];
  for (int i = 0; i < eng.length; i++) {
    input = input.replaceAll(eng[i], ara[i]);
  }
  return input;
}

Widget buildOptionButton(
    String text, {
      HomeworkButtonState state = HomeworkButtonState.idle,
      VoidCallback? onTap,
    }) {
  Color bgColor;
  Color borderColor;
  Color textColor;

  switch (state) {
    case HomeworkButtonState.correct:
      bgColor = AppColors.green5;
      borderColor = AppColors.green;
      textColor = AppColors.white;
      break;
    case HomeworkButtonState.wrong:
      bgColor = AppColors.bink.withValues(alpha: 0.15);
      borderColor = AppColors.bink;
      textColor = AppColors.bink;
      break;
    case HomeworkButtonState.idle:
      bgColor = AppColors.white;
      borderColor = AppColors.ghostWhite4;
      textColor = AppColors.black;
      break;
  }

  return GestureDetector(
    onTap: onTap,
    child: AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      width: 100.w,
      height: 95.h,
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(28.r),
        border: Border.all(color: borderColor, width: 2.w),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.07),
            blurRadius: 16.r,
            offset: Offset(0, 6.h),
          ),
        ],
      ),
      alignment: Alignment.center,
      child: PrimaryText(
        _toArabic(text), // التحويل للعربي هنا
        fontSize: 38.sp,
        fontWeight: FontWeight.w900,
        color: textColor,
      ),
    ),
  );
}