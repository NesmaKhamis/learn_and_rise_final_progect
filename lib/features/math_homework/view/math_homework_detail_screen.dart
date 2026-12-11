import 'package:get/get.dart';
import 'package:learn_and_rise_final_progect/core/imports/common_imports.dart';
import 'package:learn_and_rise_final_progect/core/routing/app_routes.dart';
import 'package:learn_and_rise_final_progect/core/routing/route_arguments.dart';
import 'package:learn_and_rise_final_progect/data/models/models.dart';
import 'package:learn_and_rise_final_progect/core/widgets/student_avatar.dart';
import 'package:learn_and_rise_final_progect/data/services/app_progress_service.dart';

class MathHomeworkDetailScreen extends StatefulWidget {
  const MathHomeworkDetailScreen({super.key, required this.args});

  final SolveFlowArgs args;

  @override
  State<MathHomeworkDetailScreen> createState() =>
      _MathHomeworkDetailScreenState();
}

class _MathHomeworkDetailScreenState extends State<MathHomeworkDetailScreen> {
  int _currentIndex = 0;
  String? _selectedAnswer;
  bool _hasAnswered = false;
  late final List<String?> _answers;

  List<QuizQuestion> get _questions => widget.args.activity.questions;
  QuizQuestion get _current => _questions[_currentIndex];

  @override
  void initState() {
    super.initState();
    _answers = List<String?>.filled(_questions.length, null);
  }

  void _onAnswer(String answer) {
    if (_hasAnswered) return;
    setState(() {
      _selectedAnswer = answer;
      _answers[_currentIndex] = answer;
      _hasAnswered = true;
    });

    Future.delayed(const Duration(milliseconds: 1200), () {
      if (!mounted) return;
      if (_currentIndex < _questions.length - 1) {
        setState(() {
          _currentIndex++;
          _selectedAnswer = null;
          _hasAnswered = false;
        });
      } else {
        _finish();
      }
    });
  }

  Future<void> _finish() async {
    final NavigatorState navigator = Navigator.of(context);

    // Record completion + real points/stars (unlocks the next homework).
    final SolveResult result = await AppProgressService.instance.submitActivity(
      subjectId: widget.args.subject.id,
      activity: widget.args.activity,
      selectedAnswers: _answers,
    );

    if (!mounted) return;
    navigator.pushReplacementNamed(
      AppRoutes.completion,
      arguments: SolveResultArgs(subject: widget.args.subject, result: result),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_questions.isEmpty) {
      return Scaffold(
        backgroundColor: AppColors.ghostWhite,
        appBar: AppBar(
          title: const Text('تفاصيل الواجب'),
          backgroundColor: AppColors.ghostWhite,
          elevation: 0,
        ),
        body: const Center(
          child: Padding(
            padding: EdgeInsets.all(24),
            child: Text(
              'لا توجد أسئلة متاحة حالياً لهذا الواجب.',
              textAlign: TextAlign.center,
            ),
          ),
        ),
      );
    }

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: AppColors.ghostWhite,
        body: SafeArea(
          child: Column(
            children: [
              _TopBar(
                questionNumber: _currentIndex + 1,
                totalQuestions: _questions.length,
                onBack: () => Navigator.of(context).pop(),
              ),
              Expanded(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      AppSizes.h20,
                      _QuestionTitle(text: _current.question),
                      AppSizes.h20,

                      buildGameCard(
                        itemCount: 1,
                        imagePath: _current.assetImagePath,
                      ),

                      AppSizes.h25,
                      _AnswerOptions(
                        options: _current.options,
                        selectedAnswer: _selectedAnswer,
                        correctAnswer: _current.correctAnswer,
                        hasAnswered: _hasAnswered,
                        onTap: _onAnswer,
                      ),
                      AppSizes.h30,
                    ],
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

class _TopBar extends StatelessWidget {
  const _TopBar({
    required this.questionNumber,
    required this.totalQuestions,
    required this.onBack,
  });

  final int questionNumber;
  final int totalQuestions;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          GestureDetector(
            onTap: onBack,
            child: Container(
              height: 46.h,
              width: 46.w,
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(14.r),
                border: Border.all(color: AppColors.archColor, width: 2.w),
              ),
              child: AppArrowIcon(
                direction: AppArrowDirection.back,
                color: AppColors.orange,
                size: AppArrowSizes.xl.sp,
              ),
            ),
          ),
          Expanded(
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Obx(
                        () => PrimaryText(
                          'أهلا بك ${AppProgressService.instance.activeStudentName.value}!',
                          fontSize: 16.sp,
                          fontWeight: FontWeight.w800,
                          color: AppColors.black,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      PrimaryText(
                        'السؤال: $questionNumber / $totalQuestions',
                        fontSize: 12.sp,
                        fontWeight: FontWeight.w500,
                        color: AppColors.gray2,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                SizedBox(width: 10.w),
                StudentAvatar(size: 48.r),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _QuestionTitle extends StatelessWidget {
  const _QuestionTitle({required this.text});
  final String text;
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 20.w),
      child: Row(
        children: [
          Text('💡', style: TextStyle(fontSize: 26.sp)),
          SizedBox(width: 8.w),
          Expanded(
            child: PrimaryText(
              text,
              fontSize: 22.sp,
              fontWeight: FontWeight.w900,
              color: AppColors.orange7,
            ),
          ),
        ],
      ),
    );
  }
}

class _AnswerOptions extends StatelessWidget {
  const _AnswerOptions({
    required this.options,
    required this.selectedAnswer,
    required this.correctAnswer,
    required this.hasAnswered,
    required this.onTap,
  });

  final List<String> options;
  final String? selectedAnswer;
  final String correctAnswer;
  final bool hasAnswered;
  final ValueChanged<String> onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 25.w),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: options.map((opt) {
          HomeworkButtonState state = HomeworkButtonState.idle;
          if (hasAnswered) {
            if (opt == correctAnswer) {
              state = HomeworkButtonState.correct;
            } else if (opt == selectedAnswer) {
              state = HomeworkButtonState.wrong;
            }
          }
          return buildOptionButton(
            opt,
            state: state,
            onTap: hasAnswered ? null : () => onTap(opt),
          );
        }).toList(),
      ),
    );
  }
}
