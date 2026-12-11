import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import 'parent_app_bar.dart';
import 'parent_bottom_nav.dart';

/// Shared scaffold for every parent screen.
///
/// Applies the professional parent theme, a consistent top bar, and the
/// optional four-tab bottom navigation.
class ParentPage extends StatelessWidget {
  const ParentPage({
    super.key,
    required this.title,
    required this.child,
    this.subtitle,
    this.navIndex,
    this.showBack = false,
  });

  final String title;
  final String? subtitle;
  final Widget child;
  final int? navIndex;
  final bool showBack;

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: AppTheme.parentTheme,
      child: Scaffold(
        backgroundColor: ParentColors.coolGrayBg,
        body: SafeArea(
          bottom: navIndex == null,
          child: Column(
            children: <Widget>[
              ParentAppBar(
                title: title,
                subtitle: subtitle,
                showBack: showBack,
              ),
              Expanded(child: child),
            ],
          ),
        ),
        bottomNavigationBar: navIndex == null
            ? null
            : ParentBottomNav(currentIndex: navIndex!),
      ),
    );
  }
}
