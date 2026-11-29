import 'dart:ui';
import 'package:flutter/material.dart';
import '../../../core/imports/common_imports.dart';
import '../../../core/routing/app_routes.dart';
import '../../../core/routing/route_arguments.dart';
import '../../../data/models/subject.dart';
import '../../../data/services/content_service.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with SingleTickerProviderStateMixin {
  late AnimationController _wiggleController;
  late Animation<double> _wiggleAnimation;

  final List<String> customSubjectImages = [
    'assets/images/1.png',
    'assets/images/2.png',
    'assets/images/3.png',
    'assets/images/4.png',
  ];

  @override
  void initState() {
    super.initState();
    _wiggleController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    )..repeat(reverse: true);

    _wiggleAnimation = Tween<double>(begin: -0.05, end: 0.05).animate(
      CurvedAnimation(parent: _wiggleController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _wiggleController.dispose();
    super.dispose();
  }

  String _getSubjectTitle(Subject subject, int index) {
    if (index == 0) return 'مملكة الأرقام';
    if (index == 1) return 'جزيرة الكلمات';
    if (index == 2) return 'كوكب العلوم';
    if (index == 3) return 'عالم ABC';
    return subject.title;
  }

  Color _getSubjectGlowColor(Subject subject, int index) {
    if (index == 0) return const Color(0xFF2962FF);
    if (index == 1) return const Color(0xFF00C853);
    if (index == 2) return const Color(0xFFFFAB00);
    if (index == 3) return const Color(0xFFFF1744);
    return const Color(0xFF2962FF);
  }

  String _getSubjectImage(int index) {
    if (index < customSubjectImages.length) {
      return customSubjectImages[index];
    }
    return customSubjectImages[0];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      body: SafeArea(
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            // 1. الجزء العلوي (Header + الولد المفكر + العنوان)
            SliverToBoxAdapter(
              child: Column(
                children: [
                  Padding(
                    padding: EdgeInsets.only(top: 16.0.h, right: 20.0.w, left: 20.0.w),
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        const HeaderSection(),
                        Align(
                          alignment: Alignment.centerLeft,
                          child: GestureDetector(
                            onTap: () => Navigator.pop(context),
                            child: Container(
                              padding: EdgeInsets.all(8.r),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                shape: BoxShape.circle,
                                border: Border.all(color: const Color(0xFFFFCC80), width: 1.5),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.05),
                                    blurRadius: 5,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: Icon(
                                Icons.arrow_forward_ios,
                                size: 25.sp,
                                color: Colors.orange,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  AppSizes.h10,
                  AnimatedBuilder(
                    animation: _wiggleAnimation,
                    builder: (context, child) {
                      return Transform.rotate(angle: _wiggleAnimation.value, child: child);
                    },
                    child: Image.asset(
                      AppImagesConstants.boyThinking,
                      height: 95.h,
                      fit: BoxFit.contain,
                    ),
                  ),
                  AppSizes.h8,
                  PrimaryText(
                    'أي مادة تريد استكشافها؟',
                    textAlign: TextAlign.center,
                    fontSize: 22.sp,
                    fontWeight: FontWeight.w900,
                    color: const Color(0xFFFF9800),
                  ),
                  AppSizes.h15,
                ],
              ),
            ),

            // 2. الجزء المتموج والكروت السلسة على مستوى الشاشة
            SliverToBoxAdapter(
              child: FutureBuilder<List<Subject>>(
                future: ContentService().getSubjects(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState != ConnectionState.done) {
                    return SizedBox(
                      height: 200.h,
                      child: const Center(child: CircularProgressIndicator()),
                    );
                  }

                  final List<Subject> subjects = snapshot.data ?? const <Subject>[];

                  if (subjects.isEmpty) {
                    return const SizedBox.shrink();
                  }

                  final double itemStep = 180.h;

                  return LayoutBuilder(
                    builder: (context, constraints) {
                      return SizedBox(
                        height: subjects.length * itemStep + 60.h,
                        width: constraints.maxWidth,
                        child: Stack(
                          children: [
                            // رسم الخط المتقطع المتموج
                            Positioned.fill(
                              child: CustomPaint(
                                painter: PrecisePathPainter(
                                  itemCount: subjects.length,
                                  itemStep: itemStep,
                                ),
                              ),
                            ),

                            // عرض البطاقات مع ربط المادة الصحيحة
                            ...List.generate(subjects.length, (index) {
                              final bool isRight = index % 2 == 0;
                              final String displayTitle = _getSubjectTitle(subjects[0], index);
                              final Color glowColor = _getSubjectGlowColor(subjects[0], index);
                              final String cardImagePath = _getSubjectImage(index);

                              // 🎯 ربط كل بطاقة ببيانات المادة المطلوبة بالضبط
                              Subject targetSubject;
                              if (index == 0) {
                                // مملكة الأرقام -> رياضيات
                                targetSubject = subjects.firstWhere(
                                      (s) => s.id.toLowerCase().contains('math') || s.title.contains('رياضيات'),
                                  orElse: () => subjects[index < subjects.length ? index : 0],
                                );
                              } else if (index == 1) {
                                // جزيرة الكلمات -> عربي
                                targetSubject = subjects.firstWhere(
                                      (s) => s.id.toLowerCase().contains('arabic') || s.title.contains('عربي'),
                                  orElse: () => subjects[index < subjects.length ? index : 0],
                                );
                              } else if (index == 2) {
                                // كوكب العلوم -> علوم
                                targetSubject = subjects.firstWhere(
                                      (s) => s.id.toLowerCase().contains('science') || s.title.contains('علوم'),
                                  orElse: () => subjects[index < subjects.length ? index : 0],
                                );
                              } else if (index == 3) {
                                // عالم ABC -> إنجليزي
                                targetSubject = subjects.firstWhere(
                                      (s) => s.id.toLowerCase().contains('english') || s.title.contains('إنجليزي') || s.title.contains('انجليزي'),
                                  orElse: () => subjects[index < subjects.length ? index : 0],
                                );
                              } else {
                                targetSubject = subjects[index % subjects.length];
                              }

                              return Positioned(
                                top: index * itemStep,
                                left: isRight ? null : 35.w,
                                right: isRight ? 35.w : null,
                                child: GestureDetector(
                                  onTap: () {
                                    Navigator.pushNamed(
                                      context,
                                      AppRoutes.subjectModule,
                                      arguments: SubjectRouteArgs(subject: targetSubject),
                                    );
                                  },
                                  child: SubjectCardDesignTwo(
                                    title: displayTitle,
                                    imagePath: cardImagePath,
                                    glowColor: glowColor,
                                  ),
                                ),
                              );
                            }),
                          ],
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// 🎨 كارت المادة
class SubjectCardDesignTwo extends StatelessWidget {
  final String title;
  final String imagePath;
  final Color glowColor;

  const SubjectCardDesignTwo({
    super.key,
    required this.title,
    required this.imagePath,
    required this.glowColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 175.w,
      height: 165.h,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
          BoxShadow(
            color: glowColor.withOpacity(0.7),
            blurRadius: 10,
            spreadRadius: -3,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          Expanded(
            child: Padding(
              padding: EdgeInsets.all(8.r),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(18.r),
                child: Container(
                  width: double.infinity,
                  color: Colors.white,
                  child: Image.asset(
                    imagePath,
                    fit: BoxFit.cover,
                  ),
                ),
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.only(bottom: 12.h, top: 2.h, left: 6.w, right: 6.w),
            child: Text(
              title,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 16.sp,
                fontWeight: FontWeight.w900,
                color: Colors.black,
                fontFamily: 'Cairo',
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// ✏️ رسم المسار المتموج المتقطع
class PrecisePathPainter extends CustomPainter {
  final int itemCount;
  final double itemStep;

  PrecisePathPainter({required this.itemCount, required this.itemStep});

  @override
  void paint(Canvas canvas, Size size) {
    if (itemCount <= 1) return;

    final paint = Paint()
      ..color = const Color(0xFF607D8B)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5.5
      ..strokeCap = StrokeCap.round;

    final path = Path();
    List<Offset> cardCenters = [];

    for (int i = 0; i < itemCount; i++) {
      double y = (i * itemStep) + 82.5.h;
      double x = (i % 2 == 0) ? size.width - 122.w : 122.w;
      cardCenters.add(Offset(x, y));
    }

    path.moveTo(cardCenters[0].dx, cardCenters[0].dy);

    for (int i = 0; i < cardCenters.length - 1; i++) {
      Offset pStart = cardCenters[i];
      Offset pEnd = cardCenters[i + 1];

      double controlY = (pStart.dy + pEnd.dy) / 2;

      path.cubicTo(
        pStart.dx, controlY,
        pEnd.dx, controlY,
        pEnd.dx, pEnd.dy,
      );
    }

    final Path dashPath = Path();
    double dashWidth = 10.0;
    double dashSpace = 7.0;

    for (PathMetric metric in path.computeMetrics()) {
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
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}