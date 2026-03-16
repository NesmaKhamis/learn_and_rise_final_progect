import '../imports/common_imports.dart';

class HeaderSection extends StatelessWidget {
  const HeaderSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.start,
      children: [
        Container(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: const Color(0xFFE0E0E0), width: 1),
          ),
          child: const CircleAvatar(
            radius: 30,
            backgroundColor: Color(0xFFE0E0E0),
            backgroundImage: AssetImage(AppImagesConstants.avatar),
          ),
        ),
        AppSizes.w10,
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children:  [
            PrimaryText(
              'أهلاً بك جوري!',

              fontSize: 22.sp,
              fontWeight: FontWeight.w700,
              color:  AppColors.black,
              heightText: 1.2.h,
            ),
            Text(
              'المستوى 2',
              style: TextStyle(
                fontSize: 12.sp,
                fontWeight: FontWeight.w500,
                color: AppColors.black,
              ),
            ),
          ],
        ),


      ],
    );
  }
}