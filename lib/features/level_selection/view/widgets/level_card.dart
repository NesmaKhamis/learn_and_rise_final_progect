import '../../../../core/imports/common_imports.dart';

class LevelCard extends StatefulWidget {
  final String title;
  final String subtitle;
  final String imagePath;
  final List<Color> gradientColors;
  final Color textColor;
  final bool isYellow;
  final VoidCallback? onTap;
  final bool isDisabled;

  const LevelCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.imagePath,
    required this.gradientColors,
    required this.textColor,
    this.isYellow = false,
    this.onTap,
    this.isDisabled = false,
  });

  @override
  State<LevelCard> createState() => _LevelCardState();
}

class _LevelCardState extends State<LevelCard> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    );

    _scaleAnimation = Tween<double>(begin: 1.0, end: 1.03).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );

    if (!widget.isDisabled) {
      _controller.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ScaleTransition(
      scale: widget.isDisabled ? const AlwaysStoppedAnimation(1.0) : _scaleAnimation,
      child: InkWell(
        onTap: widget.isDisabled ? null : widget.onTap,
        borderRadius: BorderRadius.circular(48.r),
        child: Opacity(
          opacity: widget.isDisabled ? 0.55 : 1.0,
          child: Container(
            width: double.infinity,
            height: 192.h,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(48.r),
              border: Border.all(color: AppColors.white, width: 2),
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: widget.gradientColors,
              ),
              boxShadow: [
                BoxShadow(
                  color: widget.gradientColors.last.withValues(alpha: 0.25),
                  blurRadius: 18.r,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Stack(
              children: [
                Row(
                  children: [
                    Expanded(
                      flex: 6,
                      child: Padding(
                        padding: const EdgeInsets.all(18.0),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            PrimaryText(
                              widget.title,
                              fontSize: 20.sp,
                              fontWeight: FontWeight.w900,
                              color: widget.textColor,
                              textAlign: TextAlign.start,
                              heightText: 1.1.h,
                            ),
                            AppSizes.h8,
                            PrimaryText(
                              widget.subtitle,
                              fontSize: 14.sp,
                              fontWeight: FontWeight.w700,
                              textAlign: TextAlign.start,
                              color: widget.isYellow
                                  ? AppColors.white
                                  : widget.textColor.withValues(alpha: 0.85),
                              heightText: 1.2.h,
                            ),
                          ],
                        ),
                      ),
                    ),
                    Expanded(
                      flex: 5,
                      child: Image.asset(
                        widget.imagePath,
                        fit: BoxFit.contain,
                      ),
                    ),
                  ],
                ),
                if (widget.isDisabled)
                  Positioned(
                    top: 14.h,
                    left: 16.w,
                    child: Container(
                      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 5.h),
                      decoration: BoxDecoration(
                        color: AppColors.gray2,
                        borderRadius: BorderRadius.circular(20.r),
                      ),
                      child: PrimaryText(
                        'قريباً',
                        fontSize: 13.sp,
                        fontWeight: FontWeight.w800,
                        color: AppColors.white,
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