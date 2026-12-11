import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';

/// Slim, rounded progress bar used across parent report cards.
class ParentProgressBar extends StatelessWidget {
  const ParentProgressBar({
    super.key,
    required this.value,
    required this.color,
    this.label,
    this.valueLabel,
    this.height = 8,
    this.trackColor,
    this.gap = 8,
  });

  final double value;
  final Color color;
  final String? label;
  final String? valueLabel;
  final double height;
  final Color? trackColor;
  final double gap;

  @override
  Widget build(BuildContext context) {
    final bool hasHeader = label != null || valueLabel != null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        if (hasHeader) ...<Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  label ?? '',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: ParentColors.slateText,
                  ),
                ),
              ),
              if (valueLabel != null)
                Text(
                  valueLabel!,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    color: ParentColors.deepNavy,
                  ),
                ),
            ],
          ),
          SizedBox(height: gap),
        ],
        ClipRRect(
          borderRadius: BorderRadius.circular(100),
          child: LinearProgressIndicator(
            value: value.clamp(0.0, 1.0),
            minHeight: height,
            backgroundColor:
                trackColor ?? ParentColors.border.withValues(alpha: 0.65),
            valueColor: AlwaysStoppedAnimation<Color>(color),
          ),
        ),
      ],
    );
  }
}
