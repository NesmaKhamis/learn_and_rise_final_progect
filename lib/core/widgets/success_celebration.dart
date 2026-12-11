import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';

/// Kid-friendly celebratory checkmark with a one-shot star burst.
///
/// Respects the platform accessibility flag [MediaQueryData.disableAnimations]
/// by jumping straight to the final frame instead of animating. The animation
/// runs once (never repeats), which keeps widget tests and navigation safe.
class SuccessCelebration extends StatefulWidget {
  const SuccessCelebration({
    super.key,
    this.message,
    this.subtitle,
    this.color = ChildColors.mintGreen,
    this.size = 72,
  });

  final String? message;
  final String? subtitle;
  final Color color;
  final double size;

  @override
  State<SuccessCelebration> createState() => _SuccessCelebrationState();
}

class _SuccessCelebrationState extends State<SuccessCelebration>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _scale;
  late final Animation<double> _fade;
  bool _started = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 850),
    );
    _scale = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.0, 0.62, curve: Curves.elasticOut),
    );
    _fade = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.35, 1.0, curve: Curves.easeOut),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    final bool reduceMotion =
        MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    if (reduceMotion) {
      _controller.value = 1;
    } else {
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final double burstSize = widget.size * 1.7;

    return Semantics(
      liveRegion: true,
      label: widget.message ?? 'تمت العملية بنجاح',
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          SizedBox(
            width: burstSize,
            height: burstSize,
            child: Stack(
              alignment: Alignment.center,
              children: <Widget>[
                AnimatedBuilder(
                  animation: _controller,
                  builder: (BuildContext context, Widget? child) {
                    final double progress = _controller.value;
                    final double distance = widget.size * 0.72 * progress;
                    final double opacity = (1 - progress).clamp(0.0, 1.0);
                    return Stack(
                      alignment: Alignment.center,
                      children: List<Widget>.generate(8, (int index) {
                        final double angle =
                            (math.pi * 2 / 8) * index - math.pi / 2;
                        return Transform.translate(
                          offset: Offset(
                            math.cos(angle) * distance,
                            math.sin(angle) * distance,
                          ),
                          child: Opacity(
                            opacity: opacity,
                            child: Icon(
                              index.isEven
                                  ? Icons.star_rounded
                                  : Icons.auto_awesome_rounded,
                              size: index.isEven ? 16 : 12,
                              color: index.isEven
                                  ? ChildColors.sunnyYellow
                                  : widget.color,
                            ),
                          ),
                        );
                      }),
                    );
                  },
                ),
                ScaleTransition(
                  scale: _scale,
                  child: Container(
                    width: widget.size,
                    height: widget.size,
                    decoration: BoxDecoration(
                      color: widget.color,
                      shape: BoxShape.circle,
                      boxShadow: <BoxShadow>[
                        BoxShadow(
                          color: widget.color.withValues(alpha: 0.32),
                          blurRadius: 22,
                          offset: const Offset(0, 10),
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.check_rounded,
                      color: Colors.white,
                      size: 40,
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (widget.message != null) ...<Widget>[
            const SizedBox(height: AppSpacing.xs),
            FadeTransition(
              opacity: _fade,
              child: Text(
                widget.message!,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: ParentColors.deepNavy,
                ),
              ),
            ),
          ],
          if (widget.subtitle != null) ...<Widget>[
            const SizedBox(height: 3),
            FadeTransition(
              opacity: _fade,
              child: Text(
                widget.subtitle!,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w500,
                  color: ParentColors.mutedText,
                  height: 1.5,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Calm confirmation banner with a soft check pulse used after sending a
/// teacher note or marking a notification read.
class SuccessBanner extends StatelessWidget {
  const SuccessBanner({
    super.key,
    required this.title,
    this.subtitle,
    this.color = ChildColors.mintGreen,
    this.icon = Icons.check_circle_rounded,
  });

  final String title;
  final String? subtitle;
  final Color color;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    // Accessibility-aware: honor reduced-motion instead of animating.
    final bool reduceMotion =
        MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.sm),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(AppSpacing.radiusMedium),
        border: Border.all(color: color.withValues(alpha: 0.28)),
      ),
      child: Row(
        children: <Widget>[
          TweenAnimationBuilder<double>(
            tween: Tween<double>(begin: reduceMotion ? 1 : 0.65, end: 1),
            duration: reduceMotion
                ? Duration.zero
                : const Duration(milliseconds: 360),
            curve: Curves.easeOutBack,
            builder: (BuildContext context, double value, Widget? child) {
              return Transform.scale(scale: value, child: child);
            },
            child: Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
              child: Icon(icon, color: Colors.white, size: 19),
            ),
          ),
          const SizedBox(width: AppSpacing.xs),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w800,
                    color: ParentColors.deepNavy,
                  ),
                ),
                if (subtitle != null) ...<Widget>[
                  const SizedBox(height: 2),
                  Text(
                    subtitle!,
                    style: const TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w500,
                      color: ParentColors.mutedText,
                      height: 1.4,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
