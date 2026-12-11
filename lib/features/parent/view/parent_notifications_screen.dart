import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/subject_palette.dart';
import '../controllers/parent_controller.dart';
import '../models/parent_models.dart';
import '../widgets/parent_card.dart';
import '../widgets/parent_filter_chip.dart';
import '../widgets/parent_page.dart';

/// Notifications centre fed by real teacher notes from Firestore.
///
/// Every card shows the subject badge, the teacher name and the child it is
/// about, and can be marked read with a calm success animation.
class ParentNotificationsScreen extends GetView<ParentController> {
  const ParentNotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ParentPage(
      title: 'الإشعارات',
      subtitle: 'ملاحظات المعلمين وتحديثات الأبناء',
      showBack: true,
      child: ListView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.screenPadding,
          AppSpacing.sm,
          AppSpacing.screenPadding,
          AppSpacing.sectionSpacing,
        ),
        children: <Widget>[
          Obx(() {
            return Row(
              children: <Widget>[
                // Chips scroll horizontally if space is tight (small screens
                // or large font scales) instead of overflowing the row.
                Expanded(
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: <Widget>[
                        ParentFilterChip(
                          label: 'الكل',
                          selected: !controller.showUnreadOnly.value,
                          onTap: () => controller.setUnreadFilter(false),
                        ),
                        const SizedBox(width: AppSpacing.xs),
                        ParentFilterChip(
                          label: 'غير المقروءة',
                          selected: controller.showUnreadOnly.value,
                          onTap: () => controller.setUnreadFilter(true),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.xs),
                TextButton(
                  onPressed: controller.unreadCount > 0
                      ? controller.markAllNotificationsRead
                      : null,
                  style: TextButton.styleFrom(
                    foregroundColor: ParentColors.royalBlue,
                    disabledForegroundColor: ParentColors.mutedText,
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    textStyle: const TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  child: const Text('تحديد الكل كمقروء'),
                ),
              ],
            );
          }),
          const SizedBox(height: AppSpacing.sm),
          Obx(() {
            final List<ParentNotification> visible =
                controller.visibleNotifications;
            if (visible.isEmpty) {
              return _EmptyNotifications(
                isFiltered: controller.showUnreadOnly.value,
              );
            }
            return _GroupedNotifications(
              notifications: visible,
              onToggleRead: controller.toggleNotificationRead,
            );
          }),
        ],
      ),
    );
  }
}

class _GroupedNotifications extends StatelessWidget {
  const _GroupedNotifications({
    required this.notifications,
    required this.onToggleRead,
  });

  final List<ParentNotification> notifications;
  final ValueChanged<String> onToggleRead;

  static const List<String> _groupOrder = <String>[
    'اليوم',
    'أمس',
    'هذا الأسبوع',
    'أقدم',
  ];

  @override
  Widget build(BuildContext context) {
    // Preserve the incoming (newest-first) order while grouping.
    final List<String> groups = <String>[];
    for (final ParentNotification item in notifications) {
      if (!groups.contains(item.groupLabel)) {
        groups.add(item.groupLabel);
      }
    }
    groups.sort((String a, String b) {
      final int indexA = _groupOrder.indexOf(a);
      final int indexB = _groupOrder.indexOf(b);
      return (indexA == -1 ? _groupOrder.length : indexA).compareTo(
        indexB == -1 ? _groupOrder.length : indexB,
      );
    });

    final List<Widget> children = <Widget>[];
    for (final String group in groups) {
      final List<ParentNotification> items = notifications
          .where((ParentNotification item) => item.groupLabel == group)
          .toList();
      if (items.isEmpty) continue;

      children.add(
        Padding(
          padding: EdgeInsets.only(
            top: children.isEmpty ? 0 : AppSpacing.cardSpacing,
            bottom: AppSpacing.xs,
          ),
          child: Row(
            children: <Widget>[
              Text(
                group,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  color: ParentColors.deepNavy,
                ),
              ),
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: ParentColors.border.withValues(alpha: 0.6),
                  borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
                ),
                child: Text(
                  '${items.length}',
                  style: const TextStyle(
                    fontSize: 9,
                    fontWeight: FontWeight.w800,
                    color: ParentColors.slateText,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              const Expanded(child: Divider(color: ParentColors.border)),
            ],
          ),
        ),
      );

      for (final ParentNotification item in items) {
        children.add(
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.xs),
            child: _NotificationCard(
              notification: item,
              onToggleRead: () => onToggleRead(item.id),
            ),
          ),
        );
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: children,
    );
  }
}

class _NotificationCard extends StatelessWidget {
  const _NotificationCard({
    required this.notification,
    required this.onToggleRead,
  });

