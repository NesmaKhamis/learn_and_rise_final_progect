import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../core/routing/app_routes.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/widgets/app_arrow.dart';

class DrawingHubScreen extends StatelessWidget {
  const DrawingHubScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: const Color(0xFFF8F9FE),
        body: SafeArea(
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: EdgeInsetsDirectional.only(
                    top: AppSpacing.sm.h,
                    start: AppSpacing.screenPadding,
                  ),
                  child: IconButton(
                    icon: AppArrowIcon(
                      direction: AppArrowDirection.back,
                      color: Colors.orange,
                      size: AppArrowSizes.lg.r,
                    ),
                    onPressed: () => Navigator.pop(context),
                  ),
                ),

                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.screenPadding,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'ارسم ولون',
                        style: TextStyle(
                          fontFamily: 'Tajawal',
                          fontSize: 23.sp,
                          fontWeight: FontWeight.bold,
                          color: Colors.orange,
                        ),
                      ),
                      Text(
                        'خيالك هو القلم، واللوحة هي المدى.. أرنا ما يدور في ذهنك',
                        style: TextStyle(
                          fontFamily: 'Tajawal',
                          fontSize: 13.sp,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ),

                Center(
                  child: Image.asset(
                    'assets/images/kids.png',
                    width: 0.8.sw,
                    height: 138.h,
                    fit: BoxFit.contain,
                  ),
                ),

                SizedBox(height: AppSpacing.xs.h),

                _buildHubCard(
                  context,
                  color: const Color(0xFFC792FF),
                  iconPath: 'assets/images/تنزيل (1).png',
                  title: 'أطلق العنان لمبدعك الصغير! اضغط وابدأ الرسم',
                  onTap: () => Get.toNamed(AppRoutes.drawing),
                ),

                _buildHubCard(
                  context,
                  color: const Color(0xFF8EDFFF),
                  iconPath: 'assets/images/photo.png',
                  title: 'خربشاتي وإبداعاتي',
                  onTap: () => Get.toNamed(AppRoutes.myDrawings),
                ),

                StreamBuilder<DocumentSnapshot>(
                  stream: _dailyChallengeStream(),
                  builder: (context, snapshot) {
                    String? challengeImg;
                    String challengeTitle = 'تحدي اليوم.. ارسم قطة';

                    if (snapshot.hasData && snapshot.data!.exists) {
                      final data =
                          snapshot.data!.data() as Map<String, dynamic>;
                      if (data['imageUrl'] != null &&
                          data['imageUrl'].toString().isNotEmpty) {
                        challengeImg = data['imageUrl'];
                      }
                      if (data['title'] != null) {
                        challengeTitle = data['title'];
                      }
                    }

                    return _buildHubCard(
                      context,
                      color: const Color(0xFF91F0AD),
                      iconPath: 'assets/images/stars.png',
                      title: challengeTitle,
                      onTap: () => Get.toNamed(
                        AppRoutes.drawing,
                        arguments: <String, String?>{
                          'challengeImageUrl': challengeImg,
                        },
                      ),
                    );
                  },
                ),

                SizedBox(height: AppSpacing.sectionSpacing.h),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Null-safe daily-challenge stream (null when Firebase is unavailable,
  /// e.g. offline or in tests — the default challenge card then shows).
  Stream<DocumentSnapshot>? _dailyChallengeStream() {
    try {
      return FirebaseFirestore.instance
          .collection('challenges')
          .doc('drawing_daily_challenge')
          .snapshots();
    } catch (_) {
      return null;
    }
  }

  Widget _buildHubCard(
    BuildContext context, {
    required Color color,
    required String iconPath,
    required String title,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 112.h,
        width: double.infinity,
        margin: EdgeInsets.symmetric(
          horizontal: AppSpacing.screenPadding,
          vertical: AppSpacing.xs.h,
        ),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(24.r),
          border: Border.all(color: Colors.white, width: 2.w),
          boxShadow: [
            BoxShadow(
              color: color.withValues(alpha: 0.45),
              blurRadius: 12,
              spreadRadius: 0,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: EdgeInsets.all(9.r),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.3),
                shape: BoxShape.circle,
              ),
              child: Image.asset(iconPath, width: 38.r, height: 38.r),
            ),
            SizedBox(height: 8.h),
            Container(
              width: 0.82.sw,
              padding: EdgeInsets.symmetric(vertical: 6.h, horizontal: 12.w),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.4),
                borderRadius: BorderRadius.circular(16.r),
              ),
              child: Text(
                title,
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontFamily: 'Tajawal',
                  fontSize: 13.sp,
                  fontWeight: FontWeight.bold,
                  color: Colors.black.withValues(alpha: 0.8),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
