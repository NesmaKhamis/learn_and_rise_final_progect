import '../../../../core/imports/common_imports.dart';

class AnswerGrid extends StatelessWidget {
  final List<String> selectedLetters;
  final Function(int) onDelete;

  const AnswerGrid({
    super.key,
    required this.selectedLetters,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 2.3,
        crossAxisSpacing: 15.w,
        mainAxisSpacing: 15.h,
      ),
      itemCount: 6, // نعرض 6 مربعات دائماً
      itemBuilder: (context, index) {
        // إذا كان هناك حرف في هذا الموقع، نعرضه
        if (index < selectedLetters.length) {
          return GestureDetector(
            onTap: () => onDelete(index),
            child: _FilledAnswerBox(char: selectedLetters[index]),
          );
        }
        // وإلا نعرض مربعاً فارغاً
        return const _EmptyAnswerBox();
      },
    );
  }
}

class _FilledAnswerBox extends StatelessWidget {
  final String char;
  const _FilledAnswerBox({required this.char});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.orange5, // لون الحرف المختار
        borderRadius: BorderRadius.circular(15.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.10),
            blurRadius: 8.r,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Center(
        child: PrimaryText(
          char,
          fontSize: 24.sp,
          fontWeight: FontWeight.bold,
          color: AppColors.white,
        ),
      ),
    );
  }
}

class _EmptyAnswerBox extends StatelessWidget {
  const _EmptyAnswerBox();

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(15.r),
        border: Border.all(color: AppColors.gray2, width: 1.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 8.r,
            offset: const Offset(0, 4),
          ),
        ],
      ),
    );
  }
}
