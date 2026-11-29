import '../../../core/imports/common_imports.dart';
import '../../../core/routing/app_routes.dart';
import '../../../data/models/app_user.dart';
import '../../../data/services/app_progress_service.dart';
import '../../../data/services/auth_service.dart';
import '../../../data/services/firestore_service.dart';
import 'package:firebase_auth/firebase_auth.dart';

class StudentLoginScreen extends StatefulWidget {
  const StudentLoginScreen({super.key});

  @override
  State<StudentLoginScreen> createState() => _StudentLoginScreenState();
}

class _StudentLoginScreenState extends State<StudentLoginScreen> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final AuthService _authService = AuthService();
  final FirestoreService _firestoreService = FirestoreService();
  bool _isLoading = false;
  String? _errorText;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final Size size = MediaQuery.of(context).size;
    return Scaffold(
      backgroundColor: AppColors.bgColor,
      body: Stack(
        children: [
          Align(
            alignment: Alignment.bottomCenter,
            child: Container(
              width: double.infinity,
              height: size.height * 0.78,
              decoration: BoxDecoration(
                color: AppColors.archColor,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(500.r),
                  topRight: Radius.circular(500.r),
                ),
              ),
            ),
          ),

          SafeArea(
            child: Directionality(
              textDirection: TextDirection.rtl,
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                child: Column(
                  children: [
                    AppSizes.h10,
                    Center(
                      child: Image.asset(
                        AppImagesConstants.studentsGroup,
                        height: size.height * 0.35,
                        fit: BoxFit.contain,
                      ),
                    ),
                    AppSizes.h20,
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 40),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          PrimaryText(
                            'البريد الإلكتروني',
                            fontSize: 20.sp,
                            fontWeight: FontWeight.w800,
                            color: AppColors.black,
                            heightText: 1.2.h,
                          ),
                          AppSizes.h10,
                          CustomTextField(
                            hint: 'example@email.com',
                            controller: _emailController,
                            keyboardType: TextInputType.emailAddress,
                          ),
                          AppSizes.h20,
                          PrimaryText(
                            'كلمة المرور',
                            fontSize: 20.sp,
                            fontWeight: FontWeight.w800,
                            color: AppColors.black,
                            heightText: 1.2.h,
                          ),
                          AppSizes.h10,
                          CustomTextField(
                            hint: '******',
                            controller: _passwordController,
                            obscureText: true,
                          ),
                          if (_errorText != null) ...[
                            AppSizes.h10,
                            PrimaryText(
                              _errorText!,
                              fontSize: 14.sp,
                              fontWeight: FontWeight.w700,
                              color: AppColors.bink,
                            ),
                          ],
                          AppSizes.h60,
                          Center(
                            child: LetGoButton(
                              isLoading: _isLoading,
                              onTap: _isLoading ? null : _signIn,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          Positioned(
            top: 40.h,
            left: 20.w,
            child: InkWell(
              onTap: () {
                // يرجع للخلف مباشرة لشاشة الـ User Selection
                Navigator.pop(context);
              },
              child: Container(
                width: 45.w,
                height: 45.w,
                decoration: BoxDecoration(
                  color: AppColors.white.withValues(alpha:0.9),
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha:0.1),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Center(
                  child: Transform.flip(
                    flipX: true,
                    child: Icon(
                      Icons.arrow_back_ios_rounded,
                      color: AppColors.gray,
                      size: 20.sp,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _signIn() async {
    setState(() { _isLoading = true; _errorText = null; });
    try {
      final email = _emailController.text.trim();
      final password = _passwordController.text.trim();
      final credential = await _authService.signInWithEmailAndPassword(email: email, password: password);

      final user = credential.user;
      if (user != null) {
        final existingUser = await _firestoreService.getUser(user.uid);
        await _firestoreService.saveUser(AppUser(
          id: user.uid,
          displayName: existingUser?.displayName ?? user.displayName ?? email,
          email: existingUser?.email ?? user.email ?? email,
          role: 'student',
          selectedLevel: existingUser?.selectedLevel ?? 'grade_1',
          points: existingUser?.points ?? 0,
          stars: existingUser?.stars ?? 0,
          badges: existingUser?.badges ?? 0,
          avatarUrl: existingUser?.avatarUrl ?? user.photoURL,
          createdAt: existingUser?.createdAt ?? DateTime.now(),
          updatedAt: DateTime.now(),
        ));
      }
      await AppProgressService.instance.initialize();

      if (mounted) {
        // الحل السحري: بنحذف كل الشاشات القديمة (السبلاش واختيار اليوزر واللوجن)
        // وبنفتح شاشة الأفاتار كأنها الشاشة الأولى والوحيدة في التطبيق حالياً
        Navigator.pushNamedAndRemoveUntil(
          context,
          AppRoutes.avatarSelection,
              (route) => false, // false تعني احذف كل شيء قبلي في الـ Stack
        );
      }
    } catch (_) {
      setState(() { _errorText = 'تعذر تسجيل الدخول. تحقق من البيانات.'; });
    } finally {
      if (mounted) setState(() { _isLoading = false; });
    }
  }
}

class LetGoButton extends StatefulWidget {
  const LetGoButton({super.key, required this.onTap, required this.isLoading});
  final VoidCallback? onTap;
  final bool isLoading;

  @override
  State<LetGoButton> createState() => _LetGoButtonState();
}

class _LetGoButtonState extends State<LetGoButton> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(duration: const Duration(milliseconds: 1000), vsync: this)..repeat(reverse: true);
    _scaleAnimation = Tween<double>(begin: 1.0, end: 1.06).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));
  }

  @override
  void dispose() { _controller.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return ScaleTransition(
      scale: _scaleAnimation,
      child: InkWell(
        onTap: widget.onTap,
        child: SizedBox(
          width: double.infinity,
          child: Stack(
            alignment: Alignment.bottomCenter,
            clipBehavior: Clip.none,
            children: [
              Container(
                width: 231.w,
                height: 55.h,
                margin: EdgeInsets.only(bottom: 5.h),
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(30.r),
                  boxShadow: [BoxShadow(color: Colors.black.withValues(alpha:0.15), blurRadius: 10, offset: const Offset(0, 4))],
                ),
                child: Center(
                  child: widget.isLoading
                      ? SizedBox(width: 24.w, height: 24.w, child: const CircularProgressIndicator(strokeWidth: 2))
                      : PrimaryText('هيا بنا!', fontSize: 24.sp, fontWeight: FontWeight.w900, color: AppColors.black),
                ),
              ),
              Positioned(
                right: 205.w,
                bottom: 15.h,
                child: Image.asset(AppImagesConstants.happyKidsIcon, height: 85.h, fit: BoxFit.contain),
              ),
            ],
          ),
        ),
      ),
    );
  }
}