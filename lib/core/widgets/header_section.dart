import 'package:cloud_firestore/cloud_firestore.dart';

import '../../data/services/app_progress_service.dart';
import '../imports/common_imports.dart';
import 'student_avatar.dart';

class HeaderSection extends StatelessWidget {
  const HeaderSection({super.key});

  /// Null-safe user-document stream keyed by the active session id
  /// (Firebase Auth uid or Firestore-student session).
  Stream<DocumentSnapshot>? _userStream(String userId) {
    if (userId.isEmpty) return null;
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
    final String userId = AppProgressService.instance.effectiveUserId ?? '';

    return StreamBuilder<DocumentSnapshot>(
      stream: _userStream(userId),
      builder: (context, snapshot) {
        // Session-first defaults so the header matches «حسابي» immediately,
        // even before/offline the Firestore document loads.
        // StudentAvatar prefers the live session selection; this fallback
        // is only the Firestore profile avatar (empty = clean icon).
        String avatarAsset = '';
        String displayName =
            AppProgressService.instance.activeStudentDisplayName;

        if (snapshot.hasData && snapshot.data!.exists) {
          final data = snapshot.data!.data() as Map<String, dynamic>;

          if (data['avatarUrl'] != null &&
              data['avatarUrl'].toString().isNotEmpty &&
              AppProgressService.instance.sessionAvatar.value.isEmpty) {
            avatarAsset = data['avatarUrl'].toString();
          }
          if (data['displayName'] != null &&
              data['displayName'].toString().isNotEmpty) {
            displayName = data['displayName'].toString();
          }
        }

        return Row(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: const Color(
                    0xFF8BC34A,
                  ).withValues(alpha: 0.5), // لون أخضر خفيف ليناسب التصميم
                  width: 2,
                ),
              ),
              // عرض صورة البطل التي اختارها الطالب (موحدة عبر كل الشاشات)
              child: StudentAvatar(size: 60.r, fallbackPath: avatarAsset),
            ),
            AppSizes.w10,
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  PrimaryText(
                    'أهلاً بك $displayName!', // عرض اسم الطالب المعدل
                    fontSize: 20.sp,
                    fontWeight: FontWeight.w700,
                    color: AppColors.black,
                    heightText: 1.2.h,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    'المستوى 1',
                    style: TextStyle(
                      fontSize: 12.sp,
                      fontWeight: FontWeight.w500,
                      color: AppColors.black,
                      fontFamily: 'Cairo', // لضمان ظهور النص العربي بشكل جميل
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}
