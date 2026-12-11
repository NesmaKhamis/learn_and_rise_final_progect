import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_colors.dart';
import 'app_spacing.dart';

/// Unified theme configuration for Learn & Rise.
///
/// The app is Arabic-first (RTL), uses the Tajawal font family, rounded input
/// fields with filled backgrounds, and a soft cream surface for the child
/// experience.
class AppTheme {
  AppTheme._();

  // ---------------------------------------------------------------------------
  // Child theme (student experience)
  // ---------------------------------------------------------------------------
  static ThemeData get childTheme {
    final TextTheme textTheme = GoogleFonts.tajawalTextTheme().copyWith(
      displayLarge: TextStyle(
        fontSize: 30.sp,
        fontWeight: FontWeight.w800,
        color: ChildColors.textDark,
        height: 1.25,
      ),
      displayMedium: TextStyle(
        fontSize: 26.sp,
        fontWeight: FontWeight.w800,
        color: ChildColors.textDark,
        height: 1.25,
      ),
      headlineLarge: TextStyle(
        fontSize: 24.sp,
        fontWeight: FontWeight.w700,
        color: ChildColors.textDark,
        height: 1.3,
      ),
      headlineMedium: TextStyle(
        fontSize: 20.sp,
        fontWeight: FontWeight.w700,
        color: ChildColors.textDark,
        height: 1.3,
      ),
      titleLarge: TextStyle(
        fontSize: 18.sp,
        fontWeight: FontWeight.w700,
        color: ChildColors.textDark,
        height: 1.3,
      ),
      titleMedium: TextStyle(
        fontSize: 16.sp,
        fontWeight: FontWeight.w600,
        color: ChildColors.textDark,
        height: 1.35,
      ),
      bodyLarge: TextStyle(
        fontSize: 16.sp,
        fontWeight: FontWeight.w400,
        color: ChildColors.textDark,
        height: 1.5,
      ),
      bodyMedium: TextStyle(
        fontSize: 14.sp,
        fontWeight: FontWeight.w400,
        color: ChildColors.textMuted,
        height: 1.5,
      ),
      labelLarge: TextStyle(
        fontSize: 14.sp,
        fontWeight: FontWeight.w600,
        color: ChildColors.textDark,
      ),
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      fontFamily: GoogleFonts.tajawal().fontFamily,
      primaryColor: ChildColors.primaryOrange,
      scaffoldBackgroundColor: ChildColors.softCreamBg,
      canvasColor: ChildColors.softCreamBg,
      cardColor: ChildColors.cardWhite,
      dividerColor: ChildColors.divider,
      splashColor: ChildColors.primaryOrange.withValues(alpha: 0.08),
      highlightColor: ChildColors.primaryOrange.withValues(alpha: 0.04),
      textTheme: textTheme,
      colorScheme: ColorScheme.fromSeed(
        seedColor: ChildColors.primaryOrange,
        brightness: Brightness.light,
        primary: ChildColors.primaryOrange,
        secondary: ChildColors.skyBlue,
        tertiary: ChildColors.mintGreen,
        surface: ChildColors.softCreamBg,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: ChildColors.softCreamBg,
        foregroundColor: ChildColors.textDark,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        iconTheme: const IconThemeData(color: ChildColors.textDark, size: 22),
        titleTextStyle: GoogleFonts.tajawal(
          color: ChildColors.textDark,
          fontSize: 18.sp,
          fontWeight: FontWeight.w700,
        ),
      ),
      iconTheme: const IconThemeData(color: ChildColors.textDark),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: ChildColors.cardWhite,
        isDense: false,
        contentPadding: EdgeInsets.symmetric(
          horizontal: AppSpacing.elementSpacing,
          vertical: 16.h,
        ),
        hintStyle: GoogleFonts.tajawal(
          fontSize: 14.sp,
          color: ChildColors.textMuted,
        ),
        labelStyle: GoogleFonts.tajawal(
          fontSize: 14.sp,
          color: ChildColors.textMuted,
        ),
        floatingLabelStyle: GoogleFonts.tajawal(
          fontSize: 14.sp,
          color: ChildColors.primaryOrange,
          fontWeight: FontWeight.w600,
        ),
        prefixIconColor: ChildColors.textMuted,
        suffixIconColor: ChildColors.textMuted,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusMedium),
          borderSide: const BorderSide(color: ChildColors.divider, width: 1.2),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusMedium),
          borderSide: const BorderSide(color: ChildColors.divider, width: 1.2),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusMedium),
          borderSide: const BorderSide(
            color: ChildColors.primaryOrange,
            width: 1.8,
          ),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusMedium),
          borderSide: const BorderSide(color: ChildColors.coralRed, width: 1.4),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusMedium),
          borderSide: const BorderSide(color: ChildColors.coralRed, width: 1.8),
        ),
      ),
      cardTheme: CardThemeData(
        color: ChildColors.cardWhite,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusLarge),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: ChildColors.primaryOrange,
          foregroundColor: Colors.white,
          elevation: 0,
          minimumSize: const Size.fromHeight(54),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppSpacing.radiusMedium),
          ),
          textStyle: GoogleFonts.tajawal(
            fontSize: 16.sp,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: ChildColors.primaryOrange,
          textStyle: GoogleFonts.tajawal(
            fontSize: 14.sp,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: ChildColors.primaryOrange,
          side: const BorderSide(color: ChildColors.primaryOrange, width: 1.4),
          minimumSize: const Size.fromHeight(54),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppSpacing.radiusMedium),
          ),
          textStyle: GoogleFonts.tajawal(
            fontSize: 16.sp,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: ChildColors.primaryOrange,
        foregroundColor: Colors.white,
        elevation: 2,
      ),
      dividerTheme: const DividerThemeData(
        color: ChildColors.divider,
        thickness: 1,
        space: AppSpacing.cardSpacing,
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: ChildColors.textDark,
        contentTextStyle: GoogleFonts.tajawal(
          fontSize: 14.sp,
          color: Colors.white,
        ),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusMedium),
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Parent theme (dashboard)
  // ---------------------------------------------------------------------------
  static ThemeData get parentTheme {
    final TextTheme textTheme = GoogleFonts.tajawalTextTheme().apply(
      bodyColor: ParentColors.deepNavy,
      displayColor: ParentColors.deepNavy,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      fontFamily: GoogleFonts.tajawal().fontFamily,
      primaryColor: ParentColors.royalBlue,
      scaffoldBackgroundColor: ParentColors.coolGrayBg,
      canvasColor: ParentColors.coolGrayBg,
      cardColor: ParentColors.whiteCard,
      dividerColor: ParentColors.border,
      textTheme: textTheme,
      colorScheme: ColorScheme.fromSeed(
        seedColor: ParentColors.royalBlue,
        brightness: Brightness.light,
        primary: ParentColors.royalBlue,
        secondary: ParentColors.accentTeal,
        surface: ParentColors.coolGrayBg,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: ParentColors.coolGrayBg,
        foregroundColor: ParentColors.deepNavy,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        iconTheme: const IconThemeData(color: ParentColors.deepNavy),
        titleTextStyle: GoogleFonts.tajawal(
          color: ParentColors.deepNavy,
          fontSize: 18.sp,
          fontWeight: FontWeight.w700,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: ParentColors.whiteCard,
        contentPadding: EdgeInsets.symmetric(
          horizontal: AppSpacing.elementSpacing,
          vertical: 16.h,
        ),
        hintStyle: GoogleFonts.tajawal(
          fontSize: 14.sp,
          color: ParentColors.mutedText,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusMedium),
          borderSide: const BorderSide(color: ParentColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusMedium),
          borderSide: const BorderSide(color: ParentColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusMedium),
          borderSide: const BorderSide(
            color: ParentColors.royalBlue,
            width: 1.8,
          ),
        ),
      ),
      cardTheme: CardThemeData(
        color: ParentColors.whiteCard,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusLarge),
        ),
      ),
      dividerTheme: const DividerThemeData(
        color: ParentColors.border,
        thickness: 1,
        space: AppSpacing.cardSpacing,
      ),
    );
  }

  /// Backwards-compatible alias for the original app theme.
  static ThemeData get lightTheme => childTheme;
}
