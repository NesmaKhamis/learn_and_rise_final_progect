import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:learn_and_rise_final_progect/features/drawing_screen/drawing_screen.dart';
import 'package:learn_and_rise_final_progect/features/my_drawings_screen/my_drawings_screen.dart';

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
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Padding(
                  padding: EdgeInsets.only(top: 20.h, right: 20.w),
                  child: IconButton(
                    icon: Icon(Icons.arrow_forward_ios, color: Colors.orange, size: 28.r),
                    onPressed: () => Navigator.pop(context),
                  ),
                ),

                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 30.w),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'ارسم ولون',
                        style: TextStyle(
                          fontFamily: 'Tajawal',
                          fontSize: 26.sp,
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
                    width: 0.95.sw,
                    height: 180.h,
                    fit: BoxFit.contain,
                  ),
                ),

                SizedBox(height: 10.h),

                _buildHubCard(
                  context,
                  color: const Color(0xFFC792FF),
                  iconPath: 'assets/images/تنزيل (1).png',
                  title: 'أطلق العنان لمبدعك الصغير! اضغط وابدأ الرسم',
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const DrawingScreen())),
                ),

                _buildHubCard(
                  context,
                  color: const Color(0xFF8EDFFF),
                  iconPath: 'assets/images/photo.png',
                  title: 'خربشاتي وإبداعاتي',
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const MyDrawingsScreen())),
                ),

                StreamBuilder<DocumentSnapshot>(
                  stream: FirebaseFirestore.instance
                      .collection('challenges')
                      .doc('drawing_daily_challenge')
                      .snapshots(),
                  builder: (context, snapshot) {
                    String? challengeImg;
                    String challengeTitle = 'تحدي اليوم.. ارسم قطة';

                    if (snapshot.hasData && snapshot.data!.exists) {
                      final data = snapshot.data!.data() as Map<String, dynamic>;
                      if (data['imageUrl'] != null && data['imageUrl'].toString().isNotEmpty) {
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
                      onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (context) => DrawingScreen(challengeImageUrl: challengeImg)
                          )
                      ),
                    );
                  },
                ),

                SizedBox(height: 40.h),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHubCard(BuildContext context, {required Color color, required String iconPath, required String title, required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 145.h,
        width: double.infinity,
        margin: EdgeInsets.symmetric(horizontal: 20.w, vertical: 12.h),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(35.r),
          border: Border.all(color: Colors.white, width: 4.w),
          boxShadow: [
            BoxShadow(
              color: color.withOpacity(0.6),
              blurRadius: 25,
              spreadRadius: 2,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: EdgeInsets.all(12.r),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.3),
                shape: BoxShape.circle,
              ),
              child: Image.asset(iconPath, width: 48.r, height: 48.r),
            ),
            SizedBox(height: 12.h),
            Container(
              width: 0.75.sw,
              padding: EdgeInsets.symmetric(vertical: 8.h, horizontal: 15.w),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.4),
                borderRadius: BorderRadius.circular(20.r),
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
                  color: Colors.black.withOpacity(0.8),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}