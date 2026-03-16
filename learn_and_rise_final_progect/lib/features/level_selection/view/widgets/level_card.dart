import '../../../../core/imports/common_imports.dart';

class LevelCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final String imagePath;
  final List<Color> gradientColors;
  final Color textColor;
  final bool isYellow;

    const LevelCard({super.key,
    required this.title,
    required this.subtitle,
    required this.imagePath,
    required this.gradientColors,
    required this.textColor,
    this.isYellow = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: 192.h,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(48.r),
        border: Border.all(color:AppColors.white,width: 2),
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: gradientColors,
        ),
        boxShadow: [
          BoxShadow(
            color: gradientColors.last.withValues(alpha: 0.25),
            blurRadius: 18.r,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Stack(
        children: [
          Row(
            children: [
              Expanded(
                flex: 6,
                child: Padding(
                  padding: const EdgeInsets.all(18.0),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      PrimaryText(
                        title,
                        fontSize: 20.sp,
                        fontWeight: FontWeight.w900,
                        color: textColor,
                        textAlign: TextAlign.start,
                        heightText: 1.1.h,
                      ),
                      AppSizes.h8,
                      PrimaryText(
                        subtitle,
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w700,
                        textAlign: TextAlign.start,
                        color: isYellow
                            ? AppColors.white
                            : textColor.withValues(alpha: 0.85),
                        heightText: 1.2.h,
                      ),
                    ],
                  ),
                ),
              ),

              Expanded(
                flex: 5,
                child: Image.asset(
                  imagePath,
                  fit: BoxFit.contain,
                ),
              ),


            ],
          ),
        ],
      ),
    );
  }
}