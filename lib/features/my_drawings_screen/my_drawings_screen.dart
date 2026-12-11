import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../core/routing/app_routes.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/widgets/app_arrow.dart';
import '../../core/widgets/child_bottom_nav.dart';
import '../../data/services/app_progress_service.dart';

class MyDrawingsScreen extends StatelessWidget {
  const MyDrawingsScreen({super.key, this.showBottomNav = true});

  /// When hosted inside [ChildShellScreen] the shell already renders the
  /// bottom navigation bar, so it is hidden here (and the back arrow is
  /// dropped) to avoid stacking two bars. Standalone instances show the
  /// bar with tab 2 («إنجازاتي») highlighted.
  final bool showBottomNav;

  void _handleTab(int index) {
    switch (index) {
      case 0:
        Get.toNamed(AppRoutes.dashboard);
        break;
      case 1:
        Get.toNamed(AppRoutes.challenges);
        break;
      case 2:
        // The gallery is no longer the tab destination; «إنجازاتي» now
        // opens the badges & level screen (drawings stay reachable here
        // via the hub / Home quick card).
        Get.toNamed(AppRoutes.achievements);
        break;
      case 3:
        Get.toNamed(AppRoutes.profile);
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    // Firebase Auth uid or Firestore-student session id.
    final String userId = AppProgressService.instance.effectiveUserId ?? '';

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: const Color(0xFFF8F9FE),
        bottomNavigationBar: showBottomNav
            ? ChildBottomNav(currentIndex: 2, onTabSelected: _handleTab)
            : null,
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          leading: showBottomNav
              ? IconButton(
                  icon: const AppArrowIcon(
                    direction: AppArrowDirection.back,
                    color: Colors.black,
                    size: AppArrowSizes.md,
                  ),
                  onPressed: () => Get.back(),
                )
              : null,
          title: const Text(
            'معرض إبداعاتي 🎨',
            style: TextStyle(
              fontFamily: 'Tajawal',
              fontWeight: FontWeight.bold,
              color: Colors.black,
            ),
          ),
          centerTitle: true,
        ),
        body: userId.isEmpty
            ? const _EmptyGalleryState(
                icon: Icons.lock_outline_rounded,
                message: 'يرجى تسجيل الدخول أولاً',
                subtitle: 'سجّل دخولك لعرض رسوماتك المحفوظة هنا.',
              )
            : StreamBuilder<DocumentSnapshot>(
                stream: _userStream(userId),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  if (!snapshot.hasData || !snapshot.data!.exists) {
                    return _EmptyGalleryState(
                      icon: Icons.palette_outlined,
                      message: 'ابدأ برسم أول لوحة لك!',
                      subtitle: 'اضغط الزر بالأسفل وابدأ أول إبداع لك.',
                      actionLabel: 'ابدأ الرسم الآن',
                      onAction: () => Get.toNamed(AppRoutes.drawingHub),
                    );
                  }

                  var userData = snapshot.data!.data() as Map<String, dynamic>;
                  List<dynamic> drawings = userData['drawings'] ?? [];

                  if (drawings.isEmpty) {
                    return _EmptyGalleryState(
                      icon: Icons.palette_outlined,
                      message: 'لا توجد رسومات محفوظة حالياً',
                      subtitle: 'لوحتك الأولى بانتظار لمساتك المبدعة!',
                      actionLabel: 'ابدأ الرسم الآن',
                      onAction: () => Get.toNamed(AppRoutes.drawingHub),
                    );
                  }

                  return GridView.builder(
                    padding: const EdgeInsets.all(AppSpacing.screenPadding),
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: AppSpacing.sm.w,
                      mainAxisSpacing: AppSpacing.sm.h,
                      childAspectRatio: 0.86,
                    ),
                    itemCount: drawings.length,
                    itemBuilder: (context, index) {
                      String drawingData = drawings[index];

                      return Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20.r),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.05),
                              blurRadius: 8,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: Column(
                          children: [
                            Expanded(
                              child: ClipRRect(
                                borderRadius: BorderRadius.vertical(
                                  top: Radius.circular(17.r),
                                ),
                                child: _buildDrawingImage(drawingData),
                              ),
                            ),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                              children: [
                                IconButton(
                                  icon: const Icon(
                                    Icons.edit,
                                    color: Colors.blueAccent,
                                    size: 20,
                                  ),
                                  onPressed: () {
                                    Get.toNamed(
                                      AppRoutes.drawing,
                                      arguments: <String, Object?>{
                                        'initialImageData': drawingData,
                                        'drawingIndex': index,
                                      },
                                    );
                                  },
                                ),
                                IconButton(
                                  icon: const Icon(
                                    Icons.delete_forever,
                                    color: Colors.redAccent,
                                    size: 20,
                                  ),
                                  onPressed: () => _confirmDelete(
                                    context,
                                    userId,
                                    drawingData,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      );
                    },
                  );
                },
              ),
      ),
    );
  }

  /// Null-safe stream (null when Firebase is unavailable — the gallery
  /// then shows its clean empty state instead of crashing offline).
  Stream<DocumentSnapshot>? _userStream(String userId) {
    try {
      return FirebaseFirestore.instance
          .collection('users')
          .doc(userId)
          .snapshots();
    } catch (_) {
      return null;
    }
  }

  void _confirmDelete(BuildContext context, String userId, String drawingData) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('حذف الرسمة'),
        content: const Text('هل أنت متأكد أنك تريد حذف هذه الرسمة؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('إلغاء'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              await _deleteDrawing(userId, drawingData);
            },
            child: const Text('حذف', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  Future<void> _deleteDrawing(String userId, String drawingData) async {
    try {
      await FirebaseFirestore.instance.collection('users').doc(userId).update({
        'drawings': FieldValue.arrayRemove([drawingData]),
      });
    } catch (e) {
      debugPrint("خطأ في الحذف: $e");
    }
  }

  Widget _buildDrawingImage(String data) {
    try {
      return Image.memory(
        base64Decode(data),
        fit: BoxFit.cover,
        errorBuilder: (c, e, s) => const Icon(Icons.broken_image),
      );
    } catch (e) {
      return const Icon(Icons.error);
    }
  }
}

