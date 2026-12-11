import 'package:flutter/services.dart';

import '../../../../core/imports/common_imports.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';

/// Wide island card used on the subject map.
///
/// It keeps the playful map feeling (tinted surface, rounded corners, soft
/// shadow) while adding a clear lesson progress indicator.
class SubjectCard extends StatefulWidget {
  const SubjectCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.imagePath,
    required this.accentColor,
    required this.pastelColor,
    required this.completedLessons,
    required this.totalLessons,
    required this.onTap,
    this.isDisabled = false,
  });

  final String title;
  final String subtitle;
  final String imagePath;
  final Color accentColor;
  final Color pastelColor;
  final int completedLessons;
  final int totalLessons;
  final VoidCallback onTap;
  final bool isDisabled;

  @override
  State<SubjectCard> createState() => _SubjectCardState();
}

class _SubjectCardState extends State<SubjectCard> {
  bool _isPressed = false;

  double get _progress {
    if (widget.totalLessons <= 0) return 0;
    return (widget.completedLessons / widget.totalLessons)
        .clamp(0.0, 1.0)
        .toDouble();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedScale(
      scale: _isPressed ? 0.97 : 1.0,
      duration: const Duration(milliseconds: 130),
      curve: Curves.easeOut,
      child: GestureDetector(
        onTapDown: (_) => setState(() => _isPressed = true),
        onTapUp: (_) => setState(() => _isPressed = false),
        onTapCancel: () => setState(() => _isPressed = false),
        onTap: widget.isDisabled
            ? null
            : () {
                HapticFeedback.selectionClick();
                widget.onTap();
              },
        child: Opacity(
          opacity: widget.isDisabled ? 0.6 : 1.0,
          child: Container(
            height: 146,
            padding: const EdgeInsets.all(AppSpacing.elementSpacing),
            decoration: BoxDecoration(
              color: ChildColors.cardWhite,
              borderRadius: BorderRadius.circular(26),
              border: Border.all(
                color: widget.accentColor.withValues(alpha: 0.22),
                width: 1.4,
              ),
              boxShadow: <BoxShadow>[
                BoxShadow(
                  color: widget.accentColor.withValues(alpha: 0.16),
                  blurRadius: 20,
                  offset: const Offset(0, 10),
                ),
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.035),
                  blurRadius: 8,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Row(
              children: <Widget>[
                Container(
                  width: 92,
                  height: 92,
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: widget.pastelColor,
                    borderRadius: BorderRadius.circular(22),
                  ),
                  child: Image.asset(
                    widget.imagePath,
                    fit: BoxFit.contain,
                    errorBuilder:
                        (
                          BuildContext context,
                          Object error,
                          StackTrace? stackTrace,
                        ) {
                          return Icon(
                            Icons.auto_stories_rounded,
                            size: 42,
                            color: widget.accentColor,
                          );
                        },
                  ),
                ),
                const SizedBox(width: AppSpacing.elementSpacing),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Row(
                        children: <Widget>[
                          Expanded(
                            child: Text(
                              widget.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 18.sp,
                                fontWeight: FontWeight.w800,
                                color: ChildColors.textDark,
                                height: 1.2,
                              ),
                            ),
                          ),
                          Container(
                            width: 30,
                            height: 30,
                            decoration: BoxDecoration(
                              color: widget.accentColor.withValues(alpha: 0.12),
                              shape: BoxShape.circle,
                            ),
                            child: AppArrowIcon(
                              direction: AppArrowDirection.forward,
                              size: AppArrowSizes.sm,
                              color: widget.accentColor,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 5),
                      Text(
                        widget.subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 11.sp,
                          fontWeight: FontWeight.w500,
                          color: ChildColors.textMuted,
                        ),
                      ),
                      const SizedBox(height: 11),
                      // Progress bar only — no completed/total counter badge.
                      ClipRRect(
                        borderRadius: BorderRadius.circular(
                          AppSpacing.radiusPill,
                        ),
                        child: LinearProgressIndicator(
                          value: _progress,
                          minHeight: 7,
                          backgroundColor: widget.accentColor.withValues(
                            alpha: 0.12,
                          ),
                          valueColor: AlwaysStoppedAnimation<Color>(
                            widget.accentColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
