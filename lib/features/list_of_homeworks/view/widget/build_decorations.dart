import '../../../../core/imports/common_imports.dart';
import '../../../../core/theme/app_colors.dart';

/// Background decorations for the homework path.
///
/// Decorations sit in the vertical gaps between stages, alternating sides, so
/// they follow the winding route without colliding with the stage labels.
Widget buildDecorations({
  required double width,
  required List<Offset> nodeCenters,
}) {
  if (nodeCenters.length < 2) {
    return const SizedBox.shrink();
  }

  const List<IconData> icons = <IconData>[
    Icons.cloud_rounded,
    Icons.star_rounded,
    Icons.auto_awesome_rounded,
    Icons.spa_rounded,
    Icons.edit_rounded,
    Icons.lightbulb_rounded,
  ];

  const List<Color> colors = <Color>[
    ChildColors.skyBlue,
    ChildColors.sunnyYellow,
    ChildColors.bubblegumPink,
    ChildColors.mintGreen,
    ChildColors.grapePurple,
    ChildColors.primaryOrange,
  ];

  return Stack(
    clipBehavior: Clip.none,
    children: <Widget>[
      for (int i = 0; i < nodeCenters.length - 1; i++)
        Positioned(
          top: ((nodeCenters[i].dy + nodeCenters[i + 1].dy) / 2 - 14)
              .clamp(0.0, double.infinity)
              .toDouble(),
          left: i.isEven ? width * 0.07 : width * 0.78,
          child: Transform.rotate(
            angle: i.isEven ? -0.12 : 0.14,
            child: Icon(
              icons[i % icons.length],
              size: 26 + (i % 3) * 5,
              color: colors[i % colors.length].withValues(alpha: 0.30),
            ),
          ),
        ),
      for (int i = 0; i < nodeCenters.length - 1; i++) ...[
        Positioned(
          top: ((nodeCenters[i].dy + nodeCenters[i + 1].dy) / 2 + 20)
              .clamp(0.0, double.infinity)
              .toDouble(),
          left: i.isEven ? width * 0.34 : width * 0.54,
          child: Icon(
            Icons.circle,
            size: 6,
            color: ChildColors.primaryOrange.withValues(alpha: 0.22),
          ),
        ),
        Positioned(
          top: ((nodeCenters[i].dy + nodeCenters[i + 1].dy) / 2 - 34)
              .clamp(0.0, double.infinity)
              .toDouble(),
          left: i.isEven ? width * 0.44 : width * 0.40,
          child: Icon(
            Icons.circle,
            size: 5,
            color: ChildColors.skyBlue.withValues(alpha: 0.25),
          ),
        ),
      ],
    ],
  );
}
