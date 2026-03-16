import '../../../../core/imports/common_imports.dart';

Widget buildGameCard() {
  return Container(
    margin: EdgeInsets.symmetric(horizontal: 20.w),
    padding: EdgeInsets.all(15.w),
    decoration: BoxDecoration(
      color: AppColors.ghostWhite3,
      borderRadius: BorderRadius.circular(30.r),
      border: Border.all(color: AppColors.ghostWhite3, width: 2),
    ),
    child: GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        mainAxisSpacing: 5.h,
        crossAxisSpacing: 5.w,
        childAspectRatio: 0.8,
      ),
      itemCount: 7,
      itemBuilder: (context, index) {
        return Center(
          child: Image.asset(AppImagesConstants.bunny, fit: BoxFit.contain),
        );
      },
    ),
  );
}