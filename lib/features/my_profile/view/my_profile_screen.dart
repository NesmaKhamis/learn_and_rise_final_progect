import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:learn_and_rise_final_progect/core/imports/common_imports.dart';
import 'package:learn_and_rise_final_progect/data/services/app_progress_service.dart';
import 'package:learn_and_rise_final_progect/data/services/auth_service.dart';
import 'package:learn_and_rise_final_progect/features/profile/view/profile_screen.dart';

class MyProfileScreen extends StatelessWidget {
  const MyProfileScreen({super.key});

  // دالة لإظهار نافذة تعديل الاسم معدلة لتدعم الكتابة بالعربية
  void _showEditNameDialog(BuildContext context, String userId, String currentName) {
    final TextEditingController nameController = TextEditingController(text: currentName);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20.r)),
        title: const Text(
          'تعديل اسم البطل',
          textAlign: TextAlign.center,
          style: TextStyle(fontWeight: FontWeight.bold, fontFamily: 'Cairo'),
        ),
        content: TextField(
          controller: nameController,
          textAlign: TextAlign.right, // محاذاة النص لليمين
          textDirection: TextDirection.rtl, // تحديد اتجاه الكتابة من اليمين لليسار
          style: const TextStyle(fontFamily: 'Cairo'), // استخدام الخط العربي
          decoration: InputDecoration(
            hintText: 'اكتب اسمك الجديد هنا',
            hintTextDirection: TextDirection.rtl, // اتجاه النص المساعد
            hintStyle: const TextStyle(fontFamily: 'Cairo'),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(15.r)),
          ),
        ),
        actionsAlignment: MainAxisAlignment.center,
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('إلغاء', style: TextStyle(color: Colors.grey, fontFamily: 'Cairo')),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.orange2,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10.r)),
            ),
            onPressed: () async {
              if (nameController.text.trim().isNotEmpty) {
                await FirebaseFirestore.instance
                    .collection('users')
                    .doc(userId)
                    .update({'displayName': nameController.text.trim()});

                Navigator.pop(context);
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('تم تغيير الاسم بنجاح!', style: TextStyle(fontFamily: 'Cairo'))),
                  );
                }
              }
            },
            child: const Text('حفظ التعديل', style: TextStyle(color: Colors.white, fontFamily: 'Cairo')),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final String userId = FirebaseAuth.instance.currentUser?.uid ?? '';

    return ValueListenableBuilder<AppProgressSnapshot>(
      valueListenable: AppProgressService.instance.progress,
      builder: (context, progress, _) {
        final double levelProgress = (progress.totalPoints == 0)
            ? 0.5
            : (progress.totalPoints / 1000).clamp(0, 1).toDouble();

        return Scaffold(
          backgroundColor: Colors.white,
          body: SafeArea(
            bottom: false,
            child: StreamBuilder<DocumentSnapshot>(
              stream: FirebaseFirestore.instance.collection('users').doc(userId).snapshots(),
              builder: (context, snapshot) {
                String avatarAsset = 'assets/images/avatar.png';
                String displayName = 'جوري محمد';

                if (snapshot.hasData && snapshot.data!.exists) {
                  final data = snapshot.data!.data() as Map<String, dynamic>;
                  avatarAsset = data['avatarUrl'] ?? 'assets/images/avatar.png';
                  displayName = data['displayName'] ?? 'جوري محمد';
                }

                return Column(
                  children: [
                    Padding(
                      padding: EdgeInsets.fromLTRB(24.w, 16.h, 24.w, 10.h),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          CustomCircleButton(
                            icon: Icons.edit_outlined,
                            isOutline: false,
                            onTap: () => _showEditNameDialog(context, userId, displayName),
                          ),
                          PrimaryText(
                            'ملفي الشخصي',
                            fontSize: 20.sp,
                            fontWeight: FontWeight.w900,
                            color: AppColors.black,
                          ),
                          CustomCircleButton(
                            icon: Icons.arrow_forward_ios_rounded,
                            isOutline: true,
                            onTap: () => Navigator.pop(context),
                          ),
                        ],
                      ),
                    ),

                    Center(
                      child: Container(
                        padding: EdgeInsets.all(4.r),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: const Color(0xFF8BC34A).withOpacity(0.4),
                            width: 3,
                          ),
                        ),
                        child: CircleAvatar(
                          radius: 60.r,
                          backgroundColor: Colors.white,
                          backgroundImage: AssetImage(avatarAsset),
                        ),
                      ),
                    ),

                    AppSizes.h10,
                    // استبدال PrimaryText بـ Text عادي إذا استمرت مشكلة العربي هنا
                    Text(
                      displayName,
                      style: TextStyle(
                        fontSize: 25.sp,
                        fontWeight: FontWeight.w900,
                        color: AppColors.black,
                        fontFamily: 'Cairo', //
                      ),
                    ),

                    AppSizes.h15,

                    Expanded(
                      child: Stack(
                        children: [
                          Align(
                            alignment: Alignment.bottomCenter,
                            child: Container(
                              height: 150.h,
                              color: AppColors.orange2,
                            ),
                          ),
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
                            physics: const BouncingScrollPhysics(),
                            child: Padding(
                              padding: EdgeInsets.symmetric(horizontal: 20.w),
                              child: Column(
                                children: [
                                  AppSizes.h20,
                                  StarRating(
                                    color: AppColors.white,
                                    largeStarSize: 95,
                                    smallStarSize: 65,
                                  ),
                                  AppSizes.h20,
                                  LevelProgressCard(
                                    progress: levelProgress,
                                    pointsText: '${progress.totalPoints == 0 ? 500 : progress.totalPoints}/1000 نقطة',
                                  ),
                                  AppSizes.h20,
                                  Row(
                                    children: [
                                      Expanded(
                                        child: StatCard(
                                          title: '${progress.totalStars == 0 ? 10 : progress.totalStars}',
                                          subtitle: 'نجمة',
                                          isMedal: false,
                                        ),
                                      ),
                                      AppSizes.w10,
                                      Expanded(
                                        child: StatCard(
                                          title: '${progress.completedChallenges == 0 ? 2 : progress.completedChallenges}',
                                          subtitle: 'تحديات منجزة',
                                          isMedal: true,
                                        ),
                                      ),
                                    ],
                                  ),
                                  AppSizes.h40,
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        );
      },
    );
  }
}