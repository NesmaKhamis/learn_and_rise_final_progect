import 'dart:math';
import '../imports/common_imports.dart';

class StarRating extends StatefulWidget {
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
  State<StarRating> createState() => _StarRatingState();
}

class _StarRatingState extends State<StarRating> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );

    // أنيميشن التكبير من 0 إلى الحجم الكامل مع "نطة" خفيفة (Elastic)
    _scaleAnimation = CurvedAnimation(
      parent: _controller,
      curve: Curves.elasticOut,
    );

    _controller.forward(); // تشغيل الحركة فوراً
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final Color effectiveColor = widget.color ?? AppColors.orange;

    return ScaleTransition(
      scale: _scaleAnimation,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          // النجمة الأولى (صغيرة)
          Icon(
            Icons.star_rounded,
            size: widget.smallStarSize.r,
            color: effectiveColor,
          ),

          // النجمة الوسطى (كبيرة ومعها بادينج)
          Padding(
            padding: EdgeInsets.only(bottom: widget.bottomPadding.h),
            child: Icon(
              Icons.star_rounded,
              size: widget.largeStarSize.r,
              color: effectiveColor,
            ),
          ),

          // النجمة الثالثة (صغيرة)
          Icon(
            Icons.star_rounded,
            size: widget.smallStarSize.r,
            color: effectiveColor,
          ),
        ],
      ),
    );
  }
}