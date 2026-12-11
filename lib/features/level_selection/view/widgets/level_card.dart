import 'package:flutter/services.dart';

import '../../../../core/imports/common_imports.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';

/// Rich, tappable grade card used on the level selection screen.
class LevelCard extends StatefulWidget {
  const LevelCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.levelLabel,
    required this.imagePath,
    required this.gradientColors,
    required this.accentColor,
    this.onTap,
    this.isDisabled = false,
  });

  final String title;
  final String subtitle;
  final String levelLabel;
  final String imagePath;
  final List<Color> gradientColors;
  final Color accentColor;
  final VoidCallback? onTap;
  final bool isDisabled;

  @override
  State<LevelCard> createState() => _LevelCardState();
}

class _LevelCardState extends State<LevelCard> {
  bool _isPressed = false;

  void _setPressed(bool value) {
    if (widget.isDisabled || _isPressed == value) return;
    setState(() => _isPressed = value);
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedScale(
      scale: _isPressed ? 0.97 : 1.0,
      duration: const Duration(milliseconds: 130),
      curve: Curves.easeOut,
      child: GestureDetector(
        onTapDown: (_) => _setPressed(true),
        onTapUp: (_) => _setPressed(false),
        onTapCancel: () => _setPressed(false),
        onTap: widget.isDisabled
            ? null
            : () {
                HapticFeedback.selectionClick();
                widget.onTap?.call();
              },
        child: Opacity(
          opacity: widget.isDisabled ? 0.6 : 1.0,
          child: Container(
            height: 148,
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topRight,
                end: Alignment.bottomLeft,
                colors: widget.gradientColors,
              ),
              borderRadius: BorderRadius.circular(26),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.9),
                width: 2,
              ),
              boxShadow: <BoxShadow>[
                BoxShadow(
                  color: widget.accentColor.withValues(alpha: 0.22),
                  blurRadius: 22,
                  offset: const Offset(0, 12),
                ),
              ],
            ),
            child: Stack(
              children: <Widget>[
                Positioned(
                  top: -34,
                  left: -28,
                  child: _SoftCircle(
                    size: 118,
                    color: Colors.white.withValues(alpha: 0.28),
                  ),
                ),
                Positioned(
                  bottom: -42,
                  right: -18,
                  child: _SoftCircle(
                    size: 132,
                    color: Colors.white.withValues(alpha: 0.18),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.cardSpacing,
                    vertical: 14,
                  ),
                  child: Row(
                    children: <Widget>[
                      Expanded(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.55),
                                borderRadius: BorderRadius.circular(
                                  AppSpacing.radiusPill,
                                ),
                              ),
                              child: Text(
                                widget.levelLabel,
                                style: TextStyle(
                                  fontSize: 10.sp,
                                  fontWeight: FontWeight.w800,
                                  color: widget.accentColor,
                                ),
                              ),
                            ),
                            const SizedBox(height: 7),
                            Text(
                              widget.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 21.sp,
                                fontWeight: FontWeight.w900,
                                color: widget.accentColor,
                                height: 1.15,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              widget.subtitle,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 12.sp,
                                fontWeight: FontWeight.w600,
                                color: widget.accentColor.withValues(
                                  alpha: 0.78,
                                ),
                                height: 1.35,
                              ),
                            ),
                            const SizedBox(height: 9),
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: <Widget>[
                                Text(
                                  'ابدأ الآن',
                                  style: TextStyle(
                                    fontSize: 11.sp,
                                    fontWeight: FontWeight.w800,
                                    color: widget.accentColor,
                                  ),
                                ),
                                const SizedBox(width: 3),
                                AppArrowIcon(
                                  direction: AppArrowDirection.forward,
                                  size: AppArrowSizes.sm,
                                  color: widget.accentColor,
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      SizedBox(
                        width: 108,
                        height: 116,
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
                                  Icons.school_rounded,
                                  size: 64,
                                  color: widget.accentColor,
                                );
                              },
                        ),
                      ),
                    ],
                  ),
                ),
                if (widget.isDisabled)
                  Positioned(
                    top: 12,
                    left: 14,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: ChildColors.textMuted,
                        borderRadius: BorderRadius.circular(
                          AppSpacing.radiusPill,
                        ),
                      ),
                      child: Text(
                        'قريباً',
                        style: TextStyle(
                          fontSize: 11.sp,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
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
