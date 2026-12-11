import 'package:flutter/services.dart';
import 'package:confetti/confetti.dart';
import '../../../core/imports/common_imports.dart';
import '../../../core/routing/app_routes.dart';
import '../../../core/routing/route_arguments.dart';
import '../../../core/widgets/background_bot.dart';

class CompletionScreen extends StatefulWidget {
  const CompletionScreen({super.key, required this.args});
  final SolveResultArgs args;

  @override
  State<CompletionScreen> createState() => _CompletionScreenState();
}

class _CompletionScreenState extends State<CompletionScreen> {
  late ConfettiController _confettiController;

  @override
  void initState() {
    super.initState();

    HapticFeedback.vibrate();

    _confettiController = ConfettiController(
      duration: const Duration(seconds: 2),
    );

    _confettiController.play();
  }

  @override
  void dispose() {
    _confettiController.dispose();
    super.dispose();
  }

  double _ratio() {
    final result = widget.args.result;
    if (result.totalQuestions == 0) return 0;
    return result.correctAnswers / result.totalQuestions;
  }

  String _getTitle(double ratio) {
    if (ratio == 1) {
      return 'ممتاز! أداء رائع 🔥';
    } else if (ratio >= 0.7) {
      return 'أحسنت! أداء ممتاز 👏';
    } else if (ratio >= 0.4) {
      return 'جيد، حاول مرة أخرى 👍';
    } else {
      return 'لا بأس، تحتاج تدريب أكثر 💪';
    }
  }

  Color _getColor(double ratio) {
    if (ratio == 1) return Colors.green;
    if (ratio >= 0.7) return Colors.orange;
    if (ratio >= 0.4) return Colors.amber;
    return Colors.redAccent;
  }

  int _getStars(double ratio) {
    if (ratio == 1) return 5;
    if (ratio >= 0.7) return 4;
    if (ratio >= 0.4) return 3;
    if (ratio >= 0.2) return 2;
    return 1;
  }

  @override
  Widget build(BuildContext context) {
    final result = widget.args.result;

    final ratio = _ratio();
    final title = _getTitle(ratio);
    final color = _getColor(ratio);
    final stars = _getStars(ratio);

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: AppColors.ghostWhite6,
        body: ScatteredDotsBackground(
          child: Stack(
            children: [
              Column(
                children: [
                  Expanded(
                    child: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            width: 120.w,
                            height: 120.w,
                            decoration: BoxDecoration(
                              color: color,
                              shape: BoxShape.circle,
                            ),
                            child: const Center(
                              child: Icon(
                                Icons.check,
                                color: Colors.white,
                                size: 90,
                              ),
                            ),
                          ),

                          AppSizes.h30,

                          PrimaryText(
                            title,
                            fontSize: 22.sp,
                            fontWeight: FontWeight.w900,
                            color: color,
                            textAlign: TextAlign.center,
                          ),

                          AppSizes.h8,

                          PrimaryText(
                            'أجبت عن ${result.correctAnswers} من ${result.totalQuestions}',
                            fontSize: 22.sp,
                            fontWeight: FontWeight.w500,
                            color: AppColors.gray2,
                          ),

                          AppSizes.h20,

                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: List.generate(5, (index) {
                              return Icon(
                                index < stars ? Icons.star : Icons.star_border,
                                color: Colors.amber,
                                size: 32,
                              );
                            }),
                          ),
                        ],
                      ),
                    ),
                  ),

                  Expanded(
                    child: Container(
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: AppColors.ghostWhite5,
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
                            PrimaryButton(
                              text: 'العودة لقائمة الواجبات',
                              icon: AppArrows.iconFor(
                                context,
                                direction: AppArrowDirection.forward,
                              ),
                              onPressed: () {
                                HapticFeedback.lightImpact();
                                Navigator.pushNamedAndRemoveUntil(
                                  context,
                                  AppRoutes.homeworks,
                                  (route) => false,
                                  arguments: SubjectRouteArgs(
                                    subject: widget.args.subject,
                                  ),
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

              Align(
                alignment: Alignment.topCenter,
                child: ConfettiWidget(
                  confettiController: _confettiController,
                  blastDirectionality: BlastDirectionality.explosive,
                  shouldLoop: false,
                  colors: [color, Colors.yellow, Colors.blue],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
