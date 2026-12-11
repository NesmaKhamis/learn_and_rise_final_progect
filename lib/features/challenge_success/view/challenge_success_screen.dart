import 'package:flutter/services.dart';
import 'package:confetti/confetti.dart';
import '../../../core/imports/common_imports.dart';
import '../../../core/routing/app_routes.dart';
import '../../../core/routing/route_arguments.dart';
import '../../../core/widgets/background_bot.dart';

class ChallengeSuccessScreen extends StatefulWidget {
  const ChallengeSuccessScreen({super.key, required this.args});

  final SolveResultArgs args;

  @override
  State<ChallengeSuccessScreen> createState() => _ChallengeSuccessScreenState();
}

class _ChallengeSuccessScreenState extends State<ChallengeSuccessScreen>
    with TickerProviderStateMixin {
  late AnimationController _floatController;
  late Animation<double> _floatAnimation;
  late ConfettiController _confettiController;

  @override
  void initState() {
    super.initState();

    _floatController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    )..repeat(reverse: true);

    _floatAnimation = Tween<double>(begin: -12.0, end: 12.0).animate(
      CurvedAnimation(parent: _floatController, curve: Curves.easeInOut),
    );

    _confettiController = ConfettiController(
      duration: const Duration(seconds: 3),
    );
    _confettiController.play();

    HapticFeedback.vibrate();
  }

  @override
  void dispose() {
    _floatController.dispose();
    _confettiController.dispose();
    super.dispose();
  }

  String _getTitle(double ratio) {
    final r = ratio.clamp(0.0, 1.0);

    if (r >= 0.95) {
      return 'أسطورة! ولا غلطة 🔥';
    } else if (r >= 0.7) {
      return 'أداء ممتاز 👏';
    } else if (r >= 0.4) {
      return 'جيد، اقتربت 👍';
    } else {
      return 'بدك تدريب أكثر 💪';
    }
  }

  @override
  Widget build(BuildContext context) {
    final result = widget.args.result;

    final double ratio = (result.totalQuestions == 0)
        ? 0
        : result.correctAnswers / result.totalQuestions;

    final String title = _getTitle(ratio);

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: const Color(0xFFF9E7C8),
        body: ScatteredDotsBackground(
          child: Stack(
            children: [
              SafeArea(
                bottom: false,
                child: Column(
                  children: [
                    AppSizes.h20,

                    AnimatedBuilder(
                      animation: _floatAnimation,
                      builder: (context, child) {
                        return Transform.translate(
                          offset: Offset(0, _floatAnimation.value),
                          child: child,
                        );
                      },
                      child: Center(
                        child: Image.asset(
                          'assets/images/winners.png',
                          height: 180.h,
                          fit: BoxFit.contain,
                          errorBuilder: (context, error, stackTrace) => Icon(
                            Icons.emoji_events_rounded,
                            size: 150.r,
                            color: AppColors.orange2,
                          ),
                        ),
                      ),
                    ),

                    AppSizes.h20,

                    PrimaryText(
                      title,
                      textAlign: TextAlign.center,
                      fontSize: 27.sp,
                      fontWeight: FontWeight.w900,
                      color: const Color(0xFF212121),
                    ),

                    PrimaryText(
                      'أجبت ${result.correctAnswers} من ${result.totalQuestions}',
                      textAlign: TextAlign.center,
                      fontSize: 20.sp,
                      fontWeight: FontWeight.w600,
                      color: AppColors.gray9,
                    ),

                    AppSizes.h15,

                    StarRating(
                      largeStarSize: 79,
                      color: AppColors.orange,
                      smallStarSize: 58,
                    ),

                    AppSizes.h20,

                    Expanded(
                      child: Container(
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: const Color(0xFFF7D9B1),
                          borderRadius: BorderRadius.only(
                            topLeft: Radius.circular(60.r),
                            topRight: Radius.circular(60.r),
                          ),
                        ),
                        child: SingleChildScrollView(
                          physics: const BouncingScrollPhysics(),
                          padding: EdgeInsets.fromLTRB(28.w, 45.h, 28.w, 45.h),
                          child: Column(
                            children: [
                              ScoreCard(
                                rankLabel: '#${result.correctAnswers}',
                                pointsLabel: result.earnedPoints.toString(),
                              ),

                              AppSizes.h20,

                              PrimaryButton(
                                text: 'العودة للتحديات',
                                icon: AppArrows.iconFor(
                                  context,
                                  direction: AppArrowDirection.forward,
                                ),
                                onPressed: () {
                                  HapticFeedback.lightImpact();
                                  Navigator.pushNamedAndRemoveUntil(
                                    context,
                                    AppRoutes.challenges,
                                    (route) => false,
                                  );
                                },
                              ),

                              AppSizes.h20,

                              Row(
                                children: [
                                  Expanded(
                                    child: ActionLongButton(
                                      label: 'محاولة مرة أخرى',
                                      icon: Icons.refresh_rounded,
                                      onTap: () {
                                        HapticFeedback.lightImpact();
                                        Navigator.pushReplacementNamed(
                                          context,
                                          AppRoutes.solveRouteFor(
                                            result.activity.type,
                                          ),
                                          arguments: SolveFlowArgs(
                                            subject: widget.args.subject,
                                            activity: result.activity,
                                          ),
                                        );
                                      },
                                    ),
                                  ),
                                  AppSizes.w10,
                                  ActionCircleButton(
                                    icon: Icons.home_outlined,
                                    onTap: () {
                                      HapticFeedback.lightImpact();
                                      Navigator.pushNamedAndRemoveUntil(
                                        context,
                                        AppRoutes.homeShell,
                                        (route) => false,
                                      );
                                    },
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              Align(
                alignment: Alignment.topCenter,
                child: ConfettiWidget(
                  confettiController: _confettiController,
                  blastDirectionality: BlastDirectionality.explosive,
                  shouldLoop: false,
                  colors: const [
                    Colors.orange,
                    Colors.red,
                    Colors.yellow,
                    Colors.blue,
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
