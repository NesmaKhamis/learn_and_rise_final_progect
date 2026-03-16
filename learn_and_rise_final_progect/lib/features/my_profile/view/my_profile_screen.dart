import 'package:learn_and_rise_final_progect/core/imports/common_imports.dart';
class MyProfileScreen extends StatelessWidget {
  const MyProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(24.w, 16.h, 24.w, 20.h),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                   CustomCircleButton(icon: Icons.edit_outlined, isOutline: false, onTap: () {  },),

                  PrimaryText(
                    'ملفي الشخصي',
                      fontSize: 20.sp,
                      fontWeight: FontWeight.w900,
                      color: AppColors.black,

                  ),
                   CustomCircleButton(icon: Icons.arrow_back_ios_rounded, isOutline: true, onTap: () {
                     Navigator.pop(context);
                   },),
                ],
              ),
            ),
             ProfileAvatar(),

            PrimaryText(
              'جوري محمود',
                fontSize: 25.sp,
                fontWeight: FontWeight.w900,
                color: AppColors.black,

            ),
            AppSizes.h10,
            Expanded(
              child: Stack(
                children: [
                  Container(
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: AppColors.orange2,
                      borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(200.r),
                        topRight: Radius.circular(200.r),
                      ),
                    ),
                  ),
                  SingleChildScrollView(
                    child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: 20.w),
                      child: Column(
                        children: [
                          StarRating(color:AppColors.white,
                          largeStarSize: 95,
                            smallStarSize:65 ,
                          ),
                          AppSizes.h20,
                           LevelProgressCard(progress: 50/100 , pointsText: ' 60/1000  نقطة',),
                          AppSizes.h20,
                          Row(
                            children: [
                              const Expanded(
                                child: StatCard(
                                  title: '150',
                                  subtitle: 'نجمة',
                                  isMedal: false,
                                ),
                              ),
                              AppSizes.w4,
                               Expanded(
                                child: StatCard(
                                  title: 'الأوسمة',
                                  subtitle: '12 وسام',
                                  isMedal: true,
                                ),
                              ),


                            ],
                          ),

                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}








