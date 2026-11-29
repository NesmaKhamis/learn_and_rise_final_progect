import 'package:google_fonts/google_fonts.dart';
import '/core/imports/common_imports.dart';

class AppTheme {
  static const Color primaryColor = AppColors.ghostWhite;
  static const Color white = Colors.white;

  static ThemeData get lightTheme {
    return ThemeData(
      primaryColor: primaryColor,
      scaffoldBackgroundColor: white,
      useMaterial3: true,

      // 1. اعتماد خط Tajawal كخط أساسي للتطبيق
      fontFamily: GoogleFonts.tajawal().fontFamily,

      // 2. تخصيص نصوص التطبيق بالكامل
      textTheme: GoogleFonts.tajawalTextTheme().copyWith(
        displayLarge: TextStyle(
          fontSize: 24.sp,
          fontWeight: FontWeight.bold,
          color: Colors.black,
        ),
        bodyLarge: TextStyle(
          fontSize: 16.sp, // خط Tajawal يحتاج حجم أكبر قليلاً ليظهر بوضوح
          color: Colors.black,
        ),
        titleMedium: TextStyle(
          fontSize: 16.sp,
          color: Colors.black,
          fontWeight: FontWeight.w600,
        ),
      ),

      appBarTheme: AppBarTheme(
        backgroundColor: primaryColor,
        elevation: 0,
        centerTitle: false,
        iconTheme: const IconThemeData(color: Colors.black),
        titleTextStyle: GoogleFonts.tajawal(
          color: Colors.black,
          fontSize: 18.sp,
          fontWeight: FontWeight.w700,
        ),
      ),

      // 3. تحسين شكل خانات الإدخال لضمان وضوح الكتابة بالعربي
      inputDecorationTheme: InputDecorationTheme(
        contentPadding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
        hintStyle: GoogleFonts.tajawal(fontSize: 14.sp, color: Colors.grey),
        labelStyle: GoogleFonts.tajawal(fontSize: 14.sp),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15.r),
          borderSide: const BorderSide(color: Color(0xFFE0E0E0)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15.r),
          borderSide: BorderSide(color: AppColors.orange2, width: 2),
        ),
      ),
    );
  }
}