import 'package:learn_and_rise_final_progect/core/imports/common_imports.dart';

class WordChallengeScreen extends StatelessWidget {
  const WordChallengeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      body: SafeArea(
        child: Stack(
          children: [
            const BackgroundDecorations(),

            SingleChildScrollView(
              padding: EdgeInsets.symmetric(horizontal: 18.w, vertical: 10.h),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  AppSizes.h10,
                  buildTopProfileBar(trailing: const Spacer()),
                  AppSizes.h20,
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Expanded(
                        child: Text(
                          'كوّن أكبر عدد من الكلمات',
                          textAlign: TextAlign.right,
                          style: TextStyle(
                            fontSize: 22.sp,
                            fontWeight: FontWeight.w900,
                            color: AppColors.black,
                            height: 1.2,
                          ),
                        ),
                      ),
                      SizedBox(width: 8.w),
                      Image.asset(
                        AppImagesConstants.studentBoy,
                        width: 90.w,
                        height: 110.h,
                        fit: BoxFit.contain,
                      ),
                    ],
                  ),
                  AppSizes.h10,
                  SizedBox(
                    height: 230.h,
                    child: const LettersCloud(),
                  ),

                  AppSizes.h20,

                  const AnswerGrid(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}



