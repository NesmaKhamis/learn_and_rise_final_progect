import '../imports/common_imports.dart';

Widget buildTopProfileBar({Widget? trailing}) {
  return Padding(
    padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 8.h),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color:AppColors.green7, width: 2.r),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.1),
                    blurRadius: 8.r,
                  ),
                ],
              ),
              child: CircleAvatar(
                radius: 28.r,
                backgroundColor: AppColors.green7,
                backgroundImage:  AssetImage(AppImagesConstants.avatar),
              ),
            ),
            AppSizes.w12,
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                PrimaryText(
                  'أهلاً بك جوري!',
                    fontSize: 18.sp,
                    fontWeight: FontWeight.w800,
                    color: AppColors.black,

                ),
                PrimaryText(
                  'المستوى 2',
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w300,
                    color: AppColors.black,
                ),
              ],
            ),


          ],
        ),
         AppSizes.w10,
        trailing ?? const SizedBox.shrink(),

      ],
    ),
  );
}
