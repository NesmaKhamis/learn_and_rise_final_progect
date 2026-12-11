import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../../core/routing/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';

class _ParentNavItem {
  const _ParentNavItem({
    required this.label,
    required this.icon,
    required this.activeIcon,
  });

  final String label;
  final IconData icon;
  final IconData activeIcon;
}

/// Docked, professional bottom navigation for the parent experience.
///
/// Tapping a tab switches between the four parent destinations with GetX.
class ParentBottomNav extends StatelessWidget {
  const ParentBottomNav({
    super.key,
    required this.currentIndex,
    this.onTabSelected,
  });

  final int currentIndex;
  final ValueChanged<int>? onTabSelected;

  static const double barHeight = 70.0;

  static const List<String> _routes = <String>[
    AppRoutes.parentDashboard,
    AppRoutes.parentChildProgress,
    AppRoutes.parentReports,
    AppRoutes.parentControls,
  ];

  static const List<_ParentNavItem> _items = <_ParentNavItem>[
    _ParentNavItem(
      label: 'الرئيسية',
      icon: Icons.home_outlined,
      activeIcon: Icons.home_rounded,
    ),
    _ParentNavItem(
      label: 'المتابعة',
      icon: Icons.insights_outlined,
      activeIcon: Icons.insights_rounded,
    ),
    _ParentNavItem(
      label: 'التقارير',
      icon: Icons.bar_chart_outlined,
      activeIcon: Icons.bar_chart_rounded,
    ),
    _ParentNavItem(
      label: 'التحكم',
      icon: Icons.tune_outlined,
      activeIcon: Icons.tune_rounded,
    ),
  ];

  void _handleTap(int index) {
    if (index == currentIndex) return;
    HapticFeedback.selectionClick();
    if (onTabSelected != null) {
      onTabSelected!(index);
      return;
    }
    Get.offNamed(_routes[index]);
  }

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: ParentColors.whiteCard,
        border: Border(top: BorderSide(color: ParentColors.border)),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: Color(0x0F0F172A),
            blurRadius: 20,
            offset: Offset(0, -6),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: barHeight,
          child: Row(
            children: List<Widget>.generate(_items.length, (int index) {
              return Expanded(
                child: _ParentNavButton(
                  item: _items[index],
                  isSelected: currentIndex == index,
                  onTap: () => _handleTap(index),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}

class _ParentNavButton extends StatelessWidget {
  const _ParentNavButton({
    required this.item,
    required this.isSelected,
    required this.onTap,
  });

  final _ParentNavItem item;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final Color color = isSelected
        ? ParentColors.royalBlue
        : ParentColors.mutedText;

    return Semantics(
      button: true,
      selected: isSelected,
      label: item.label,
      child: InkWell(
        onTap: onTap,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              curve: Curves.easeOut,
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 4),
              decoration: BoxDecoration(
                color: isSelected
                    ? ParentColors.royalBlue.withValues(alpha: 0.10)
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
              ),
              child: Icon(
                isSelected ? item.activeIcon : item.icon,
                size: 22,
                color: color,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              item.label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 10.5,
                fontWeight: isSelected ? FontWeight.w800 : FontWeight.w500,
                color: color,
                height: 1.1,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
