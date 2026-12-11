import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/student_avatar.dart';
import '../controllers/parent_controller.dart';
import '../models/parent_models.dart';
import '../widgets/add_child_dialog.dart';
import '../widgets/parent_card.dart';
import '../widgets/parent_page.dart';
import '../widgets/parent_section_header.dart';
import '../widgets/remove_child_dialog.dart';

/// Children management plus screen-time and content controls.
class ParentControlsScreen extends GetView<ParentController> {
  const ParentControlsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ParentPage(
      title: 'إدارة الأبناء والتحكم',
      subtitle: 'الحسابات والقيود الأسرية',
      navIndex: 3,
      child: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.screenPadding,
          AppSpacing.sm,
          AppSpacing.screenPadding,
          AppSpacing.sectionSpacing,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            const ParentSectionHeader(
              title: 'الأبناء المرتبطون',
              subtitle: 'الحسابات التي يمكنك متابعتها',
            ),
            const SizedBox(height: AppSpacing.sm),
            Obx(() {
              return Column(
                children: List<Widget>.generate(controller.children.length, (
                  int index,
                ) {
                  final ParentChild child = controller.children[index];
                  return Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.xs),
                    child: _ChildAccountCard(
                      child: child,
                      isActive: controller.activeChildIndex.value == index,
                      onSelect: () => controller.selectChild(index),
                      onCopy: () => controller.copyLoginCode(child.loginCode),
                      onRemove: child.id == 'none'
                          ? null
                          : () => removeChildWithFeedback(
                              context,
                              controller,
                              child,
                            ),
                    ),
                  );
                }),
              );
            }),
            const SizedBox(height: AppSpacing.xs),
            SizedBox(
              height: 44,
              child: OutlinedButton.icon(
                onPressed: () => showAddChildDialog(context, controller),
                style: OutlinedButton.styleFrom(
                  foregroundColor: ParentColors.royalBlue,
                  side: const BorderSide(
                    color: ParentColors.royalBlue,
                    width: 1.3,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppSpacing.radiusSmall),
                  ),
                  textStyle: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                icon: const Icon(Icons.person_add_alt_1_rounded, size: 18),
                label: const Text('إضافة طفل جديد'),
              ),
            ),
            const SizedBox(height: AppSpacing.sectionSpacing),
            const ParentSectionHeader(
              title: 'وقت الشاشة والتحكم',
              subtitle: 'حدود الاستخدام اليومي للطفل',
            ),
            const SizedBox(height: AppSpacing.sm),
            _ScreenTimeCard(controller: controller),
            const SizedBox(height: AppSpacing.sectionSpacing),
            const ParentSectionHeader(
              title: 'ظهور المواد',
              subtitle: 'تحكم في المحتوى المتاح داخل حساب الطفل',
            ),
            const SizedBox(height: AppSpacing.sm),
            Obx(() {
              final List<String> subjects = controller.subjectVisibility.keys
                  .toList();
              return ParentCard(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.cardSpacing,
                  vertical: AppSpacing.xs,
                ),
                child: Column(
                  children: List<Widget>.generate(subjects.length, (int index) {
                    final String subject = subjects[index];
                    final bool isVisible =
                        controller.subjectVisibility[subject] ?? true;
                    return Column(
                      children: <Widget>[
                        if (index != 0)
                          const Divider(color: ParentColors.border, height: 1),
                        _SubjectSwitchRow(
                          subject: subject,
                          color: _subjectColor(controller, subject),
                          value: isVisible,
                          onChanged: (bool value) => controller
                              .toggleSubjectVisibility(subject, value),
                        ),
                      ],
                    );
                  }),
                ),
              );
            }),
            const SizedBox(height: AppSpacing.cardSpacing),
            const _ControlsNote(),
          ],
        ),
      ),
    );
  }
}

Color _subjectColor(ParentController controller, String subject) {
  for (final ParentSubjectReport report in controller.subjectReports) {
    if (report.name == subject) return report.color;
  }
  return ParentColors.slateText;
}

class _ChildAccountCard extends StatelessWidget {
  const _ChildAccountCard({
    required this.child,
    required this.isActive,
    required this.onSelect,
    required this.onCopy,
    this.onRemove,
  });

