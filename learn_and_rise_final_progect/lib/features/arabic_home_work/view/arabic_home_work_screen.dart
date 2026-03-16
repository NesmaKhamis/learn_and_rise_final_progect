
import 'package:learn_and_rise_final_progect/core/imports/common_imports.dart';


class ArabicHomeWorkScreen extends StatelessWidget {
  const ArabicHomeWorkScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.inputBackground,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.only(top: 10.0, right: 10.0, left: 10.0),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Padding(
                    padding: EdgeInsets.only(top: 16.0, right: 20.0, left: 20.0),
                    child: HeaderSection(),
                  ),
                  GestureDetector(
                    onTap: () {

                    },
                    child: Container(
                      height: 50.h,
                      width: 50.w,
                      decoration: BoxDecoration(
                        color: AppColors.white,
                        shape: BoxShape.circle,
                        border: Border.all(color:  AppColors.archColor, width: 2.w),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.05),
                            blurRadius: 10.r,
                            offset: Offset(0, 4.h),
                          )
                        ],
                      ),
                      child: Icon(
                        Icons.arrow_forward_ios_rounded,
                        color: AppColors.orange,
                        size: 20.sp,
                      ),
                    ),
                  ),


                ],
              ),
              AppSizes.h20,
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Stack(
                    alignment: Alignment.topLeft,
                    children: [
                      Image.asset(AppImagesConstants.boyCharacter,
                          width: 100.w, height: 100.h, errorBuilder: (context,_,_) {
                            return  Icon(Icons.face, size: 80.w, color: Colors.grey);
                          }),
                    ],
                  ),
                  AppSizes.w10,
                   Expanded(
                    child: PrimaryText(
                      'هيا بنا نبحث عن الحروف المفقودة',
                      textAlign: TextAlign.right,
                          fontSize: 20.sp,
                          fontWeight: FontWeight.w900,
                          color: AppColors.orange6,
                          heightText: 1.2.h),
                  ),



                ],
              ),
              AppSizes.h20,
              Expanded(
                child: SingleChildScrollView(
                  padding: EdgeInsets.symmetric(horizontal: 24.w),
                  child: Column(
                    children: [
                       ExerciseItem(
                        letter: 'ق',
                        prefix: '',
                        suffix: 'طـة',
                        imagePath: AppImagesConstants.cat,
                        borderColor: AppColors.orange,
                      ),

                       ExerciseItem(
                        letter: 'ق',
                        prefix: 'بطريـ',
                        suffix: '',
                        imagePath: AppImagesConstants.penguin,
                        borderColor: AppColors.brown,
                      ),
                       ExerciseItem(
                        letter: 'ل',
                        prefix: 'نحـ',
                        suffix: 'ـة',
                        imagePath: AppImagesConstants.bee,
                        borderColor: AppColors.yellow,
                      ),
                       ExerciseItem(
                        letter: 'د',
                        prefix: 'ضفـ',
                        suffix: 'ع',
                        imagePath: AppImagesConstants.frog,
                        borderColor: AppColors.green,
                      ),
                    ],
                  ),
                ),
              ),

            ],
          ),
        ),
      ),
    );
  }
}
