
import 'package:learn_and_rise_final_progect/core/imports/common_imports.dart';


class MathHomeworkScreen extends StatelessWidget {
  const MathHomeworkScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor:  AppColors.ghostWhite,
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
                        Icons.navigate_next_outlined,
                        color: AppColors.orange,
                        size: 20.sp,
                      ),
                    ),
                  ),

                ],
              ),
              Expanded(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  child: Column(
                    children: [
                    AppSizes.h20,
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        Image.asset(
                          AppImagesConstants.boyCharacter,
                          height: 120.h,
                          fit: BoxFit.contain,
                        ),
                        PrimaryText(
                          'فكر وأختر الاجابة الصحيحة!',
                          textAlign: TextAlign.start,
                            fontSize: 20.sp,
                            fontWeight: FontWeight.w900,
                            color: AppColors.orange7,

                        ),
                      ],
                    ),
                      buildGameCard(),
                      AppSizes.h20,
                      _buildAnswerOptions(),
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




  Widget _buildAnswerOptions() {
    final List<String> options = ['9', '7', '6'];
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 25.w),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: options.map((opt) => buildOptionButton(opt)).toList(),
      ),
    );
  }


}
