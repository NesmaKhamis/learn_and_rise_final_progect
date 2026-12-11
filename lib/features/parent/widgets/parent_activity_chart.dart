import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';

/// Small weekly bar chart used on the parent dashboard.
class ParentActivityChart extends StatelessWidget {
  const ParentActivityChart({
    super.key,
    required this.values,
    this.highlightIndex = 0,
    this.height = 96,
  });

  /// Values between 0 and 1, one per day (Saturday first).
  final List<double> values;
  final int highlightIndex;
  final double height;

  static const List<String> _dayLabels = <String>[
    'السبت',
    'الأحد',
    'الاثنين',
    'الثلاثاء',
    'الأربعاء',
    'الخميس',
    'الجمعة',
  ];

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: List<Widget>.generate(_dayLabels.length, (int index) {
          final double value = index < values.length ? values[index] : 0;
          final bool isHighlighted = index == highlightIndex;
          return Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 3),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                children: <Widget>[
                  Container(
                    height: (value.clamp(0.06, 1.0) * 62) + 4,
                    decoration: BoxDecoration(
                      color: isHighlighted
                          ? ParentColors.royalBlue
                          : ParentColors.chartBlue.withValues(alpha: 0.32),
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(6),
                        bottom: Radius.circular(3),
                      ),
                    ),
                  ),
                  const SizedBox(height: 7),
                  Text(
                    _dayLabels[index],
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 8.5,
                      fontWeight: isHighlighted
                          ? FontWeight.w800
                          : FontWeight.w500,
                      color: isHighlighted
                          ? ParentColors.royalBlue
                          : ParentColors.mutedText,
                    ),
                  ),
                ],
              ),
            ),
          );
        }),
      ),
    );
  }
}
