import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_theme.dart';
import '../controllers/parent_controller.dart';
import '../models/parent_models.dart';
import '../widgets/parent_card.dart';
import '../widgets/parent_page.dart';

typedef ParentTaskSaver =
    void Function(
      String title,
      String subject,
      int dayIndex,
      String timeLabel,
      ParentTaskKind kind,
    );

/// Weekly schedule for the active child with add-task capability.
class ParentSchedulesScreen extends GetView<ParentController> {
  const ParentSchedulesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ParentPage(
      title: 'الجداول والمهام',
      subtitle: 'خطة الطفل خلال الأسبوع الدراسي',
      showBack: true,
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
            // Read selectedDay inside the Obx builder so GetX subscribes to
            // it; reading it only inside _WeekStrip.build would be missed.
            Obx(
              () => _WeekStrip(
                controller: controller,
                selectedDay: controller.selectedDay.value,
              ),
            ),
            const SizedBox(height: AppSpacing.cardSpacing),
            Obx(() {
              final List<ParentTask> dayTasks = controller.selectedDayTasks;
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              'مهام ${controller.dayNameFor(controller.selectedDay.value)}',
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                                color: ParentColors.deepNavy,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${dayTasks.length} عناصر في هذا اليوم',
                              style: const TextStyle(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w500,
                                color: ParentColors.mutedText,
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(
                        height: 36,
                        child: FilledButton.icon(
                          onPressed: () => _showAddTaskDialog(context),
                          style: FilledButton.styleFrom(
                            backgroundColor: ParentColors.royalBlue,
                            foregroundColor: Colors.white,
                            elevation: 0,
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(
                                AppSpacing.radiusSmall,
                              ),
                            ),
                            textStyle: const TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          icon: const Icon(Icons.add_rounded, size: 17),
                          label: const Text('إضافة مهمة'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  if (dayTasks.isEmpty)
                    _EmptyDay(onAdd: () => _showAddTaskDialog(context))
                  else
                    ...dayTasks.map(
                      (ParentTask task) => Padding(
                        padding: const EdgeInsets.only(bottom: AppSpacing.xs),
                        child: _TaskCard(
                          task: task,
                          todayIndex: controller.todayIndex,
                          onToggle: () => controller.toggleTask(task.id),
                        ),
                      ),
                    ),
                ],
              );
            }),
            const SizedBox(height: AppSpacing.xs),
            const _ScheduleTip(),
          ],
        ),
      ),
    );
  }

  Future<void> _showAddTaskDialog(BuildContext context) {
    return showDialog<void>(
      context: context,
      builder: (BuildContext dialogContext) {
        return Theme(
          data: AppTheme.parentTheme,
          child: _AddTaskDialog(
            subjectNames: controller.subjectNames,
            initialDay: controller.selectedDay.value,
            onSave:
                (
                  String title,
                  String subject,
                  int dayIndex,
                  String timeLabel,
                  ParentTaskKind kind,
                ) {
                  controller.addTask(
                    title: title,
                    subject: subject,
                    dayIndex: dayIndex,
                    timeLabel: timeLabel,
                    kind: kind,
                  );
                },
          ),
        );
      },
    );
  }
}

class _WeekStrip extends StatelessWidget {
  const _WeekStrip({required this.controller, required this.selectedDay});

