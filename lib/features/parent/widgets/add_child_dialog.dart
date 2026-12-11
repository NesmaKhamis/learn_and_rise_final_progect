import 'package:flutter/material.dart';

import '../../../core/grade/student_grade.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/success_celebration.dart';
import '../controllers/parent_controller.dart';
import '../models/parent_models.dart';

enum _AddChildMode { create, link }

/// Opens the shared "إضافة / ربط طفل" dialog from the dashboard switcher or
/// the controls screen.
Future<void> showAddChildDialog(
  BuildContext context,
  ParentController controller,
) {
  return showDialog<void>(
    context: context,
    builder: (BuildContext dialogContext) {
      return Theme(
        data: AppTheme.parentTheme,
        child: _AddChildDialog(controller: controller),
      );
    },
  );
}

class _AddChildDialog extends StatefulWidget {
  const _AddChildDialog({required this.controller});

  final ParentController controller;

  @override
  State<_AddChildDialog> createState() => _AddChildDialogState();
}

class _AddChildDialogState extends State<_AddChildDialog> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _codeController = TextEditingController();

  _AddChildMode _mode = _AddChildMode.create;
  String _grade = '1';
  bool _isSubmitting = false;
  String? _errorText;
  ParentChild? _resultChild;
  bool _linkedExisting = false;

  @override
  void dispose() {
    _nameController.dispose();
    _codeController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_isSubmitting) return;
    FocusScope.of(context).unfocus();

    setState(() {
      _isSubmitting = true;
      _errorText = null;
    });

    final ParentChildActionResult result = _mode == _AddChildMode.create
        ? await widget.controller.createChild(
            name: _nameController.text,
            grade: _grade,
          )
        : await widget.controller.linkChildByCode(_codeController.text);

    if (!mounted) return;
    setState(() {
      _isSubmitting = false;
      if (result.isSuccess) {
        _resultChild = result.child;
        _linkedExisting = _mode == _AddChildMode.link;
      } else {
        _errorText = result.error;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final ParentChild? child = _resultChild;
    return AlertDialog(
      backgroundColor: ParentColors.whiteCard,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      titlePadding: const EdgeInsets.fromLTRB(20, 20, 20, 6),
      contentPadding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
      title: Row(
        children: <Widget>[
          Icon(
            child != null
                ? Icons.celebration_rounded
                : Icons.family_restroom_rounded,
            color: ParentColors.royalBlue,
            size: 22,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              child != null
                  ? (_linkedExisting
                        ? 'تم ربط الطفل بنجاح'
                        : 'تم إنشاء حساب الطفل')
                  : 'إضافة / ربط طفل',
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: ParentColors.deepNavy,
              ),
            ),
          ),
        ],
      ),
      content: SingleChildScrollView(
        child: child != null ? _buildSuccess(child) : _buildForm(),
      ),
      actions: child != null
          ? <Widget>[
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('تم'),
              ),
            ]
          : <Widget>[
              TextButton(
                onPressed: _isSubmitting
                    ? null
                    : () => Navigator.of(context).pop(),
                child: const Text('إلغاء'),
              ),
              FilledButton(
                onPressed: _isSubmitting ? null : _submit,
                style: FilledButton.styleFrom(
                  backgroundColor: ParentColors.royalBlue,
                ),
                child: _isSubmitting
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : Text(
                        _mode == _AddChildMode.create
                            ? 'إنشاء الحساب'
                            : 'ربط الطفل',
                      ),
              ),
            ],
    );
  }

  Widget _buildForm() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Row(
          children: <Widget>[
            Expanded(
              child: _ModeChip(
                label: 'إنشاء حساب جديد',
                icon: Icons.person_add_alt_1_rounded,
                selected: _mode == _AddChildMode.create,
                onTap: () => setState(() {
                  _mode = _AddChildMode.create;
                  _errorText = null;
                }),
              ),
            ),
            const SizedBox(width: AppSpacing.xs),
            Expanded(
              child: _ModeChip(
                label: 'ربط طفل موجود',
                icon: Icons.link_rounded,
                selected: _mode == _AddChildMode.link,
                onTap: () => setState(() {
                  _mode = _AddChildMode.link;
                  _errorText = null;
                }),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        if (_mode == _AddChildMode.create) ...<Widget>[
          const Text(
            'سيتم إنشاء ملف طالب جديد مرتبط بحسابك مع بيانات دخول جاهزة.',
            style: TextStyle(
              fontSize: 11,
              color: ParentColors.mutedText,
              height: 1.5,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          TextField(
            controller: _nameController,
            textInputAction: TextInputAction.done,
            decoration: const InputDecoration(
              labelText: 'اسم الطفل',
              hintText: 'مثال: عمر أحمد',
              prefixIcon: Icon(Icons.person_outline_rounded),
            ),
            onSubmitted: (_) => _submit(),
          ),
          const SizedBox(height: AppSpacing.md),
          const Text(
            'الصف الدراسي',
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
              color: ParentColors.deepNavy,
            ),
          ),
          const SizedBox(height: 6),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: StudentGrade.all.map((StudentGrade grade) {
              final String value = '${grade.number}';
              final bool selected = _grade == value;
              return Material(
                color: selected
                    ? ParentColors.royalBlue
                    : ParentColors.coolGrayBg,
                borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
                child: InkWell(
                  onTap: () => setState(() => _grade = value),
                  borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 7,
                    ),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(
                        AppSpacing.radiusPill,
                      ),
                      border: Border.all(
                        color: selected
                            ? ParentColors.royalBlue
                            : ParentColors.border,
                      ),
                    ),
                    child: Text(
                      grade.title,
                      style: TextStyle(
                        fontSize: 10.5,
                        fontWeight: selected
                            ? FontWeight.w700
                            : FontWeight.w500,
                        color: selected ? Colors.white : ParentColors.slateText,
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: AppSpacing.md),
          _InfoBox(
            icon: Icons.auto_awesome_rounded,
            text:
                'سنولّد اسم مستخدم ورمز دخول ورمز ربط عائلي '
                '(مثل LR-1234) ليتمكن طفلك من الدخول فوراً.',
          ),
        ] else ...<Widget>[
          const Text(
            'أدخل رمز الربط العائلي الموجود في حساب طفلك الحالي.',
            style: TextStyle(
              fontSize: 11,
              color: ParentColors.mutedText,
              height: 1.5,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          TextField(
            controller: _codeController,
            textCapitalization: TextCapitalization.characters,
            textInputAction: TextInputAction.done,
            decoration: const InputDecoration(
              labelText: 'رمز ربط الطفل',
              hintText: 'LR-1234',
              prefixIcon: Icon(Icons.vpn_key_outlined),
            ),
            onSubmitted: (_) => _submit(),
          ),
          const SizedBox(height: AppSpacing.md),
          _InfoBox(
            icon: Icons.family_restroom_rounded,
            text:
                'بعد الربط ستتم مزامنة تقدم الطفل وصورته وإشعاراته '
                'مع لوحتك تلقائياً.',
          ),
        ],
        if (_errorText != null) ...<Widget>[
          const SizedBox(height: AppSpacing.sm),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: ParentColors.danger.withValues(alpha: 0.07),
              borderRadius: BorderRadius.circular(AppSpacing.radiusSmall),
              border: Border.all(
                color: ParentColors.danger.withValues(alpha: 0.22),
              ),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                const Icon(
                  Icons.error_outline_rounded,
                  size: 16,
                  color: ParentColors.danger,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    _errorText!,
                    style: const TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w600,
                      color: ParentColors.danger,
                      height: 1.45,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildSuccess(ParentChild child) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        SuccessCelebration(
          message: _linkedExisting
              ? 'تم ربط ${child.name} بحسابك'
              : 'أهلاً بـ ${child.name}!',
          subtitle: _linkedExisting
              ? 'تقدمه وإشعاراته أصبحت متاحة في لوحتك الآن.'
              : 'حساب الطفل جاهز — احتفظ ببيانات الدخول بالأسفل.',
          size: 64,
        ),
        const SizedBox(height: AppSpacing.md),
        if (!_linkedExisting) ...<Widget>[
          _CredentialRow(
            label: 'اسم المستخدم',
            value: child.username,
            icon: Icons.person_rounded,
            onCopy: () => widget.controller.copyText(
              child.username,
              label: 'اسم المستخدم',
            ),
          ),
          const SizedBox(height: 6),
          _CredentialRow(
            label: 'رمز الدخول',
            value: child.loginCode,
            icon: Icons.lock_rounded,
            onCopy: () => widget.controller.copyLoginCode(child.loginCode),
          ),
          const SizedBox(height: 6),
        ],
        _CredentialRow(
          label: 'رمز ربط ولي الأمر',
          value: child.parentLinkCode,
          icon: Icons.family_restroom_rounded,
          onCopy: () => widget.controller.copyText(
            child.parentLinkCode,
            label: 'رمز الربط',
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        _InfoBox(
          icon: Icons.school_rounded,
          text:
              'الصف: ${child.grade} • يمكن لطفلك تسجيل الدخول '
              'باسمه ورمز الدخول مباشرة.',
        ),
      ],
    );
  }
}

class _ModeChip extends StatelessWidget {
  const _ModeChip({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected
          ? ParentColors.royalBlue.withValues(alpha: 0.10)
          : ParentColors.coolGrayBg,
      borderRadius: BorderRadius.circular(AppSpacing.radiusSmall),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppSpacing.radiusSmall),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 9),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppSpacing.radiusSmall),
            border: Border.all(
              color: selected ? ParentColors.royalBlue : ParentColors.border,
              width: selected ? 1.4 : 1,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              Icon(
                icon,
                size: 15,
                color: selected
                    ? ParentColors.royalBlue
                    : ParentColors.slateText,
              ),
              const SizedBox(width: 4),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                    color: selected
                        ? ParentColors.royalBlue
                        : ParentColors.slateText,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CredentialRow extends StatelessWidget {
  const _CredentialRow({
    required this.label,
    required this.value,
    required this.icon,
    required this.onCopy,
  });

  final String label;
  final String value;
  final IconData icon;
  final VoidCallback onCopy;

  @override
  Widget build(BuildContext context) {
    final String safeValue = value.trim().isEmpty ? '—' : value;
    return Container(
      padding: const EdgeInsetsDirectional.only(start: 10, end: 2),
      decoration: BoxDecoration(
        color: ParentColors.coolGrayBg,
        borderRadius: BorderRadius.circular(AppSpacing.radiusSmall),
        border: Border.all(color: ParentColors.border),
      ),
      child: Row(
        children: <Widget>[
          Icon(icon, size: 15, color: ParentColors.royalBlue),
          const SizedBox(width: 7),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 9,
                    fontWeight: FontWeight.w500,
                    color: ParentColors.mutedText,
                  ),
                ),
                Text(
                  safeValue,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    color: ParentColors.deepNavy,
                    letterSpacing: 0.4,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: value.trim().isEmpty ? null : onCopy,
            tooltip: 'نسخ $label',
            visualDensity: VisualDensity.compact,
            icon: const Icon(
              Icons.content_copy_rounded,
              size: 15,
              color: ParentColors.royalBlue,
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoBox extends StatelessWidget {
  const _InfoBox({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: const Color(0xFFEFF6FF),
        borderRadius: BorderRadius.circular(AppSpacing.radiusSmall),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Icon(icon, size: 16, color: ParentColors.royalBlue),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w500,
                color: ParentColors.slateText,
                height: 1.45,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
