import '../../../../core/imports/common_imports.dart';
import 'package:url_launcher/url_launcher.dart';

class LessonCard extends StatelessWidget {
  final String title;
  final String description;
  final String imagePath;
  final String? videoUrl;
  final VoidCallback? onTap;

  const LessonCard({
    super.key,
    required this.title,
    required this.description,
    required this.imagePath,
    this.videoUrl,
    this.onTap,
  });

  String _getVideoUrlByTitle() {
    if (videoUrl != null && videoUrl!.isNotEmpty) return videoUrl!;

    if (title.contains('الحروف المفقودة')) {
      return 'https://youtu.be/0DNh2CYMy_Y?si=U23lDOfTQFaf73sF';
    } else if (title.contains('بناء الكلمات')) {
      return 'https://youtu.be/jlPK4Cg49Vg?si=HBkx318EpigS_ytc';
    }

    else if (title.contains('جمع') || title.contains('الجمع')) {
      return 'https://youtu.be/IhkRM33kb7E?si=yPrfKHMGEERGvSdy';
    } else if (title.contains('طرح') || title.contains('الطرح')) {
      return 'https://youtu.be/ypsHZmPa_3o?si=BdnzV9BLkwtVIuG3';
    } else if (title.contains('ضرب') || title.contains('الضرب')) {
      return 'https://youtu.be/PjWVYQLPU_U?si=P-Xsw-tsL17Qi85V';
    }

    return 'https://www.youtube.com';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(bottom: 16.h),
      padding: EdgeInsets.all(16.r),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(24.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 12.r,
            offset: Offset(0, 6.h),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                PrimaryText(
                  title,
                  fontSize: 16.sp,
                  fontWeight: FontWeight.bold,
                  color: AppColors.orange3,
                ),
                AppSizes.h5,
                PrimaryText(
                  'هيا يا أبطال لنبدأ التعلم',
                  fontSize: 13.sp,
                  fontWeight: FontWeight.bold,
                  color: AppColors.gray6,
                ),
                AppSizes.h5,
                PrimaryText(
                  description,
                  fontSize: 12.sp,
                  color: AppColors.gray2,
                  heightText: 1.4,
                ),
                AppSizes.h10,

                InkWell(
                  onTap: () async {
                    final String targetUrl = _getVideoUrlByTitle();
                    final Uri url = Uri.parse(targetUrl);

                    try {
                      await launchUrl(
                        url,
                        mode: LaunchMode.externalApplication,
                      );
                    } catch (e) {
                      await launchUrl(
                        url,
                        mode: LaunchMode.platformDefault,
                      );
                    }
                  },
                  child: Container(
                    padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
                    decoration: BoxDecoration(
                      color: AppColors.green,
                      borderRadius: BorderRadius.circular(8.r),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.play_circle_fill, color: AppColors.white, size: 16.sp),
                        AppSizes.h10,
                        PrimaryText(
                          'مشاهدة الشرح',
                          color: AppColors.white,
                          fontSize: 12.sp,
                          fontWeight: FontWeight.bold,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(width: 16.w),
          Image.asset(imagePath, width: 80.w, height: 80.h),
        ],
      ),
    );
  }
}