import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

// استيرادات المشروع (تأكدي من مطابقة المسارات في مجلد core و data)
import '../../../core/imports/common_imports.dart';
import '../../../core/routing/app_routes.dart';
import '../../../data/services/app_progress_service.dart';
import '../../../data/services/auth_service.dart';
import '../../my_profile/view/my_profile_screen.dart';
import '../../my_drawings_screen/my_drawings_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // 1. الحصول على المستخدم الحالي
    final User? user = FirebaseAuth.instance.currentUser;
    final String userId = user?.uid ?? '';

    // 2. فحص الأمان: إذا كان الـ ID فارغاً (لا يوجد مستخدم)، نعرض رسالة وزر لتسجيل الدخول
    if (userId.isEmpty) {
      return Directionality(
        textDirection: TextDirection.rtl,
        child: Scaffold(
          body: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const PrimaryText('لم يتم تسجيل الدخول بعد'),
                AppSizes.h20,
                ElevatedButton(
                  onPressed: () {
                    // الانتقال لشاشة اختيار المستخدم أو تسجيل الدخول
                    Navigator.pushNamedAndRemoveUntil(
                        context,
                        AppRoutes.userSelection,
                            (route) => false
                    );
                  },
                  child: const Text('الذهاب لتسجيل الدخول'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    // 3. إذا وجد مستخدم، نعرض الشاشة بشكل طبيعي
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: AppColors.white,
        body: Stack(
          children: [
            const Positioned.fill(
              child: StarBackground(),
            ),
            SafeArea(
              child: Column(
                children: [
                  AppSizes.h30,

                  // --- الأفاتار الديناميكي من Firestore ---
                  Center(
                    child: StreamBuilder<DocumentSnapshot>(
                      stream: FirebaseFirestore.instance.collection('users').doc(userId).snapshots(),
                      builder: (context, snapshot) {
                        String avatarAsset = 'assets/images/avatar.png';

                        if (snapshot.hasData && snapshot.data!.exists) {
                          final data = snapshot.data!.data() as Map<String, dynamic>;
                          if (data['avatarUrl'] != null && data['avatarUrl'].toString().isNotEmpty) {
                            avatarAsset = data['avatarUrl'];
                          }
                        }

                        return Container(
                          padding: EdgeInsets.all(4.r),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: AppColors.orange.withOpacity(0.2),
                              width: 3,
                            ),
                          ),
                          child: CircleAvatar(
                            radius: 75.r,
                            backgroundColor: Colors.white,
                            backgroundImage: AssetImage(avatarAsset),
                          ),
                        );
                      },
                    ),
                  ),

                  AppSizes.h15,
                  PrimaryText(
                    'ملفي الشخصي',
                    fontSize: 22.sp,
                    fontWeight: FontWeight.w900,
                    color: AppColors.black,
                  ),

                  AppSizes.h25,

                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      child: Container(
                        decoration: BoxDecoration(
                          color: AppColors.white,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: const Color(0xFFD1D1D1),
                            width: 1.2,
                          ),
                        ),
                        child: SingleChildScrollView(
                          child: Column(
                            children: [
                              AppSizes.h10,
                              MenuTile(
                                title: 'ملفي الشخصي',
                                icon: Icons.person_outline_rounded,
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(builder: (context) => const MyProfileScreen()),
                                  );
                                },
                              ),
                              MenuTile(
                                title: 'رسوماتي المبدعة',
                                icon: Icons.palette_outlined,
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(builder: (context) => const MyDrawingsScreen()),
                                  );
                                },
                              ),
                              MenuTile(
                                title: 'اعدادات التطبيق',
                                icon: Icons.settings_outlined,
                                onTap: () {
                                  _showSettingsDialog(context);
                                },
                              ),
                              MenuTile(
                                title: 'شارك التطبيق',
                                icon: Icons.share_outlined,
                                onTap: () {
                                  _shareApp(context);
                                },
                              ),
                              MenuTile(
                                title: 'التقييم للتطبيق',
                                icon: Icons.star_border_rounded,
                                onTap: () {
                                  _rateApp();
                                },
                              ),
                              MenuTile(
                                title: 'تسجيل الخروج',
                                icon: Icons.logout_outlined,
                                onTap: () {
                                  _handleLogout(context);
                                },
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  AppSizes.h20,
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // --- الدوال المساعدة ---

  void _handleLogout(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const PrimaryText('تسجيل الخروج'),
          content: const PrimaryText('هل أنت متأكد أنك تريد تسجيل الخروج؟'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const PrimaryText('إلغاء'),
            ),
            TextButton(
              onPressed: () async {
                Navigator.pop(dialogContext);
                await AuthService().signOut();
                AppProgressService.instance.clear();
                if (context.mounted) {
                  Navigator.pushNamedAndRemoveUntil(
                    context,
                    AppRoutes.userSelection,
                        (route) => false,
                  );
                }
              },
              child: const PrimaryText('خروج'),
            ),
          ],
        );
      },
    );
  }

  void _showSettingsDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const PrimaryText('إعدادات التطبيق'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.notifications),
                title: const PrimaryText('الإشعارات'),
                trailing: Switch(
                  value: true,
                  onChanged: (value) {},
                ),
              ),
              const ListTile(
                leading: Icon(Icons.language),
                title: PrimaryText('اللغة'),
                trailing: PrimaryText('العربية'),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const PrimaryText('إغلاق'),
            ),
          ],
        );
      },
    );
  }

  void _shareApp(BuildContext context) {
    Share.share(
      'تطبيق تعليمي رائع للأطفال! حمل التطبيق الآن واستمتع بتعلم الرياضيات واللغة العربية بطريقة ممتعة.',
      subject: 'تطبيق تعليمي',
    );
  }

  Future<void> _rateApp() async {
    const String appUrl = 'https://play.google.com/store/apps/details?id=com.example.learn_and_rise';
    final Uri uri = Uri.parse(appUrl);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }
}