import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../data/services/app_progress_service.dart';

enum _SurprisePhase { closed, opening, revealed }

/// Animated «صندوق المفاجآت» dialog.
///
/// Closed: the box gently pulses (anticipation). Opening: it shakes,
/// grows and bursts into sparkles while the real daily reward is claimed
/// through [onClaim] (persisted in `AppProgressService`). Revealed: a
/// reward card pops in showing exactly what was earned. A box already
/// claimed today opens straight to the "come back tomorrow" state.
class SurpriseBoxDialog extends StatefulWidget {
  const SurpriseBoxDialog({
    super.key,
    required this.onClaim,
    this.alreadyClaimed = false,
    this.starsReward = AppProgressService.surpriseBoxStars,
    this.pointsReward = AppProgressService.surpriseBoxPoints,
  });

  /// Claims the reward; returns true when a new reward was granted.
  final Future<bool> Function() onClaim;

  /// Whether today's reward was already claimed before opening.
  final bool alreadyClaimed;

  final int starsReward;
  final int pointsReward;

  @override
  State<SurpriseBoxDialog> createState() => _SurpriseBoxDialogState();
}

class _SurpriseBoxDialogState extends State<SurpriseBoxDialog>
    with TickerProviderStateMixin {
  late final AnimationController _idleController;
  late final AnimationController _openController;

  _SurprisePhase _phase = _SurprisePhase.closed;
  bool _awardRequested = false;

  static const List<Color> _sparkleColors = <Color>[
    ChildColors.sunnyYellow,
    ChildColors.primaryOrange,
    ChildColors.mintGreen,
    ChildColors.coralRed,
    ChildColors.skyBlue,
  ];

  @override
  void initState() {
    super.initState();
    _idleController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat(reverse: true);
    _openController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 950),
    );
    _openController.addListener(_onOpenTick);
  }

  @override
  void dispose() {
    _openController.removeListener(_onOpenTick);
    _idleController.dispose();
    _openController.dispose();
    super.dispose();
  }

  void _onOpenTick() {
    // Grant the real reward at the burst peak so the revealed card and
    // the updated totals land together.
    if (!_awardRequested && _openController.value >= 0.45) {
      _awardRequested = true;
      unawaited(widget.onClaim());
    }
    if (_openController.status == AnimationStatus.completed &&
        _phase == _SurprisePhase.opening &&
        mounted) {
      setState(() => _phase = _SurprisePhase.revealed);
    }
  }

  void _openBox() {
    if (_phase != _SurprisePhase.closed || widget.alreadyClaimed) return;
    HapticFeedback.mediumImpact();
    _idleController.stop();
    setState(() => _phase = _SurprisePhase.opening);
    unawaited(_openController.forward());
  }

  void _close() {
    if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool claimed = widget.alreadyClaimed;

    return Container(
      padding: const EdgeInsets.fromLTRB(22, 26, 22, 22),
      decoration: BoxDecoration(
        color: ChildColors.cardWhite,
        borderRadius: BorderRadius.circular(30),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: ChildColors.primaryOrange.withValues(alpha: 0.18),
            blurRadius: 34,
            offset: const Offset(0, 16),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          _buildBoxStage(),
          const SizedBox(height: AppSpacing.cardSpacing),
          Text(
            'صندوق المفاجآت',
            style: TextStyle(
              fontSize: 22.sp,
              fontWeight: FontWeight.w800,
              color: ChildColors.textDark,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          _buildBodyText(claimed),
          if (_phase == _SurprisePhase.revealed) ...<Widget>[
            const SizedBox(height: AppSpacing.elementSpacing),
            _buildRewardCard(),
          ],
          const SizedBox(height: AppSpacing.lg),
          _buildActionButton(claimed),
        ],
      ),
    );
  }

  Widget _buildBodyText(bool claimed) {
    final String text;
    switch (_phase) {
      case _SurprisePhase.opening:
        text = 'جارٍ فتح الصندوق... افتح عينيك يا بطل!';
        break;
      case _SurprisePhase.revealed:
        text = 'مبروك! حصلت على مكافأة اليوم 🎉';
        break;
      case _SurprisePhase.closed:
        text = claimed
            ? 'لقد حصلت على مكافأة اليوم! عُد غداً لمفاجأة جديدة.'
            : 'افتح الصندوق واحصل على ${widget.starsReward} نجوم و${widget.pointsReward} نقطة هدية!';
        break;
    }
    return Text(
      text,
      textAlign: TextAlign.center,
      style: TextStyle(
        fontSize: 13.sp,
        fontWeight: FontWeight.w500,
        color: ChildColors.textMuted,
        height: 1.55,
      ),
    );
  }

  Widget _buildRewardCard() {
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0.6, end: 1.0),
      duration: const Duration(milliseconds: 550),
      curve: Curves.elasticOut,
      builder: (BuildContext context, double scale, Widget? child) {
        return Transform.scale(scale: scale, child: child);
      },
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.cardSpacing,
          vertical: AppSpacing.sm,
        ),
        decoration: BoxDecoration(
          color: ChildColors.sunnyYellow.withValues(alpha: 0.16),
          borderRadius: BorderRadius.circular(AppSpacing.radiusMedium),
          border: Border.all(
            color: ChildColors.sunnyYellow.withValues(alpha: 0.45),
            width: 1.4,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            _RewardChip(
              icon: Icons.star_rounded,
              iconColor: ChildColors.sunnyYellow,
              label: '+${widget.starsReward} نجمة',
            ),
            const SizedBox(width: AppSpacing.elementSpacing),
            _RewardChip(
              icon: Icons.stars_rounded,
              iconColor: ChildColors.primaryOrange,
              label: '+${widget.pointsReward} نقطة',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButton(bool claimed) {
    final bool isOpening = _phase == _SurprisePhase.opening;
    final bool isRevealed = _phase == _SurprisePhase.revealed;
    final String label = isOpening
        ? 'جارٍ الفتح...'
        : isRevealed
        ? 'رائع يا بطل!'
        : claimed
        ? 'حسناً'
        : 'افتح الصندوق';

    return SizedBox(
      width: double.infinity,
      height: 50,
      child: ElevatedButton(
        onPressed: isOpening
            ? null
            : () {
                if (isRevealed || claimed) {
                  HapticFeedback.selectionClick();
                  _close();
                } else {
                  _openBox();
                }
              },
        style: ElevatedButton.styleFrom(
          backgroundColor: ChildColors.primaryOrange,
          foregroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppSpacing.radiusMedium),
          ),
        ),
        child: Text(
          label,
          style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.w800),
        ),
      ),
    );
  }

  Widget _buildBoxStage() {
    return SizedBox(
      width: 170,
      height: 150,
      child: Stack(
        alignment: Alignment.center,
        clipBehavior: Clip.none,
        children: <Widget>[
          if (_phase != _SurprisePhase.closed)
            Positioned.fill(child: _buildSparkles()),
          AnimatedBuilder(
            animation: _phase == _SurprisePhase.opening
                ? _openController
                : _idleController,
            builder: (BuildContext context, Widget? child) {
              final double scale;
              double angle = 0;
              if (_phase == _SurprisePhase.opening) {
                final double t = _openController.value;
                scale = 1.0 + math.sin(t * math.pi) * 0.28 + t * 0.06;
                angle = math.sin(t * math.pi * 4) * 0.10 * (1 - t);
              } else if (_phase == _SurprisePhase.revealed) {
                scale = 1.06;
              } else {
                // Idle anticipation pulse.
                scale = 1.0 + _idleController.value * 0.05;
              }
              return Transform.rotate(
                angle: angle,
                child: Transform.scale(scale: scale, child: child),
              );
            },
            child: Container(
              width: 116,
              height: 116,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: ChildColors.primaryOrange.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Image.asset(
                'assets/images/hdia1.png',
                fit: BoxFit.contain,
                errorBuilder:
                    (
                      BuildContext context,
                      Object error,
                      StackTrace? stackTrace,
                    ) {
                      return const Icon(
                        Icons.card_giftcard_rounded,
                        size: 56,
                        color: ChildColors.primaryOrange,
                      );
                    },
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSparkles() {
    return AnimatedBuilder(
      animation: _openController,
      builder: (BuildContext context, Widget? child) {
        final double t = _phase == _SurprisePhase.revealed
            ? 1.0
            : _openController.value;
        return Stack(
          alignment: Alignment.center,
          children: <Widget>[
            for (int i = 0; i < 6; i++)
              Positioned.fill(
                child: Align(
                  alignment: Alignment.center,
                  child: Transform.translate(
                    offset: _sparkleOffset(i, t),
                    child: Opacity(
                      opacity: (1 - t).clamp(0.0, 1.0),
                      child: Icon(
                        Icons.star_rounded,
                        size: 20 - (i % 3) * 3,
                        color: _sparkleColors[i % _sparkleColors.length],
                      ),
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }

  Offset _sparkleOffset(int index, double t) {
    final double angle = (index * 60 - 30) * math.pi / 180;
    final double distance = 34 + t * 44;
    return Offset(math.cos(angle) * distance, math.sin(angle) * distance);
  }
}

class _RewardChip extends StatelessWidget {
  const _RewardChip({
    required this.icon,
    required this.iconColor,
    required this.label,
  });

  final IconData icon;
  final Color iconColor;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Icon(icon, size: 20, color: iconColor),
        const SizedBox(width: 5),
        Text(
          label,
          style: TextStyle(
            fontSize: 14.sp,
            fontWeight: FontWeight.w800,
            color: ChildColors.textDark,
          ),
        ),
      ],
    );
  }
}
