import '../../../../core/imports/common_imports.dart';

class AnswerButtonsRow extends StatelessWidget {
  const AnswerButtonsRow({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: [
        CircleButton(text: toArabic('27'), color: AppColors.green),
        CircleButton(text: toArabic('25'), color: AppColors.ghostWhite5),
        CircleButton(text: toArabic('22'), color: AppColors.ghostWhite5),
      ],
    );
  }
}
