import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:learn_and_rise_final_progect/core/imports/common_imports.dart';
import 'package:learn_and_rise_final_progect/core/routing/app_routes.dart';
import 'package:learn_and_rise_final_progect/core/theme/app_colors.dart';
import 'package:learn_and_rise_final_progect/core/theme/app_spacing.dart';

/// First friendly screen after the splash.
///
/// Replaces the old unfinished placeholder with an illustrated hero section,
/// balanced spacing and a single clear call to action.
class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen>
    with TickerProviderStateMixin {
  late final AnimationController _entranceController;
  late final AnimationController _floatController;
  late final Animation<double> _heroFade;
  late final Animation<double> _heroScale;
  late final Animation<double> _contentFade;
  late final Animation<Offset> _contentSlide;
  late final Animation<double> _floatAnimation;

  @override
  void initState() {
    super.initState();

    _entranceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    )..forward();

    _floatController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2600),
    )..repeat(reverse: true);

    _heroFade = CurvedAnimation(
      parent: _entranceController,
      curve: const Interval(0.0, 0.65, curve: Curves.easeOut),
    );
    _heroScale = Tween<double>(begin: 0.9, end: 1.0).animate(
      CurvedAnimation(
        parent: _entranceController,
        curve: const Interval(0.0, 0.7, curve: Curves.easeOutBack),
      ),
    );
    _contentFade = CurvedAnimation(
      parent: _entranceController,
      curve: const Interval(0.35, 1.0, curve: Curves.easeOut),
    );
    _contentSlide =
        Tween<Offset>(begin: const Offset(0, 0.12), end: Offset.zero).animate(
          CurvedAnimation(
            parent: _entranceController,
            curve: const Interval(0.35, 1.0, curve: Curves.easeOutCubic),
          ),
        );
    _floatAnimation = Tween<double>(begin: -8.0, end: 8.0).animate(
      CurvedAnimation(parent: _floatController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _entranceController.dispose();
    _floatController.dispose();
    super.dispose();
  }

  void _startJourney() {
    HapticFeedback.mediumImpact();
    Get.toNamed(AppRoutes.userSelection);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ChildColors.softCreamBg,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.screenPadding,
                AppSpacing.cardSpacing,
                AppSpacing.screenPadding,
                AppSpacing.sectionSpacing,
              ),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: constraints.maxHeight - AppSpacing.sectionSpacing,
                ),
                child: IntrinsicHeight(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      _buildBrandBar(),
                      const SizedBox(height: AppSpacing.sectionSpacing),
                      FadeTransition(
                        opacity: _heroFade,
                        child: ScaleTransition(
                          scale: _heroScale,
                          child: _WelcomeHero(floatAnimation: _floatAnimation),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sectionSpacing),
                      FadeTransition(
                        opacity: _contentFade,
                        child: SlideTransition(
                          position: _contentSlide,
                          child: Column(
                            children: <Widget>[
                              Text(
                                'أهلاً بك في عالم التعلم والمرح!',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 27.sp,
                                  fontWeight: FontWeight.w800,
                                  color: ChildColors.textDark,
                                  height: 1.35,
                                ),
                              ),
                              const SizedBox(height: AppSpacing.elementSpacing),
                              Text(
                                'دروس مشوقة، تحديات ممتعة، ونجوم تجمعها في كل مغامرة. رفيقك الذكي بانتظارك!',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 15.sp,
                                  fontWeight: FontWeight.w500,
                                  color: ChildColors.textMuted,
                                  height: 1.6,
                                ),
                              ),
                              const SizedBox(height: AppSpacing.cardSpacing),
                              const _FeatureStrip(),
                            ],
                          ),
                        ),
                      ),
                      const Spacer(),
                      const SizedBox(height: AppSpacing.sectionSpacing),
                      FadeTransition(
                        opacity: _contentFade,
                        child: Column(
                          children: <Widget>[
                            SizedBox(
                              width: double.infinity,
                              height: 58,
                              child: ElevatedButton(
                                onPressed: _startJourney,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: ChildColors.primaryOrange,
                                  foregroundColor: Colors.white,
                                  elevation: 6,
                                  shadowColor: ChildColors.primaryOrange
                                      .withValues(alpha: 0.35),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(
                                      AppSpacing.radiusMedium,
                                    ),
                                  ),
                                ),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: <Widget>[
                                    Text(
                                      'هيا نبدأ',
                                      style: TextStyle(
                                        fontSize: 20.sp,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    const Icon(
                                      Icons.rocket_launch_rounded,
                                      size: 22,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(height: AppSpacing.elementSpacing),
                            Text(
                              'مناسب للأطفال من 6 إلى 9 سنوات',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 12.sp,
                                fontWeight: FontWeight.w500,
                                color: ChildColors.textMuted,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildBrandBar() {
    return Row(
      children: <Widget>[
        Container(
          width: 46,
          height: 46,
          decoration: BoxDecoration(
            color: ChildColors.primaryOrange.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(AppSpacing.radiusMedium),
          ),
          child: const Icon(
            Icons.auto_stories_rounded,
            color: ChildColors.primaryOrange,
            size: 24,
          ),
        ),
        const SizedBox(width: AppSpacing.elementSpacing),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                'Learn & Rise',
                style: TextStyle(
                  fontSize: 17.sp,
                  fontWeight: FontWeight.w800,
                  color: ChildColors.textDark,
                ),
              ),
              Text(
                'تعلّم • العب • انجح',
                style: TextStyle(
                  fontSize: 12.sp,
                  fontWeight: FontWeight.w500,
                  color: ChildColors.textMuted,
                ),
              ),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
          decoration: BoxDecoration(
            color: ChildColors.cardWhite,
            borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
            boxShadow: <BoxShadow>[
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.05),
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
                size: 16,
                color: ChildColors.sunnyYellow,
              ),
              const SizedBox(width: 4),
              Text(
                'مغامرة',
                style: TextStyle(
                  fontSize: 12.sp,
                  fontWeight: FontWeight.w700,
                  color: ChildColors.textDark,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _WelcomeHero extends StatelessWidget {
  const _WelcomeHero({required this.floatAnimation});

  final Animation<double> floatAnimation;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 336,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(32),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[
            Color(0xFFE0F2FE),
            Color(0xFFFFF7ED),
            Color(0xFFF0FDF4),
          ],
        ),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: ChildColors.skyBlue.withValues(alpha: 0.18),
            blurRadius: 30,
            offset: const Offset(0, 16),
          ),
        ],
      ),
      child: Stack(
        children: <Widget>[
          // Soft rings behind the illustration.
          Positioned(
            top: 40,
            left: -40,
            child: _SoftCircle(
              size: 170,
              color: ChildColors.skyBlue.withValues(alpha: 0.16),
            ),
          ),
          Positioned(
            bottom: -55,
            right: -30,
            child: _SoftCircle(
              size: 200,
              color: ChildColors.primaryOrange.withValues(alpha: 0.12),
            ),
          ),
          Positioned(
            bottom: 26,
            left: 22,
            child: _SoftCircle(
              size: 88,
              color: ChildColors.mintGreen.withValues(alpha: 0.18),
            ),
          ),

          // Sparkles.
          const Positioned(
            top: 30,
            right: 34,
            child: Icon(
              Icons.auto_awesome,
              color: ChildColors.sunnyYellow,
              size: 30,
            ),
          ),
          const Positioned(
            top: 88,
            left: 30,
            child: Icon(
              Icons.star_rounded,
              color: ChildColors.coralRed,
              size: 20,
            ),
          ),
          const Positioned(
            bottom: 42,
            right: 44,
            child: Icon(
              Icons.star_rounded,
              color: ChildColors.skyBlue,
              size: 18,
            ),
          ),

          // Floating book badge.
          AnimatedBuilder(
            animation: floatAnimation,
            builder: (context, child) {
              return Positioned(
                top: 70 + floatAnimation.value,
                left: 24,
                child: child!,
              );
            },
            child: _FloatingBadge(
              icon: Icons.menu_book_rounded,
              color: ChildColors.mintGreen,
            ),
          ),

          // Floating rocket badge.
          AnimatedBuilder(
            animation: floatAnimation,
            builder: (context, child) {
              return Positioned(
                top: 54 - floatAnimation.value,
                right: 74,
                child: child!,
              );
            },
            child: _FloatingBadge(
              icon: Icons.rocket_launch_rounded,
              color: ChildColors.primaryOrange,
            ),
          ),

          // Hero illustration (real asset, no placeholder).
          Positioned.fill(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(28, 82, 28, 12),
              child: Image.asset(
                AppImagesConstants.kidsReading,
                fit: BoxFit.contain,
                errorBuilder: (context, error, stackTrace) {
                  return const Center(
                    child: Icon(
                      Icons.auto_stories_rounded,
                      size: 96,
                      color: ChildColors.primaryOrange,
                    ),
                  );
                },
              ),
            ),
          ),

          // Small caption pill at the bottom of the hero.
          Positioned(
            left: 20,
            right: 20,
            bottom: 16,
            child: Center(
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: ChildColors.cardWhite.withValues(alpha: 0.92),
                  borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
                  boxShadow: <BoxShadow>[
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.06),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    const Icon(
                      Icons.emoji_objects_rounded,
                      size: 17,
                      color: ChildColors.sunnyYellow,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'كل يوم مغامرة جديدة!',
                      style: TextStyle(
                        fontSize: 12.sp,
                        fontWeight: FontWeight.w700,
                        color: ChildColors.textDark,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SoftCircle extends StatelessWidget {
  const _SoftCircle({required this.size, required this.color});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
  }
}

class _FloatingBadge extends StatelessWidget {
  const _FloatingBadge({required this.icon, required this.color});

  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 46,
      height: 46,
      decoration: BoxDecoration(
        color: ChildColors.cardWhite,
        borderRadius: BorderRadius.circular(15),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: color.withValues(alpha: 0.25),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Icon(icon, color: color, size: 24),
    );
  }
}

class _FeatureStrip extends StatelessWidget {
  const _FeatureStrip();

  @override
  Widget build(BuildContext context) {
    return Wrap(
      alignment: WrapAlignment.center,
      spacing: 8,
      runSpacing: 8,
      children: const <Widget>[
        _FeatureChip(
          icon: Icons.menu_book_rounded,
          label: 'دروس تفاعلية',
          color: ChildColors.skyBlue,
        ),
        _FeatureChip(
          icon: Icons.emoji_events_rounded,
          label: 'تحديات ممتعة',
          color: ChildColors.primaryOrange,
        ),
        _FeatureChip(
          icon: Icons.star_rounded,
          label: 'نجوم وإنجازات',
          color: ChildColors.mintGreen,
        ),
      ],
    );
  }
}

class _FeatureChip extends StatelessWidget {
  const _FeatureChip({
    required this.icon,
    required this.label,
    required this.color,
  });

  final IconData icon;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(icon, size: 16, color: color),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              fontSize: 12.sp,
              fontWeight: FontWeight.w700,
              color: ChildColors.textDark,
            ),
          ),
        ],
      ),
    );
  }
}
