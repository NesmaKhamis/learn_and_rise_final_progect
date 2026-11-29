import 'package:learn_and_rise_final_progect/core/imports/common_imports.dart';
import 'package:learn_and_rise_final_progect/core/routing/app_routes.dart';
import 'package:learn_and_rise_final_progect/data/services/app_progress_service.dart';
import 'package:learn_and_rise_final_progect/data/services/auth_service.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  final AuthService _authService = AuthService();

  @override
  void initState() {
    super.initState();
    _startAppFlow();
  }

  Future<void> _startAppFlow() async {
    // 10 ثوانٍ مدة طويلة جداً على السبلاش (يفضل 3 ثوانٍ)، لكن تركتها حسب كودك
    await Future.delayed(const Duration(seconds: 10));

    if (!mounted) return;

    // طالما تريدين تجربة تسجيل دخول كاملة وجديدة، نتوجه دائماً لـ User Selection
    Navigator.of(context).pushReplacementNamed(AppRoutes.userSelection);
  }

  Future<void> _navigateToHome() async {
    await AppProgressService.instance.initialize();
    if (mounted) {
      Navigator.of(context).pushReplacementNamed(AppRoutes.levelSelection);
    }
  }

  Future<void> _navigateToUserSelection() async {
    if (mounted) {
      Navigator.of(context).pushReplacementNamed(AppRoutes.userSelection);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          image: DecorationImage(
            image: AssetImage(AppImagesConstants.splashImg),
            fit: BoxFit.cover,
          ),
        ),
      ),
    );
  }
}