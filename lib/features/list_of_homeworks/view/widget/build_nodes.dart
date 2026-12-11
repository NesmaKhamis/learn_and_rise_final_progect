import 'package:learn_and_rise_final_progect/features/list_of_homeworks/view/widget/path_node.dart';

import '../../../../core/imports/common_imports.dart';

Widget buildNodes() {
  return LayoutBuilder(
    builder: (context, constraints) {
      final double w = constraints.maxWidth;
      final double h = constraints.maxHeight;

      return Stack(
        children: [
          Positioned(
            bottom: h * 0.04,
            left: w * 0.52,
            child: PathNode(
              label: '1',
              color: AppColors.green5,
              ringColor: AppColors.green6,
              isActive: true,
            ),
          ),
          Positioned(
            bottom: h * 0.23,
            left: w * 0.35,
            child: PathNode(
              label: '2',
              color: AppColors.orange5.withValues(alpha: 0.9),
            ),
          ),
          Positioned(
            bottom: h * 0.43,
            left: w * 0.68,
            child: PathNode(
              label: '3',
              color: AppColors.orange5.withValues(alpha: 0.9),
            ),
          ),

          Positioned(
            top: h * 0.28,
            left: w * 0.22,
            child: PathNode(isLocked: true, color: AppColors.gray7),
          ),
          Positioned(
            top: h * 0.08,
            left: w * 0.32,
            child: const PathNode(isLocked: true, color: AppColors.gray7),
          ),
        ],
      );
    },
  );
}
