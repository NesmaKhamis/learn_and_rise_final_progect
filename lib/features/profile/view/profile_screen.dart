import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/grade/student_grade.dart';
import '../../../core/imports/common_imports.dart';
import '../../../core/routing/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/child_bottom_nav.dart';
import '../../../core/widgets/student_avatar.dart';
import '../../../data/services/app_progress_service.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key, this.showBottomNav = true});

  /// When hosted inside [ChildShellScreen] the shared shell already renders a
  /// bottom navigation bar, so this flag avoids stacking two of them.
  final bool showBottomNav;

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: ChildColors.softCreamBg,
        body: SafeArea(
          bottom: false,
          // Rebuilds the moment a student session is established or cleared,
          // so «حسابي» recognizes the login immediately.
          child: ValueListenableBuilder<bool>(
            valueListenable: AppProgressService.instance.hasStudentSession,
            builder: (BuildContext context, bool _, Widget? child) {
              final String userId =
                  AppProgressService.instance.effectiveUserId ?? '';
              if (userId.isEmpty) {
                return _buildSignedOutState(context);
              }
              return Column(
                children: [
                  _buildHeader(userId),
                  _buildStatsRow(),
                  Expanded(
                    child: SingleChildScrollView(
                      physics: const BouncingScrollPhysics(),
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.screenPadding,
                        AppSpacing.xs,
                        AppSpacing.screenPadding,
                        AppSpacing.sectionSpacing,
                      ),
                      child: _buildMenu(context),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
        bottomNavigationBar: showBottomNav
            ? ChildBottomNav(currentIndex: 3, onTabSelected: _handleTab)
            : null,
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

  // ---------------------------------------------------------------------------
  // Header + menu
  // ---------------------------------------------------------------------------

  /// Null-safe user-document stream (null when Firebase is unavailable,
  /// e.g. in tests — the header then falls back to the session name).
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

  /// Live points & stars chips under the header; rebuilds on every award.
  Widget _buildStatsRow() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.screenPadding,
        AppSpacing.xs,
        AppSpacing.screenPadding,
        AppSpacing.xxs,
      ),
      child: ValueListenableBuilder<AppProgressSnapshot>(
        valueListenable: AppProgressService.instance.progress,
        builder: (BuildContext context, AppProgressSnapshot progress, _) {
          return Row(
            children: <Widget>[
              Expanded(
                child: _buildStatChip(
                  icon: Icons.stars_rounded,
                  iconColor: ChildColors.sunnyYellow,
                  value: '${progress.totalPoints}',
                  label: 'نقطة',
                ),
              ),
              const SizedBox(width: AppSpacing.elementSpacing),
              Expanded(
                child: _buildStatChip(
                  icon: Icons.star_rounded,
                  iconColor: ChildColors.primaryOrange,
                  value: '${progress.totalStars}',
                  label: 'نجمة',
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildStatChip({
    required IconData icon,
    required Color iconColor,
    required String value,
    required String label,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.elementSpacing,
        vertical: AppSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: ChildColors.cardWhite,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLarge),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          Icon(icon, color: iconColor, size: 20),
          const SizedBox(width: AppSpacing.xs),
          Text(
            '$value $label',
            style: TextStyle(
              fontSize: 14.sp,
              fontWeight: FontWeight.w800,
              color: ChildColors.textDark,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(String userId) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.screenPadding,
        AppSpacing.xs,
        AppSpacing.screenPadding,
        AppSpacing.xxs,
      ),
      child: StreamBuilder<DocumentSnapshot>(
        stream: _userStream(userId),
        builder: (context, snapshot) {
          // Empty until the profile document supplies an avatarUrl; the
          // session selection (inside StudentAvatar) wins reactively.
          String avatarAsset = '';
          String displayName =
              AppProgressService.instance.activeStudentDisplayName;

          String profileGradeTitle = '';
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
            profileGradeTitle = StudentGrade.titleForId(
              data['selectedLevel'] ?? data['grade'],
            );
          }

          return Container(
            padding: const EdgeInsets.all(AppSpacing.cardSpacing),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topRight,
                end: Alignment.bottomLeft,
                colors: <Color>[Colors.white, Color(0xFFFFF6E9)],
              ),
              borderRadius: BorderRadius.circular(AppSpacing.radiusLarge),
              boxShadow: [
                BoxShadow(
                  color: ChildColors.primaryOrange.withValues(alpha: 0.10),
                  blurRadius: 22,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(3),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: ChildColors.primaryOrange.withValues(alpha: 0.28),
                      width: 2.5,
                    ),
                  ),
                  // Unified avatar: the locally selected session avatar wins
                  // and updates live; falls back to the profile document,
                  // then to the clean face icon.
                  child: StudentAvatar(size: 60.w, fallbackPath: avatarAsset),
                ),
                const SizedBox(width: AppSpacing.elementSpacing),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'مرحباً، $displayName',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 17.sp,
                          fontWeight: FontWeight.w800,
                          color: ChildColors.textDark,
                          height: 1.2,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'هيا نكمل رحلة التعلم معاً',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12.sp,
                          fontWeight: FontWeight.w500,
                          color: ChildColors.textMuted,
                        ),
                      ),
                      const SizedBox(height: 5),
                      _buildGradeBadge(profileGradeTitle),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.xs),
                Container(
                  width: 42.w,
                  height: 42.w,
                  decoration: BoxDecoration(
                    color: ChildColors.sunnyYellow.withValues(alpha: 0.18),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.auto_awesome_rounded,
                    color: ChildColors.primaryOrange,
                    size: 22.sp,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  /// Saved-grade badge in the «حسابي» header. The reactive session grade
  /// wins; the Firestore profile grade is the fallback; nothing renders
  /// until a grade has actually been chosen.
  Widget _buildGradeBadge(String profileGradeTitle) {
    return Obx(() {
      final String gradeId = AppProgressService.instance.sessionGradeId.value;
      final String title = StudentGrade.titleForId(gradeId).isNotEmpty
          ? StudentGrade.titleForId(gradeId)
          : profileGradeTitle;
      if (title.isEmpty) return const SizedBox.shrink();
      return Align(
        alignment: AlignmentDirectional.centerStart,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
          decoration: BoxDecoration(
            color: ChildColors.primaryOrange.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              const Icon(
                Icons.school_rounded,
                size: 12,
                color: ChildColors.primaryOrange,
              ),
              const SizedBox(width: 3),
              Text(
                title,
                style: TextStyle(
                  fontSize: 10.sp,
                  fontWeight: FontWeight.w800,
                  color: ChildColors.primaryOrange,
                ),
              ),
            ],
          ),
        ),
      );
    });
  }

  Widget _buildMenu(BuildContext context) {
    final List<Widget> items = [
      _buildMenuItem(
        title: 'ملفي الشخصي',
        icon: Icons.person_outline_rounded,
        accentColor: ChildColors.skyBlue,
        onTap: () => Get.toNamed(AppRoutes.myProfile),
      ),
      _buildMenuItem(
        title: 'تغيير الشخصية',
        icon: Icons.face_retouching_natural_rounded,
        accentColor: ChildColors.coralRed,
        onTap: () =>
            Get.toNamed(AppRoutes.avatarSelection, arguments: 'manual_switch'),
      ),
      _buildMenuItem(
        title: 'تغيير الصف الدراسي',
        icon: Icons.school_rounded,
        accentColor: ChildColors.primaryOrange,
        onTap: () =>
            Get.toNamed(AppRoutes.levelSelection, arguments: 'manual_switch'),
      ),
      _buildMenuItem(
        title: 'إعدادات التطبيق',
        icon: Icons.settings_outlined,
        accentColor: ChildColors.grapePurple,
        onTap: () => _showSettingsDialog(context),
      ),
      _buildMenuItem(
        title: 'شارك التطبيق',
        icon: Icons.share_outlined,
        accentColor: ChildColors.mintGreen,
        onTap: _shareApp,
      ),
      _buildMenuItem(
        title: 'تقييم التطبيق',
        icon: Icons.star_outline_rounded,
        accentColor: ChildColors.sunnyYellow,
        onTap: _rateApp,
      ),
      _buildMenuItem(
        title: 'تسجيل الخروج',
        icon: Icons.logout_rounded,
        accentColor: ChildColors.coralRed,
        onTap: () => _handleLogout(context),
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (int i = 0; i < items.length; i++) ...[
          items[i],
          if (i != items.length - 1)
            const SizedBox(height: AppSpacing.elementSpacing),
        ],
      ],
    );
  }

  Widget _buildMenuItem({
    required String title,
    required IconData icon,
    required Color accentColor,
    required VoidCallback onTap,
  }) {
    return MenuTile(
      title: title,
      icon: icon,
      accentColor: accentColor,
      onTap: onTap,
    );
  }

  // ---------------------------------------------------------------------------
  // Signed-out fallback
  // ---------------------------------------------------------------------------

  Widget _buildSignedOutState(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.screenPadding),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.person_off_outlined,
              size: 64.sp,
              color: ChildColors.textMuted,
            ),
            const SizedBox(height: AppSpacing.cardSpacing),
            Text(
              'لم يتم تسجيل الدخول بعد',
              style: TextStyle(
                fontSize: 18.sp,
                fontWeight: FontWeight.w800,
                color: ChildColors.textDark,
              ),
            ),
            const SizedBox(height: AppSpacing.xxs),
            Text(
              'سجّل الدخول لتعرض ملفك وإنجازاتك.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13.sp, color: ChildColors.textMuted),
            ),
            const SizedBox(height: AppSpacing.lg),
            ElevatedButton(
              onPressed: () => Get.offAllNamed(AppRoutes.userSelection),
              style: ElevatedButton.styleFrom(
                backgroundColor: ChildColors.primaryOrange,
                foregroundColor: Colors.white,
                elevation: 0,
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.lg,
                  vertical: AppSpacing.sm,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppSpacing.radiusMedium),
                ),
              ),
              child: Text(
                'الذهاب لتسجيل الدخول',
                style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.w800),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Actions
  // ---------------------------------------------------------------------------

  void _handleLogout(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppSpacing.radiusLarge),
          ),
          title: const Text(
            'تسجيل الخروج',
            textAlign: TextAlign.center,
            style: TextStyle(fontWeight: FontWeight.w800),
          ),
          content: const Text(
            'هل أنت متأكد أنك تريد تسجيل الخروج؟',
            textAlign: TextAlign.center,
          ),
          actionsAlignment: MainAxisAlignment.center,
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('إلغاء'),
            ),
            TextButton(
              onPressed: () async {
                Navigator.pop(dialogContext);
                await AppProgressService.instance.signOutSession();
                Get.offAllNamed(AppRoutes.userSelection);
              },
              child: const Text(
                'خروج',
                style: TextStyle(
                  color: ChildColors.coralRed,
                  fontWeight: FontWeight.w800,
                ),
              ),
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
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppSpacing.radiusLarge),
          ),
          title: const Text(
            'إعدادات التطبيق',
            textAlign: TextAlign.center,
            style: TextStyle(fontWeight: FontWeight.w800),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                secondary: const Icon(
                  Icons.notifications_active_outlined,
                  color: ChildColors.primaryOrange,
                ),
                title: const Text('الإشعارات'),
                value: true,
                onChanged: (_) {},
              ),
              const ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Icon(
                  Icons.language_rounded,
                  color: ChildColors.skyBlue,
                ),
                title: Text('اللغة'),
                trailing: Text('العربية'),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('إغلاق'),
            ),
          ],
        );
      },
    );
  }

  Future<void> _shareApp() async {
    await SharePlus.instance.share(
      ShareParams(
        text:
            'تطبيق تعليمي رائع للأطفال! حمل التطبيق الآن واستمتع بتعلم الرياضيات واللغة العربية بطريقة ممتعة.',
        subject: 'تطبيق تعليمي',
        title: 'تطبيق تعليمي',
      ),
    );
  }

  Future<void> _rateApp() async {
    const String appUrl =
        'https://play.google.com/store/apps/details?id=com.example.learn_and_rise';
    final Uri uri = Uri.parse(appUrl);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }
}