  final ParentController controller;
  final int selectedDay;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: List<Widget>.generate(parentDayNames.length, (int index) {
        final bool isSelected = selectedDay == index;
        final bool isToday = controller.todayIndex == index;
        final DateTime date = controller.dateForDay(index);
        final Color labelColor = isSelected
            ? Colors.white
            : ParentColors.mutedText;
        final Color dateColor = isSelected
            ? Colors.white
            : ParentColors.deepNavy;

        return Expanded(
          child: Padding(
            padding: EdgeInsets.only(left: index == 0 ? 0 : 4),
            child: Material(
              color: isSelected
                  ? ParentColors.royalBlue
                  : ParentColors.whiteCard,
              borderRadius: BorderRadius.circular(14),
              child: InkWell(
                onTap: () => controller.selectDay(index),
                borderRadius: BorderRadius.circular(14),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: isSelected
                          ? ParentColors.royalBlue
                          : isToday
                          ? ParentColors.royalBlue.withValues(alpha: 0.45)
                          : ParentColors.border,
                    ),
                    boxShadow: isSelected
                        ? const <BoxShadow>[
                            BoxShadow(
                              color: Color(0x332563EB),
                              blurRadius: 10,
                              offset: Offset(0, 4),
                            ),
                          ]
                        : null,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Text(
                        controller.dayNameFor(index),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 8.5,
                          fontWeight: isSelected
                              ? FontWeight.w700
                              : FontWeight.w500,
                          color: labelColor,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${date.day}',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: dateColor,
                          height: 1.1,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Container(
                        width: 4,
                        height: 4,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: isSelected
                              ? Colors.white
                              : isToday
                              ? ParentColors.royalBlue
                              : Colors.transparent,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      }),
    );
  }
}

class _TaskCard extends StatelessWidget {
  const _TaskCard({
    required this.task,
    required this.todayIndex,
    required this.onToggle,
  });

  final ParentTask task;
  final int todayIndex;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final bool isOverdue = !task.isDone && task.dayIndex < todayIndex;
    final bool isToday = task.dayIndex == todayIndex;
    final String statusLabel = task.isDone
        ? 'مكتمل'
        : isOverdue
        ? 'متأخر'
        : isToday
        ? 'اليوم'
        : 'قادم';
    final Color statusColor = task.isDone
        ? ParentColors.success
        : isOverdue
        ? ParentColors.danger
        : isToday
        ? ParentColors.warning
        : ParentColors.info;

    return ParentCard(
      onTap: onToggle,
      padding: const EdgeInsets.all(12),
      backgroundColor: task.isDone
          ? const Color(0xFFF8FAFC)
          : ParentColors.whiteCard,
      child: Row(
        children: <Widget>[
          AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            width: 26,
            height: 26,
            decoration: BoxDecoration(
              color: task.isDone ? ParentColors.royalBlue : Colors.transparent,
              shape: BoxShape.circle,
              border: Border.all(
                color: task.isDone
                    ? ParentColors.royalBlue
                    : ParentColors.border,
                width: 1.6,
              ),
            ),
            child: task.isDone
                ? const Icon(Icons.check_rounded, size: 16, color: Colors.white)
                : null,
          ),
          const SizedBox(width: 10),
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: task.kind.color.withValues(alpha: 0.11),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(task.kind.icon, size: 19, color: task.kind.color),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  task.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: task.isDone
                        ? ParentColors.mutedText
                        : ParentColors.deepNavy,
                    decoration: task.isDone
                        ? TextDecoration.lineThrough
                        : TextDecoration.none,
                  ),
                ),
                const SizedBox(height: 3),
                Row(
                  children: <Widget>[
                    const Icon(
                      Icons.schedule_rounded,
                      size: 11,
                      color: ParentColors.mutedText,
                    ),
                    const SizedBox(width: 3),
                    Flexible(
                      child: Text(
                        '${task.timeLabel} • ${task.subject}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 9.5,
                          fontWeight: FontWeight.w500,
                          color: ParentColors.mutedText,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 6),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
            decoration: BoxDecoration(
              color: statusColor.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
            ),
            child: Text(
              statusLabel,
              style: TextStyle(
                fontSize: 9,
                fontWeight: FontWeight.w800,
                color: statusColor,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyDay extends StatelessWidget {
  const _EmptyDay({required this.onAdd});

  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    return ParentCard(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.lg,
      ),
      child: Column(
        children: <Widget>[
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: ParentColors.royalBlue.withValues(alpha: 0.08),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.event_available_rounded,
              size: 22,
              color: ParentColors.royalBlue,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          const Text(
            'لا توجد مهام في هذا اليوم',
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w800,
              color: ParentColors.deepNavy,
            ),
          ),
          const SizedBox(height: 3),
          const Text(
            'أضف مهمة أو تذكيراً لمساعدة الطفل على تنظيم يومه.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 10.5,
              color: ParentColors.mutedText,
              height: 1.5,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          OutlinedButton.icon(
            onPressed: onAdd,
            style: OutlinedButton.styleFrom(
              foregroundColor: ParentColors.royalBlue,
              side: const BorderSide(color: ParentColors.royalBlue),
              minimumSize: const Size(0, 38),
              padding: const EdgeInsets.symmetric(horizontal: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppSpacing.radiusSmall),
              ),
              textStyle: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
              ),
            ),
            icon: const Icon(Icons.add_rounded, size: 16),
            label: const Text('إضافة تذكير'),
          ),
        ],
      ),
    );
  }
}

class _ScheduleTip extends StatelessWidget {
  const _ScheduleTip();

  @override
  Widget build(BuildContext context) {
    return ParentCard(
      backgroundColor: const Color(0xFFF0FDFA),
      borderColor: ParentColors.accentTeal.withValues(alpha: 0.20),
      showShadow: false,
      child: Row(
        children: <Widget>[
          const Icon(
            Icons.notifications_active_outlined,
            size: 19,
            color: ParentColors.accentTeal,
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              'ستصل تذكيرات المهام إلى الطفل في الوقت المحدد، ويمكنك '
              'متابعة إنجازه من هذه الصفحة.',
              style: TextStyle(
                fontSize: 10.5,
                fontWeight: FontWeight.w500,
                color: ParentColors.slateText,
                height: 1.55,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AddTaskDialog extends StatefulWidget {
  const _AddTaskDialog({
    required this.subjectNames,
    required this.initialDay,
    required this.onSave,
  });

  final List<String> subjectNames;
  final int initialDay;
  final ParentTaskSaver onSave;

  @override
  State<_AddTaskDialog> createState() => _AddTaskDialogState();
}

class _AddTaskDialogState extends State<_AddTaskDialog> {
  final TextEditingController _titleController = TextEditingController();
  late String _subject;
  late int _dayIndex;
  String _timeLabel = '05:00 م';
  ParentTaskKind _kind = ParentTaskKind.reminder;
  String? _errorText;

  static const List<String> _timePresets = <String>[
    '09:00 ص',
    '03:00 م',
    '05:00 م',
    '06:30 م',
    '08:00 م',
  ];

  @override
  void initState() {
    super.initState();
    _subject = widget.subjectNames.first;
    _dayIndex = widget.initialDay;
  }

  @override
  void dispose() {
    _titleController.dispose();
    super.dispose();
  }

  void _save() {
    final String title = _titleController.text.trim();
    if (title.isEmpty) {
      setState(() => _errorText = 'اكتب عنوان المهمة أو التذكير');
      return;
    }
    Navigator.of(context).pop();
    widget.onSave(title, _subject, _dayIndex, _timeLabel, _kind);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: ParentColors.whiteCard,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      titlePadding: const EdgeInsets.fromLTRB(20, 20, 20, 6),
      contentPadding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
      title: const Row(
        children: <Widget>[
          Icon(Icons.add_task_rounded, color: ParentColors.royalBlue, size: 22),
          SizedBox(width: 8),
          Expanded(
            child: Text(
              'إضافة مهمة / تذكير للطفل',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: ParentColors.deepNavy,
              ),
            ),
          ),
        ],
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            const Text(
              'سيظهر هذا العنصر في جدول الطفل داخل التطبيق.',
              style: TextStyle(
                fontSize: 11,
                color: ParentColors.mutedText,
                height: 1.5,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            TextField(
              controller: _titleController,
              decoration: InputDecoration(
                labelText: 'عنوان المهمة',
                hintText: 'مثال: مراجعة درس الكسور',
                errorText: _errorText,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            const _FieldLabel('المادة'),
            const SizedBox(height: 6),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: widget.subjectNames
                  .map(
                    (String subject) => _MiniChip(
                      label: subject,
                      selected: _subject == subject,
                      onTap: () => setState(() => _subject = subject),
                    ),
                  )
                  .toList(),
            ),
            const SizedBox(height: AppSpacing.md),
            const _FieldLabel('اليوم'),
            const SizedBox(height: 6),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: List<Widget>.generate(parentDayNames.length, (
                int index,
              ) {
                return _MiniChip(
                  label: parentDayNames[index],
                  selected: _dayIndex == index,
                  onTap: () => setState(() => _dayIndex = index),
                );
              }),
            ),
            const SizedBox(height: AppSpacing.md),
            const _FieldLabel('نوع العنصر'),
            const SizedBox(height: 6),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: ParentTaskKind.values
                  .map(
                    (ParentTaskKind kind) => _MiniChip(
                      label: kind.label,
                      selected: _kind == kind,
                      onTap: () => setState(() => _kind = kind),
                    ),
                  )
                  .toList(),
            ),
            const SizedBox(height: AppSpacing.md),
            const _FieldLabel('الوقت'),
            const SizedBox(height: 6),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: _timePresets
                  .map(
                    (String time) => _MiniChip(
                      label: time,
                      selected: _timeLabel == time,
                      onTap: () => setState(() => _timeLabel = time),
                    ),
                  )
                  .toList(),
            ),
          ],
        ),
      ),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('إلغاء'),
        ),
        FilledButton(
          onPressed: _save,
          style: FilledButton.styleFrom(
            backgroundColor: ParentColors.royalBlue,
          ),
          child: const Text('إضافة'),
        ),
      ],
    );
  }
}

class _FieldLabel extends StatelessWidget {
  const _FieldLabel(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    return Text(
      label,
      style: const TextStyle(
        fontSize: 11.5,
        fontWeight: FontWeight.w700,
        color: ParentColors.deepNavy,
      ),
    );
  }
}

class _MiniChip extends StatelessWidget {
  const _MiniChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? ParentColors.royalBlue : ParentColors.coolGrayBg,
      borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
            border: Border.all(
              color: selected ? ParentColors.royalBlue : ParentColors.border,
            ),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 10,
              fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
              color: selected ? Colors.white : ParentColors.slateText,
            ),
          ),
        ),
      ),
    );
  }
}