/// Clean empty state for the gallery: soft tinted icon circle, message,
/// subtitle, and an optional call-to-action button.
class _EmptyGalleryState extends StatelessWidget {
  const _EmptyGalleryState({
    required this.icon,
    required this.message,
    required this.subtitle,
    this.actionLabel,
    this.onAction,
  });

  final IconData icon;
  final String message;
  final String subtitle;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.screenPadding,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Container(
              width: 84,
              height: 84,
              decoration: BoxDecoration(
                color: const Color(0xFF8EDFFF).withValues(alpha: 0.25),
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 3),
                boxShadow: <BoxShadow>[
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Icon(icon, size: 42, color: Colors.grey[600]),
            ),
            const SizedBox(height: AppSpacing.cardSpacing),
            Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'Tajawal',
                fontSize: 18.sp,
                fontWeight: FontWeight.w800,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'Tajawal',
                fontSize: 13.sp,
                color: Colors.grey[600],
                height: 1.5,
              ),
            ),
            if (actionLabel != null) ...<Widget>[
              const SizedBox(height: AppSpacing.sectionSpacing),
              SizedBox(
                height: 44,
                child: ElevatedButton.icon(
                  onPressed: onAction,
                  icon: const Icon(Icons.brush_rounded, size: 18),
                  label: Text(
                    actionLabel!,
                    style: TextStyle(
                      fontFamily: 'Tajawal',
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    foregroundColor: Colors.white,
                    backgroundColor: Colors.orange,
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.sectionSpacing,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(
                        AppSpacing.radiusMedium,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
