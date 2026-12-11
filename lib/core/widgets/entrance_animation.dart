import 'package:flutter/material.dart';

/// Subtle staggered entrance for dashboard/list cards.
///
/// Fades in while sliding up a few pixels after a short per-index delay.
/// Transform/opacity only — no layout shift, and the delay is capped so
/// long lists still appear promptly.
class EntranceAnimation extends StatefulWidget {
  const EntranceAnimation({
    super.key,
    required this.child,
    this.index = 0,
    this.duration = const Duration(milliseconds: 450),
    this.delayStep = const Duration(milliseconds: 90),
  });

  final Widget child;
  final int index;
  final Duration duration;
  final Duration delayStep;

  @override
  State<EntranceAnimation> createState() => _EntranceAnimationState();
}

class _EntranceAnimationState extends State<EntranceAnimation>
    with TickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _fade;
  late final Animation<Offset> _slide;

  @override
  void initState() {
    super.initState();
    final int cappedIndex = widget.index.clamp(0, 6);
    final Duration delay = widget.delayStep * cappedIndex;
    _controller = AnimationController(
      vsync: this,
      duration: widget.duration + delay,
    );
    final Animation<double> curved = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.35, 1.0, curve: Curves.easeOut),
    );
    _fade = Tween<double>(begin: 0.0, end: 1.0).animate(curved);
    _slide = Tween<Offset>(
      begin: const Offset(0, 0.08),
      end: Offset.zero,
    ).animate(curved);
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _fade,
      child: SlideTransition(position: _slide, child: widget.child),
    );
  }
}
