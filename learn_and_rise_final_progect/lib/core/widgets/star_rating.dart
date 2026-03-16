import '../imports/common_imports.dart';

class StarRating extends StatelessWidget {
  final Color? color;
  final double smallStarSize;
  final double largeStarSize;
  final double bottomPadding;

  const StarRating({
    super.key,
    this.color,
    this.smallStarSize = 45,
    this.largeStarSize = 75,
    this.bottomPadding = 20,
  });

  @override
  Widget build(BuildContext context) {
    final Color effectiveColor = color ?? AppColors.orange;

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Icon(
          Icons.star_rounded,
          size: smallStarSize.r,
          color: effectiveColor,
        ),

        Padding(
          padding: EdgeInsets.only(bottom: bottomPadding.h),
          child: Icon(
            Icons.star_rounded,
            size: largeStarSize.r,
            color: effectiveColor,
          ),
        ),
        Icon(
          Icons.star_rounded,
          size: smallStarSize.r,
          color: effectiveColor,
        ),
      ],
    );
  }
}