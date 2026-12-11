import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/widgets/child_bottom_nav.dart';
import '../../../data/services/app_progress_service.dart';
import '../level_selection/view/level_selection_screen.dart';

class CharacterSelectionScreen extends StatefulWidget {
  const CharacterSelectionScreen({super.key});

  @override
  State<CharacterSelectionScreen> createState() =>
      _CharacterSelectionScreenState();
}

class _CharacterSelectionScreenState extends State<CharacterSelectionScreen> {
  int? _selectedIndex;
  bool _isSaving = false;

  final List<Map<String, dynamic>> _characters = [
    {'image': 'assets/images/boy1.png', 'color': const Color(0xFF5C7DA5)},
    {'image': 'assets/images/girl3.png', 'color': const Color(0xFFE9619B)},
    {'image': 'assets/images/boy2.png', 'color': const Color(0xFF26A69A)},
    {'image': 'assets/images/girl2.png', 'color': const Color(0xFFFCB150)},
  ];

  Future<void> _saveSelectionAndProceed() async {
    if (_selectedIndex == null) return;
    setState(() => _isSaving = true);
    try {
      // Unified avatar persistence (session + local storage + Firestore).
      await AppProgressService.instance.updateSelectedAvatar(
        _characters[_selectedIndex!]['image'] as String,
      );
      if (mounted) {
        // Skip the one-time grade selection when a grade is already saved.
        final bool hasGrade =
            AppProgressService.instance.hasCompletedGradeSelection;
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(
            builder: (context) => hasGrade
                ? const ChildShellScreen()
                : const LevelSelectionScreen(),
          ),
          (route) => false,
        );
      }
    } catch (e) {
      debugPrint("Error saving avatar: $e");
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Container(
            width: double.infinity,
            height: double.infinity,
            decoration: const BoxDecoration(
              image: DecorationImage(
                image: AssetImage('assets/images/55.png'),
                fit: BoxFit.cover,
              ),
            ),
          ),

          Container(color: Colors.white.withValues(alpha: 0.5)),

          SafeArea(
            child: Column(
              children: [
                SizedBox(height: 40.h),
                Text(
                  "بطلنا الصغير، اختر رفيقك لتنطلقا معاً!",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 22.sp,
                    fontWeight: FontWeight.bold,
                    fontFamily: 'Cairo',
                    color: Colors.black87,
                    // إضافة ظل للنص ليظهر بوضوح فوق الخلفية
                    shadows: [Shadow(color: Colors.white, blurRadius: 10.r)],
                  ),
                ),

                // توسيط الكاردات في المنتصف
                const Spacer(),

                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 20.w),
                  child: GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 20.w,
                      mainAxisSpacing: 30.h,
                      childAspectRatio:
                          0.70, // للحفاظ على طول الكارد كما في تصميمك
                    ),
                    itemCount: _characters.length,
                    itemBuilder: (context, index) {
                      bool isSelected = _selectedIndex == index;
                      return GestureDetector(
                        onTap: () => setState(() => _selectedIndex = index),
                        child: _buildCharacterCard(index, isSelected),
                      );
                    },
                  ),
                ),

                const Spacer(),

                // زر الانطلاق
                _buildSubmitButton(),
                SizedBox(height: 50.h),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCharacterCard(int index, bool isSelected) {
    return AnimatedScale(
      scale: isSelected ? 1.05 : 1.0,
      duration: const Duration(milliseconds: 200),
      child: Container(
        decoration: BoxDecoration(
          color: _characters[index]['color'],
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(
              80.r,
            ), // القوس العلوي الكبير المميز لتصميمك
            topRight: Radius.circular(80.r),
            bottomLeft: Radius.circular(20.r),
            bottomRight: Radius.circular(20.r),
          ),
          border: Border.all(
            color: isSelected ? Colors.white : Colors.transparent,
            width: 4.w,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.2),
              blurRadius: 15,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Stack(
          children: [
            Positioned.fill(
              child: Padding(
                padding: EdgeInsets.only(top: 15.h),
                child: Image.asset(
                  _characters[index]['image'],
                  fit: BoxFit.contain,
                  alignment: Alignment.bottomCenter,
                ),
              ),
            ),
            if (isSelected)
              Positioned(
                bottom: 12.h,
                right: 12.w,
                child: Container(
                  padding: EdgeInsets.all(2.r),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.check_circle,
                    color: _characters[index]['color'],
                    size: 28.sp,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildSubmitButton() {
    return InkWell(
      onTap: (_selectedIndex != null && !_isSaving)
          ? _saveSelectionAndProceed
          : null,
      child: Column(
        children: [
          Container(
            padding: EdgeInsets.symmetric(horizontal: 50.w, vertical: 15.h),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(35.r),
              boxShadow: [
                BoxShadow(
                  color: Colors.black12,
                  blurRadius: 15,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: _isSaving
                ? const CircularProgressIndicator()
                : Text(
                    "انطلق للمغامرة! 🚀",
                    style: TextStyle(
                      fontSize: 20.sp,
                      fontWeight: FontWeight.bold,
                      fontFamily: 'Cairo',
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}
