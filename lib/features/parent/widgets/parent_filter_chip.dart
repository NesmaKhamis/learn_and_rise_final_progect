import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';

/// Pill-shaped filter / selector chip used for timeframes, tabs, and subjects.
class ParentFilterChip extends StatelessWidget {
  const ParentFilterChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.color = ParentColors.royalBlue,
    this.dotColor,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final Color color;
  final Color? dotColor;

  @override
  Widget build(BuildContext context) {
    final Color resolvedDot = dotColor ?? color;

    return Material(
      color: selected ? color : ParentColors.whiteCard,
      borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
            border: Border.all(color: selected ? color : ParentColors.border),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              if (dotColor != null) ...<Widget>[
                Container(
                  width: 7,
                  height: 7,
                  decoration: BoxDecoration(
                    color: selected ? Colors.white : resolvedDot,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 6),
              ],
              Text(
                label,
                maxLines: 1,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
                  color: selected ? Colors.white : ParentColors.slateText,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
