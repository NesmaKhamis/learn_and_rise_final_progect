import 'package:flutter/material.dart';

/// Animated integer counter for points/stars/totals.
///
/// Counts up from the previously displayed value whenever [value]
/// changes (and from zero on first mount), so reactive totals tick
/// smoothly instead of jumping. [formatter] renders the animated int
/// (e.g. thousands separators).
class AnimatedCounter extends StatefulWidget {
  const AnimatedCounter({
    super.key,
    required this.value,
    this.style,
    this.formatter,
    this.duration = const Duration(milliseconds: 450),
  });

  final int value;
  final TextStyle? style;
  final String Function(int value)? formatter;
  final Duration duration;

  @override
  State<AnimatedCounter> createState() => _AnimatedCounterState();
}

class _AnimatedCounterState extends State<AnimatedCounter> {
  int _shown = 0;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<int>(
      tween: IntTween(begin: _shown, end: widget.value),
      duration: widget.duration,
      curve: Curves.easeOut,
      onEnd: () => _shown = widget.value,
      builder: (BuildContext context, int value, Widget? child) {
        final String text = widget.formatter?.call(value) ?? '$value';
        return Text(text, style: widget.style);
      },
    );
  }
}
