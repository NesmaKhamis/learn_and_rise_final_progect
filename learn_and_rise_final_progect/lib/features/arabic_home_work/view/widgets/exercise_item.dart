import '../../../../core/imports/common_imports.dart';

class ExerciseItem extends StatelessWidget {
  final String letter;
  final String prefix;
  final String suffix;
  final String imagePath;
  final Color borderColor;

  const ExerciseItem({
    super.key,
    required this.letter,
    required this.prefix,
    required this.suffix,
    required this.imagePath,
    required this.borderColor,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: 16.h),
      child: Row(
        children: [
          Expanded(
            child: Container(
              height: 110.h,
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(28.r),
                border: Border.all(color: borderColor, width: 2.5.w),
              ),
              child: Row(
                textDirection: TextDirection.rtl,
                children: [
                  Expanded(
                    flex: 2,
                    child: Padding(
                      padding: EdgeInsets.all(8.w),
                      child: Image.asset(imagePath, fit: BoxFit.contain),
                    ),
                  ),
                  Expanded(
                    flex: 3,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        textDirection: TextDirection.rtl,
                        children: [
                          if (prefix.isNotEmpty)
                            Text(prefix, style: TextStyle(fontSize: 30.sp, fontWeight: FontWeight.w900)),

                          Text(' ___ ', style: TextStyle(fontSize: 30.sp, color: AppColors.white)),

                          if (suffix.isNotEmpty)
                            Text(suffix, style: TextStyle(fontSize: 30.sp, fontWeight: FontWeight.w900)),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          SizedBox(width: 12.w),
          Container(
            width: 70.w,
            height: 70.w,
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(18.r),
              border: Border.all(color:  AppColors.white, width: 2.w),
            ),
            child: Center(
              child: Text(letter, style: TextStyle(fontSize: 28.sp, fontWeight: FontWeight.w900)),
            ),
          ),

        ],
      ),
    );
  }
}