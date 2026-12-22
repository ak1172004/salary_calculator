import 'package:flutter/material.dart';

class AppColors {
  // پالت هماهنگ با آیکون اختصاصی «مزد یار» — سرمه‌ای عمیق و طلایی گرم
  static const Color primary = Color(0xFFE5A93C); // طلایی گرم (دکمه مساوی آیکون)
  static const Color primaryDark = Color(0xFF0F2942); // سرمه‌ای شرکتی
  static const Color navy = Color(0xFF0C1F38);
  static const Color navyElevated = Color(0xFF152C49);
  static const Color secondary = Color(0xFF3B82A6); // آبی فولادی ملایم
  static const Color accent = Color(0xFFE5A93C);
  static const Color success = Color(0xFF16A34A); // سبز استاندارد فقط برای امروز/مثبت
  static const Color purple = Color(0xFF64748B); // خاکستری-آبی برای جمعه‌ها (بدون بنفش نئونی)
  static const Color danger = Color(0xFFD94646); // قرمز کنترل‌شده برای کسورات/تعطیلات

  // سطوح تاریک خنثی و حرفه‌ای
  static const Color darkBg = Color(0xFF0F141A);
  static const Color darkSurface = Color(0xFF151C24);
  static const Color darkCard = Color(0xFF1A232E);
  static const Color darkBorder = Color(0xFF283341);

  // سطوح روشن تمیز و مینیمال
  static const Color lightBg = Color(0xFFF4F6F8);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightCard = Color(0xFFFFFFFF);
  static const Color lightBorder = Color(0xFFE3E7ED);
}

class AppTheme {
  static ThemeData dark() => ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        fontFamily: 'Vazirmatn',
        colorScheme: const ColorScheme.dark(
          primary: AppColors.primary,
          onPrimary: AppColors.navy,
          secondary: AppColors.secondary,
          error: AppColors.danger,
          surface: AppColors.darkSurface,
        ),
        scaffoldBackgroundColor: AppColors.darkBg,
        appBarTheme: const AppBarTheme(
          backgroundColor: AppColors.darkBg,
          foregroundColor: Colors.white,
          elevation: 0,
          scrolledUnderElevation: 0,
        ),
        navigationBarTheme: NavigationBarThemeData(
          backgroundColor: AppColors.darkSurface,
          elevation: 0,
          height: 66,
          indicatorColor: AppColors.primary.withAlpha(38),
          labelTextStyle: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) {
              return const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.primary);
            }
            return const TextStyle(fontSize: 11, color: Color(0xFF94A3B8));
          }),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: AppColors.darkSurface,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: AppColors.darkBorder)),
          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: AppColors.darkBorder)),
          focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: AppColors.primary, width: 1.4)),
          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        ),
        dividerTheme: const DividerThemeData(color: AppColors.darkBorder, thickness: 1),
        snackBarTheme: SnackBarThemeData(
          behavior: SnackBarBehavior.floating,
          backgroundColor: AppColors.navyElevated,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );

  static ThemeData light() => ThemeData(
        useMaterial3: true,
        brightness: Brightness.light,
        fontFamily: 'Vazirmatn',
        colorScheme: const ColorScheme.light(
          primary: AppColors.primaryDark,
          onPrimary: Colors.white,
          secondary: AppColors.secondary,
          error: AppColors.danger,
          surface: AppColors.lightSurface,
        ),
        scaffoldBackgroundColor: AppColors.lightBg,
        appBarTheme: const AppBarTheme(
          backgroundColor: AppColors.lightBg,
          foregroundColor: AppColors.navy,
          elevation: 0,
          scrolledUnderElevation: 0,
        ),
        navigationBarTheme: NavigationBarThemeData(
          backgroundColor: Colors.white,
          elevation: 0,
          height: 66,
          indicatorColor: AppColors.primaryDark.withAlpha(22),
          labelTextStyle: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) {
              return const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.primaryDark);
            }
            return const TextStyle(fontSize: 11, color: Color(0xFF64748B));
          }),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: AppColors.lightBorder)),
          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: AppColors.lightBorder)),
          focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: AppColors.primaryDark, width: 1.4)),
          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        ),
        dividerTheme: const DividerThemeData(color: AppColors.lightBorder, thickness: 1),
        snackBarTheme: SnackBarThemeData(
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );
}
