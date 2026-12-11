import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/subject_palette.dart';
import '../../../core/widgets/app_arrow.dart';
import '../../../core/widgets/success_celebration.dart';
import '../../../data/models/models.dart';
import '../controllers/teacher_controller.dart';

/// Subject-aware teacher portal: grade filter, live search across students and
/// their linked parents, and real note dispatch to one child or a whole grade.
class TeacherPortalScreen extends GetView<TeacherController> {
  const TeacherPortalScreen({super.key});

  static const List<String> _gradeLabels = <String>[
    'الكل',
    'الصف الأول',
    'الصف الثاني',
    'الصف الثالث',
  ];

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: AppTheme.parentTheme,
      child: Scaffold(
        backgroundColor: ParentColors.coolGrayBg,
        body: SafeArea(
          child: Column(
            children: <Widget>[
              _TeacherHeader(controller: controller),
              Expanded(
                child: ListView(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.screenPadding,
                    AppSpacing.sm,
                    AppSpacing.screenPadding,
                    AppSpacing.sectionSpacing,
                  ),
                  children: <Widget>[
                    Obx(
                      () => _GradeFilterRow(
                        labels: _gradeLabels,
                        selected: controller.selectedGrade.value,
                        onSelect: controller.setGrade,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    _SearchField(onChanged: controller.setSearch),
                    const SizedBox(height: AppSpacing.sm),
                    Obx(() {
                      if (!controller.showSuccess.value) {
                        return const SizedBox.shrink();
                      }
                      return Padding(
                        padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                        child: SuccessBanner(
                          title: controller.lastSuccessTitle.value,
                          subtitle: controller.lastSuccessSubtitle.value,
                          color: SubjectPalette.color(
                            controller.teacher.subject,
                          ),
                        ),
                      );
                    }),
                    Obx(() {
                      final List<StudentModel> visible =
                          controller.filteredStudents;
                      return Row(
                        children: <Widget>[
                          Expanded(
                            child: Text(
                              'الطلاب (${visible.length})',
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w800,
                                color: ParentColors.deepNavy,
                              ),
                            ),
                          ),
                          Obx(
                            () => TextButton.icon(
                              onPressed:
                                  visible.isEmpty || controller.isSending.value
                                  ? null
                                  : () => _composeNote(context, bulk: true),
                              style: TextButton.styleFrom(
                                foregroundColor: SubjectPalette.color(
                                  controller.teacher.subject,
                                ),
                                textStyle: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              icon: const Icon(Icons.send_rounded, size: 15),
                              label: const Text('إرسال للصف'),
                            ),
                          ),
                        ],
                      );
                    }),
                    const SizedBox(height: AppSpacing.xxs),
                    Obx(() {
                      final List<StudentModel> visible =
                          controller.filteredStudents;
                      if (visible.isEmpty) {
                        return const _EmptyRoster();
                      }
                      return Column(
                        children: <Widget>[
                          for (final StudentModel student in visible)
                            Padding(
                              padding: const EdgeInsets.only(
                                bottom: AppSpacing.xs,
                              ),
                              child: _StudentCard(
                                student: student,
                                subject: controller.teacher.subject,
                                onSend: () =>
                                    _composeNote(context, student: student),
                              ),
                            ),
                        ],
                      );
                    }),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _composeNote(
    BuildContext context, {
    StudentModel? student,
    bool bulk = false,
  }) async {
    final TextEditingController messageController = TextEditingController();
    final String? body = await showDialog<String>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          backgroundColor: ParentColors.whiteCard,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          title: Text(
            student != null
                ? 'ملاحظة إلى ${student.fullName}'
                : 'ملاحظة إلى الصف المحدد',
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: ParentColors.deepNavy,
            ),
          ),
          content: TextField(
            controller: messageController,
            autofocus: true,
            minLines: 3,
            maxLines: 5,
            textInputAction: TextInputAction.newline,
            decoration: const InputDecoration(
              labelText: 'نص الملاحظة',
              hintText: 'اكتب ملاحظتك حول أداء الطالب...',
              alignLabelWithHint: true,
            ),
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('إلغاء'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(
                dialogContext,
              ).pop(messageController.text.trim()),
              style: FilledButton.styleFrom(
                backgroundColor: SubjectPalette.color(
                  controller.teacher.subject,
                ),
              ),
              child: const Text('إرسال'),
            ),
          ],
        );
      },
    );

    if (body == null || body.trim().isEmpty) return;

    final int sent = student != null
        ? await controller.sendNoteToStudent(student, body)
        : await controller.sendNoteToGrade(body);

    if (!context.mounted) return;
    if (sent == 0) {
      Get.snackbar(
        'لا يمكن الإرسال',
        'لا يوجد طلاب مرتبطون بأولياء أمور في هذا التحديد.',
        backgroundColor: ParentColors.danger,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
        margin: const EdgeInsets.all(16),
        borderRadius: 14,
      );
    } else {
      _showSuccessSheet(context);
    }
  }

  void _showSuccessSheet(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (BuildContext sheetContext) {
        return Container(
          padding: const EdgeInsets.fromLTRB(24, 28, 24, 28),
          decoration: const BoxDecoration(
            color: ParentColors.whiteCard,
            borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              SuccessCelebration(
                message: controller.lastSuccessTitle.value,
                subtitle: controller.lastSuccessSubtitle.value,
                color: SubjectPalette.color(controller.teacher.subject),
                size: 64,
              ),
              const SizedBox(height: AppSpacing.md),
              SizedBox(
                width: double.infinity,
                height: 44,
                child: FilledButton(
                  onPressed: () => Navigator.of(sheetContext).pop(),
                  style: FilledButton.styleFrom(
                    backgroundColor: ParentColors.deepNavy,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(
                        AppSpacing.radiusSmall,
                      ),
                    ),
                  ),
                  child: const Text('تم'),
                ),
              ),
            ],
          ),
        );
      },
    ).whenComplete(controller.dismissSuccess);
  }
}

class _TeacherHeader extends StatelessWidget {
  const _TeacherHeader({required this.controller});

