import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../features/achievements/view/achievements_screen.dart';
import '../../features/challenges/view/challenges_screen.dart';
import '../../features/dashboard_screen/dashboard_screen.dart';
import '../../features/profile/view/profile_screen.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';

/// Data for a single destination inside [ChildBottomNav].
class ChildNavItem {
  const ChildNavItem({
    required this.label,
    required this.icon,
    required this.activeIcon,
  });

  final String label;
  final IconData icon;
  final IconData activeIcon;
}

/// Full-width, docked bottom navigation bar for the child experience.
///
/// Four destinations are shown, each with an icon and a visible Arabic label:
///  1. الرئيسية   -> Dashboard
///  2. التحديات   -> Challenges
///  3. إنجازاتي   -> Achievements (badges & level; drawings live in the hub)
///  4. حسابي      -> Profile
class ChildBottomNav extends StatelessWidget {
  const ChildBottomNav({
    super.key,
    required this.currentIndex,
    required this.onTabSelected,
  });

  static const double barHeight = 70.0;

  static const List<ChildNavItem> items = <ChildNavItem>[
    ChildNavItem(
      label: 'الرئيسية',
      icon: Icons.home_outlined,
      activeIcon: Icons.home_rounded,
    ),
    ChildNavItem(
      label: 'التحديات',
      icon: Icons.emoji_events_outlined,
      activeIcon: Icons.emoji_events_rounded,
    ),
    ChildNavItem(
      label: 'إنجازاتي',
      icon: Icons.emoji_events_outlined,
      activeIcon: Icons.emoji_events_rounded,
    ),
    ChildNavItem(
      label: 'حسابي',
      icon: Icons.person_outline_rounded,
      activeIcon: Icons.person_rounded,
    ),
  ];

  final int currentIndex;
  final ValueChanged<int> onTabSelected;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: ChildColors.cardWhite,
        borderRadius: AppSpacing.topRounded,
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: Color(0x14000000),
            blurRadius: 18,
            offset: Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: barHeight,
          child: Row(
            children: List<Widget>.generate(items.length, (int index) {
              return Expanded(
                child: _ChildNavButton(
                  item: items[index],
                  isSelected: currentIndex == index,
                  onTap: () => onTabSelected(index),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}

class _ChildNavButton extends StatelessWidget {
  const _ChildNavButton({
    required this.item,
    required this.isSelected,
    required this.onTap,
  });

  final ChildNavItem item;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final Color color = isSelected
        ? ChildColors.primaryOrange
        : const Color(0xFF94A3B8);

    return InkWell(
      onTap: onTap,
      borderRadius: AppSpacing.borderRadiusMedium,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOut,
            padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 4.h),
            decoration: BoxDecoration(
              color: isSelected
                  ? ChildColors.primaryOrange.withValues(alpha: 0.12)
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
            ),
            child: Icon(
              isSelected ? item.activeIcon : item.icon,
              size: 24.sp,
              color: color,
            ),
          ),
          SizedBox(height: 3.h),
          Text(
            item.label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 11.sp,
              fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
              color: color,
              height: 1.1,
            ),
          ),
        ],
      ),
    );
  }
}

/// Root scaffold hosting the four child tabs with a persistent bottom bar.
class ChildShellScreen extends StatefulWidget {
  const ChildShellScreen({super.key, this.initialIndex = 0});

  final int initialIndex;

  @override
  State<ChildShellScreen> createState() => _ChildShellScreenState();
}

class _ChildShellScreenState extends State<ChildShellScreen> {
  late int _currentIndex;

  static const List<Widget> _screens = <Widget>[
    DashboardScreen(showBottomNav: false),
    ChallengesScreen(showBottomNav: false),
    AchievementsScreen(showBottomNav: false),
    ProfileScreen(showBottomNav: false),
  ];

  @override
  void initState() {
    super.initState();
    final int initial = widget.initialIndex;
    if (initial <= 0) {
      _currentIndex = 0;
    } else if (initial >= _screens.length) {
      _currentIndex = _screens.length - 1;
    } else {
      _currentIndex = initial;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ChildColors.softCreamBg,
      body: IndexedStack(index: _currentIndex, children: _screens),
      bottomNavigationBar: ChildBottomNav(
        currentIndex: _currentIndex,
        onTabSelected: (int index) {
          if (index == _currentIndex) return;
          setState(() => _currentIndex = index);
        },
      ),
    );
  }
}
