import 'package:flutter/services.dart';
import '../../../core/imports/common_imports.dart';
import '../../../core/routing/app_routes.dart';
import '../../../data/services/app_progress_service.dart';

class UserSelectionScreen extends StatefulWidget {
  const UserSelectionScreen({super.key});

  @override
  State<UserSelectionScreen> createState() => _UserSelectionScreenState();
}

class _UserSelectionScreenState extends State<UserSelectionScreen> with TickerProviderStateMixin {
  late AnimationController _cardsController;
  late Animation<double> _floatingAnimation;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _cardsController = AnimationController(
      duration: const Duration(seconds: 3),
      vsync: this,
    )..repeat(reverse: true);

    _floatingAnimation = Tween<double>(begin: 0.0, end: 10.0).animate(
      CurvedAnimation(parent: _cardsController, curve: Curves.easeInOut),
    );

    _scaleAnimation = Tween<double>(begin: 1.0, end: 1.02).animate(
      CurvedAnimation(parent: _cardsController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _cardsController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final Size size = MediaQuery.of(context).size;
    return Scaffold(
      backgroundColor: AppColors.screenBackground,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Directionality(
            textDirection: TextDirection.rtl,
            child: Column(
              children: [
                Center(
                  child: Image.asset(
                    AppImagesConstants.headerCharacters,
                    height: size.height * 0.32,
                    fit: BoxFit.contain,
                  ),
                ),
                AppSizes.h20,
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 20.w),
                  child: PrimaryText(
                    'مرحباً بك! من سيستخدم التطبيق اليوم؟',
                    textAlign: TextAlign.center,
                    fontSize: 15.sp,
                    fontWeight: FontWeight.w800,
                    color: AppColors.gray,
                    heightText: 1.3.h,
                  ),
                ),
                AppSizes.h30,

                AnimatedBuilder(
                  animation: _cardsController,
                  builder: (context, child) {
                    return Transform.translate(
                      offset: Offset(0, _floatingAnimation.value),
                      child: ScaleTransition(scale: _scaleAnimation, child: child),
                    );
                  },
                  child: UserCard(
                    title: 'طالب/ة',
                    subtitle: 'أريد استكشاف الدروس والتحديات والتعلم أكثر',
                    iconAsset: AppImagesConstants.studentIcon,
                    arrowColor: AppColors.orange,
                    borderColor: AppColors.orange,
                    onTap: () {
                      HapticFeedback.mediumImpact();
                      // التعديل: نستخدم push العادي هنا
                      Navigator.pushNamed(context, AppRoutes.studentLogin);
                    },
                  ),
                ),
                AppSizes.h30,

                AnimatedBuilder(
                  animation: _cardsController,
                  builder: (context, child) {
                    return Transform.translate(
                      offset: Offset(0, _floatingAnimation.value * -1),
                      child: ScaleTransition(scale: _scaleAnimation, child: child),
                    );
                  },
                  child: UserCard(
                    title: 'ولي أمر',
                    subtitle: 'أريد متابعة البيانات وادارة المواد والدروس',
                    iconAsset: AppImagesConstants.parentIcon,
                    arrowColor: AppColors.yellow,
                    borderColor: AppColors.yellow,
                    onTap: () {
                      HapticFeedback.lightImpact();
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: PrimaryText(
                            'هذه الميزة ستتوفر في التحديث القادم، انتظرونا!',
                            fontSize: 16.sp, color: Colors.black, fontWeight: FontWeight.w600,
                          ),
                          backgroundColor: AppColors.yellow,
                          behavior: SnackBarBehavior.floating,
                          margin: EdgeInsets.all(20.w),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15.r)),
                        ),
                      );
                    },
                  ),
                ),

                SizedBox(height: 40.h),

                GestureDetector(
                  onTap: () async {
                    HapticFeedback.selectionClick();
                    await AppProgressService.instance.initialize();
                    if (context.mounted) {
                      Navigator.pushReplacementNamed(context, AppRoutes.levelSelection);
                    }
                  },
                  child: Padding(
                    padding: EdgeInsets.only(bottom: 24.h),
                    child: _WigglingText(),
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

class _WigglingText extends StatefulWidget {
  @override
  State<_WigglingText> createState() => _WigglingTextState();
}

class _WigglingTextState extends State<_WigglingText> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(duration: const Duration(milliseconds: 500), vsync: this)..repeat(reverse: true);
    _animation = Tween<double>(begin: -0.02, end: 0.02).animate(_controller);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RotationTransition(
      turns: _animation,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          PrimaryText('الدخول كضيف', fontSize: 14.sp, fontWeight: FontWeight.w700, color: AppColors.gray2),
          SizedBox(width: 4.w),
          Icon(Icons.arrow_back_ios_rounded, size: 14.sp, color: AppColors.gray2),
        ],
      ),
    );
  }
}