  final TeacherController controller;

  @override
  Widget build(BuildContext context) {
    // Obx lives here (not around this widget) so the authenticated
    // teacher's name/subject appear the moment the profile resolves.
    return Obx(() {
      final Color subjectColor = SubjectPalette.color(
        controller.teacher.subject,
      );
      return Container(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.screenPadding,
          AppSpacing.sm,
          AppSpacing.screenPadding,
          AppSpacing.md,
        ),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topRight,
            end: Alignment.bottomLeft,
            colors: <Color>[ParentColors.deepNavy, subjectColor],
          ),
          borderRadius: const BorderRadius.vertical(
            bottom: Radius.circular(24),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Row(
              children: <Widget>[
                IconButton(
                  onPressed: Get.back,
                  style: IconButton.styleFrom(
                    backgroundColor: Colors.white.withValues(alpha: 0.14),
                    foregroundColor: Colors.white,
                  ),
                  icon: const AppArrowIcon(
                    direction: AppArrowDirection.back,
                    size: AppArrowSizes.md,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(width: AppSpacing.xs),
                const Expanded(
                  child: Text(
                    'بوابة المعلم',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: controller.signOut,
                  tooltip: 'تسجيل الخروج',
                  style: IconButton.styleFrom(
                    backgroundColor: Colors.white.withValues(alpha: 0.14),
                    foregroundColor: Colors.white,
                  ),
                  icon: const Icon(Icons.logout_rounded, size: 20),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            Row(
              children: <Widget>[
                Container(
                  width: 46,
                  height: 46,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.18),
                    shape: BoxShape.circle,
                  ),
                  child: Text(
                    controller.teacher.initial,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        controller.teacher.teacherName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 9,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.20),
                          borderRadius: BorderRadius.circular(
                            AppSpacing.radiusPill,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            Icon(
                              SubjectPalette.icon(controller.teacher.subject),
                              size: 12,
                              color: Colors.white,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              controller.teacher.subjectLabel,
                              style: const TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      );
    });
  }
}

class _GradeFilterRow extends StatelessWidget {
  const _GradeFilterRow({
    required this.labels,
    required this.selected,
    required this.onSelect,
  });

  final List<String> labels;
  final int selected;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      physics: const BouncingScrollPhysics(),
      child: Row(
        children: <Widget>[
          for (int index = 0; index < labels.length; index++) ...<Widget>[
            _FilterChip(
              label: labels[index],
              selected: selected == index,
              onTap: () => onSelect(index),
            ),
            if (index != labels.length - 1)
              const SizedBox(width: AppSpacing.xs),
          ],
        ],
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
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
      color: selected ? ParentColors.deepNavy : ParentColors.whiteCard,
      borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
            border: Border.all(
              color: selected ? ParentColors.deepNavy : ParentColors.border,
            ),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: selected ? Colors.white : ParentColors.slateText,
            ),
          ),
        ),
      ),
    );
  }
}

class _SearchField extends StatefulWidget {
  const _SearchField({required this.onChanged});

  final ValueChanged<String> onChanged;

  @override
  State<_SearchField> createState() => _SearchFieldState();
}

class _SearchFieldState extends State<_SearchField> {
  final TextEditingController _textController = TextEditingController();

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  void _clear() {
    _textController.clear();
    widget.onChanged('');
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final bool hasText = _textController.text.isNotEmpty;
    return TextField(
      controller: _textController,
      onChanged: (String value) {
        widget.onChanged(value);
        setState(() {});
      },
      textInputAction: TextInputAction.search,
      decoration: InputDecoration(
        hintText: 'ابحث باسم الطالب أو ولي الأمر أو الصف',
        prefixIcon: const Icon(Icons.search_rounded, size: 20),
        suffixIcon: hasText
            ? IconButton(
                onPressed: _clear,
                tooltip: 'مسح البحث',
                icon: const Icon(
                  Icons.close_rounded,
                  size: 18,
                  color: ParentColors.slateText,
                ),
              )
            : null,
        filled: true,
        fillColor: ParentColors.whiteCard,
        contentPadding: const EdgeInsets.symmetric(vertical: 12),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusMedium),
          borderSide: const BorderSide(color: ParentColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusMedium),
          borderSide: const BorderSide(color: ParentColors.border),
        ),
      ),
    );
  }
}

class _StudentCard extends StatelessWidget {
  const _StudentCard({
    required this.student,
    required this.subject,
    required this.onSend,
  });

