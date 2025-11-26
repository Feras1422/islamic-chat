import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../design_system/design_system.dart';

class AppTheme {
  // Use design system colors
  static const Color primaryColor = DesignSystem.primaryDarkGreen;
  static const Color accentColor = DesignSystem.primaryMediumGreen;
  static const Color surfaceColor = DesignSystem.neutralWarmWhite;
  static const Color textColor = DesignSystem.textPrimary;
  
  // Islamic colors for backwards compatibility
  static const Color islamicGreen = DesignSystem.primaryDarkGreen;
  static const Color islamicGold = DesignSystem.islamicGold;
  static const Color islamicBeige = DesignSystem.neutralBeige;
  static const Color islamicBeigeLight = DesignSystem.neutralBeigeLight;
  static const Color darkCard = Color(0xFF2C2C2C);
  
  // Gradients
  static const List<Color> greenGradient = DesignSystem.gradientGreen;
  static const List<Color> goldGradient = DesignSystem.gradientGold;
  static const List<Color> lightGradient = [Color(0xFFF5E6CA), Color(0xFFEBD9BC)];
  static const List<Color> darkGradient = [Color(0xFF2C2C2C), Color(0xFF1F1F1F)];
  
  // Light Theme
  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      
      // Color Scheme - Using new warm beige palette
      colorScheme: const ColorScheme.light(
        primary: DesignSystem.primaryDarkGreen,
        secondary: DesignSystem.primaryMediumGreen,
        tertiary: DesignSystem.primaryAccentGreen,
        surface: DesignSystem.neutralWarmWhite,
        background: DesignSystem.primaryBackground, // #F5E6CA
        error: Color(0xFFC85A54),
        onPrimary: DesignSystem.textOnPrimary,
        onSecondary: DesignSystem.textPrimary,
        onTertiary: DesignSystem.textPrimary,
        onSurface: DesignSystem.textPrimary,
        onBackground: DesignSystem.textPrimary,
        onError: Colors.white,
      ),
      
      // Scaffold - Using primary background color
      scaffoldBackgroundColor: DesignSystem.primaryBackground,
      
