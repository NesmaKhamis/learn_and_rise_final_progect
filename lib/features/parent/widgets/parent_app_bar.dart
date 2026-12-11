import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/routing/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/app_arrow.dart';
import '../controllers/parent_controller.dart';
import '../models/parent_models.dart';

/// Professional parent top bar: page title, child switcher, notification bell.
class ParentAppBar extends StatelessWidget {
  const ParentAppBar({
    super.key,
    required this.title,
    this.subtitle,
    this.showBack = false,
  });

  final String title;
  final String? subtitle;
  final bool showBack;

  @override
  Widget build(BuildContext context) {
    final ParentController? controller = Get.isRegistered<ParentController>()
        ? Get.find<ParentController>()
        : null;

    return Container(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.screenPadding,
        AppSpacing.xs,
        AppSpacing.screenPadding,
        AppSpacing.sm,
      ),
      decoration: const BoxDecoration(
        color: ParentColors.coolGrayBg,
        border: Border(bottom: BorderSide(color: ParentColors.border)),
      ),
      child: Row(
        children: <Widget>[
          if (showBack) ...<Widget>[
            _CircleIconButton(
              icon: AppArrows.iconFor(
                context,
                direction: AppArrowDirection.back,
              ),
              tooltip: 'رجوع',
              onTap: Get.back,
            ),
            const SizedBox(width: 10),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.w800,
                    color: ParentColors.deepNavy,
                    height: 1.2,
                  ),
                ),
                if (subtitle != null) ...<Widget>[
                  const SizedBox(height: 2),
                  Text(
                    subtitle!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                      color: ParentColors.mutedText,
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (controller != null) ...<Widget>[
            Obx(
              () => _ChildSwitcher(
                controller: controller,
                activeChild: controller.activeChild,
              ),
            ),
            const SizedBox(width: 6),
            _CircleIconButton(
              icon: Icons.calendar_month_rounded,
              tooltip: 'الجداول والمهام',
              onTap: () {
                if (Get.currentRoute == AppRoutes.parentSchedules) return;
                Get.toNamed(AppRoutes.parentSchedules);
              },
            ),
            const SizedBox(width: 6),
            Obx(() => _NotificationBell(unreadCount: controller.unreadCount)),
          ],
        ],
      ),
    );
  }
}

class _ChildSwitcher extends StatelessWidget {
  const _ChildSwitcher({required this.controller, required this.activeChild});

  final ParentController controller;
  final ParentChild activeChild;

  @override
  Widget build(BuildContext context) {
    final String firstName = activeChild.name.trim().split(' ').first;

    return PopupMenuButton<int>(
      tooltip: 'تبديل الطفل',
      initialValue: controller.activeChildIndex.value,
      onSelected: controller.selectChild,
      position: PopupMenuPosition.under,
      offset: const Offset(0, 4),
      color: ParentColors.whiteCard,
      elevation: 10,
      shape: RoundedRectangleBorder(
        borderRadius: AppSpacing.borderRadiusMedium,
        side: const BorderSide(color: ParentColors.border),
      ),
      itemBuilder: (BuildContext context) {
        return List<PopupMenuEntry<int>>.generate(controller.children.length, (
          int index,
        ) {
          final ParentChild child = controller.children[index];
          final bool isActive = index == controller.activeChildIndex.value;
          return PopupMenuItem<int>(
            value: index,
            child: Row(
              children: <Widget>[
                _ChildAvatar(child: child, size: 30),
                const SizedBox(width: AppSpacing.xs),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Text(
                        child.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: ParentColors.deepNavy,
                        ),
                      ),
                      Text(
                        child.grade,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 10.5,
                          color: ParentColors.mutedText,
                        ),
                      ),
                    ],
                  ),
                ),
                if (isActive)
                  const Icon(
                    Icons.check_circle_rounded,
                    size: 18,
                    color: ParentColors.royalBlue,
                  ),
              ],
            ),
          );
        });
      },
      child: Container(
        height: 38,
        padding: const EdgeInsets.symmetric(horizontal: 8),
        decoration: BoxDecoration(
          color: ParentColors.whiteCard,
          borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
          border: Border.all(color: ParentColors.border),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            _ChildAvatar(child: activeChild, size: 24),
            const SizedBox(width: 6),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 62),
              child: Text(
                firstName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                  color: ParentColors.deepNavy,
                ),
              ),
            ),
            const Icon(
              Icons.keyboard_arrow_down_rounded,
              size: 16,
              color: ParentColors.mutedText,
            ),
          ],
        ),
      ),
    );
  }
}

class _ChildAvatar extends StatelessWidget {
  const _ChildAvatar({required this.child, required this.size});

  final ParentChild child;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: child.accent.withValues(alpha: 0.14),
        shape: BoxShape.circle,
        border: Border.all(color: child.accent.withValues(alpha: 0.25)),
      ),
      child: Text(
        child.initial,
        style: TextStyle(
          fontSize: size * 0.44,
          fontWeight: FontWeight.w800,
          color: child.accent,
          height: 1,
        ),
      ),
    );
  }
}

class _NotificationBell extends StatelessWidget {
  const _NotificationBell({required this.unreadCount});

  final int unreadCount;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: ParentColors.whiteCard,
      shape: const CircleBorder(side: BorderSide(color: ParentColors.border)),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () {
          if (Get.currentRoute == AppRoutes.parentNotifications) return;
          Get.toNamed(AppRoutes.parentNotifications);
        },
        child: SizedBox(
          width: 38,
          height: 38,
          child: Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.center,
            children: <Widget>[
              const Icon(
                Icons.notifications_none_rounded,
                size: 20,
                color: ParentColors.deepNavy,
              ),
              if (unreadCount > 0)
                Positioned(
                  top: 5,
                  right: 5,
                  child: Container(
                    constraints: const BoxConstraints(minWidth: 15),
                    height: 15,
                    padding: const EdgeInsets.symmetric(horizontal: 3.5),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: ParentColors.danger,
                      borderRadius: BorderRadius.circular(100),
                      border: Border.all(
                        color: ParentColors.whiteCard,
                        width: 1.5,
                      ),
                    ),
                    child: Text(
                      unreadCount > 9 ? '9+' : '$unreadCount',
                      style: const TextStyle(
                        fontSize: 8.5,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                        height: 1,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CircleIconButton extends StatelessWidget {
  const _CircleIconButton({
    required this.icon,
    required this.onTap,
    this.tooltip,
  });

  final IconData icon;
  final VoidCallback onTap;
  final String? tooltip;

  @override
  Widget build(BuildContext context) {
    final Widget button = Material(
      color: ParentColors.whiteCard,
      shape: const CircleBorder(side: BorderSide(color: ParentColors.border)),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: SizedBox(
          width: 38,
          height: 38,
          child: Icon(icon, size: 18, color: ParentColors.deepNavy),
        ),
      ),
    );

    if (tooltip == null) return button;
    return Tooltip(message: tooltip!, child: button);
  }
}