  final StudentModel student;
  final String subject;
  final VoidCallback onSend;

  @override
  Widget build(BuildContext context) {
    final Color subjectColor = SubjectPalette.color(subject);
    final String parentLabel = student.parentIds.isEmpty
        ? 'غير مرتبط بولي أمر'
        : student.parentNames.isEmpty
        ? 'ولي الأمر: غير مسجل'
        : 'ولي الأمر: ${student.parentNames.join(' • ')}';

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: ParentColors.whiteCard,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLarge),
        border: Border.all(color: ParentColors.border),
        boxShadow: const <BoxShadow>[
          BoxShadow(
            color: Color(0x0A0F172A),
            blurRadius: 14,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: <Widget>[
          Container(
            width: 42,
            height: 42,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: subjectColor.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(13),
            ),
            child: Text(
              student.initial,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: subjectColor,
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  student.fullName.isEmpty ? 'طالب' : student.fullName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w800,
                    color: ParentColors.deepNavy,
                  ),
                ),
                const SizedBox(height: 3),
                Row(
                  children: <Widget>[
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: ParentColors.coolGrayBg,
                        borderRadius: BorderRadius.circular(
                          AppSpacing.radiusPill,
                        ),
                      ),
                      child: Text(
                        student.gradeLabel.isEmpty
                            ? 'الصف غير محدد'
                            : student.gradeLabel,
                        style: const TextStyle(
                          fontSize: 9,
                          fontWeight: FontWeight.w600,
                          color: ParentColors.mutedText,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 3),
                Text(
                  parentLabel,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 9.5,
                    fontWeight: FontWeight.w500,
                    color: ParentColors.mutedText,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: student.parentIds.isEmpty ? null : onSend,
            tooltip: 'إرسال ملاحظة',
            style: IconButton.styleFrom(
              backgroundColor: subjectColor.withValues(alpha: 0.10),
              foregroundColor: subjectColor,
            ),
            icon: const Icon(Icons.send_rounded, size: 17),
          ),
        ],
      ),
    );
  }
}

class _EmptyRoster extends StatelessWidget {
  const _EmptyRoster();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.xl,
      ),
      decoration: BoxDecoration(
        color: ParentColors.whiteCard,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLarge),
        border: Border.all(color: ParentColors.border),
      ),
      child: Column(
        children: <Widget>[
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: ParentColors.royalBlue.withValues(alpha: 0.08),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.groups_outlined,
              size: 24,
              color: ParentColors.royalBlue,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          const Text(
            'لا يوجد طلاب مطابقون',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w800,
              color: ParentColors.deepNavy,
            ),
          ),
          const SizedBox(height: 3),
          const Text(
            'جرّب تغيير الصف أو مسح كلمة البحث.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 11, color: ParentColors.mutedText),
          ),
        ],
      ),
    );
  }
}
