import '../../../core/imports/common_imports.dart';
import '../../../core/routing/app_routes.dart';
import '../../../core/routing/route_arguments.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../data/models/models.dart';
import '../../../data/services/app_progress_service.dart';

class MathQuizApp extends StatefulWidget {
  const MathQuizApp({super.key, required this.args});

  final SolveFlowArgs args;

  @override
  State<MathQuizApp> createState() => _MathQuizAppState();
}

class _MathQuizAppState extends State<MathQuizApp> {
  static const List<Color> _blankPromptBorderColors = <Color>[
    AppColors.orange,
    AppColors.brown,
    AppColors.yellow,
    AppColors.green,
  ];

  int _currentIndex = 0;
  late final List<String?> _selectedAnswers;
  bool _isSubmitting = false;

  /// True once the child pressed the check button for the current question:
  /// the answer is then locked and correct/incorrect highlights are shown.
  bool _isChecked = false;

  @override
  void initState() {
    super.initState();
    _selectedAnswers = List<String?>.filled(
      widget.args.activity.questions.length,
      null,
    );
  }

  @override
  Widget build(BuildContext context) {
    final List<QuizQuestion> questions = widget.args.activity.questions;
    if (questions.isEmpty) {
      return Scaffold(
        backgroundColor: AppColors.white,
        body: SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.screenPadding),
              child: PrimaryText(
                'لا توجد أسئلة متاحة حالياً لهذا النشاط.',
                textAlign: TextAlign.center,
                fontSize: 20.sp,
                fontWeight: FontWeight.w900,
                color: AppColors.black,
              ),
            ),
          ),
        ),
      );
    }

    final QuizQuestion currentQuestion = questions[_currentIndex];
    final String? selectedAnswer = _selectedAnswers[_currentIndex];
    final bool isLastQuestion = _currentIndex == questions.length - 1;
    final double progress = questions.isEmpty
        ? 0
        : (_currentIndex + 1) / questions.length;

    return Scaffold(
      backgroundColor: AppColors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.screenPadding,
          ),
          child: Column(
            children: [
              buildTopProfileBar(
                trailing: Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      PrimaryText(
                        widget.args.activity.title,
                        fontSize: 18.sp,
                        fontWeight: FontWeight.w900,
                        color: AppColors.black,
                      ),
                      AppSizes.h5,
                      PrimaryText(
                        widget.args.subject.title,
                        fontSize: 13.sp,
                        color: AppColors.gray3,
                      ),
                    ],
                  ),
                ),
              ),
              AppSizes.h20,
              LinearProgressIndicator(
                value: progress,
                minHeight: 10.h,
                borderRadius: BorderRadius.circular(24.r),
                backgroundColor: AppColors.ghostWhite4,
                valueColor: const AlwaysStoppedAnimation<Color>(
                  AppColors.orange10,
                ),
              ),
              AppSizes.h10,
              Align(
                alignment: Alignment.centerRight,
                child: PrimaryText(
                  'السؤال ${_currentIndex + 1} من ${questions.length}',
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w700,
                  color: AppColors.gray3,
                ),
              ),
              AppSizes.h20,
              _buildQuestionPrompt(currentQuestion),
              AppSizes.h30,
              Expanded(
                child: GridView.builder(
                  itemCount: currentQuestion.options.length,
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 16.w,
                    mainAxisSpacing: 16.h,
                    childAspectRatio: 1.5,
                  ),
                  itemBuilder: (context, index) {
                    final String option = currentQuestion.options[index];
                    final bool isSelected = option == selectedAnswer;
                    final bool hasAnswerKey =
                        currentQuestion.correctAnswer.isNotEmpty;
                    final bool isCorrectOption =
                        hasAnswerKey && option == currentQuestion.correctAnswer;
                    final bool isWrongSelection =
                        _isChecked &&
                        isSelected &&
                        hasAnswerKey &&
                        !isCorrectOption;

                    final Color tileColor = _isChecked && isCorrectOption
                        ? AppColors.green5
                        : isWrongSelection
                        ? AppColors.bink
                        : isSelected
                        ? AppColors.orange10
                        : AppColors.ghostWhite5;

                    return InkWell(
                      onTap: _isChecked
                          ? null
                          : () {
                              setState(() {
                                _selectedAnswers[_currentIndex] = option;
                              });
                            },
                      borderRadius: BorderRadius.circular(24.r),
                      child: Container(
                        decoration: BoxDecoration(
                          color: tileColor,
                          borderRadius: BorderRadius.circular(24.r),
                        ),
                        child: Center(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: <Widget>[
                                if (_isChecked && isCorrectOption)
                                  Icon(
                                    Icons.check_circle_rounded,
                                    color: AppColors.white,
                                    size: 24.sp,
                                  ),
                                if (isWrongSelection)
                                  Icon(
                                    Icons.cancel_rounded,
                                    color: AppColors.white,
                                    size: 24.sp,
                                  ),
                                Text(
                                  option,
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: 26.sp,
                                    fontWeight: FontWeight.w900,
                                    color: tileColor == AppColors.ghostWhite5
                                        ? AppColors.black
                                        : AppColors.white,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
              SizedBox(
                height: 52.h,
                child: _isChecked
                    ? _buildFeedbackBanner(currentQuestion, selectedAnswer)
                    : const SizedBox.shrink(),
              ),
              Padding(
                padding: EdgeInsets.only(bottom: 20.h),
                child: PrimaryButton(
                  text: _isChecked
                      ? (isLastQuestion ? 'إرسال الإجابات' : 'السؤال التالي')
                      : (isLastQuestion ? 'تحقق من الإجابة' : 'تحقق وانتقل'),
                  icon: _isChecked
                      ? (isLastQuestion
                            ? Icons.send_rounded
                            : AppArrows.iconFor(
                                context,
                                direction: AppArrowDirection.forward,
                              ))
                      : Icons.check_circle_rounded,
                  onPressed: selectedAnswer == null || _isSubmitting
                      ? null
                      : () async {
                          // First press only checks the answer and reveals
                          // the correct/incorrect highlights.
                          if (!_isChecked) {
                            setState(() {
                              _isChecked = true;
                            });
                            return;
                          }

                          if (isLastQuestion) {
                            setState(() {
                              _isSubmitting = true;
                            });
                            final result = await AppProgressService.instance
                                .submitActivity(
                                  subjectId: widget.args.subject.id,
                                  activity: widget.args.activity,
                                  selectedAnswers: _selectedAnswers,
                                );

                            if (!context.mounted) {
                              return;
                            }
                            final SolveResultArgs resultArgs = SolveResultArgs(
                              subject: widget.args.subject,
                              result: result,
                            );

                            Navigator.pushReplacementNamed(
                              context,
                              widget.args.activity.type ==
                                      SolveActivityType.challenge
                                  ? AppRoutes.challengeSuccess
                                  : AppRoutes.completion,
                              arguments: resultArgs,
                            );
                            return;
                          }

                          setState(() {
                            _currentIndex++;
                            _isChecked = false;
                          });
                        },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFeedbackBanner(QuizQuestion question, String? selectedAnswer) {
    final bool hasAnswerKey = question.correctAnswer.isNotEmpty;
    final bool isCorrect =
        hasAnswerKey && selectedAnswer == question.correctAnswer;

    final Color background = !hasAnswerKey
        ? AppColors.ghostWhite4.withValues(alpha: 0.55)
        : isCorrect
        ? AppColors.green5.withValues(alpha: 0.16)
        : AppColors.bink.withValues(alpha: 0.12);
    final Color foreground = !hasAnswerKey
        ? AppColors.gray3
        : isCorrect
        ? AppColors.green2
        : AppColors.bink;
    final IconData icon = !hasAnswerKey
        ? Icons.how_to_reg_rounded
        : isCorrect
        ? Icons.check_circle_rounded
        : Icons.cancel_rounded;
    final String message = !hasAnswerKey
        ? 'تم تسجيل إجابتك!'
        : isCorrect
        ? 'إجابة صحيحة! أحسنت يا بطل 🎉'
        : 'ليست الإجابة الصحيحة — الإجابة الصحيحة مظللة بالأخضر';

    return Center(
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(icon, color: foreground, size: 22.sp),
            SizedBox(width: 8.w),
            Flexible(
              child: Text(
                message,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w800,
                  color: foreground,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuestionPrompt(QuizQuestion question) {
    if (question.usesFillInBlankPrompt) {
      return Column(
        children: [
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 12.w),
            child: Text(
              question.question,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 24.sp,
                fontWeight: FontWeight.w900,
                color: AppColors.black,
                letterSpacing: -0.3,
              ),
            ),
          ),
          AppSizes.h16,
          ExerciseItem(
            blankPrefix: question.resolvedBlankPrefix,
            blankSuffix: question.resolvedBlankSuffix,
            imagePath: question.assetImagePath,
            borderColor:
                _blankPromptBorderColors[_currentIndex %
                    _blankPromptBorderColors.length],
          ),
        ],
      );
    }

    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(vertical: 36.h, horizontal: 18.w),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(color: AppColors.orange10, width: 4.w),
        boxShadow: [
          BoxShadow(
            color: AppColors.orange10.withValues(alpha: 0.15),
            blurRadius: 8.r,
            spreadRadius: 1.r,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Center(
        child: Text(
          question.question,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 28.sp,
            fontWeight: FontWeight.bold,
            color: AppColors.black,
            letterSpacing: -0.5,
          ),
        ),
      ),
    );
  }
}
