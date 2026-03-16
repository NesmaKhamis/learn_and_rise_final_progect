import '../../../core/imports/common_imports.dart';

class MathQuizApp extends StatelessWidget {
  const MathQuizApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 24.w),
          child: Column(
            children: [
              buildTopProfileBar(
                trailing:    Expanded(
                  child: Image.asset(
                    AppImagesConstants.boyCharacterHappy,
                    width: 140.w,
                    height: 140.h,
                    fit: BoxFit.contain,
                  ),
                ),
              ),
              AppSizes.h30,
              const  ProgressSection(),
              AppSizes.h30,
              const TimerWidget(),
              AppSizes.h30,
              const MathQuestionCard(),
              AppSizes.h30,
              const AnswerButtonsRow(),
            ],
          ),
        ),
      ),
    );
  }
}






