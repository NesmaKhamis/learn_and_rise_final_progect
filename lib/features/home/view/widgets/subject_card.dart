import '../../../../core/imports/common_imports.dart';

class SubjectCard extends StatefulWidget {
  final String title;
  final String imagePath;
  final Color shadowColor;
  final VoidCallback onTap;
  final bool isDisabled;

  const SubjectCard(
      this.onTap, {
        super.key,
        required this.title,
        required this.imagePath,
        required this.shadowColor,
        this.isDisabled = false,
      });

  @override
  State<SubjectCard> createState() => _SubjectCardState();
}

class _SubjectCardState extends State<SubjectCard> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(duration: const Duration(milliseconds: 1500), vsync: this);
    _scaleAnimation = Tween<double>(begin: 1.0, end: 1.05).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
    if (!widget.isDisabled) _controller.repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: widget.isDisabled ? null : widget.onTap,
      borderRadius: BorderRadius.circular(38.r),
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(38.r),
          boxShadow: [
            BoxShadow(
              color: widget.shadowColor.withValues(alpha: 0.3),
              blurRadius: 18.r,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          children: [
            Expanded(
              flex: 3,
              child: Padding(
                padding: EdgeInsets.fromLTRB(17.w, 17.h, 17.w, 0),
                child: ScaleTransition(
                  scale: widget.isDisabled ? const AlwaysStoppedAnimation(1.0) : _scaleAnimation,
                  child: Image.asset(
                    widget.imagePath,
                    fit: BoxFit.contain,
                  ),
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.only(bottom: 15.h, top: 5.h),
              child: PrimaryText(
                widget.title,
                textAlign: TextAlign.center,
                fontSize: 22.sp,
                fontWeight: FontWeight.w600,
                color: AppColors.black,
              ),
            ),
          ],
        ),
      ),
    );
  }
}