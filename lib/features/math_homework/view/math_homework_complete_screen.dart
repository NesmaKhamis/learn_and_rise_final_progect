import 'dart:math' as math;

import 'package:get/get.dart';
import 'package:learn_and_rise_final_progect/core/grade/student_grade.dart';
import 'package:learn_and_rise_final_progect/core/imports/common_imports.dart';
import 'package:learn_and_rise_final_progect/core/routing/app_routes.dart';
import 'package:learn_and_rise_final_progect/core/routing/route_arguments.dart';
import 'package:learn_and_rise_final_progect/core/widgets/student_avatar.dart';
import 'package:learn_and_rise_final_progect/data/models/models.dart';
import 'package:learn_and_rise_final_progect/data/services/app_progress_service.dart';

const Color _kOrange = Color(0xFFF68D01);
const Color _kOrangeLight = Color(0xFFFFA022);
const Color _kOrangePale = Color(0xFFFFF3E0);
const Color _kOrangeBorder = Color(0xFFFFCC80);
const Color _kBg = Color(0xFFFFF8F0);

const int _kTotalNodes = 10;

class MathHomeworkCompleteScreen extends StatefulWidget {
  const MathHomeworkCompleteScreen({super.key, this.args});

  final SolveFlowArgs? args;

  @override
  State<MathHomeworkCompleteScreen> createState() =>
      _MathHomeworkCompleteScreenState();
}

