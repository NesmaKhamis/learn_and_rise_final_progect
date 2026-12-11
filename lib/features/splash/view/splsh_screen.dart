import 'dart:math' as math;

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';
import 'package:learn_and_rise_final_progect/core/grade/grade_onboarding.dart';
import 'package:learn_and_rise_final_progect/core/grade/student_grade.dart';
import 'package:learn_and_rise_final_progect/core/imports/common_imports.dart';
import 'package:learn_and_rise_final_progect/core/routing/app_routes.dart';
import 'package:learn_and_rise_final_progect/core/theme/app_colors.dart';
import 'package:learn_and_rise_final_progect/core/theme/app_spacing.dart';
import 'package:learn_and_rise_final_progect/data/services/app_progress_service.dart';
import '../splash_sound_hook.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  /// Total splash duration: ~2s magical intro burst/reveal, then ~4s of
  /// alternating waving character frames, then routing continues with the
  /// existing session/grade rules unchanged.
  static const Duration displayDuration = Duration(seconds: 6);

  /// Moment the central flare bursts and the characters pop in.
  static const Duration revealStart = Duration(milliseconds: 1800);

  /// Character frame alternation interval once revealed (Frame 1 ↔ 2).
  static const Duration frameInterval = Duration(milliseconds: 500);

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late final AnimationController _introController;
  late final AnimationController _sequenceController;
  late final AnimationController _floatController;
  late final Animation<double> _fadeAnimation;
  late final Animation<double> _floatAnimation;
  bool _framesPrecached = false;

  @override
  void initState() {
    super.initState();

    _introController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..forward();

    // Master timeline for the magical intro -> reveal -> frame waving.
    _sequenceController = AnimationController(
      vsync: this,
      duration: SplashScreen.displayDuration,
    )..forward();

    _floatController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2400),
    )..repeat(reverse: true);

    // Optional welcome sound/haptic cue (never blocks or throws).
    unawaited(SplashSoundHook.playWelcomeCue());

    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _introController, curve: Curves.easeOut));
    _floatAnimation = Tween<double>(begin: -7.0, end: 7.0).animate(
      CurvedAnimation(parent: _floatController, curve: Curves.easeInOut),
    );

    Future<void>.delayed(SplashScreen.displayDuration, () async {
      if (!mounted) return;
      if (Get.currentRoute != AppRoutes.splash) return;

      // Persistent session: a returning student (Firestore-students login
      // or Firebase Auth) reopens straight into the student home instead
      // of restarting from Welcome. Signed-out users still start from
      // Welcome. Logging out (حسابي) clears the persisted session, so the
      // next launch lands back here.
      await AppProgressService.instance.restoreSession();
      if (!mounted) return;
      if (Get.currentRoute != AppRoutes.splash) return;

      final String? effectiveId = AppProgressService.instance.effectiveUserId;
      final bool hasRealStudent =
          AppProgressService.instance.hasRealStudentSession ||
          (effectiveId != null && effectiveId.isNotEmpty);

      // No locally saved grade yet: give the Firestore user profile one
      // short chance to supply it (e.g. chosen on another device) before
      // deciding the student still needs the selection screen.
      if (hasRealStudent &&
          !AppProgressService.instance.hasCompletedGradeSelection) {
        try {
          final String? profileId =
              AppProgressService.instance.sessionStudentId ?? effectiveId;
          if (profileId != null) {
            final DocumentSnapshot<Map<String, dynamic>> doc =
                await FirebaseFirestore.instance
                    .collection('users')
                    .doc(profileId)
                    .get()
                    .timeout(const Duration(seconds: 2));
            final Map<String, dynamic> data =
                doc.data() ?? const <String, dynamic>{};
            final String? profileGrade = StudentGrade.normalizeGradeId(
              data['selectedLevel'] ?? data['grade'],
            );
            if (profileGrade != null) {
              await AppProgressService.instance.saveGradeSelection(
                profileGrade,
              );
            }
          }
        } catch (_) {
          // Offline / no profile: fall through to the local state.
        }
        if (!mounted) return;
        if (Get.currentRoute != AppRoutes.splash) return;
      }

      // One-time grade selection: a returning student with a saved grade
      // reopens straight into Student Home; a logged-in student who never
      // finished choosing a grade resumes at the selection screen.
      final String route = GradeOnboarding.routeOnLaunch(
        hasRealStudent: hasRealStudent,
        hasSavedGrade: AppProgressService.instance.hasCompletedGradeSelection,
      );
      if (route == AppRoutes.homeShell) {
        // Warm the locally persisted progress in the background.
        unawaited(AppProgressService.instance.initialize());
      }
      Get.offNamed(route);
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_framesPrecached) return;
    _framesPrecached = true;
    // Pre-cache both character frames so the 500ms alternation never
    // flickers or flashes blank on first swap.
    unawaited(_precacheFrames());
  }

  Future<void> _precacheFrames() async {
    try {
      await Future.wait(<Future<void>>[
        precacheImage(
          const AssetImage(AppImagesConstants.splashCharacters),
          context,
        ),
        precacheImage(
          const AssetImage(AppImagesConstants.splashCharactersJoy),
          context,
        ),
      ]);
    } catch (_) {
      // Offline/test environment: Image widgets still render via their
      // error builders if decoding is unavailable.
    }
  }

  @override
  void dispose() {
    _introController.dispose();
    _sequenceController.dispose();
    _floatController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ChildColors.softCreamBg,
      body: Stack(
        fit: StackFit.expand,
        children: <Widget>[
          // Cohesive cream-to-mint/sky/peach backdrop the artwork blends
          // into (the illustration carries the same warm gradient).
          Positioned.fill(child: _buildBackground()),

          // Main scene: hidden during the magical build-up (scale 0),
          // then pops in from the central burst with an elastic bounce.
          // Character motion comes purely from cross-fading between the
          // two clean artwork frames — no overlays are drawn over the
          // characters.
          AnimatedBuilder(
            animation: Listenable.merge(<Listenable>[
              _sequenceController,
              _floatController,
            ]),
            builder: (BuildContext context, Widget? child) {
              final int elapsedMs =
                  (_sequenceController.value *
                          SplashScreen.displayDuration.inMilliseconds)
                      .round();
              final double revealT =
                  ((elapsedMs - SplashScreen.revealStart.inMilliseconds) / 900)
                      .clamp(0.0, 1.0);
              final double sceneScale = revealT <= 0
                  ? 0.0
                  : Curves.elasticOut.transform(revealT);
              final bool isJoyFrame =
                  elapsedMs >= 2000 &&
                  (((elapsedMs - 2000) ~/
                          SplashScreen.frameInterval.inMilliseconds)
                      .isOdd);
              return FadeTransition(
                opacity: _fadeAnimation,
                child: Transform.translate(
                  offset: Offset(0, _floatAnimation.value * 0.45),
                  child: Transform.scale(
                    scale: sceneScale,
                    child: _buildScene(isJoyFrame: isJoyFrame),
                  ),
                ),
              );
            },
          ),

          // Converging particles (pre-reveal), central flare rings and
          // the outward celebratory burst (at reveal).
          _buildMagicLayer(),

          // Softens the illustration into the loading area at the bottom.
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            height: 190,
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: <Color>[
                      ChildColors.softCreamBg.withValues(alpha: 0.0),
                      ChildColors.softCreamBg.withValues(alpha: 0.85),
                      ChildColors.softCreamBg,
                    ],
                  ),
                ),
              ),
            ),
          ),

          // Twinkling magical sparkles drifting around the scene.
          _buildSparklesLayer(),

          Align(
            alignment: Alignment.bottomCenter,
            child: SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.only(
                  left: AppSpacing.screenPadding,
                  right: AppSpacing.screenPadding,
                  bottom: AppSpacing.sectionSpacing,
                ),
                child: FadeTransition(
                  opacity: _fadeAnimation,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      const _LoadingDots(),
                      SizedBox(height: AppSpacing.elementSpacing),
                      Text(
                        'نُجهّز لك عالماً مليئاً بالتعلم والمرح…',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 13.sp,
                          fontWeight: FontWeight.w600,
                          color: ChildColors.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Scene composition (artwork is 864x1152, exact 3:4 contain fit)
  // ---------------------------------------------------------------------------

  static const double _sceneAspect = 0.75;

  /// Soft warm backdrop matching the artwork's own cream/sky/peach wash,
  /// with a pulsing glow behind the characters and drifting soft clouds.
  Widget _buildBackground() {
    final Size screen = MediaQuery.sizeOf(context);
    return Stack(
      fit: StackFit.expand,
      children: <Widget>[
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: <Color>[
                Color(0xFFFFF6E0),
                ChildColors.softCreamBg,
                Color(0xFFEFF7EA),
                Color(0xFFE3F2FB),
                Color(0xFFFFE9CF),
              ],
              stops: <double>[0.0, 0.32, 0.58, 0.82, 1.0],
            ),
          ),
        ),
        // Pulsing magical glow behind the characters/book.
        AnimatedBuilder(
          animation: _floatController,
          builder: (BuildContext context, Widget? child) {
            final double pulse =
                0.26 + 0.08 * math.sin(_floatController.value * math.pi * 2);
            return Positioned(
              left: screen.width * 0.05,
              right: screen.width * 0.05,
              top: screen.height * 0.10,
              height: screen.height * 0.58,
              child: Center(
                child: Transform.scale(
                  scale:
                      1.0 +
                      0.03 * math.sin(_floatController.value * math.pi * 2),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: <Color>[
                          ChildColors.sunnyYellow.withValues(alpha: pulse),
                          ChildColors.sunnyYellow.withValues(alpha: 0.0),
                        ],
                      ),
                    ),
                    child: const SizedBox.expand(),
                  ),
                ),
              ),
            );
          },
        ),
        // Soft drifting clouds aligned with the artwork's own clouds.
        AnimatedBuilder(
          animation: _floatAnimation,
          builder: (BuildContext context, Widget? child) {
            final double drift = _floatAnimation.value;
            return Stack(
              children: <Widget>[
                _cloud(
                  left: -screen.width * 0.08,
                  top: screen.height * 0.08 + drift * 0.4,
                  width: screen.width * 0.36,
                  alpha: 0.5,
                ),
                _cloud(
                  left: screen.width * 0.66,
                  top: screen.height * 0.05 - drift * 0.3,
                  width: screen.width * 0.30,
                  alpha: 0.42,
                ),
                _cloud(
                  left: screen.width * 0.74,
                  top: screen.height * 0.80 + drift * 0.25,
                  width: screen.width * 0.32,
                  alpha: 0.35,
                ),
                _cloud(
                  left: -screen.width * 0.06,
                  top: screen.height * 0.86 - drift * 0.35,
                  width: screen.width * 0.34,
                  alpha: 0.4,
                ),
              ],
            );
          },
        ),
      ],
    );
  }

  Widget _cloud({
    required double left,
    required double top,
    required double width,
    required double alpha,
  }) {
    return Positioned(
      left: left,
      top: top,
      child: Container(
        width: width,
        height: width * 0.28,
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: alpha),
          borderRadius: BorderRadius.circular(width),
          boxShadow: <BoxShadow>[
            BoxShadow(
              color: Colors.white.withValues(alpha: alpha * 0.7),
              blurRadius: 24,
            ),
          ],
        ),
      ),
    );
  }

  /// The clean characters artwork — Frame 1 or the joy Frame 2 — contained
  /// (never cropped) inside the largest 3:4 box that fits. The two frames
  /// are cross-faded with an `AnimatedSwitcher`, so character motion comes
  /// purely from blending the two illustrations: no painted hands, limbs,
  /// eyelids, or any other overlays are drawn over the artwork.
  Widget _buildScene({required bool isJoyFrame}) {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final double sceneW = math.min(
          constraints.maxWidth,
          constraints.maxHeight * _sceneAspect,
        );
        final double sceneH = sceneW / _sceneAspect;

        return Center(
          child: SizedBox(
            width: sceneW,
            height: sceneH,
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 240),
              transitionBuilder: (Widget child, Animation<double> animation) {
                return FadeTransition(opacity: animation, child: child);
              },
              child: Image.asset(
                isJoyFrame
                    ? AppImagesConstants.splashCharactersJoy
                    : AppImagesConstants.splashCharacters,
                key: ValueKey<bool>(isJoyFrame),
                width: sceneW,
                height: sceneH,
                fit: BoxFit.contain,
                errorBuilder: (context, error, stackTrace) {
                  return const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: <Color>[
                          ChildColors.skyBlue,
                          ChildColors.softCreamBg,
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        );
      },
    );
  }

  /// Pre-reveal converging particles, central flare, and the outward
  /// celebratory burst (stars + music notes) at reveal time.
  Widget _buildMagicLayer() {
    return Positioned.fill(
      child: IgnorePointer(
        child: LayoutBuilder(
          builder: (BuildContext context, BoxConstraints constraints) {
            final Size size = constraints.biggest;
            return AnimatedBuilder(
              animation: _sequenceController,
              builder: (BuildContext context, Widget? child) {
                final int elapsedMs =
                    (_sequenceController.value *
                            SplashScreen.displayDuration.inMilliseconds)
                        .round();
                final double introProgress = (elapsedMs / 1800).clamp(0.0, 1.0);
                final double flareProgress = ((elapsedMs - 1200) / 900).clamp(
                  0.0,
                  1.0,
                );
                final double burstProgress = ((elapsedMs - 1800) / 900).clamp(
                  0.0,
                  1.0,
                );
                return Stack(
                  clipBehavior: Clip.none,
                  children: <Widget>[
                    CustomPaint(
                      key: const ValueKey<String>('splash-magic-burst'),
                      size: size,
                      painter: _MagicBurstPainter(
                        introProgress: introProgress,
                        flareProgress: flareProgress,
                        burstProgress: burstProgress,
                        timeSeconds: elapsedMs / 1000,
                      ),
                    ),
                    if (burstProgress > 0 && burstProgress < 1)
                      _buildBurstIcons(size, burstProgress),
                  ],
                );
              },
            );
          },
        ),
      ),
    );
  }

  Widget _buildBurstIcons(Size size, double burstProgress) {
    const List<Color> colors = <Color>[
      ChildColors.sunnyYellow,
      ChildColors.primaryOrange,
      ChildColors.bubblegumPink,
      ChildColors.mintGreen,
      ChildColors.skyBlue,
    ];
    const List<IconData> icons = <IconData>[
      Icons.star_rounded,
      Icons.music_note_rounded,
      Icons.auto_awesome,
      Icons.music_note_rounded,
      Icons.star_rounded,
      Icons.auto_awesome,
      Icons.music_note_rounded,
      Icons.star_rounded,
    ];
    final Offset center = Offset(size.width / 2, size.height * 0.44);
    return Stack(
      key: const ValueKey<String>('splash-burst-icons'),
      clipBehavior: Clip.none,
      children: <Widget>[
        for (int i = 0; i < icons.length; i++)
          Positioned(
            left:
                center.dx +
                math.cos(i * math.pi / 4 + 0.3) *
                    burstProgress *
                    size.width *
                    0.30 -
                11,
            top:
                center.dy +
                math.sin(i * math.pi / 4 + 0.3) *
                    burstProgress *
                    size.height *
                    0.20 -
                11,
            child: Opacity(
              opacity: (1 - burstProgress).clamp(0.0, 1.0),
              child: Icon(
                icons[i],
                size: 22 - (i % 3) * 3,
                color: colors[i % colors.length],
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildSparklesLayer() {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final double w = constraints.maxWidth;
        final double h = constraints.maxHeight;
        return AnimatedBuilder(
          animation: _floatAnimation,
          builder: (BuildContext context, Widget? child) {
            final double drift = _floatAnimation.value;
            return Stack(
              children: <Widget>[
                Positioned(
                  left: w * 0.07,
                  top: h * 0.14 + drift,
                  child: _twinkle(
                    phase: 0,
                    child: const _Sparkle(
                      icon: Icons.star_rounded,
                      color: ChildColors.sunnyYellow,
                      size: 24,
                    ),
                  ),
                ),
                Positioned(
                  right: w * 0.08,
                  top: h * 0.20 - drift,
                  child: _twinkle(
                    phase: 1.7,
                    child: const _Sparkle(
                      icon: Icons.auto_awesome,
                      color: ChildColors.skyBlue,
                      size: 22,
                    ),
                  ),
                ),
                Positioned(
                  right: w * 0.14,
                  top: h * 0.46 + drift * 0.6,
                  child: _twinkle(
                    phase: 3.1,
                    child: const _Sparkle(
                      icon: Icons.star_rounded,
                      color: ChildColors.coralRed,
                      size: 18,
                    ),
                  ),
                ),
                Positioned(
                  left: w * 0.12,
                  top: h * 0.62 - drift * 0.5,
                  child: _twinkle(
                    phase: 4.4,
                    child: const _Sparkle(
                      icon: Icons.auto_awesome,
                      color: ChildColors.mintGreen,
                      size: 16,
                    ),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Widget _twinkle({required double phase, required Widget child}) {
    return AnimatedBuilder(
      animation: _floatController,
      builder: (BuildContext context, Widget? child) {
        final double scale =
            1.0 + 0.16 * math.sin(_floatController.value * math.pi * 2 + phase);
        return Transform.scale(scale: scale, child: child);
      },
      child: child,
    );
  }
}

void _drawSparkleStar(
  Canvas canvas,
  Offset center,
  double radius,
  Color color,
) {
  final Path path = Path();
  for (int i = 0; i < 8; i++) {
    final double angle = i * math.pi / 4 - math.pi / 2;
    final double r = i.isEven ? radius : radius * 0.32;
    final Offset point =
        center + Offset(math.cos(angle) * r, math.sin(angle) * r);
    if (i == 0) {
      path.moveTo(point.dx, point.dy);
    } else {
      path.lineTo(point.dx, point.dy);
    }
  }
  path.close();
  canvas.drawPath(path, Paint()..color = color);
}

/// Magical intro/reveal particle system, painted full-screen:
///
/// * pre-reveal (0–1.8s): golden/blue/pink star particles swirl inward
///   toward the center, twinkling as they converge;
/// * flare (~1.2–2.1s): expanding glowing rings + rays from the center;
/// * burst (~1.8–2.7s): particles fly outward from the center.
class _MagicBurstPainter extends CustomPainter {
  const _MagicBurstPainter({
    required this.introProgress,
    required this.flareProgress,
    required this.burstProgress,
    required this.timeSeconds,
  });

  /// 0→1 across the pre-reveal build-up.
  final double introProgress;

  /// 0→1 across the central flare expansion.
  final double flareProgress;

  /// 0→1 across the outward burst after reveal.
  final double burstProgress;

  final double timeSeconds;

  static const List<Color> _colors = <Color>[
    ChildColors.sunnyYellow,
    ChildColors.skyBlue,
    ChildColors.bubblegumPink,
    ChildColors.mintGreen,
    ChildColors.primaryOrange,
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final Offset center = Offset(size.width / 2, size.height * 0.44);
    final double maxRadius = math.min(size.width, size.height) * 0.72;

    if (introProgress < 1) {
      final double p = introProgress * introProgress;
      for (int i = 0; i < 30; i++) {
        final double angle = i * 2.399963;
        final double frac = (i * 0.618033) % 1.0;
        final double startR = maxRadius * (0.35 + 0.75 * frac);
        final double r = startR * (1 - p);
        final double swirl = math.sin(p * 12 + i) * 14 * (1 - p);
        final Offset position =
            center +
            Offset(math.cos(angle) * r, math.sin(angle) * r) +
            Offset(-math.sin(angle) * swirl, math.cos(angle) * swirl);
        final double twinkle =
            0.55 + 0.45 * math.sin(timeSeconds * 6 + i * 1.93);
        final Color color = _colors[i % _colors.length].withValues(
          alpha: (0.25 + 0.75 * (1 - p * 0.4)) * twinkle,
        );
        final double particleSize = (2.2 + (i % 4) * 1.1) * (1 - p * 0.3);
        if (i.isEven) {
          _drawSparkleStar(canvas, position, particleSize * 2.2, color);
        } else {
          canvas.drawCircle(position, particleSize, Paint()..color = color);
        }
      }
    }

    if (flareProgress > 0 && flareProgress < 1) {
      final double flare = flareProgress;
      // Soft central glow.
      final double glowRadius = maxRadius * 0.34 * flare;
      final Rect glowRect = Rect.fromCircle(center: center, radius: glowRadius);
      canvas.drawCircle(
        center,
        glowRadius,
        Paint()
          ..shader = RadialGradient(
            colors: <Color>[
              ChildColors.sunnyYellow.withValues(alpha: 0.55 * (1 - flare)),
              ChildColors.sunnyYellow.withValues(alpha: 0.0),
            ],
          ).createShader(glowRect)
          ..style = PaintingStyle.fill,
      );
      // Expanding rings.
      for (int k = 0; k < 3; k++) {
        final double radius = flare * maxRadius * (0.16 + k * 0.15);
        canvas.drawCircle(
          center,
          radius,
          Paint()
            ..color = ChildColors.sunnyYellow.withValues(
              alpha: (1 - flare) * 0.5 * (1 - k * 0.25),
            )
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.5 - k * 0.5,
        );
      }
      // Rotating rays.
      final Paint rayPaint = Paint()
        ..color = ChildColors.sunnyYellow.withValues(alpha: (1 - flare) * 0.6)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5
        ..strokeCap = StrokeCap.round;
      for (int i = 0; i < 8; i++) {
        final double angle = i * math.pi / 4 + 0.2 + timeSeconds * 0.15;
        final Offset from =
            center +
            Offset(
              math.cos(angle) * maxRadius * 0.10 * flare,
              math.sin(angle) * maxRadius * 0.10 * flare,
            );
        final Offset to =
            center +
            Offset(
              math.cos(angle) * maxRadius * 0.40 * flare,
              math.sin(angle) * maxRadius * 0.40 * flare,
            );
        canvas.drawLine(from, to, rayPaint);
      }
    }

    if (burstProgress > 0 && burstProgress < 1) {
      for (int i = 0; i < 20; i++) {
        final double angle = i * 2.399963 + 0.6;
        final double frac = (i * 0.381966) % 1.0;
        final double distance =
            burstProgress * maxRadius * 0.62 * (0.45 + frac * 0.75);
        final Offset position =
            center +
            Offset(math.cos(angle) * distance, math.sin(angle) * distance);
        final Color color = _colors[i % _colors.length].withValues(
          alpha: (1 - burstProgress).clamp(0.0, 1.0),
        );
        if (i.isEven) {
          _drawSparkleStar(canvas, position, 6 + (i % 3) * 2, color);
        } else {
          canvas.drawCircle(position, 2.4 + (i % 3), Paint()..color = color);
        }
      }
    }
  }

  @override
  bool shouldRepaint(_MagicBurstPainter oldDelegate) =>
      oldDelegate.introProgress != introProgress ||
      oldDelegate.flareProgress != flareProgress ||
      oldDelegate.burstProgress != burstProgress ||
      oldDelegate.timeSeconds != timeSeconds;
}

class _Sparkle extends StatelessWidget {
  const _Sparkle({required this.icon, required this.color, required this.size});

  final IconData icon;
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Icon(
      icon,
      color: color.withValues(alpha: 0.85),
      size: size,
      shadows: <Shadow>[
        Shadow(color: color.withValues(alpha: 0.35), blurRadius: 12),
      ],
    );
  }
}

class _LoadingDots extends StatefulWidget {
  const _LoadingDots();

  @override
  State<_LoadingDots> createState() => _LoadingDotsState();
}

class _LoadingDotsState extends State<_LoadingDots>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: List<Widget>.generate(3, (int index) {
            final double wave = math.sin(
              (_controller.value * math.pi * 2) - (index * 0.7),
            );
            final double bounce = (wave + 1) / 2;
            return Container(
              width: 9,
              height: 9,
              margin: const EdgeInsets.symmetric(horizontal: 4),
              transform: Matrix4.translationValues(0, -4 * bounce, 0),
              decoration: BoxDecoration(
                color: index == 1
                    ? ChildColors.mintGreen
                    : ChildColors.primaryOrange,
                shape: BoxShape.circle,
              ),
            );
          }),
        );
      },
    );
  }
}
