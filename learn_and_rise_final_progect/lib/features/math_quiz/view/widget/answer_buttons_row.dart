import '../../../../core/imports/common_imports.dart';

class AnswerButtonsRow extends StatelessWidget {
  const AnswerButtonsRow({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: [
        CircleButton(text: '27', color: AppColors.green),
        CircleButton(text: '25', color: AppColors.ghostWhite5),
        CircleButton(text: '22', color: AppColors.ghostWhite5),

      ],
    );
  }
}