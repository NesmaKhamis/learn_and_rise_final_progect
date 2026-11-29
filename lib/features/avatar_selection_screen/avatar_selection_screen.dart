import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
// إشراك حزمة Lottie للأنيميشن (احذفي التعليق لو استخدمتيها)
// import 'package:lottie/lottie.dart';

import '../../../core/imports/common_imports.dart';
import '../../../core/routing/app_routes.dart';
import '../../../data/models/character_model.dart';

class AvatarSelectionScreen extends StatefulWidget {
  const AvatarSelectionScreen({super.key});

  @override
  State<AvatarSelectionScreen> createState() => _AvatarSelectionScreenState();
}

class _AvatarSelectionScreenState extends State<AvatarSelectionScreen> {
  int _selectedIndex = 0;
  bool _isSaving = false;

  final List<Character> appCharacters = [
    Character(id: 0, fullBodyPath: 'assets/images/B1.png', avatarPath: 'assets/images/A1.png'),
    Character(id: 1, fullBodyPath: 'assets/images/G1.png', avatarPath: 'assets/images/A2.png'),
    Character(id: 2, fullBodyPath: 'assets/images/B2.png', avatarPath: 'assets/images/A3.png'),
    Character(id: 3, fullBodyPath: 'assets/images/G2.png', avatarPath: 'assets/images/A4.png'),
    Character(id: 4, fullBodyPath: 'assets/images/B3.png', avatarPath: 'assets/images/A5.png'),
    Character(id: 5, fullBodyPath: 'assets/images/G3.png', avatarPath: 'assets/images/A6.png'),
  ];

  Future<void> _saveSelectedAvatar() async {
    final User? user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    setState(() {
      _isSaving = true;
    });

    try {
      await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .update({
        'avatarUrl': appCharacters[_selectedIndex].avatarPath,
        'updatedAt': DateTime.now(),
      });

      if (mounted) {
        Navigator.pushReplacementNamed(context, AppRoutes.levelSelection);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'حدث خطأ أثناء حفظ الأفاتار، حاول مجدداً',
              style: TextStyle(fontFamily: 'Cairo'),
            ),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final Size size = MediaQuery.of(context).size;
    return Scaffold(
      backgroundColor: AppColors.archColor,
      body: Stack(
        children: [
          // الدوائر الخلفية الزخرفية
          Positioned(
            top: -30.h,
            left: -20.w,
            child: Container(
              width: 100.w,
              height: 120.h,
              decoration: const BoxDecoration(
                color: Color(0xFFD3A165),
                shape: BoxShape.circle,
              ),
            ),
          ),
          Positioned(
            top: 60.h,
            left: -25.w,
            child: Container(
              width: 60.w,
              height: 120.h,
              decoration: const BoxDecoration(
                color: Color(0xFFD3A165),
                shape: BoxShape.circle,
              ),
            ),
          ),
          Positioned(
            top: 20.h,
            right: -30.w,
            child: Container(
              width: 70.w,
              height: 70.h,
              decoration: const BoxDecoration(
                color: Color(0xFFD3A165),
                shape: BoxShape.circle,
              ),
            ),
          ),

          // الخلفية البيضاء المقوسة بالأسفل
          Align(
            alignment: Alignment.bottomCenter,
            child: Container(
              width: double.infinity,
              height: size.height * 0.74,
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(500.r),
                  topRight: Radius.circular(500.r),
                ),
              ),
            ),
          ),

          // محتوى الشاشة
          SafeArea(
            child: Directionality(
              textDirection: TextDirection.rtl,
              child: CustomScrollView(
                physics: const BouncingScrollPhysics(),
                slivers: [
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: Column(
                      children: [
                        SizedBox(height: 40.h),

                        // العنوان العلوي
                        Center(
                          child: PrimaryText(
                            'اختر رفيقك لتنطلقا معاً!',
                            fontSize: 24.sp,
                            fontWeight: FontWeight.w900,
                            color: AppColors.white,
                          ),
                        ),

                        // مساحة العرض التفاعلية الكبيرة بالمنتصف
                        Expanded(
                          child: Align(
                            alignment: Alignment.bottomCenter,
                            child: Padding(
                              padding: EdgeInsets.only(top: 60.h, bottom: 10.h),
                              child: AnimatedSwitcher(
                                duration: const Duration(milliseconds: 500),
                                transitionBuilder: (Widget child, Animation<double> animation) {
                                  return ScaleTransition(
                                    scale: animation,
                                    child: FadeTransition(opacity: animation, child: child),
                                  );
                                },
                                child: Image.asset(
                                  appCharacters[_selectedIndex].fullBodyPath,
                                  key: ValueKey<int>(_selectedIndex),
                                  height: size.height * 0.38,
                                  fit: BoxFit.contain,
                                  errorBuilder: (context, error, stackTrace) {
                                    return Icon(Icons.person, size: 120.r, color: AppColors.gray2);
                                  },
                                ),
                              ),
                            ),
                          ),
                        ),

                        // قائمة اختيار رؤوس الأفاتار الأفقية بالأسفل
                        Container(
                          height: 110.h,
                          margin: EdgeInsets.symmetric(vertical: 10.h),
                          child: ListView.builder(
                            scrollDirection: Axis.horizontal,
                            physics: const BouncingScrollPhysics(),
                            padding: EdgeInsets.symmetric(horizontal: 16.w),
                            itemCount: appCharacters.length,
                            itemBuilder: (context, index) {
                              bool isSelected = _selectedIndex == index;
                              return GestureDetector(
                                onTap: () {
                                  setState(() {
                                    _selectedIndex = index;
                                  });
                                },
                                child: AnimatedScale(
                                  scale: isSelected ? 1.25 : 1.0,
                                  duration: const Duration(milliseconds: 200),
                                  child: AnimatedContainer(
                                    duration: const Duration(milliseconds: 200),
                                    margin: EdgeInsets.symmetric(horizontal: 8.w, vertical: 8.h),
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: isSelected ? AppColors.green : Colors.transparent,
                                        width: 6.w,
                                      ),
                                      boxShadow: [
                                        BoxShadow(
                                          color: isSelected
                                              ? AppColors.green.withOpacity(0.4)
                                              : Colors.black.withOpacity(0.06),
                                          blurRadius: isSelected ? 12 : 6,
                                          offset: const Offset(0, 4),
                                        )
                                      ],
                                    ),
                                    child: CircleAvatar(
                                      radius: 32.r,
                                      backgroundColor: AppColors.bgColor,
                                      backgroundImage: AssetImage(appCharacters[index].avatarPath),
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                        ),

                        // زر الاستمرار
                        Padding(
                          padding: EdgeInsets.symmetric(horizontal: 30.w, vertical: 15.h),
                          child: SizedBox(
                            width: double.infinity,
                            height: 54.h,
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.orange2,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(25.r),
                                ),
                                elevation: 3,
                              ),
                              onPressed: _isSaving ? null : _saveSelectedAvatar,
                              child: _isSaving
                                  ? const CircularProgressIndicator(color: Colors.white)
                                  : PrimaryText(
                                'استمرار',
                                fontSize: 20.sp,
                                fontWeight: FontWeight.bold,
                                color: AppColors.white,
                              ),
                            ),
                          ),
                        ),
                        SizedBox(height: 10.h),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}