      // App Bar Theme
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        foregroundColor: DesignSystem.textPrimary,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: GoogleFonts.notoSansArabic(
          fontSize: 24,
          fontWeight: FontWeight.w600,
          color: DesignSystem.textPrimary,
        ),
      ),
      
      // Card Theme
      cardTheme: ThemeData.light().cardTheme.copyWith(
        color: DesignSystem.neutralWarmWhite,
        elevation: 0,
        shadowColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(DesignSystem.radius2XL),
        ),
        margin: EdgeInsets.only(bottom: DesignSystem.cardMarginBottom),
      ),
      
      // Elevated Button Theme
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: DesignSystem.primaryDarkGreen,
          foregroundColor: DesignSystem.neutralWarmWhite,
          elevation: 0,
          shadowColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(DesignSystem.radiusXL),
          ),
          padding: const EdgeInsets.symmetric(
            horizontal: DesignSystem.buttonPaddingH,
            vertical: DesignSystem.buttonPaddingV,
          ),
          textStyle: GoogleFonts.notoSansArabic(
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      
      // Text Button Theme
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: DesignSystem.primaryDarkGreen,
          textStyle: GoogleFonts.notoSansArabic(
            fontSize: 15,
            fontWeight: FontWeight.w500,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(DesignSystem.radiusMD),
          ),
        ),
      ),
      
      // Input Decoration Theme
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: DesignSystem.neutralWarmWhite,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(DesignSystem.radiusLG),
          borderSide: const BorderSide(
            color: DesignSystem.functionalDivider,
            width: 1.5,
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(DesignSystem.radiusLG),
          borderSide: const BorderSide(
            color: DesignSystem.functionalDivider,
            width: 1.5,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(DesignSystem.radiusLG),
          borderSide: const BorderSide(
            color: DesignSystem.primaryMediumGreen,
            width: 1.5,
          ),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(DesignSystem.radiusLG),
          borderSide: const BorderSide(
            color: Color(0xFFC85A54),
            width: 1.5,
          ),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: DesignSystem.inputPaddingH,
          vertical: DesignSystem.inputPaddingV,
        ),
        hintStyle: GoogleFonts.notoSansArabic(
          fontSize: 16,
          color: DesignSystem.textPlaceholder,
          fontWeight: FontWeight.w400,
        ),
        labelStyle: GoogleFonts.notoSansArabic(
          fontSize: 16,
          color: DesignSystem.textPrimary,
          fontWeight: FontWeight.w400,
        ),
      ),
      
      // Text Theme
      textTheme: TextTheme(
        displayLarge: GoogleFonts.notoSansArabic(
          fontSize: 28,
          fontWeight: FontWeight.w700,
          color: DesignSystem.textPrimary,
          letterSpacing: -0.02,
          height: 1.3,
        ),
        displayMedium: GoogleFonts.notoSansArabic(
          fontSize: 24,
          fontWeight: FontWeight.w700,
          color: DesignSystem.textPrimary,
          height: 1.3,
        ),
        displaySmall: GoogleFonts.notoSansArabic(
          fontSize: 22,
          fontWeight: FontWeight.w600,
          color: DesignSystem.textPrimary,
          height: 1.4,
        ),
        headlineLarge: GoogleFonts.notoSansArabic(
          fontSize: 22,
          fontWeight: FontWeight.w600,
          color: DesignSystem.textPrimary,
          height: 1.4,
        ),
        headlineMedium: GoogleFonts.notoSansArabic(
          fontSize: 20,
          fontWeight: FontWeight.w600,
          color: DesignSystem.textPrimary,
          height: 1.4,
        ),
        headlineSmall: GoogleFonts.notoSansArabic(
          fontSize: 18,
          fontWeight: FontWeight.w600,
          color: DesignSystem.textPrimary,
          height: 1.4,
        ),
        titleLarge: GoogleFonts.notoSansArabic(
          fontSize: 18,
          fontWeight: FontWeight.w600,
          color: DesignSystem.textPrimary,
          height: 1.4,
        ),
        titleMedium: GoogleFonts.notoSansArabic(
          fontSize: 16,
          fontWeight: FontWeight.w500,
          color: DesignSystem.textPrimary,
        ),
        titleSmall: GoogleFonts.notoSansArabic(
          fontSize: 14,
          fontWeight: FontWeight.w500,
          color: DesignSystem.textSecondary,
        ),
        bodyLarge: GoogleFonts.notoSansArabic(
          fontSize: 16,
          fontWeight: FontWeight.w400,
          color: DesignSystem.textPrimary,
          height: 1.6,
        ),
        bodyMedium: GoogleFonts.notoSansArabic(
          fontSize: 15,
          fontWeight: FontWeight.w400,
          color: DesignSystem.textSecondary,
          height: 1.5,
        ),
        bodySmall: GoogleFonts.notoSansArabic(
          fontSize: 14,
          fontWeight: FontWeight.w400,
          color: DesignSystem.textSecondary,
          height: 1.5,
        ),
        labelLarge: GoogleFonts.notoSansArabic(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          color: DesignSystem.textPrimary,
          height: 1.2,
        ),
        labelMedium: GoogleFonts.notoSansArabic(
          fontSize: 14,
          fontWeight: FontWeight.w500,
          color: DesignSystem.textSecondary,
        ),
        labelSmall: GoogleFonts.notoSansArabic(
          fontSize: 13,
          fontWeight: FontWeight.w400,
          color: DesignSystem.textSecondary,
          height: 1.4,
        ),
      ),
    );
  }
  
  // Dark Theme - Proper dark mode implementation
  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      
      // Color Scheme - Dark theme with warm tones
      colorScheme: const ColorScheme.dark(
        primary: DesignSystem.primaryMediumGreen,
        secondary: DesignSystem.primaryAccentGreen,
        tertiary: DesignSystem.islamicGold,
        surface: Color(0xFF2C2C2C),
        background: Color(0xFF1F1F1F), // Dark background
        error: Color(0xFFE57373),
        onPrimary: Colors.white,
        onSecondary: Colors.white,
        onTertiary: Colors.black,
        onSurface: Colors.white,
        onBackground: Colors.white,
        onError: Colors.white,
      ),
      
      // Scaffold - Dark background
      scaffoldBackgroundColor: const Color(0xFF1F1F1F),
      
      // App Bar Theme
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: GoogleFonts.notoSansArabic(
          fontSize: 24,
          fontWeight: FontWeight.w600,
          color: Colors.white,
        ),
      ),
      
      // Card Theme
      cardTheme: ThemeData.dark().cardTheme.copyWith(
        color: const Color(0xFF2C2C2C),
        elevation: 2,
        shadowColor: Colors.black.withOpacity(0.3),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(DesignSystem.radius2XL),
        ),
        margin: EdgeInsets.only(bottom: DesignSystem.cardMarginBottom),
      ),
      
      // Elevated Button Theme
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: DesignSystem.primaryDarkGreen,
          foregroundColor: Colors.white,
          elevation: 2,
          shadowColor: Colors.black.withOpacity(0.3),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(DesignSystem.radiusXL),
          ),
          padding: const EdgeInsets.symmetric(
            horizontal: DesignSystem.buttonPaddingH,
            vertical: DesignSystem.buttonPaddingV,
          ),
          textStyle: GoogleFonts.notoSansArabic(
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      
      // Text Button Theme
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: DesignSystem.primaryMediumGreen,
          textStyle: GoogleFonts.notoSansArabic(
            fontSize: 15,
            fontWeight: FontWeight.w500,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(DesignSystem.radiusMD),
          ),
        ),
      ),
      
      // Input Decoration Theme
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: const Color(0xFF2C2C2C),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(DesignSystem.radiusLG),
          borderSide: BorderSide(
            color: Colors.white.withOpacity(0.2),
            width: 1.5,
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(DesignSystem.radiusLG),
          borderSide: BorderSide(
            color: Colors.white.withOpacity(0.2),
            width: 1.5,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(DesignSystem.radiusLG),
          borderSide: const BorderSide(
            color: DesignSystem.primaryMediumGreen,
            width: 1.5,
          ),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(DesignSystem.radiusLG),
          borderSide: const BorderSide(
            color: Color(0xFFE57373),
            width: 1.5,
          ),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: DesignSystem.inputPaddingH,
          vertical: DesignSystem.inputPaddingV,
        ),
        hintStyle: GoogleFonts.notoSansArabic(
          fontSize: 16,
          color: Colors.white.withOpacity(0.6),
          fontWeight: FontWeight.w400,
        ),
        labelStyle: GoogleFonts.notoSansArabic(
          fontSize: 16,
          color: Colors.white,
          fontWeight: FontWeight.w400,
        ),
      ),
      
      // Text Theme - Lighter colors for better readability in dark mode
      textTheme: TextTheme(
        displayLarge: GoogleFonts.notoSansArabic(
          fontSize: 28,
          fontWeight: FontWeight.w700,
          color: Colors.white.withOpacity(0.95),
          letterSpacing: -0.02,
          height: 1.3,
        ),
        displayMedium: GoogleFonts.notoSansArabic(
          fontSize: 24,
          fontWeight: FontWeight.w700,
          color: Colors.white.withOpacity(0.95),
          height: 1.3,
        ),
        displaySmall: GoogleFonts.notoSansArabic(
          fontSize: 22,
          fontWeight: FontWeight.w600,
          color: Colors.white.withOpacity(0.95),
          height: 1.4,
        ),
        headlineLarge: GoogleFonts.notoSansArabic(
          fontSize: 22,
          fontWeight: FontWeight.w600,
          color: Colors.white.withOpacity(0.95),
          height: 1.4,
        ),
        headlineMedium: GoogleFonts.notoSansArabic(
          fontSize: 20,
          fontWeight: FontWeight.w600,
          color: Colors.white.withOpacity(0.95),
          height: 1.4,
        ),
        headlineSmall: GoogleFonts.notoSansArabic(
          fontSize: 18,
          fontWeight: FontWeight.w600,
          color: Colors.white.withOpacity(0.95),
          height: 1.4,
        ),
        titleLarge: GoogleFonts.notoSansArabic(
          fontSize: 18,
          fontWeight: FontWeight.w600,
          color: Colors.white.withOpacity(0.95),
          height: 1.4,
        ),
        titleMedium: GoogleFonts.notoSansArabic(
          fontSize: 16,
          fontWeight: FontWeight.w500,
          color: Colors.white.withOpacity(0.9),
        ),
        titleSmall: GoogleFonts.notoSansArabic(
          fontSize: 14,
          fontWeight: FontWeight.w500,
          color: Colors.white.withOpacity(0.85),
        ),
        bodyLarge: GoogleFonts.notoSansArabic(
          fontSize: 16,
          fontWeight: FontWeight.w400,
          color: Colors.white.withOpacity(0.9),
          height: 1.6,
        ),
        bodyMedium: GoogleFonts.notoSansArabic(
          fontSize: 15,
          fontWeight: FontWeight.w400,
          color: Colors.white.withOpacity(0.85),
          height: 1.5,
        ),
        bodySmall: GoogleFonts.notoSansArabic(
          fontSize: 14,
          fontWeight: FontWeight.w400,
          color: Colors.white.withOpacity(0.8),
          height: 1.5,
        ),
        labelLarge: GoogleFonts.notoSansArabic(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          color: Colors.white.withOpacity(0.9),
          height: 1.2,
        ),
        labelMedium: GoogleFonts.notoSansArabic(
          fontSize: 14,
          fontWeight: FontWeight.w500,
          color: Colors.white.withOpacity(0.85),
        ),
        labelSmall: GoogleFonts.notoSansArabic(
          fontSize: 13,
          fontWeight: FontWeight.w400,
          color: Colors.white.withOpacity(0.7),
          height: 1.4,
        ),
      ),
    );
  }
  
  // ============================================================================
  // FRAME DECORATION
  // ============================================================================
  
  static BoxDecoration getFrameDecoration() {
    return BoxDecoration(
      color: DesignSystem.frameBorder,
      // No border radius - frame extends to screen edges
    );
  }
  
  static BoxDecoration getContentDecoration({Color? backgroundColor}) {
    return BoxDecoration(
      color: backgroundColor ?? DesignSystem.primaryBackground,
      borderRadius: BorderRadius.circular(DesignSystem.radiusFrame - DesignSystem.frameBorderWidth / 2),
    );
  }
  
  static Widget withFrame({
    required Widget child,
    EdgeInsets? padding,
    BuildContext? context,
  }) {
    // Get theme background color if context is provided
    Color? backgroundColor;
    if (context != null) {
      final theme = Theme.of(context);
      backgroundColor = theme.colorScheme.background;
    }
    
    return SizedBox.expand(
      child: Container(
        decoration: getFrameDecoration(),
        padding: EdgeInsets.all(DesignSystem.frameBorderWidth),
        child: Container(
          decoration: getContentDecoration(backgroundColor: backgroundColor),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(DesignSystem.radiusFrame - DesignSystem.frameBorderWidth / 2),
            child: SafeArea(
              child: child,
            ),
          ),
        ),
      ),
    );
  }
}
