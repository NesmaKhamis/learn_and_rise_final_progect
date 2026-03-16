import 'package:device_preview/device_preview.dart';
import 'core/imports/common_imports.dart';
import 'core/theme/app_theme.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter/foundation.dart';

void main() {
  runApp(
    DevicePreview(
      enabled: !kReleaseMode,
      builder: (context) => const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      designSize: const Size(390, 844),
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (context, child) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'Mathematics App',
          theme: AppTheme.lightTheme,
          locale: const Locale('ar', 'EG'),
          localizationsDelegates: [
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: const [
            Locale('ar', 'EG'),
          ],
          builder: (context, child) {
            child = DevicePreview.appBuilder(context, child);
            return Directionality(
              textDirection: TextDirection.rtl,
              child: child,
            );
          },

          home: const SplashScreen(),
        );
      },
    );
  }
}