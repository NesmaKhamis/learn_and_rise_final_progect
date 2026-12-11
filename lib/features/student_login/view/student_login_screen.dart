import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:learn_and_rise_final_progect/core/grade/grade_onboarding.dart';
import 'package:learn_and_rise_final_progect/core/grade/student_grade.dart';
import 'package:learn_and_rise_final_progect/core/imports/common_imports.dart';
import 'package:learn_and_rise_final_progect/core/routing/app_routes.dart';
import 'package:learn_and_rise_final_progect/core/theme/app_colors.dart';
import 'package:learn_and_rise_final_progect/core/theme/app_spacing.dart';
import 'package:learn_and_rise_final_progect/data/models/app_user.dart';
import 'package:learn_and_rise_final_progect/data/services/app_progress_service.dart';
import 'package:learn_and_rise_final_progect/data/services/firestore_service.dart';

class StudentLoginScreen extends StatefulWidget {
  const StudentLoginScreen({super.key});

  @override
  State<StudentLoginScreen> createState() => _StudentLoginScreenState();
}

class _StudentLoginScreenState extends State<StudentLoginScreen> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _codeController = TextEditingController();
  final FirestoreService _firestoreService = FirestoreService();

  /// Resolved lazily so creating the screen never touches Firebase before
  /// it is initialized.
  FirebaseFirestore get _firestore => FirebaseFirestore.instance;

  bool _isLoading = false;
  String? _errorText;

  @override
  void dispose() {
    _nameController.dispose();
    _codeController.dispose();
    super.dispose();
  }

  String _extractStudentCode(Map<String, dynamic> data) {
    final List<String> candidateKeys = <String>[
      'code',
      'loginCode',
      'studentCode',
      'student_code',
      'pin',
      'password',
    ];
    for (final String key in candidateKeys) {
      final dynamic value = data[key];
      if (value != null && value.toString().trim().isNotEmpty) {
        return value.toString().trim();
      }
    }
    return '';
  }

  Future<void> _signIn() async {
    if (_isLoading) return;

    final String studentName = _nameController.text.trim();
    final String studentCode = _codeController.text.trim();

    if (studentName.isEmpty && studentCode.isEmpty) {
      setState(() {
        _errorText = 'من فضلك اكتب اسم الطالب والكود التعريفي أولاً.';
      });
      return;
    }
    if (studentName.isEmpty) {
      setState(() {
        _errorText = 'من فضلك اكتب اسم الطالب.';
      });
      return;
    }
    if (studentCode.isEmpty) {
      setState(() {
        _errorText = 'من فضلك أدخل الكود التعريفي للطالب.';
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _errorText = null;
    });
    try {
      final snapshot = await _firestore
          .collection('students')
          .where('name', isEqualTo: studentName)
          .get();

      var matchedDocs = snapshot.docs.where((doc) {
        final String savedCode = _extractStudentCode(doc.data());
        return savedCode == studentCode;
      }).toList();

      if (matchedDocs.isEmpty) {
        if (!mounted) return;
        setState(() {
          _errorText =
              'اسم الطالب أو الكود التعريفي غير صحيح. تأكد من البيانات المسجلة.';
        });
        return;
      }

      final matchedDoc = matchedDocs.first;
      final Map<String, dynamic> data = matchedDoc.data();
      final String studentId = matchedDoc.id;
      final String resolvedName =
          (data['name'] ?? data['displayName'] ?? studentName)
              .toString()
              .trim();
      final AppUser? existingUser = await _firestoreService.getUser(studentId);

      // The student's saved grade, when one exists: the Firestore student
      // profile first, then the mirrored user document. Deliberately NO
      // default — a missing/invalid grade means the one-time selection
      // still has to happen after login.
      final String? resolvedLevel =
          StudentGrade.normalizeGradeId(
            data['selectedLevel'] ?? data['grade'],
          ) ??
          StudentGrade.normalizeGradeId(existingUser?.selectedLevel);

      await _firestoreService.saveUser(
        AppUser(
          id: studentId,
          displayName: resolvedName.isEmpty ? studentName : resolvedName,
          email: existingUser?.email ?? '$studentId@student.local',
          role: 'student',
          selectedLevel: resolvedLevel ?? '',
          points:
              existingUser?.points ?? ((data['points'] as num?)?.toInt() ?? 0),
          stars: existingUser?.stars ?? ((data['stars'] as num?)?.toInt() ?? 0),
          badges:
              existingUser?.badges ?? ((data['badges'] as num?)?.toInt() ?? 0),
          avatarUrl: existingUser?.avatarUrl ?? data['avatarUrl']?.toString(),
          createdAt: existingUser?.createdAt ?? DateTime.now(),
          updatedAt: DateTime.now(),
        ),
      );

      // Persist the student session (SharedPreferences + reactive state) so
      // «حسابي» and every progress screen recognize this student right away,
      // without a Firebase Auth account. Loading/merging progress for the
      // session id happens inside establishStudentSession.
      await AppProgressService.instance.establishStudentSession(
        studentId: studentId,
        name: resolvedName.isEmpty ? studentName : resolvedName,
        code: studentCode,
        level: resolvedLevel,
        avatarPath: data['avatarUrl']?.toString(),
      );
      if (!mounted) return;

      HapticFeedback.mediumImpact();
      // Login first, then branch on the saved grade: returning students go
      // straight to Student Home; first-time students continue through
      // avatar selection to the one-time grade selection.
      final String route = GradeOnboarding.routeAfterLogin(
        hasSavedGrade: AppProgressService.instance.hasCompletedGradeSelection,
      );
      if (route == AppRoutes.homeShell) {
        Get.offAllNamed(route);
      } else {
        Get.toNamed(route);
      }
    } on FirebaseException {
      if (!mounted) return;
      setState(() {
        _errorText =
            'تعذر الاتصال بقاعدة البيانات. تحقق من الإنترنت وصلاحيات Firestore.';
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _errorText = 'حدث خطأ أثناء التحقق من البيانات. حاول مرة أخرى.';
      });
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ChildColors.softCreamBg,
      body: Stack(
        children: <Widget>[
          Positioned(
            top: -70,
            right: -50,
            child: _Blob(
              size: 190,
              color: ChildColors.skyBlue.withValues(alpha: 0.14),
            ),
          ),
          Positioned(
            top: 100,
            left: -60,
            child: _Blob(
              size: 150,
              color: ChildColors.mintGreen.withValues(alpha: 0.12),
            ),
          ),
          SafeArea(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.screenPadding,
                AppSpacing.cardSpacing,
                AppSpacing.screenPadding,
                AppSpacing.sectionSpacing,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  _buildBackButton(),
                  const SizedBox(height: AppSpacing.xs),
                  _buildHero(),
                  const SizedBox(height: AppSpacing.cardSpacing),
                  Text(
                    'سجّل دخولك يا بطل',
                    textAlign: TextAlign.start,
                    style: TextStyle(
                      fontSize: 26.sp,
                      fontWeight: FontWeight.w800,
                      color: ChildColors.textDark,
                      height: 1.3,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    'أدخل اسمك وكودك التعريفي لتبدأ مغامرتك التعليمية.',
                    textAlign: TextAlign.start,
                    style: TextStyle(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w500,
                      color: ChildColors.textMuted,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sectionSpacing),
                  _LoginField(
                    label: 'اسم الطالب',
                    hint: 'اكتب اسم الطالب هنا',
                    icon: Icons.person_rounded,
                    controller: _nameController,
                    keyboardType: TextInputType.name,
                  ),
                  const SizedBox(height: AppSpacing.cardSpacing),
                  _LoginField(
                    label: 'الكود التعريفي',
                    hint: 'أدخل الكود التعريفي',
                    icon: Icons.lock_rounded,
                    controller: _codeController,
                    obscureText: true,
                    keyboardType: TextInputType.text,
                  ),
                  if (_errorText != null) ...<Widget>[
                    const SizedBox(height: AppSpacing.elementSpacing),
                    _buildErrorBox(),
                  ],
                  const SizedBox(height: AppSpacing.sectionSpacing),
                  _buildSubmitButton(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBackButton() {
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: GestureDetector(
        onTap: () => Get.back(),
        child: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: ChildColors.cardWhite,
            shape: BoxShape.circle,
            boxShadow: <BoxShadow>[
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.06),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: const AppArrowIcon(
            direction: AppArrowDirection.back,
            color: ChildColors.textDark,
            size: AppArrowSizes.lg,
          ),
        ),
      ),
    );
  }

  Widget _buildHero() {
    return SizedBox(
      height: 190,
      child: Stack(
        alignment: Alignment.center,
        children: <Widget>[
          Container(
            width: 190,
            height: 190,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: <Color>[
                  ChildColors.primaryOrange.withValues(alpha: 0.15),
                  ChildColors.primaryOrange.withValues(alpha: 0.0),
                ],
              ),
            ),
          ),
          Positioned(
            top: 16,
            left: 28,
            child: Icon(
              Icons.auto_awesome,
              size: 24,
              color: ChildColors.skyBlue.withValues(alpha: 0.9),
            ),
          ),
          Positioned(
            bottom: 28,
            right: 24,
            child: Icon(
              Icons.star_rounded,
              size: 22,
              color: ChildColors.sunnyYellow.withValues(alpha: 0.9),
            ),
          ),
          Image.asset(
            AppImagesConstants.studentsGroup,
            height: 186,
            fit: BoxFit.contain,
            errorBuilder: (context, error, stackTrace) {
              return const Icon(
                Icons.school_rounded,
                size: 110,
                color: ChildColors.primaryOrange,
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildErrorBox() {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.elementSpacing),
      decoration: BoxDecoration(
        color: ChildColors.coralRed.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(AppSpacing.radiusMedium),
        border: Border.all(color: ChildColors.coralRed.withValues(alpha: 0.3)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const Icon(
            Icons.error_outline_rounded,
            color: ChildColors.coralRed,
            size: 20,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              _errorText!,
              style: TextStyle(
                fontSize: 13.sp,
                fontWeight: FontWeight.w600,
                color: ChildColors.coralRed,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSubmitButton() {
    return SizedBox(
      width: double.infinity,
      height: 56,
      child: ElevatedButton(
        onPressed: _isLoading ? null : _signIn,
        style: ElevatedButton.styleFrom(
          backgroundColor: ChildColors.primaryOrange,
          foregroundColor: Colors.white,
          disabledBackgroundColor: ChildColors.primaryOrange.withValues(
            alpha: 0.55,
          ),
          elevation: 6,
          shadowColor: ChildColors.primaryOrange.withValues(alpha: 0.35),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppSpacing.radiusMedium),
          ),
        ),
        child: _isLoading
            ? const SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(
                  strokeWidth: 2.4,
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              )
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  Text(
                    'هيا بنا!',
                    style: TextStyle(
                      fontSize: 20.sp,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(width: 10),
                  const Icon(Icons.rocket_launch_rounded, size: 22),
                ],
              ),
      ),
    );
  }
}

class _LoginField extends StatelessWidget {
  const _LoginField({
    required this.label,
    required this.hint,
    required this.icon,
    required this.controller,
    this.obscureText = false,
    this.keyboardType,
  });

  final String label;
  final String hint;
  final IconData icon;
  final TextEditingController controller;
  final bool obscureText;
  final TextInputType? keyboardType;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          label,
          style: TextStyle(
            fontSize: 14.sp,
            fontWeight: FontWeight.w700,
            color: ChildColors.textDark,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            color: ChildColors.cardWhite,
            borderRadius: BorderRadius.circular(AppSpacing.radiusMedium),
            border: Border.all(color: ChildColors.divider),
            boxShadow: <BoxShadow>[
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.05),
                blurRadius: 14,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: TextField(
            controller: controller,
            obscureText: obscureText,
            keyboardType: keyboardType,
            style: TextStyle(
              fontSize: 15.sp,
              fontWeight: FontWeight.w600,
              color: ChildColors.textDark,
            ),
            decoration: InputDecoration(
              hintText: hint,
              filled: false,
              hintStyle: TextStyle(
                fontSize: 14.sp,
                fontWeight: FontWeight.w500,
                color: ChildColors.textMuted,
              ),
              prefixIcon: Icon(
                icon,
                color: ChildColors.primaryOrange,
                size: 22,
              ),
              border: InputBorder.none,
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
              errorBorder: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.elementSpacing,
                vertical: 17,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _Blob extends StatelessWidget {
  const _Blob({required this.size, required this.color});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
  }
}