  final ParentChild child;
  final bool isActive;
  final VoidCallback onSelect;
  final VoidCallback onCopy;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    return ParentCard(
      onTap: onSelect,
      padding: const EdgeInsets.all(12),
      borderColor: isActive
          ? ParentColors.royalBlue.withValues(alpha: 0.30)
          : ParentColors.border,
      child: Row(
        children: <Widget>[
          Container(
            width: 44,
            height: 44,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: child.accent.withValues(alpha: 0.13),
              borderRadius: BorderRadius.circular(14),
            ),
            child: child.avatarPath != null && child.avatarPath!.isNotEmpty
                ? StudentAvatar(
                    size: 44,
                    fallbackPath: child.avatarPath!,
                    preferSessionAvatar: false,
                  )
                : Text(
                    child.initial,
                    style: TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.w800,
                      color: child.accent,
                      height: 1,
                    ),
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
                        child.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w800,
                          color: ParentColors.deepNavy,
                        ),
                      ),
                    ),
                    if (isActive)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: ParentColors.royalBlue.withValues(alpha: 0.10),
                          borderRadius: BorderRadius.circular(
                            AppSpacing.radiusPill,
                          ),
                        ),
                        child: const Text(
                          'نشط',
                          style: TextStyle(
                            fontSize: 9,
                            fontWeight: FontWeight.w800,
                            color: ParentColors.royalBlue,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  child.grade,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w500,
                    color: ParentColors.mutedText,
                  ),
                ),
                const SizedBox(height: 5),
                Row(
                  children: <Widget>[
                    const Icon(
                      Icons.badge_outlined,
                      size: 12,
                      color: ParentColors.mutedText,
                    ),
                    const SizedBox(width: 4),
                    Flexible(
                      child: Text(
                        child.loginCode,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w700,
                          color: ParentColors.slateText,
                          letterSpacing: 0.4,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 4),
          if (onRemove != null)
            Material(
              color: ParentColors.danger.withValues(alpha: 0.08),
              shape: const CircleBorder(),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: onRemove,
                child: const SizedBox(
                  width: 34,
                  height: 34,
                  child: Icon(
                    Icons.person_remove_alt_1_rounded,
                    size: 15,
                    color: ParentColors.danger,
                  ),
                ),
              ),
            ),
          const SizedBox(width: 4),
          Material(
            color: ParentColors.royalBlue.withValues(alpha: 0.08),
            shape: const CircleBorder(),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: onCopy,
              child: const SizedBox(
                width: 34,
                height: 34,
                child: Icon(
                  Icons.content_copy_rounded,
                  size: 15,
                  color: ParentColors.royalBlue,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ScreenTimeCard extends StatelessWidget {
  const _ScreenTimeCard({required this.controller});

  final ParentController controller;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final int minutes = controller.screenTimeLimit.value.round();

      return ParentCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Row(
              children: <Widget>[
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: ParentColors.royalBlue.withValues(alpha: 0.10),
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: const Icon(
                    Icons.hourglass_bottom_rounded,
                    size: 18,
                    color: ParentColors.royalBlue,
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        'الحد اليومي لوقت الشاشة',
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w800,
                          color: ParentColors.deepNavy,
                        ),
                      ),
                      Text(
                        'يُطبّق على حساب الطفل النشط',
                        style: TextStyle(
                          fontSize: 10,
                          color: ParentColors.mutedText,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: ParentColors.royalBlue.withValues(alpha: 0.10),
                    borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
                  ),
                  child: Text(
                    '$minutes دقيقة',
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      color: ParentColors.royalBlue,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            SliderTheme(
              data: SliderTheme.of(context).copyWith(
                activeTrackColor: ParentColors.royalBlue,
                inactiveTrackColor: ParentColors.border,
                thumbColor: ParentColors.royalBlue,
                overlayColor: ParentColors.royalBlue.withValues(alpha: 0.12),
                trackHeight: 6,
                thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 10),
                overlayShape: const RoundSliderOverlayShape(overlayRadius: 18),
              ),
              child: Slider(
                value: controller.screenTimeLimit.value,
                min: 30,
                max: 120,
                divisions: 18,
                onChanged: controller.setScreenTimeLimit,
              ),
            ),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 8),
              child: Row(
                children: <Widget>[
                  Text(
                    '30 دقيقة',
                    style: TextStyle(
                      fontSize: 9.5,
                      color: ParentColors.mutedText,
                    ),
                  ),
                  Spacer(),
                  Text(
                    '120 دقيقة',
                    style: TextStyle(
                      fontSize: 9.5,
                      color: ParentColors.mutedText,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            const Divider(color: ParentColors.border, height: 1),
            _ToggleRow(
              icon: Icons.bedtime_outlined,
              title: 'قفل وقت النوم',
              subtitle: 'إيقاف التطبيق تلقائياً عند الساعة 9:00 م',
              value: controller.bedtimeLock.value,
              onChanged: controller.setBedtimeLock,
            ),
            const Divider(color: ParentColors.border, height: 1),
            _ToggleRow(
              icon: Icons.volume_up_outlined,
              title: 'المؤثرات الصوتية',
              subtitle: 'أصوات التشجيع والانتقالات داخل التطبيق',
              value: controller.soundEffects.value,
              onChanged: controller.setSoundEffects,
            ),
          ],
        ),
      );
    });
  }
}

class _ToggleRow extends StatelessWidget {
  const _ToggleRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      child: Row(
        children: <Widget>[
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: ParentColors.coolGrayBg,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: ParentColors.border),
            ),
            child: Icon(icon, size: 17, color: ParentColors.slateText),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: ParentColors.deepNavy,
                  ),
                ),
                const SizedBox(height: 1),
                Text(
                  subtitle,
                  maxLines: 2,
                  style: const TextStyle(
                    fontSize: 10,
                    color: ParentColors.mutedText,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 6),
          Switch(value: value, onChanged: onChanged),
        ],
      ),
    );
  }
}

class _SubjectSwitchRow extends StatelessWidget {
  const _SubjectSwitchRow({
    required this.subject,
    required this.color,
    required this.value,
    required this.onChanged,
  });

  final String subject;
  final Color color;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: <Widget>[
          Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              subject,
              style: const TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: ParentColors.deepNavy,
              ),
            ),
          ),
          Switch(value: value, onChanged: onChanged),
        ],
      ),
    );
  }
}

class _ControlsNote extends StatelessWidget {
  const _ControlsNote();

  @override
  Widget build(BuildContext context) {
    return ParentCard(
      backgroundColor: const Color(0xFFEFF6FF),
      borderColor: ParentColors.royalBlue.withValues(alpha: 0.18),
      showShadow: false,
      padding: const EdgeInsets.all(12),
      child: Row(
        children: <Widget>[
          const Icon(
            Icons.info_outline_rounded,
            size: 18,
            color: ParentColors.royalBlue,
          ),
          const SizedBox(width: AppSpacing.xs),
          Expanded(
            child: Text(
              'يتم تطبيق جميع التغييرات فوراً على حساب الطفل النشط.',
              style: TextStyle(
                fontSize: 10.5,
                fontWeight: FontWeight.w500,
                color: ParentColors.slateText,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
