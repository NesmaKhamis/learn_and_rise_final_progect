import '../../../../core/imports/common_imports.dart';

class ExerciseItem extends StatefulWidget {
  const ExerciseItem({
    super.key,
    this.answerLabel,
    this.blankPrefix = '',
    this.blankSuffix = '',
    this.imagePath,
    this.borderColor = AppColors.orange,
    this.onAnswered,
  });

  final String? answerLabel;
  final String blankPrefix;
  final String blankSuffix;
  final String? imagePath;
  final Color borderColor;
  final VoidCallback? onAnswered;

  @override
  State<ExerciseItem> createState() => _ExerciseItemState();
}

class _ExerciseItemState extends State<ExerciseItem> {
  bool _answered = false;

  @override
  Widget build(BuildContext context) {
    final String correctChar = widget.answerLabel ?? "";

    return Container(
      margin: EdgeInsets.only(bottom: 18.h),
      height: 110.h,
      decoration: BoxDecoration(
        color: _answered
            ? AppColors.green.withValues(alpha: 0.05)
            : AppColors.white,
        borderRadius: BorderRadius.circular(24.r),
        border: Border.all(
          color: _answered ? AppColors.green : widget.borderColor,
          width: 2.w,
        ),
      ),
      child: DragTarget<String>(
        onWillAcceptWithDetails: (DragTargetDetails<String> details) =>
            details.data == correctChar && !_answered,
        onAcceptWithDetails: (DragTargetDetails<String> details) {
          setState(() => _answered = true);
          widget.onAnswered?.call();
        },
        builder: (context, candidateData, rejectedData) {
          return Row(
            textDirection: TextDirection.rtl, // لضمان ترتيب العناصر من اليمين
            children: [
              if (widget.imagePath != null && widget.imagePath!.isNotEmpty)
                Padding(
                  padding: EdgeInsets.all(12.w),
                  child: Image.asset(
                    widget.imagePath!,
                    width: 85.w,
                    fit: BoxFit.contain,
                  ),
                ),
              Expanded(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // السلسلة النصية قبل الفراغ (مثل: بطريـ)
                    if (widget.blankPrefix.isNotEmpty)
                      Text(
                        widget.blankPrefix,
                        style: TextStyle(
                          fontSize: 26.sp,
                          fontWeight: FontWeight.w900,
                        ),
                      ),

                    // منطقة الفراغ
                    Container(
                      margin: EdgeInsets.symmetric(horizontal: 4.w),
                      decoration: BoxDecoration(
                        border: Border(
                          bottom: BorderSide(
                            color: _answered
                                ? AppColors.green
                                : AppColors.gray5,
                            width: 2,
                          ),
                        ),
                      ),
                      child: Text(
                        _answered ? correctChar : " _ ",
                        style: TextStyle(
                          fontSize: 26.sp,
                          fontWeight: FontWeight.w900,
                          color: _answered ? AppColors.green : AppColors.gray5,
                        ),
                      ),
                    ),

                    // السلسلة النصية بعد الفراغ (مثل: ة)
                    if (widget.blankSuffix.isNotEmpty)
                      Text(
                        widget.blankSuffix,
                        style: TextStyle(
                          fontSize: 26.sp,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
