import 'package:learn_and_rise_final_progect/core/imports/common_imports.dart';
import 'package:learn_and_rise_final_progect/core/routing/app_routes.dart';
import 'package:learn_and_rise_final_progect/core/routing/route_arguments.dart';
import 'package:learn_and_rise_final_progect/data/models/models.dart';
import 'widgets/build_game_card.dart';

class MathHomeworkDetailScreen extends StatefulWidget {
  const MathHomeworkDetailScreen({super.key, required this.args});

  final SolveFlowArgs args;

  @override
  State<MathHomeworkScreen> createState() => _MathHomeworkScreenState();
}

class _MathHomeworkScreenState extends State<MathHomeworkScreen> {
  int _currentIndex = 0;
  String? _selectedAnswer;
  bool _hasAnswered = false;
  int _correctCount = 0;

  List<QuizQuestion> get _questions => widget.args.activity.questions;
  QuizQuestion get _current => _questions[_currentIndex];

  void _onAnswer(String answer) {
    if (_hasAnswered) return;
    final bool correct = answer == _current.correctAnswer;
    setState(() {
      _selectedAnswer = answer;
      _hasAnswered = true;
      if (correct) _correctCount++;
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

  void _finish() {
    final int points =
    (_correctCount / _questions.length * widget.args.activity.pointsReward)
        .round();
    final int stars = _correctCount == _questions.length
        ? 3
        : _correctCount >= (_questions.length / 2).ceil()
        ? 2
        : 1;

    Navigator.pushReplacementNamed(
      context,
      AppRoutes.completion,
      arguments: SolveResultArgs(
        subject: widget.args.subject,
        result: SolveResult(
          activity: widget.args.activity,
          totalQuestions: _questions.length,
          correctAnswers: _correctCount,
          earnedPoints: points,
          earnedStars: stars,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_questions.isEmpty) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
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
              height: 46.h, width: 46.w,
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(14.r),
                border: Border.all(color: AppColors.archColor, width: 2.w),
              ),
              child: Icon(Icons.chevron_left_rounded, color: AppColors.orange, size: 26.sp),
            ),
          ),
          Row(
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                mainAxisSize: MainAxisSize.min,
                children: [
                  PrimaryText('أهلا بك جوري!', fontSize: 16.sp, fontWeight: FontWeight.w800, color: AppColors.black),
                  PrimaryText('السؤال: $questionNumber / $totalQuestions', fontSize: 12.sp, fontWeight: FontWeight.w500, color: AppColors.gray2),
                ],
              ),
              SizedBox(width: 10.w),
              CircleAvatar(
                radius: 24.r,
                backgroundColor: AppColors.green7,
                backgroundImage: const AssetImage(AppImagesConstants.avatar),
              ),
            ],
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
            child: PrimaryText(text, fontSize: 22.sp, fontWeight: FontWeight.w900, color: AppColors.orange7),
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
            if (opt == correctAnswer) state = HomeworkButtonState.correct;
            else if (opt == selectedAnswer) state = HomeworkButtonState.wrong;
          }
          return buildOptionButton(opt, state: state, onTap: hasAnswered ? null : () => onTap(opt));
        }).toList(),
      ),
    );
  }
}