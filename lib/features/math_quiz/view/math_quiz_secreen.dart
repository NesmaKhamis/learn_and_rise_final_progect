import '../../../core/imports/common_imports.dart';
import '../../../core/routing/app_routes.dart';
import '../../../core/routing/route_arguments.dart';
import '../../../data/models/models.dart';
import '../../../data/services/app_progress_service.dart';

class MathQuizApp extends StatefulWidget {
  const MathQuizApp({
    super.key,
    required this.args,
  });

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
              padding: EdgeInsets.all(24.w),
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
          padding: EdgeInsets.symmetric(horizontal: 24.w),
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

                    return InkWell(
                      onTap: () {
                        setState(() {
                          _selectedAnswers[_currentIndex] = option;
                        });
                      },
                      borderRadius: BorderRadius.circular(24.r),
                      child: Container(
                        decoration: BoxDecoration(
                          color: isSelected
                              ? AppColors.orange10
                              : AppColors.ghostWhite5,
                          borderRadius: BorderRadius.circular(24.r),
                        ),
                        child: Center(
                          child: Text(
                            option,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 26.sp,
                              fontWeight: FontWeight.w900,
                              color: isSelected
                                  ? AppColors.white
                                  : AppColors.black,
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
              Padding(
                padding: EdgeInsets.only(bottom: 20.h),
                child: PrimaryButton(
                  text: isLastQuestion ? 'إرسال الإجابات' : 'تحقق وانتقل',
                  icon: isLastQuestion
                      ? Icons.send_rounded
                      : Icons.navigate_next_rounded,
                  onPressed: selectedAnswer == null || _isSubmitting
                      ? null
                      : () async {
                          if (isLastQuestion) {
                            setState(() {
                              _isSubmitting = true;
                            });
                            final result = await
                                AppProgressService.instance.submitActivity(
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
            borderColor: _blankPromptBorderColors[
                _currentIndex % _blankPromptBorderColors.length],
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
        border: Border.all(
          color: AppColors.orange10,
          width: 4.w,
        ),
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
