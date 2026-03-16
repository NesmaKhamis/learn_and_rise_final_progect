
import '../../../../core/imports/common_imports.dart';

class AnswerGrid extends StatelessWidget {
  const AnswerGrid({super.key});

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
      itemCount: 6,
      itemBuilder: (context, index) => const _EmptyAnswerBox(),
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
        border: Border.all(color:AppColors.white, width: 1.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.10),
            blurRadius: 8.r,
            offset: const Offset(0, 4),
          ),
        ],
      ),
    );
  }
}