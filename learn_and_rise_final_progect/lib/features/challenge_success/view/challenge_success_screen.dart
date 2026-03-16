import '../../../core/imports/common_imports.dart';
import '../../../core/widgets/background_bot.dart';

class ChallengeSuccessScreen extends StatelessWidget {
  const ChallengeSuccessScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: AppColors.inputBackground,
        body: ScatteredDotsBackground(
         child:  SafeArea(
           child: Column(
             children: [
               AppSizes.h20,
               Center(
                 child: Image.asset(
                   'assets/images/winners.png',
                   height: 180.h,
                   fit: BoxFit.contain,
                   errorBuilder: (context, error, stackTrace) =>
                       Icon(Icons.emoji_events_rounded, size: 150.r, color: AppColors.orange2),
                 ),
               ),
               AppSizes.h20,
               PrimaryText(
                 'أحسنت يا بطل!',
                 textAlign: TextAlign.center,
                 fontSize: 27.sp,
                 fontWeight: FontWeight.w900,
                 color: const Color(0xFF212121),
                 heightText: 1.1.h,

               ),
               PrimaryText(
                 'لقد أنهيت التحدي',
                 textAlign: TextAlign.center,
                 fontSize: 20.sp,
                 fontWeight: FontWeight.w600,
                 color: AppColors.gray9,
               ),
               AppSizes.h15,
               StarRating(largeStarSize: 79,color: AppColors.orange,smallStarSize: 58,),
               AppSizes.h20,
               Expanded(
                 child: Container(
                   width: double.infinity,
                   decoration: BoxDecoration(
                     color: AppColors.ghostWhite5,
                     borderRadius: BorderRadius.only(
                       topLeft: Radius.circular(60.r),
                       topRight: Radius.circular(60.r),
                     ),
                   ),
                   child: SingleChildScrollView(
                     physics: const BouncingScrollPhysics(),
                     padding: EdgeInsets.fromLTRB(28.w, 45.h, 28.w, 45.h),
                     child: Column(
                       children: [
                         ScoreCard(),
                         AppSizes.h20,
                         PrimaryButton(text: 'التالي',icon:Icons.navigate_next ,),
                         AppSizes.h20,
                         Row(
                           children: [
                             Expanded(
                               child: ActionLongButton(
                                 label: 'محاولة مرة أخرى',
                                 icon: Icons.refresh_rounded,
                               ),
                             ),
                             AppSizes.w10,
                             ActionCircleButton(icon: Icons.home_outlined),
                           ],
                         ),
                       ],
                     ),
                   ),
                 ),
               ),
             ],
           ),
         ),
        ),
      ),
    );
  }
}
