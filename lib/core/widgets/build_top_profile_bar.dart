import '../../data/services/app_progress_service.dart';
import '../imports/common_imports.dart';
import 'student_avatar.dart';

/// Shared greeting header used by quiz/challenge screens.
///
/// The greeting text is wrapped in [Expanded] with ellipsis so the bar can
/// never overflow horizontally on small screens or large font scales; the
/// optional [leading] widget (back button, ...) sits at the reading start and
/// [trailing] (title block, ...) at the reading end. Avatar and name come from
/// the unified student session, so they match «حسابي» and the dashboard.
Widget buildTopProfileBar({Widget? leading, Widget? trailing}) {
  return Padding(
    padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 8.h),
    child: Row(
      children: [
        if (leading != null) ...<Widget>[leading, AppSizes.w10],
        Expanded(
          child: ValueListenableBuilder<bool>(
            valueListenable: AppProgressService.instance.hasStudentSession,
            builder: (BuildContext context, bool _, Widget? child) {
              final String sessionName =
                  AppProgressService.instance.activeStudentDisplayName;
              return Row(
                children: [
                  Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.green7, width: 2.r),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.1),
                          blurRadius: 8.r,
                        ),
                      ],
                    ),
                    child: StudentAvatar(size: 56.r),
                  ),
                  AppSizes.w12,
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        PrimaryText(
                          'أهلاً بك $sessionName!',
                          fontSize: 18.sp,
                          fontWeight: FontWeight.w800,
                          color: AppColors.black,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        PrimaryText(
                          'المستوى 2',
                          fontSize: 13.sp,
                          fontWeight: FontWeight.w300,
                          color: AppColors.black,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
        ),
        AppSizes.w10,
        trailing ?? const SizedBox.shrink(),
      ],
    ),
  );
}
