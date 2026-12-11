import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';

import '../../../core/grade/student_grade.dart';
import '../../../core/imports/common_imports.dart';
import '../../../core/routing/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/child_bottom_nav.dart';
import '../../../data/services/app_progress_service.dart';

class MyProfileScreen extends StatelessWidget {
  const MyProfileScreen({super.key});

  // نافذة تعديل اسم البطل (تدعم الكتابة بالعربية).
  void _showEditNameDialog(
    BuildContext context,
    String userId,
    String currentName,
  ) {
    final TextEditingController nameController = TextEditingController(
      text: currentName,
    );

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusLarge),
        ),
        title: const Text(
          'تعديل اسم البطل',
          textAlign: TextAlign.center,
          style: TextStyle(fontWeight: FontWeight.w800, fontFamily: 'Cairo'),
        ),
        content: TextField(
          controller: nameController,
          textAlign: TextAlign.right,
          textDirection: TextDirection.rtl,
          style: const TextStyle(fontFamily: 'Cairo'),
          decoration: InputDecoration(
            hintText: 'اكتب اسمك الجديد هنا',
            hintTextDirection: TextDirection.rtl,
            hintStyle: const TextStyle(fontFamily: 'Cairo'),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppSpacing.radiusSmall),
            ),
          ),
        ),
        actionsAlignment: MainAxisAlignment.center,
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(
              'إلغاء',
              style: TextStyle(color: Colors.grey, fontFamily: 'Cairo'),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: ChildColors.primaryOrange,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppSpacing.radiusSmall),
              ),
            ),
            onPressed: () async {
              final String newName = nameController.text.trim();
              if (newName.isNotEmpty) {
                final ScaffoldMessengerState messenger = ScaffoldMessenger.of(
                  context,
                );
                if (userId.isNotEmpty) {
                  try {
                    await FirebaseFirestore.instance
                        .collection('users')
                        .doc(userId)
                        .update({'displayName': newName});
                  } catch (_) {
                    // Offline: the local session name below still updates.
                  }
                }
                await AppProgressService.instance.updateSessionName(newName);

                if (!context.mounted) return;
                Navigator.pop(context);
                messenger.showSnackBar(
                  const SnackBar(
                    content: Text(
                      'تم تغيير الاسم بنجاح!',
                      style: TextStyle(fontFamily: 'Cairo'),
                    ),
                  ),
                );
              }
            },
            child: const Text(
              'حفظ التعديل',
              style: TextStyle(
                color: Colors.white,
                fontFamily: 'Cairo',
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _handleTab(int index) {
    if (index == 3) return;
    switch (index) {
      case 0:
        Get.toNamed(AppRoutes.dashboard);
        break;
      case 1:
        Get.toNamed(AppRoutes.challenges);
        break;
      case 2:
        Get.toNamed(AppRoutes.achievements);
        break;
    }
  }

  /// Null-safe user-document stream (null when Firebase is unavailable).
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

  @override
  Widget build(BuildContext context) {
    // Recognizes Firebase Auth users AND Firestore-student sessions.
    final String userId = AppProgressService.instance.effectiveUserId ?? '';
    final String sessionName =
        AppProgressService.instance.activeStudentDisplayName;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: ChildColors.softCreamBg,
        body: SafeArea(
          bottom: false,
          child: ValueListenableBuilder<AppProgressSnapshot>(
            valueListenable: AppProgressService.instance.progress,
            builder: (context, progress, _) {
              if (userId.isEmpty) {
                return _buildContent(
                  context,
                  userId: userId,
                  avatarAsset: '',
                  displayName: sessionName,
                  progress: progress,
                );
              }

              return StreamBuilder<DocumentSnapshot>(
                stream: _userStream(userId),
                builder: (context, snapshot) {
                  // Empty until the profile document supplies an avatar;
                  // ProfileAvatar/StudentAvatar prefer the live session
                  // selection and fall back to the face icon.
                  String avatarAsset = '';
                  String displayName = sessionName;
                  String gradeTitle = '';

                  if (snapshot.hasData && snapshot.data!.exists) {
                    final Map<String, dynamic> data =
                        snapshot.data!.data() as Map<String, dynamic>;
                    final Object? avatarUrl = data['avatarUrl'];
                    final Object? name = data['displayName'];
                    if (avatarUrl != null && avatarUrl.toString().isNotEmpty) {
                      avatarAsset = avatarUrl.toString();
                    }
                    if (name != null && name.toString().trim().isNotEmpty) {
                      displayName = name.toString();
                    }
                    gradeTitle = StudentGrade.titleForId(
                      data['selectedLevel'] ?? data['grade'],
                    );
                  }

                  return _buildContent(
                    context,
                    userId: userId,
                    avatarAsset: avatarAsset,
                    displayName: displayName,
                    progress: progress,
                    gradeTitle: gradeTitle,
                  );
                },
              );
            },
          ),
        ),
        bottomNavigationBar: ChildBottomNav(
          currentIndex: 3,
          onTabSelected: _handleTab,
        ),
      ),
    );
  }

  Widget _buildContent(
    BuildContext context, {
    required String userId,
    required String avatarAsset,
    required String displayName,
    required AppProgressSnapshot progress,
    String gradeTitle = '',
  }) {
    final double levelProgress = (progress.totalPoints / 1000)
        .clamp(0.0, 1.0)
        .toDouble();

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.screenPadding,
        AppSpacing.xs,
        AppSpacing.screenPadding,
        AppSpacing.sectionSpacing,
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              CustomCircleButton(
                icon: AppArrows.iconFor(
                  context,
                  direction: AppArrowDirection.back,
                ),
                isOutline: true,
                onTap: () => Get.back(),
              ),
              Text(
                'ملفي الشخصي',
                style: TextStyle(
                  fontSize: 20.sp,
                  fontWeight: FontWeight.w900,
                  color: ChildColors.textDark,
                ),
              ),
              CustomCircleButton(
                icon: Icons.edit_outlined,
                isOutline: false,
                onTap: () => _showEditNameDialog(context, userId, displayName),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.cardSpacing),
          // Unified avatar: session selection wins and updates live.
          Obx(() {
            final String sessionAvatar =
                AppProgressService.instance.sessionAvatar.value;
            return ProfileAvatar(
              imagePath: sessionAvatar.isNotEmpty ? sessionAvatar : avatarAsset,
              radius: 52,
            );
          }),
          const SizedBox(height: AppSpacing.sm),
          Text(
            displayName,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 24.sp,
              fontWeight: FontWeight.w900,
              color: ChildColors.textDark,
              fontFamily: 'Cairo',
            ),
          ),
          const SizedBox(height: AppSpacing.xxs),
          // Saved grade badge (falls back to the generic hero label until a
          // grade has been chosen); rebuilds live on grade changes.
          Obx(() {
            final String savedTitle = StudentGrade.titleForId(
              AppProgressService.instance.sessionGradeId.value,
            );
            final String label = savedTitle.isNotEmpty
                ? savedTitle
                : (gradeTitle.isNotEmpty ? gradeTitle : 'بطل التعلم');
            return Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
              decoration: BoxDecoration(
                color: ChildColors.primaryOrange.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  const Icon(
                    Icons.school_rounded,
                    size: 13,
                    color: ChildColors.primaryOrange,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    label,
                    style: TextStyle(
                      fontSize: 11.sp,
                      fontWeight: FontWeight.w700,
                      color: ChildColors.primaryOrange,
                    ),
                  ),
                ],
              ),
            );
          }),
          const SizedBox(height: AppSpacing.xxs),
          TextButton.icon(
            onPressed: () => Get.toNamed(
              AppRoutes.levelSelection,
              arguments: 'manual_switch',
            ),
            icon: const Icon(Icons.swap_horiz_rounded, size: 16),
            label: const Text('تغيير الصف الدراسي'),
            style: TextButton.styleFrom(
              foregroundColor: ChildColors.primaryOrange,
              textStyle: TextStyle(
                fontSize: 12.sp,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.cardSpacing),
          _buildBadgeShowcase(),
          const SizedBox(height: AppSpacing.cardSpacing),
          LevelProgressCard(
            progress: levelProgress,
            pointsText: '${progress.totalPoints}/1000 نقطة',
          ),
          const SizedBox(height: AppSpacing.cardSpacing),
          Row(
            children: [
              Expanded(
                child: StatCard(
                  title: '${progress.totalStars}',
                  subtitle: 'نجمة',
                  isMedal: false,
                  accentColor: ChildColors.sunnyYellow,
                ),
              ),
              const SizedBox(width: AppSpacing.elementSpacing),
              Expanded(
                child: StatCard(
                  title: '${progress.completedChallenges}',
                  subtitle: 'تحديات منجزة',
                  isMedal: true,
                  accentColor: ChildColors.grapePurple,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBadgeShowcase() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        vertical: AppSpacing.cardSpacing,
        horizontal: AppSpacing.cardSpacing,
      ),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: <Color>[Color(0xFFFFF7E8), Colors.white],
        ),
        borderRadius: BorderRadius.circular(AppSpacing.radiusLarge),
        border: Border.all(
          color: ChildColors.sunnyYellow.withValues(alpha: 0.30),
          width: 1.2,
        ),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.workspace_premium_rounded,
                color: ChildColors.primaryOrange,
                size: 20.sp,
              ),
              const SizedBox(width: 6),
              Text(
                'أوسمة الأبطال',
                style: TextStyle(
                  fontSize: 15.sp,
                  fontWeight: FontWeight.w800,
                  color: ChildColors.textDark,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          const StarRating(
            color: ChildColors.primaryOrange,
            largeStarSize: 58,
            smallStarSize: 40,
            bottomPadding: 8,
          ),
        ],
      ),
    );
  }
}