class _MathHomeworkCompleteScreenState extends State<MathHomeworkCompleteScreen>
    with SingleTickerProviderStateMixin {
  int _activeNode = 1;

  String? _selectedAnswer;
  bool _confirmed = false;

  late final AnimationController _shakeCtrl;
  late final Animation<double> _shakeAnim;

  static const List<_QuestionData> _demoQuestions = [
    _QuestionData(
      text: 'ما ناتج 15 + 12؟',
      options: ['22', '27', '25'],
      correct: '27',
    ),
    _QuestionData(
      text: 'ما ناتج 20 - 8؟',
      options: ['10', '14', '12'],
      correct: '12',
    ),
    _QuestionData(
      text: 'ما ناتج 6 × 3؟',
      options: ['18', '21', '15'],
      correct: '18',
    ),
    _QuestionData(
      text: 'ما ناتج 36 ÷ 4؟',
      options: ['8', '9', '7'],
      correct: '9',
    ),
    _QuestionData(
      text: 'ما ناتج 14 + 9؟',
      options: ['23', '21', '25'],
      correct: '23',
    ),
    _QuestionData(
      text: 'ما ناتج 30 - 13؟',
      options: ['15', '19', '17'],
      correct: '17',
    ),
    _QuestionData(
      text: 'ما ناتج 5 × 7؟',
      options: ['30', '35', '40'],
      correct: '35',
    ),
    _QuestionData(
      text: 'ما ناتج 48 ÷ 6؟',
      options: ['7', '9', '8'],
      correct: '8',
    ),
    _QuestionData(
      text: 'ما ناتج 22 + 18؟',
      options: ['38', '42', '40'],
      correct: '40',
    ),
    _QuestionData(
      text: 'ما ناتج 50 - 27؟',
      options: ['21', '25', '23'],
      correct: '23',
    ),
  ];

  _QuestionData get _currentQ {
    if (widget.args != null) {
      final questions = widget.args!.activity.questions;
      final idx = (_activeNode - 1).clamp(0, questions.length - 1);
      final q = questions[idx];
      return _QuestionData(
        text: q.question,
        options: q.options,
        correct: q.correctAnswer,
      );
    }
    return _demoQuestions[(_activeNode - 1).clamp(
      0,
      _demoQuestions.length - 1,
    )];
  }

  final Set<int> _completedNodes = {};

  @override
  void initState() {
    super.initState();
    _shakeCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _shakeAnim = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 0.0, end: -9.0), weight: 1),
      TweenSequenceItem(tween: Tween(begin: -9.0, end: 9.0), weight: 2),
      TweenSequenceItem(tween: Tween(begin: 9.0, end: -6.0), weight: 2),
      TweenSequenceItem(tween: Tween(begin: -6.0, end: 6.0), weight: 2),
      TweenSequenceItem(tween: Tween(begin: 6.0, end: 0.0), weight: 1),
    ]).animate(CurvedAnimation(parent: _shakeCtrl, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _shakeCtrl.dispose();
    super.dispose();
  }

  void _onNodeTap(int node) {
    if (node != 1 && !_completedNodes.contains(node - 1)) return;
    if (_activeNode == node) return;
    setState(() {
      _activeNode = node;
      _selectedAnswer = null;
      _confirmed = false;
    });
  }

  void _onAnswerTap(String answer) {
    if (_confirmed) return;
    setState(() {
      _selectedAnswer = _selectedAnswer == answer ? null : answer;
    });
  }

  Future<void> _onConfirm() async {
    if (_selectedAnswer == null) {
      _shakeCtrl.forward(from: 0);
      return;
    }
    if (_confirmed) return;

    final bool correct = _selectedAnswer == _currentQ.correct;
    setState(() => _confirmed = true);
    if (correct) _completedNodes.add(_activeNode);

    await Future.delayed(const Duration(milliseconds: 900));
    if (!mounted) return;

    if (_completedNodes.length == _kTotalNodes) {
      _navigateToCompletion();
      return;
    }

    final int next = _nextNode();
    setState(() {
      _activeNode = next;
      _selectedAnswer = null;
      _confirmed = false;
    });
  }

  int _nextNode() {
    for (int i = _activeNode + 1; i <= _kTotalNodes; i++) {
      if (!_completedNodes.contains(i)) return i;
    }
    for (int i = 1; i < _activeNode; i++) {
      if (!_completedNodes.contains(i)) return i;
    }
    return _activeNode;
  }

  void _navigateToCompletion() {
    if (widget.args == null) {
      Navigator.of(context).pop();
      return;
    }
    Navigator.pushReplacementNamed(
      context,
      AppRoutes.completion,
      arguments: SolveResultArgs(
        subject: widget.args!.subject,
        result: SolveResult(
          activity: widget.args!.activity,
          totalQuestions: _kTotalNodes,
          correctAnswers: _completedNodes.length,
          earnedPoints: widget.args!.activity.pointsReward,
          earnedStars: 3,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: _kBg,
        body: SafeArea(
          child: Column(
            children: [
              _Header(onBack: () => Navigator.of(context).pop()),
              _ThinkingBoyBanner(questionHint: _currentQ.text),
              Expanded(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: EdgeInsets.fromLTRB(18.w, 4.h, 18.w, 16.h),
                  child: Column(
                    children: [
                      _MainPanel(
                        question: _currentQ,
                        selectedAnswer: _selectedAnswer,
                        confirmed: _confirmed,
                        onAnswerTap: _onAnswerTap,
                        completedNodes: _completedNodes,
                        activeNode: _activeNode,
                        onNodeTap: _onNodeTap,
                      ),
                      SizedBox(height: 20.h),
                      AnimatedBuilder(
                        animation: _shakeAnim,
                        builder: (_, child) => Transform.translate(
                          offset: Offset(_shakeAnim.value, 0),
                          child: child,
                        ),
                        child: _ConfirmButton(
                          enabled: _selectedAnswer != null && !_confirmed,
                          onTap: _onConfirm,
                        ),
                      ),
                      SizedBox(height: 8.h),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        bottomNavigationBar: const _BottomNav(),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.onBack});
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 11.h),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: _kOrange.withValues(alpha: 0.10),
            blurRadius: 12.r,
            offset: Offset(0, 3.h),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Back button
          GestureDetector(
            onTap: onBack,
            child: Container(
              width: 42.w,
              height: 42.h,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12.r),
                border: Border.all(color: _kOrange, width: 2.w),
                boxShadow: [
                  BoxShadow(
                    color: _kOrange.withValues(alpha: 0.20),
                    blurRadius: 8.r,
                    offset: Offset(0, 3.h),
                  ),
                ],
              ),
              child: AppArrowIcon(
                direction: AppArrowDirection.back,
                color: _kOrange,
                size: AppArrowSizes.sm.sp,
              ),
            ),
          ),
          // Centered title
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                PrimaryText(
                  'واجب الرياضيات ممتع! 🔢',
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w900,
                  color: _kOrange,
                  textAlign: TextAlign.center,
                ),
                Obx(() {
                  final String gradeTitle = StudentGrade.titleForId(
                    AppProgressService.instance.sessionGradeId.value,
                  );
                  return PrimaryText(
                    gradeTitle.isEmpty
                        ? 'العد والحساب'
                        : '$gradeTitle — العد والحساب',
                    fontSize: 10.sp,
                    fontWeight: FontWeight.w600,
                    color: _kOrangeLight,
                    textAlign: TextAlign.center,
                  );
                }),
              ],
            ),
          ),
          // Profile
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Obx(() {
                    final String name =
                        AppProgressService.instance.activeStudentName.value;
                    return PrimaryText(
                      'أهلاً بك يا $name!',
                      fontSize: 10.sp,
                      fontWeight: FontWeight.w800,
                      color: AppColors.black,
                    );
                  }),
                  Obx(() {
                    final String gradeTitle = StudentGrade.titleForId(
                      AppProgressService.instance.sessionGradeId.value,
                    );
                    return PrimaryText(
                      gradeTitle.isEmpty ? 'بطل الرياضيات' : gradeTitle,
                      fontSize: 9.sp,
                      fontWeight: FontWeight.w500,
                      color: AppColors.gray2,
                    );
                  }),
                ],
              ),
              SizedBox(width: 7.w),
              Container(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: _kOrange, width: 2.r),
                  boxShadow: [
                    BoxShadow(
                      color: _kOrange.withValues(alpha: 0.28),
                      blurRadius: 6.r,
                    ),
                  ],
                ),
                child: StudentAvatar(size: 38.r),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ThinkingBoyBanner extends StatelessWidget {
  const _ThinkingBoyBanner({required this.questionHint});
  final String questionHint;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: _kBg,
      padding: EdgeInsets.symmetric(horizontal: 18.w, vertical: 6.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          SizedBox(
            width: 100.w,
            height: 110.h,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Positioned(
                  bottom: 0,
                  right: 0,
                  child: Image.asset(
                    AppImagesConstants.boyThinking,
                    height: 100.h,
                    fit: BoxFit.contain,
                  ),
                ),
                Positioned(
                  top: 0,
                  left: 0,
                  child: Container(
                    padding: EdgeInsets.all(5.r),
                    decoration: BoxDecoration(
                      color: _kOrange.withValues(alpha: 0.13),
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: _kOrange.withValues(alpha: 0.22),
                          blurRadius: 10.r,
                          spreadRadius: 1.r,
                        ),
                      ],
                    ),
                    child: Image.asset(
                      AppImagesConstants.lightbulbQuestion,
                      height: 42.h,
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 11.h),
              decoration: BoxDecoration(
                color: _kOrange.withValues(alpha: 0.09),
                borderRadius: BorderRadius.only(
                  topRight: Radius.circular(18.r),
                  topLeft: Radius.circular(18.r),
                  bottomRight: Radius.circular(4.r),
                  bottomLeft: Radius.circular(18.r),
                ),
                border: Border.all(
                  color: _kOrange.withValues(alpha: 0.28),
                  width: 1.5.w,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  PrimaryText(
                    'احسب وأختر الاجابة الصحيحة! 💭',
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w800,
                    color: const Color(0xFFE07800),
                    heightText: 1.4,
                  ),
                  SizedBox(height: 4.h),
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 10.w,
                      vertical: 4.h,
                    ),
                    decoration: BoxDecoration(
                      color: _kOrange,
                      borderRadius: BorderRadius.circular(10.r),
                    ),
                    child: PrimaryText(
                      questionHint,
                      fontSize: 15.sp,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MainPanel extends StatelessWidget {
  const _MainPanel({
    required this.question,
    required this.selectedAnswer,
    required this.confirmed,
    required this.onAnswerTap,
    required this.completedNodes,
    required this.activeNode,
    required this.onNodeTap,
  });

  final _QuestionData question;
  final String? selectedAnswer;
  final bool confirmed;
  final ValueChanged<String> onAnswerTap;
  final Set<int> completedNodes;
  final int activeNode;
  final ValueChanged<int> onNodeTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28.r),
        border: Border.all(color: _kOrangeBorder, width: 1.5.w),
        boxShadow: [
          BoxShadow(
            color: _kOrange.withValues(alpha: 0.10),
            blurRadius: 20.r,
            offset: Offset(0, 8.h),
          ),
        ],
      ),
      child: Column(
        children: [
          _ProblemSection(
            question: question,
            selectedAnswer: selectedAnswer,
            confirmed: confirmed,
            onAnswerTap: onAnswerTap,
          ),
          _PanelDivider(),
          _PathSection(
            completedNodes: completedNodes,
            activeNode: activeNode,
            onNodeTap: onNodeTap,
          ),
        ],
      ),
    );
  }
}

class _ProblemSection extends StatelessWidget {
  const _ProblemSection({
    required this.question,
    required this.selectedAnswer,
    required this.confirmed,
    required this.onAnswerTap,
  });

  final _QuestionData question;
  final String? selectedAnswer;
  final bool confirmed;
  final ValueChanged<String> onAnswerTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(16.w, 20.h, 16.w, 20.h),
      child: Column(
        children: [
          Container(
            width: double.infinity,
            padding: EdgeInsets.symmetric(vertical: 18.h, horizontal: 20.w),
            decoration: BoxDecoration(
              color: _kOrangePale,
              borderRadius: BorderRadius.circular(20.r),
              border: Border.all(color: _kOrangeBorder, width: 1.5.w),
            ),
            child: Column(
              children: [
                PrimaryText(
                  'المسألة الرياضية',
                  fontSize: 12.sp,
                  fontWeight: FontWeight.w700,
                  color: _kOrangeLight,
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: 6.h),
                Text(
                  question.text,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 36.sp,
                    fontWeight: FontWeight.w900,
                    color: _kOrange,
                    letterSpacing: 1,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 18.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: question.options.map((opt) {
              final bool isSelected = opt == selectedAnswer;
              final bool isCorrect = confirmed && opt == question.correct;
              final bool isWrong =
                  confirmed && isSelected && opt != question.correct;

              Color bg = Colors.white;
              Color border = _kOrangeBorder;
              Color fg = _kOrange;

              if (isCorrect) {
                bg = AppColors.green5;
                border = AppColors.green;
                fg = Colors.white;
              } else if (isWrong) {
                bg = AppColors.bink.withValues(alpha: 0.10);
                border = AppColors.bink;
                fg = AppColors.bink;
              } else if (isSelected) {
                bg = _kOrange;
                border = const Color(0xFFE07800);
                fg = Colors.white;
              }

              return GestureDetector(
                onTap: () => onAnswerTap(opt),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: 94.w,
                  height: 88.h,
                  decoration: BoxDecoration(
                    color: bg,
                    borderRadius: BorderRadius.circular(24.r),
                    border: Border.all(color: border, width: 2.w),
                    boxShadow: [
                      BoxShadow(
                        color: (isSelected || isCorrect)
                            ? border.withValues(alpha: 0.32)
                            : Colors.black.withValues(alpha: 0.05),
                        blurRadius: isSelected ? 14.r : 8.r,
                        offset: Offset(0, isSelected ? 5.h : 2.h),
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        opt,
                        style: TextStyle(
                          fontSize: 30.sp,
                          fontWeight: FontWeight.w900,
                          color: fg,
                          height: 1,
                        ),
                      ),
                      if (isCorrect) ...[
                        SizedBox(height: 2.h),
                        Icon(
                          Icons.check_circle_rounded,
                          color: Colors.white,
                          size: 14.sp,
                        ),
                      ] else if (isWrong) ...[
                        SizedBox(height: 2.h),
                        Icon(
                          Icons.cancel_rounded,
                          color: AppColors.bink,
                          size: 14.sp,
                        ),
                      ],
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}

class _PanelDivider extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      child: Row(
        children: [
          Expanded(child: Divider(color: _kOrangeBorder, thickness: 1.5)),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 10.w),
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 4.h),
              decoration: BoxDecoration(
                color: _kOrangePale,
                borderRadius: BorderRadius.circular(12.r),
                border: Border.all(color: _kOrangeBorder),
              ),
              child: PrimaryText(
                'مسار التقدم',
                fontSize: 11.sp,
                fontWeight: FontWeight.w800,
                color: _kOrange,
              ),
            ),
          ),
          Expanded(child: Divider(color: _kOrangeBorder, thickness: 1.5)),
        ],
      ),
    );
  }
}

class _PathSection extends StatelessWidget {
  const _PathSection({
    required this.completedNodes,
    required this.activeNode,
    required this.onNodeTap,
  });

  final Set<int> completedNodes;
  final int activeNode;
  final ValueChanged<int> onNodeTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 20.h),
      child: Column(
        children: [
          // Progress label
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              PrimaryText(
                '${completedNodes.length} / $_kTotalNodes مكتمل',
                fontSize: 11.sp,
                fontWeight: FontWeight.w700,
                color: AppColors.gray2,
              ),
              PrimaryText(
                'السؤال $activeNode نشط الآن',
                fontSize: 11.sp,
                fontWeight: FontWeight.w700,
                color: _kOrange,
              ),
            ],
          ),
          SizedBox(height: 10.h),
          // Progress bar
          ClipRRect(
            borderRadius: BorderRadius.circular(6.r),
            child: LinearProgressIndicator(
              value: completedNodes.length / _kTotalNodes,
              backgroundColor: _kOrangeBorder.withValues(alpha: 0.4),
              valueColor: const AlwaysStoppedAnimation<Color>(_kOrange),
              minHeight: 6,
            ),
          ),
          SizedBox(height: 14.h),
          SizedBox(
            height: 220.h,
            child: CustomPaint(
              painter: _PathPainter(
                completedNodes: completedNodes,
                activeNode: activeNode,
              ),
              child: _NodeGrid(
                completedNodes: completedNodes,
                activeNode: activeNode,
                onNodeTap: onNodeTap,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _NodeGrid extends StatelessWidget {
  const _NodeGrid({
    required this.completedNodes,
    required this.activeNode,
    required this.onNodeTap,
  });

  final Set<int> completedNodes;
  final int activeNode;
  final ValueChanged<int> onNodeTap;

  static List<Offset> _nodeOffsets(Size size) {
    final double w = size.width;
    final double h = size.height;
    final double rowY0 = h * 0.22;
    final double rowY1 = h * 0.78;
    const int cols = 5;
    final List<Offset> positions = [];
    for (int i = 0; i < cols; i++) {
      final double x = w - (w / (cols - 1)) * i;
      positions.add(Offset(x.clamp(0, w), rowY0));
    }
    for (int i = 0; i < cols; i++) {
      final double x = (w / (cols - 1)) * i;
      positions.add(Offset(x.clamp(0, w), rowY1));
    }
    return positions;
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final Size size = Size(constraints.maxWidth, constraints.maxHeight);
        final List<Offset> positions = _nodeOffsets(size);

        return Stack(
          clipBehavior: Clip.none,
          children: List.generate(_kTotalNodes, (i) {
            final int node = i + 1;
            final Offset pos = positions[i];
            final bool completed = completedNodes.contains(node);
            final bool active = node == activeNode;
            final bool locked =
                node != 1 && !completedNodes.contains(node - 1) && !active;

            return Positioned(
              left: pos.dx - 22.r,
              top: pos.dy - 22.r,
              child: GestureDetector(
                onTap: locked ? null : () => onNodeTap(node),
                child: _PathNode(
                  label: '$node',
                  completed: completed,
                  active: active,
                  locked: locked,
                ),
              ),
            );
          }),
        );
      },
    );
  }
}

class _PathPainter extends CustomPainter {
  const _PathPainter({required this.completedNodes, required this.activeNode});

  final Set<int> completedNodes;
  final int activeNode;

  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;
    final double rowY0 = h * 0.22;
    final double rowY1 = h * 0.78;
    const int cols = 5;

    final List<Offset> pos = [];
    for (int i = 0; i < cols; i++) {
      pos.add(Offset(w - (w / (cols - 1)) * i, rowY0));
    }
    for (int i = 0; i < cols; i++) {
      pos.add(Offset((w / (cols - 1)) * i, rowY1));
    }

    for (int i = 0; i < _kTotalNodes - 1; i++) {
      final bool segmentDone =
          completedNodes.contains(i + 1) && completedNodes.contains(i + 2);
      _drawDashedLine(
        canvas,
        pos[i],
        pos[i + 1],
        segmentDone ? _kOrange : _kOrangeBorder,
        segmentDone ? 3.0 : 2.0,
      );
    }
  }

  void _drawDashedLine(
    Canvas canvas,
    Offset p1,
    Offset p2,
    Color color,
    double strokeWidth,
  ) {
    final Paint paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    const double dashLen = 8;
    const double gapLen = 5;
    final double dx = p2.dx - p1.dx;
    final double dy = p2.dy - p1.dy;
    final double dist = math.sqrt(dx * dx + dy * dy);
    final double stepX = dx / dist;
    final double stepY = dy / dist;

    double traveled = 0;
    bool drawing = true;
    while (traveled < dist) {
      final double segEnd = math.min(
        traveled + (drawing ? dashLen : gapLen),
        dist,
      );
      if (drawing) {
        canvas.drawLine(
          Offset(p1.dx + stepX * traveled, p1.dy + stepY * traveled),
          Offset(p1.dx + stepX * segEnd, p1.dy + stepY * segEnd),
          paint,
        );
      }
      traveled = segEnd;
      drawing = !drawing;
    }
  }

  @override
  bool shouldRepaint(covariant _PathPainter old) =>
      old.completedNodes != completedNodes || old.activeNode != activeNode;
}

class _PathNode extends StatelessWidget {
  const _PathNode({
    required this.label,
    required this.completed,
    required this.active,
    required this.locked,
  });

  final String label;
  final bool completed;
  final bool active;
  final bool locked;

  @override
  Widget build(BuildContext context) {
    Color bg;
    Color border;
    Color fg;

    if (completed) {
      bg = AppColors.green5;
      border = AppColors.green;
      fg = Colors.white;
    } else if (active) {
      bg = _kOrange;
      border = const Color(0xFFE07800);
      fg = Colors.white;
    } else if (locked) {
      bg = AppColors.ghostWhite4;
      border = AppColors.ghostWhite4;
      fg = AppColors.gray2;
    } else {
      bg = Colors.white;
      border = _kOrangeBorder;
      fg = _kOrange;
    }

    final double size = active ? 46.r : 40.r;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: bg,
        shape: BoxShape.circle,
        border: Border.all(color: border, width: active ? 3 : 2),
        boxShadow: active || completed
            ? [
                BoxShadow(
                  color: border.withValues(alpha: 0.38),
                  blurRadius: active ? 14 : 8,
                  offset: const Offset(0, 3),
                ),
              ]
            : [],
      ),
      alignment: Alignment.center,
      child: completed
          ? Icon(Icons.check_rounded, color: Colors.white, size: 18.sp)
          : locked
          ? Icon(Icons.lock_rounded, color: AppColors.gray2, size: 14.sp)
          : Text(
              label,
              style: TextStyle(
                fontSize: active ? 16.sp : 14.sp,
                fontWeight: FontWeight.w900,
                color: fg,
              ),
            ),
    );
  }
}

class _ConfirmButton extends StatelessWidget {
  const _ConfirmButton({required this.enabled, required this.onTap});

  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: enabled ? onTap : null,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        width: double.infinity,
        height: 56.h,
        decoration: BoxDecoration(
          gradient: enabled
              ? const LinearGradient(
                  colors: [Color(0xFFFFA022), Color(0xFFF68D01)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                )
              : LinearGradient(
                  colors: [AppColors.ghostWhite4, AppColors.ghostWhite4],
                ),
          borderRadius: BorderRadius.circular(28.r),
          boxShadow: enabled
              ? [
                  BoxShadow(
                    color: _kOrange.withValues(alpha: 0.38),
                    blurRadius: 16.r,
                    offset: Offset(0, 6.h),
                  ),
                ]
              : [],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (enabled)
              Padding(
                padding: EdgeInsets.only(left: 8.w),
                child: Icon(
                  Icons.check_circle_outline_rounded,
                  color: Colors.white,
                  size: 20.sp,
                ),
              ),
            PrimaryText(
              'تأكيد وإكمال',
              fontSize: 19.sp,
              fontWeight: FontWeight.w900,
              color: enabled ? Colors.white : AppColors.gray2,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class _BottomNav extends StatelessWidget {
  const _BottomNav();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 68.h,
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(
          top: BorderSide(color: _kOrangeBorder, width: 1.5.w),
        ),
        borderRadius: BorderRadius.vertical(top: Radius.circular(22.r)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.07),
            blurRadius: 12.r,
            offset: const Offset(0, -3),
          ),
        ],
      ),
      child: Directionality(
        textDirection: TextDirection.rtl,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: const [
            _NavItem(icon: Icons.home_rounded, label: 'الرئيسية', active: true),
            _NavItem(icon: Icons.trending_up_rounded, label: 'تقدمي'),
            _NavItem(icon: Icons.extension_outlined, label: 'تحديات'),
            _NavItem(icon: Icons.person_outline_rounded, label: 'ملفي'),
          ],
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.icon,
    required this.label,
    this.active = false,
  });

  final IconData icon;
  final String label;
  final bool active;

  @override
  Widget build(BuildContext context) {
    final Color c = active ? _kOrange : Colors.black38;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: c, size: 24.sp),
        SizedBox(height: 2.h),
        Text(
          label,
          style: TextStyle(
            fontSize: 9.sp,
            fontWeight: active ? FontWeight.w800 : FontWeight.w500,
            color: c,
          ),
        ),
        SizedBox(height: 2.h),
        AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          height: 3.h,
          width: active ? 18.w : 0,
          decoration: BoxDecoration(
            color: _kOrange,
            borderRadius: BorderRadius.circular(10.r),
          ),
        ),
      ],
    );
  }
}

class _QuestionData {
  const _QuestionData({
    required this.text,
    required this.options,
    required this.correct,
  });

  final String text;
  final List<String> options;
  final String correct;
}