  final ParentNotification notification;
  final VoidCallback onToggleRead;

  @override
  Widget build(BuildContext context) {
    final bool isRead = notification.isRead;
    final Color subjectColor = notification.subjectColor;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 240),
      curve: Curves.easeOut,
      child: ParentCard(
        onTap: onToggleRead,
        padding: const EdgeInsets.all(12),
        borderColor: isRead
            ? ParentColors.border
            : subjectColor.withValues(alpha: 0.30),
        showShadow: !isRead,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: notification.subjectSurface,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    notification.subjectIcon,
                    size: 20,
                    color: subjectColor,
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Row(
                        children: <Widget>[
                          Expanded(
                            child: Text(
                              notification.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: isRead
                                    ? FontWeight.w600
                                    : FontWeight.w800,
                                color: isRead
                                    ? ParentColors.slateText
                                    : ParentColors.deepNavy,
                              ),
                            ),
                          ),
                          AnimatedSwitcher(
                            duration: const Duration(milliseconds: 220),
                            child: isRead
                                ? const SizedBox(
                                    key: ValueKey<String>('read'),
                                    width: 7,
                                    height: 7,
                                  )
                                : Container(
                                    key: const ValueKey<String>('unread'),
                                    width: 7,
                                    height: 7,
                                    decoration: BoxDecoration(
                                      color: subjectColor,
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Wrap(
                        spacing: 5,
                        runSpacing: 4,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: <Widget>[
                          _SubjectBadge(
                            label: notification.subjectLabel,
                            color: subjectColor,
                            surface: notification.subjectSurface,
                          ),
                          if (notification.childName != null &&
                              notification.childName!.trim().isNotEmpty)
                            _MetaBadge(
                              icon: Icons.child_care_rounded,
                              label: notification.childName!,
                            ),
                          if (notification.teacherName != null &&
                              notification.teacherName!.trim().isNotEmpty)
                            _MetaBadge(
                              icon: Icons.person_outline_rounded,
                              label: notification.teacherName!,
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              notification.message,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w500,
                color: isRead ? ParentColors.mutedText : ParentColors.slateText,
                height: 1.6,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: <Widget>[
                const Icon(
                  Icons.schedule_rounded,
                  size: 11,
                  color: ParentColors.mutedText,
                ),
                const SizedBox(width: 3),
                Text(
                  notification.timeLabel,
                  style: const TextStyle(
                    fontSize: 9.5,
                    fontWeight: FontWeight.w500,
                    color: ParentColors.mutedText,
                  ),
                ),
                const Spacer(),
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 220),
                  child: Text(
                    isRead ? 'مقروءة' : 'تحديد كمقروءة',
                    key: ValueKey<String>('read-state-$isRead'),
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      color: isRead
                          ? ParentColors.mutedText
                          : ParentColors.royalBlue,
                    ),
                  ),
                ),
                if (!isRead) ...<Widget>[
                  const SizedBox(width: 3),
                  Icon(
                    Icons.mark_email_read_outlined,
                    size: 13,
                    color: subjectColor,
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _SubjectBadge extends StatelessWidget {
  const _SubjectBadge({
    required this.label,
    required this.color,
    required this.surface,
  });

  final String label;
  final Color color;
  final Color surface;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
        border: Border.all(color: color.withValues(alpha: 0.30)),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 9,
          fontWeight: FontWeight.w800,
          color: color,
        ),
      ),
    );
  }
}

class _MetaBadge extends StatelessWidget {
  const _MetaBadge({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Icon(icon, size: 11, color: ParentColors.mutedText),
        const SizedBox(width: 2),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 120),
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 9.5,
              fontWeight: FontWeight.w600,
              color: ParentColors.mutedText,
            ),
          ),
        ),
      ],
    );
  }
}

class _EmptyNotifications extends StatelessWidget {
  const _EmptyNotifications({this.isFiltered = false});

  final bool isFiltered;

  @override
  Widget build(BuildContext context) {
    return ParentCard(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.xl,
      ),
      child: Column(
        children: <Widget>[
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: SubjectPalette.surface(SubjectPalette.arabic),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.notifications_none_rounded,
              size: 24,
              color: ParentColors.royalBlue,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            isFiltered ? 'لا توجد إشعارات غير مقروءة' : 'لا توجد إشعارات بعد',
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w800,
              color: ParentColors.deepNavy,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            isFiltered
                ? 'لقد اطّلعت على كل التحديثات الجديدة.'
                : 'ستظهر هنا ملاحظات المعلمين حول أبنائك فور وصولها.',
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 11, color: ParentColors.mutedText),
          ),
        ],
      ),
    );
  }
}
