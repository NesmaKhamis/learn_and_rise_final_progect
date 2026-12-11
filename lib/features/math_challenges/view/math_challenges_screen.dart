import 'package:percent_indicator/circular_percent_indicator.dart';

import '../../../core/imports/common_imports.dart';
import '../../../core/routing/app_routes.dart';
import '../../../core/routing/route_arguments.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../data/services/app_progress_service.dart';

class MathChallengesScreen extends StatefulWidget {
  const MathChallengesScreen({super.key, required this.args});

  final SolveFlowArgs args;

  @override
  State<MathChallengesScreen> createState() => _MathChallengesScreenState();
}

class _MathChallengesScreenState extends State<MathChallengesScreen>
    with SingleTickerProviderStateMixin {
  int _currentIndex = 0;
  late final List<String?> _selectedAnswers;
  bool _isSubmitting = false;

  late int _remainingSeconds;
  Timer? _timer;

  int _getTimeForQuestion(int index) {
    int baseTime = 12;
    int decrease = index * 2;

    int time = baseTime - decrease;

    if (time < 5) return 5;
    return time;
  }

  @override
  void initState() {
    super.initState();
    _selectedAnswers = List<String?>.filled(
      widget.args.activity.questions.length,
      null,
    );

    _remainingSeconds = _getTimeForQuestion(_currentIndex);
    _startTimer();
  }

  String _toArabicNumbers(int number) {
    final String input = number.toString();
    const Map<String, String> arabicDigits = {
      '0': '٠',
      '1': '١',
      '2': '٢',
      '3': '٣',
      '4': '٤',
      '5': '٥',
      '6': '٦',
      '7': '٧',
      '8': '٨',
      '9': '٩',
    };
    return input
        .split('')
        .map((digit) => arabicDigits[digit] ?? digit)
        .join('');
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;

      setState(() {
        if (_remainingSeconds > 0) {
          _remainingSeconds--;
        } else {
          _timer?.cancel();

          _handleTimeUp();
        }
      });
    });
  }

  void _handleTimeUp() {
    final questions = widget.args.activity.questions;
    final bool isLast = _currentIndex == questions.length - 1;

    if (isLast) {
      _handleSubmit();
    } else {
      setState(() {
        _currentIndex++;
        _remainingSeconds = _getTimeForQuestion(_currentIndex);
        _timer?.cancel();
        _startTimer();
      });
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  double get _timerPercent =>
      _remainingSeconds / _getTimeForQuestion(_currentIndex);

  Color _buttonColorFor(String option, String? selectedAnswer) {
    if (option == selectedAnswer) return AppColors.green;
    return AppColors.ghostWhite5;
  }

  Color _textColorFor(String option, String? selectedAnswer) {
    if (option == selectedAnswer) return AppColors.white;
    return AppColors.black;
  }

  Future<void> _handleSubmit() async {
    setState(() => _isSubmitting = true);
    _timer?.cancel();

    final result = await AppProgressService.instance.submitActivity(
      subjectId: widget.args.subject.id,
      activity: widget.args.activity,
      selectedAnswers: _selectedAnswers,
    );

    if (!mounted) return;

    Navigator.pushReplacementNamed(
      context,
      AppRoutes.challengeSuccess,
      arguments: SolveResultArgs(subject: widget.args.subject, result: result),
    );
  }

  Future<void> _handleAction() async {
    final questions = widget.args.activity.questions;
    final bool isLast = _currentIndex == questions.length - 1;

    if (isLast) {
      _handleSubmit();
    } else {
      setState(() {
        _currentIndex++;
        _remainingSeconds = _getTimeForQuestion(_currentIndex);
        _timer?.cancel();
        _startTimer();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final questions = widget.args.activity.questions;

    if (questions.isEmpty) {
      return Scaffold(
        backgroundColor: AppColors.white,
        body: SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.screenPadding),
              child: PrimaryText(
                'لا توجد أسئلة متاحة حالياً لهذا التحدي.',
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

    final currentQuestion = questions[_currentIndex];
    final selectedAnswer = _selectedAnswers[_currentIndex];
    final isLastQuestion = _currentIndex == questions.length - 1;
    final progress = (_currentIndex + 1) / questions.length;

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

              LinearPercentIndicator(
                lineHeight: 10.h,
                percent: progress,
                padding: EdgeInsets.zero,
                backgroundColor: AppColors.ghostWhite4,
                progressColor: AppColors.orange10,
                barRadius: Radius.circular(24.r),
                animation: true,
                animationDuration: 600,
                isRTL: true,
              ),

              AppSizes.h10,

              Align(
                alignment: Alignment.centerRight,
                child: PrimaryText(
                  'السؤال ${_toArabicNumbers(_currentIndex + 1)} من ${_toArabicNumbers(questions.length)}',
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w700,
                  color: AppColors.orange10,
                ),
              ),

              AppSizes.h20,

              CircularPercentIndicator(
                radius: 80.r,
                lineWidth: 12.w,
                percent: _timerPercent.clamp(0.0, 1.0),
                center: Text(
                  '${_toArabicNumbers(_remainingSeconds)} ثانية',
                  textDirection: TextDirection.rtl,
                  style: TextStyle(
                    fontSize: 24.sp,
                    fontWeight: FontWeight.w900,
                    color: _remainingSeconds <= 5
                        ? AppColors.bink
                        : AppColors.black,
                  ),
                ),
                circularStrokeCap: CircularStrokeCap.round,
                backgroundColor: AppColors.ghostWhite,
                progressColor: _remainingSeconds <= 5
                    ? AppColors.bink
                    : AppColors.orange10,
                animation: true,
                reverse: true,
              ),

              AppSizes.h20,

              Container(
                width: double.infinity,
                padding: EdgeInsets.symmetric(vertical: 36.h, horizontal: 18.w),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20.r),
                  border: Border.all(color: AppColors.orange10, width: 4.w),
                ),
                child: Center(
                  child: Text(
                    currentQuestion.question,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 36.sp,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),

              AppSizes.h30,

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: currentQuestion.options.map((option) {
                  return GestureDetector(
                    onTap: _isSubmitting
                        ? null
                        : () {
                            setState(() {
                              _selectedAnswers[_currentIndex] = option;
                            });
                          },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      width: 95.r,
                      height: 95.r,
                      decoration: BoxDecoration(
                        color: _buttonColorFor(option, selectedAnswer),
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: Text(
                          option,
                          style: TextStyle(
                            fontSize: 28.sp,
                            fontWeight: FontWeight.bold,
                            color: _textColorFor(option, selectedAnswer),
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),

              const Spacer(),

              Padding(
                padding: EdgeInsets.only(bottom: 20.h),
                child: PrimaryButton(
                  text: isLastQuestion ? 'إرسال الإجابات' : 'التالي',
                  icon: isLastQuestion
                      ? Icons.send_rounded
                      : AppArrows.iconFor(
                          context,
                          direction: AppArrowDirection.forward,
                        ),
                  onPressed: selectedAnswer == null || _isSubmitting
                      ? null
                      : _handleAction,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
