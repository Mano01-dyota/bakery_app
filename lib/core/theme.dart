import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppColors {
  // Premium SaaS Aesthetic
  static const Color primaryAccent = Color(0xFFC5A059); // Champagne Gold
  static const Color deepCharcoal = Color(0xFF141414); // Dark Mode Background
  static const Color surfaceDark = Color(0xFF1A1A1A);  // Dark Mode Cards
  static const Color surfaceLight = Color(0xFFFFFFFF); // Light Mode Cards
  static const Color backgroundLight = Color(0xFFF9F9FA); // Light Mode Background

  // Semantic
  static const Color textDark = Color(0xFF121212); // Text in light mode
  static const Color textLight = Color(0xFFF0F0F0); // Text in dark mode
  static const Color textMutedDark = Color(0xFF6B6B6B);
  static const Color textMutedLight = Color(0xFFA0A0A0);

  // Soft accents
  static const Color errorRed = Color(0xFFD32F2F);
  static const Color successGreen = Color(0xFF388E3C);
}

class AppGradients {
  static const LinearGradient premiumGold = LinearGradient(
    colors: [Color(0xFFE8C881), Color(0xFFC5A059)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  
  static const LinearGradient glassGradient = LinearGradient(
    colors: [
      Color(0x66FFFFFF),
      Color(0x1AFFFFFF),
    ],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}

class AppSpacing {
  static const double xs = 4.0;
  static const double sm = 8.0;
  static const double md = 16.0;
  static const double lg = 24.0;
  static const double xl = 32.0;
  static const double xxl = 48.0;
}

class AppAnimations {
  static const Duration quick = Duration(milliseconds: 200);
  static const Duration normal = Duration(milliseconds: 400);
  static const Duration slow = Duration(milliseconds: 800);
  static const Curve defaultCurve = Curves.easeOutQuart;
}

class AppShadows {
  static List<BoxShadow> get premiumLight => [
    BoxShadow(
      color: Colors.black.withValues(alpha: 0.04),
      blurRadius: 24,
      spreadRadius: 0,
      offset: const Offset(0, 8),
    ),
  ];
  
  static List<BoxShadow> get premiumDark => [
    BoxShadow(
      color: Colors.black.withValues(alpha: 0.5),
      blurRadius: 32,
      spreadRadius: 4,
      offset: const Offset(0, 12),
    ),
  ];
}

class AppIllustrations {
  static const String dashboard = 'assets/images/hero_dashboard.png';
  static const String inventory = 'assets/images/hero_inventory.png';
  static const String recipe = 'assets/images/hero_recipes.png';
  static const String pricing = 'assets/images/hero_pricing.png';
  static const String sales = 'assets/images/hero_sales.png';
  static const String settings = 'assets/images/hero_settings.png';
  static const String emptyPantry = 'assets/images/empty_pantry.png';
  
  static const String catFlour = 'assets/images/cat_flour.png';
  static const String catSugar = 'assets/images/cat_sugar.png';
  static const String catChocolate = 'assets/images/cat_chocolate.png';
  static const String catDairy = 'assets/images/cat_dairy.png';
  static const String catNuts = 'assets/images/cat_nuts.png';
  static const String catPackaging = 'assets/images/cat_packaging.png';
}

class AppTheme {
  // Use Outfit for a modern, sleek geometry.
  static TextTheme _buildTextTheme(Color textColor, Color mutedColor, {bool isDark = false}) {
    final baseTextTheme = isDark ? ThemeData.dark().textTheme : ThemeData.light().textTheme;
    return GoogleFonts.outfitTextTheme(baseTextTheme).copyWith(
      headlineLarge: GoogleFonts.outfit(
        fontSize: 34,
        fontWeight: FontWeight.w700,
        color: textColor,
        letterSpacing: -1.2,
      ),
      headlineMedium: GoogleFonts.outfit(
        fontSize: 24,
        fontWeight: FontWeight.w600,
        color: textColor,
        letterSpacing: -0.5,
      ),
      titleLarge: GoogleFonts.outfit(
        fontSize: 18,
        fontWeight: FontWeight.w600,
        color: textColor,
      ),
      bodyLarge: GoogleFonts.outfit(
        fontSize: 16,
        fontWeight: FontWeight.w400,
        color: textColor,
      ),
      bodyMedium: GoogleFonts.outfit(
        fontSize: 14,
        fontWeight: FontWeight.w400,
        color: mutedColor,
      ),
      labelSmall: GoogleFonts.outfit(
        fontSize: 12,
        fontWeight: FontWeight.w500,
        color: mutedColor,
        letterSpacing: 0.5,
      ),
    );
  }

  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: Colors.transparent, 
      brightness: Brightness.light,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.primaryAccent,
        brightness: Brightness.light,
        primary: AppColors.primaryAccent,
        secondary: AppColors.deepCharcoal,
        surface: AppColors.surfaceLight,
        background: AppColors.backgroundLight,
        onPrimary: Colors.white,
      ),
      textTheme: _buildTextTheme(AppColors.textDark, AppColors.textMutedDark, isDark: false),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
        iconTheme: const IconThemeData(color: AppColors.textDark),
        titleTextStyle: GoogleFonts.outfit(
          fontSize: 24,
          fontWeight: FontWeight.w600,
          color: AppColors.textDark,
          letterSpacing: -0.5,
        ),
      ),
      cardTheme: CardThemeData(
        color: AppColors.surfaceLight.withValues(alpha: 0.8),
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
        ),
        margin: EdgeInsets.zero,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white.withValues(alpha: 0.9),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: Colors.black26, width: 1.5),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: Colors.black26, width: 1.5),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppColors.primaryAccent, width: 2),
        ),
      ),
    );
  }

  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: Colors.transparent,
      brightness: Brightness.dark,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.primaryAccent,
        brightness: Brightness.dark,
        primary: AppColors.primaryAccent,
        secondary: Colors.white,
        surface: AppColors.surfaceDark.withValues(alpha: 0.8),
        background: AppColors.deepCharcoal,
        onPrimary: Colors.white,
      ),
      textTheme: _buildTextTheme(AppColors.textLight, AppColors.textMutedLight, isDark: true),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
        iconTheme: const IconThemeData(color: Colors.white),
        titleTextStyle: GoogleFonts.outfit(
          fontSize: 24,
          fontWeight: FontWeight.w600,
          color: Colors.white,
          letterSpacing: -0.5,
        ),
      ),
      cardTheme: CardThemeData(
        color: AppColors.surfaceDark.withValues(alpha: 0.6),
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
        ),
        margin: EdgeInsets.zero,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: const Color(0xFF1A1A1A).withValues(alpha: 0.7),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: Colors.white30, width: 1.5),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: Colors.white30, width: 1.5),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppColors.primaryAccent, width: 2),
        ),
      ),
    );
  }

  // True frosted glass appearance relying on a global blurred background
  static BoxDecoration glassDecoration(BuildContext context, {double radius = 24}) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return BoxDecoration(
      color: isDark 
          ? const Color(0xFF141414).withValues(alpha: 0.6)
          : Colors.white.withValues(alpha: 0.85),
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(
        color: isDark 
            ? Colors.white.withValues(alpha: 0.08)
            : Colors.white.withValues(alpha: 0.6), 
        width: 1
      ),
      boxShadow: isDark ? AppShadows.premiumDark : AppShadows.premiumLight,
    );
  }

  static InputDecoration inputDecoration(BuildContext context, String label, {IconData? icon}) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return InputDecoration(
      labelText: label,
      prefixIcon: icon != null ? Icon(icon, color: isDark ? Colors.white54 : Colors.black54) : null,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      filled: true,
      fillColor: isDark ? const Color(0xFF1A1A1A).withValues(alpha: 0.7) : Colors.white.withValues(alpha: 0.9),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: isDark ? Colors.white30 : Colors.black26),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: isDark ? Colors.white30 : Colors.black26),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: AppColors.primaryAccent, width: 2),
      ),
    );
  }

  static ButtonStyle primaryButtonStyle(BuildContext context, {double padding = 16.0}) {
    return AppButtonStyles.primary(padding: padding);
  }

  static InputDecoration compactInputDecoration(BuildContext context, String label) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return InputDecoration(
      labelText: label,
      isDense: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      filled: true,
      fillColor: isDark ? const Color(0xFF1A1A1A).withValues(alpha: 0.7) : Colors.white.withValues(alpha: 0.9),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: isDark ? Colors.white30 : Colors.black26),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: isDark ? Colors.white30 : Colors.black26),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.primaryAccent, width: 2),
      ),
    );
  }
}

class AppIcons {
  static const double nav = 28.0;
  static const double action = 24.0;
  static const double status = 32.0;
  static const double small = 20.0;
}

class AppButtonStyles {
  static ButtonStyle primary({double padding = 16.0}) {
    return ElevatedButton.styleFrom(
      backgroundColor: AppColors.primaryAccent,
      foregroundColor: Colors.white,
      textStyle: GoogleFonts.outfit(fontSize: 16, fontWeight: FontWeight.bold),
      padding: EdgeInsets.symmetric(horizontal: padding * 2, vertical: padding),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 0,
      shadowColor: AppColors.primaryAccent.withValues(alpha: 0.3),
      minimumSize: const Size(48, 48),
    );
  }
}
