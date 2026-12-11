import 'dart:math' as math;
import 'dart:ui' show PathMetric;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../core/constants/app_images.dart';
import '../../../core/routing/app_routes.dart';
import '../../../core/routing/route_arguments.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/app_arrow.dart';
import '../../../core/widgets/child_bottom_nav.dart';
import '../../../core/grade/student_grade.dart';
import '../../../data/curriculum/grade_curriculum.dart';
import '../../../data/models/subject.dart';
import '../../../data/services/app_progress_service.dart';
import '../../../data/services/content_service.dart';
import 'widgets/subject_card.dart';

/// Winding island map used to pick a subject.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  static const int _lessonsPerSubject = 12;
  static const double _sideInset = 26;
  static const double _itemStep = 172;
  static const double _cardHeight = 146;

  late final AnimationController _wiggleController;
  late final Animation<double> _wiggleAnimation;
  late final Future<List<Subject>> _subjectsFuture;

  static const List<_SubjectIslandData> _islandData = <_SubjectIslandData>[
    _SubjectIslandData(
      id: 'math',
      title: 'مملكة الأرقام',
      subtitle: 'الجمع والطرح ومغامرات الأرقام',
      imagePath: 'assets/images/1.png',
      accentColor: ChildColors.math,
      pastelColor: ChildColors.mathPastel,
    ),
    _SubjectIslandData(
      id: 'arabic',
      title: 'جزيرة الكلمات',
      subtitle: 'الحروف والقراءة وبناء الكلمات',
      imagePath: 'assets/images/2.png',
      accentColor: ChildColors.arabic,
      pastelColor: ChildColors.arabicPastel,
    ),
    _SubjectIslandData(
      id: 'science',
      title: 'كوكب العلوم',
      subtitle: 'اكتشف وتجرّب واعرف أسرار الكون',
      imagePath: 'assets/images/3.png',
      accentColor: ChildColors.science,
      pastelColor: ChildColors.sciencePastel,
    ),
    _SubjectIslandData(
      id: 'english',
      title: 'عالم ABC',
      subtitle: 'الحروف الإنجليزية وكلماتك الأولى',
      imagePath: 'assets/images/4.png',
      accentColor: ChildColors.english,
      pastelColor: ChildColors.englishPastel,
    ),
  ];

  /// Grade this map instance was opened for (resolved at init from the
  /// saved grade). The fallback subjects and the Firestore query both use
  /// it so the map always serves the student's own grade.
  late final String _effectiveGradeId;

  static List<Subject> _fallbackSubjectsFor(String gradeId) {
    return GradeCurriculum.subjectsForGrade(
      StudentGrade.normalizeGradeId(gradeId) ?? StudentGrade.grade1Id,
    );
  }

  @override
  void initState() {
    super.initState();
    _effectiveGradeId = AppProgressService.instance.savedGradeId ?? '';
    _subjectsFuture = ContentService().getSubjects(
      grade: _effectiveGradeId.isEmpty ? null : _effectiveGradeId,
    );
    _wiggleController = AnimationController(
      duration: const Duration(milliseconds: 1600),
      vsync: this,
    )..repeat(reverse: true);
    _wiggleAnimation = Tween<double>(begin: -0.04, end: 0.04).animate(
      CurvedAnimation(parent: _wiggleController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _wiggleController.dispose();
    super.dispose();
  }

  void _handleTab(int index) {
    if (index == 0) return;
    HapticFeedback.selectionClick();
    switch (index) {
      case 1:
        Get.toNamed(AppRoutes.challenges);
        break;
      case 2:
        Get.toNamed(AppRoutes.achievements);
        break;
      case 3:
        Get.toNamed(AppRoutes.profile);
        break;
    }
  }

  void _openSubject(Subject subject) {
    Get.toNamed(
      AppRoutes.subjectModule,
      arguments: SubjectRouteArgs(subject: subject),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ChildColors.softCreamBg,
      body: SafeArea(
        bottom: false,
        child: ValueListenableBuilder<AppProgressSnapshot>(
          valueListenable: AppProgressService.instance.progress,
          builder:
              (
                BuildContext context,
                AppProgressSnapshot progress,
                Widget? child,
              ) {
                return CustomScrollView(
                  physics: const BouncingScrollPhysics(),
                  slivers: <Widget>[
                    SliverToBoxAdapter(child: _buildHeader(progress)),
                    SliverToBoxAdapter(
                      child: FutureBuilder<List<Subject>>(
                        future: _subjectsFuture,
                        builder:
                            (
                              BuildContext context,
                              AsyncSnapshot<List<Subject>> snapshot,
                            ) {
                              if (snapshot.connectionState !=
                                  ConnectionState.done) {
                                return SizedBox(
                                  height: 260,
                                  child: Center(
                                    child: CircularProgressIndicator(
                                      color: ChildColors.primaryOrange,
                                    ),
                                  ),
                                );
                              }

                              final List<Subject> firestoreSubjects =
                                  snapshot.data ?? const <Subject>[];
                              final List<Subject> subjects =
                                  firestoreSubjects.isEmpty
                                  ? _fallbackSubjectsFor(_effectiveGradeId)
                                  : firestoreSubjects;

                              return _buildIslandMap(subjects, progress);
                            },
                      ),
                    ),
                    const SliverToBoxAdapter(
                      child: SizedBox(height: AppSpacing.sectionSpacing),
                    ),
                  ],
                );
              },
        ),
      ),
      bottomNavigationBar: ChildBottomNav(
        currentIndex: 0,
        onTabSelected: _handleTab,
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Header
  // ---------------------------------------------------------------------------
  Widget _buildHeader(AppProgressSnapshot progress) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.screenPadding,
        AppSpacing.sm,
        AppSpacing.screenPadding,
        0,
      ),
      child: Column(
        children: <Widget>[
          Row(
            children: <Widget>[
              GestureDetector(
                onTap: () {
                  HapticFeedback.selectionClick();
                  Get.back();
                },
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
              const SizedBox(width: AppSpacing.elementSpacing),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'خريطة المواد',
                      style: TextStyle(
                        fontSize: 21.sp,
                        fontWeight: FontWeight.w800,
                        color: ChildColors.textDark,
                        height: 1.2,
                      ),
                    ),
                    Text(
                      'اختر جزيرتك وابدأ المغامرة',
                      style: TextStyle(
                        fontSize: 11.5.sp,
                        fontWeight: FontWeight.w500,
                        color: ChildColors.textMuted,
                      ),
                    ),
                    const SizedBox(height: 5),
                    _buildGradeBadge(),
                  ],
                ),
              ),
              _buildStarsPill(progress.totalStars),
            ],
          ),
          const SizedBox(height: AppSpacing.cardSpacing),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topRight,
                end: Alignment.bottomLeft,
                colors: <Color>[Color(0xFFFFF7ED), Color(0xFFFFFDF9)],
              ),
              borderRadius: BorderRadius.circular(22),
              border: Border.all(
                color: ChildColors.primaryOrange.withValues(alpha: 0.14),
              ),
            ),
            child: Row(
              children: <Widget>[
                AnimatedBuilder(
                  animation: _wiggleAnimation,
                  builder: (BuildContext context, Widget? child) {
                    return Transform.rotate(
                      angle: _wiggleAnimation.value,
                      child: child,
                    );
                  },
                  child: Image.asset(
                    AppImagesConstants.boyThinking,
                    width: 72,
                    height: 72,
                    fit: BoxFit.contain,
                    errorBuilder:
                        (
                          BuildContext context,
                          Object error,
                          StackTrace? stackTrace,
                        ) {
                          return const Icon(
                            Icons.psychology_alt_rounded,
                            size: 54,
                            color: ChildColors.primaryOrange,
                          );
                        },
                  ),
                ),
                const SizedBox(width: AppSpacing.elementSpacing),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        'أي مادة تريد استكشافها؟',
                        style: TextStyle(
                          fontSize: 16.sp,
                          fontWeight: FontWeight.w800,
                          color: const Color(0xFFC2410C),
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        'كل جزيرة تحمل دروساً وتحديات ممتعة بانتظارك.',
                        style: TextStyle(
                          fontSize: 11.sp,
                          fontWeight: FontWeight.w500,
                          color: ChildColors.textMuted,
                          height: 1.4,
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
    );
  }

  /// Saved-grade badge under the map title; rebuilds the moment the
  /// student picks or switches a grade.
  Widget _buildGradeBadge() {
    return Obx(() {
      final String gradeId = AppProgressService.instance.sessionGradeId.value;
      final String title = StudentGrade.titleForId(
        gradeId.isEmpty ? _effectiveGradeId : gradeId,
      );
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

  Widget _buildStarsPill(int stars) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: ChildColors.cardWhite,
        borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: ChildColors.sunnyYellow.withValues(alpha: 0.2),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          const Icon(
            Icons.star_rounded,
            size: 17,
            color: ChildColors.sunnyYellow,
          ),
          const SizedBox(width: 3),
          Text(
            '$stars',
            style: TextStyle(
              fontSize: 12.sp,
              fontWeight: FontWeight.w800,
              color: ChildColors.textDark,
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Island map
  // ---------------------------------------------------------------------------
  Widget _buildIslandMap(List<Subject> subjects, AppProgressSnapshot progress) {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final double cardWidth =
            constraints.maxWidth - (AppSpacing.screenPadding * 2) - _sideInset;
        final double mapHeight =
            (subjects.length - 1) * _itemStep + _cardHeight + 12;

        return SizedBox(
          height: mapHeight,
          child: Stack(
            clipBehavior: Clip.none,
            children: <Widget>[
              Positioned.fill(
                child: CustomPaint(
                  painter: PrecisePathPainter(
                    itemCount: subjects.length,
                    itemStep: _itemStep,
                    cardWidth: cardWidth,
                    cardHeight: _cardHeight,
                    screenPadding: AppSpacing.screenPadding,
                  ),
                ),
              ),
              ...List<Widget>.generate(subjects.length, (int index) {
                final _SubjectIslandData data =
                    _islandData[index % _islandData.length];
                final Subject subject = _resolveSubject(subjects, data, index);
                final int completed = math.min(
                  _completedLessons(subject.id, progress),
                  _lessonsPerSubject,
                );
                final bool alignRight = index.isEven;
                final double left = alignRight
                    ? constraints.maxWidth -
                          AppSpacing.screenPadding -
                          cardWidth
                    : AppSpacing.screenPadding;

                return Positioned(
                  top: index * _itemStep,
                  left: left,
                  width: cardWidth,
                  child: SubjectCard(
                    title: data.title,
                    subtitle: data.subtitle,
                    imagePath: data.imagePath,
                    accentColor: data.accentColor,
                    pastelColor: data.pastelColor,
                    completedLessons: completed,
                    totalLessons: _lessonsPerSubject,
                    onTap: () => _openSubject(subject),
                  ),
                );
              }),
            ],
          ),
        );
      },
    );
  }

  Subject _resolveSubject(
    List<Subject> subjects,
    _SubjectIslandData data,
    int index,
  ) {
    for (final Subject subject in subjects) {
      final String id = subject.id.toLowerCase();
      final String title = subject.title.toLowerCase();

      switch (data.id) {
        case 'math':
          if (id.contains('math') || subject.title.contains('رياض')) {
            return subject;
          }
          break;
        case 'arabic':
          if (id.contains('arabic') || subject.title.contains('عربي')) {
            return subject;
          }
          break;
        case 'science':
          if (id.contains('science') || subject.title.contains('علوم')) {
            return subject;
          }
          break;
        case 'english':
          if (id.contains('english') ||
              title.contains('english') ||
              subject.title.contains('إنجليز') ||
              subject.title.contains('انجليز')) {
            return subject;
          }
          break;
      }
    }

    if (subjects.isEmpty) {
      final List<Subject> fallback = _fallbackSubjectsFor(_effectiveGradeId);
      return fallback[index % fallback.length];
    }
    return subjects[index % subjects.length];
  }

  int _completedLessons(String subjectId, AppProgressSnapshot snapshot) {
    return snapshot.completedLessonIds
        .where((String lessonId) => lessonId.startsWith('${subjectId}_'))
        .length;
  }
}

class _SubjectIslandData {
  const _SubjectIslandData({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.imagePath,
    required this.accentColor,
    required this.pastelColor,
  });

  final String id;
  final String title;
  final String subtitle;
  final String imagePath;
  final Color accentColor;
  final Color pastelColor;
}

/// Dashed winding path that connects the centre of every island card.
class PrecisePathPainter extends CustomPainter {
  PrecisePathPainter({
    required this.itemCount,
    required this.itemStep,
    required this.cardWidth,
    required this.cardHeight,
    required this.screenPadding,
  });

  final int itemCount;
  final double itemStep;
  final double cardWidth;
  final double cardHeight;
  final double screenPadding;

  @override
  void paint(Canvas canvas, Size size) {
    if (itemCount <= 1) return;

    final Paint paint = Paint()
      ..color = ChildColors.primaryOrange.withValues(alpha: 0.32)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4.5
      ..strokeCap = StrokeCap.round;

    final Path path = Path();
    final List<Offset> cardCenters = <Offset>[];

    for (int i = 0; i < itemCount; i++) {
      final bool alignRight = i.isEven;
      final double left = alignRight
          ? size.width - screenPadding - cardWidth
          : screenPadding;
      cardCenters.add(
        Offset(left + (cardWidth / 2), (i * itemStep) + (cardHeight / 2)),
      );
    }

    path.moveTo(cardCenters[0].dx, cardCenters[0].dy);

    for (int i = 0; i < cardCenters.length - 1; i++) {
      final Offset start = cardCenters[i];
      final Offset end = cardCenters[i + 1];
      final double controlY = (start.dy + end.dy) / 2;

      path.cubicTo(start.dx, controlY, end.dx, controlY, end.dx, end.dy);
    }

    final Path dashPath = Path();
    const double dashWidth = 9.0;
    const double dashSpace = 7.0;

    for (final PathMetric metric in path.computeMetrics()) {
      double distance = 0.0;
      while (distance < metric.length) {
        dashPath.addPath(
          metric.extractPath(distance, distance + dashWidth),
          Offset.zero,
        );
        distance += dashWidth + dashSpace;
      }
    }

    canvas.drawPath(dashPath, paint);
  }

  @override
  bool shouldRepaint(covariant PrecisePathPainter oldDelegate) {
    return oldDelegate.itemCount != itemCount ||
        oldDelegate.itemStep != itemStep ||
        oldDelegate.cardWidth != cardWidth ||
        oldDelegate.cardHeight != cardHeight ||
        oldDelegate.screenPadding != screenPadding;
  }
}
