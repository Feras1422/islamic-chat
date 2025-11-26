import 'package:flutter/material.dart';

class DesignSystem {
  static const Color primaryBackground = Color(0xFFF5E6CA);
  
  static const Color frameBorder = Color(0xFF3B2A1A);
  
  static const Color primaryDarkGreen = Color(0xFF4A8F60);
  
  static const Color primaryMediumGreen = Color(0xFF5CA870);
  
  static const Color primaryAccentGreen = Color(0xFF6BB880);
  
  static const Color primaryLightGreen = Color(0xFFE8F5E9);
  
  static const Color islamicGold = Color(0xFFD4AF37);
  
  static const Color goldLight = Color(0xFFF4E4B7);
  
  static const Color goldDark = Color(0xFFB8941F);
  
  static const Color neutralWarmWhite = Color(0xFFFFFBF5);
  
  static const Color neutralCream = Color(0xFFF5E6CA);
  
  static const Color neutralBeigeLight = Color(0xFFF9F0DC);
  
  static const Color neutralBeige = Color(0xFFEBD9BC);
  
  static const Color neutralBrownLight = Color(0xFF8B7355);
  
  static const Color neutralBrownMedium = Color(0xFF6B5744);
  
  static const Color neutralBrownDark = Color(0xFF3B2A1A);
  
  static const Color textPrimary = Color(0xFF3B2A1A);
  
  static const Color textSecondary = Color(0xFF6B5744);
  
  static const Color textTertiary = Color(0xFF8B7355);
  
  static const Color textPlaceholder = Color(0xFFA89A83);
  
  static const Color textOnDark = Color(0xFFFFFBF5);
  
  static const Color textOnPrimary = Colors.white;
  
  static const Color functionalSuccess = Color(0xFF4CAF50);
  
  static const Color functionalWarning = Color(0xFFFFA726);
  
  static const Color functionalError = Color(0xFFE57373);
  
  static const Color functionalInfo = Color(0xFF42A5F5);
  
  static const Color functionalDivider = Color(0xFFD4C4A8);
  
  static const Color functionalShadow = Color(0x1A3B2A1A);
  
  static const List<Color> gradientGreen = [
    Color(0xFF5CA870),
    Color(0xFF6BB880),
  ];
  
  static const List<Color> gradientGold = [
    Color(0xFFD4AF37),
    Color(0xFFB8941F),
  ];
  
  static const List<Color> gradientBeige = [
    Color(0xFFF5E6CA),
    Color(0xFFEBD9BC),
  ];
  
  static const double radiusXS = 4.0;
  
  static const double radiusSM = 8.0;
  
  static const double radiusMD = 12.0;
  
  static const double radiusLG = 16.0;
  
  static const double radiusXL = 20.0;
  
  static const double radius2XL = 24.0;
  
  static const double radius3XL = 28.0;
  
  static const double radiusFull = 999.0;
  
  static const double radiusFrame = 40.0;
  
  static const double spaceXS = 4.0;
  
  static const double spaceSM = 8.0;
  
  static const double spaceMD = 12.0;
  
  static const double spaceLG = 16.0;
  
  static const double spaceXL = 20.0;
  
  static const double space2XL = 24.0;
  
  static const double space3XL = 32.0;
  
  static const double space4XL = 40.0;
  
  static const double space5XL = 48.0;
  
  static const double frameBorderWidth = 8.0;
  
  static const double borderWidthStandard = 1.5;
  
  static const double borderWidthThick = 2.0;
  
  static const double borderWidthExtraThick = 3.0;
  
  static List<BoxShadow> get shadowSM => [
    BoxShadow(
      color: functionalShadow,
      blurRadius: 8,
      offset: const Offset(0, 2),
    ),
  ];
  
  static List<BoxShadow> get shadowMD => [
    BoxShadow(
      color: functionalShadow,
      blurRadius: 16,
      offset: const Offset(0, 4),
    ),
  ];
  
  static List<BoxShadow> get shadowLG => [
    BoxShadow(
      color: functionalShadow,
      blurRadius: 24,
      offset: const Offset(0, 8),
    ),
  ];
  
  static List<BoxShadow> get shadowXL => [
    BoxShadow(
      color: functionalShadow.withOpacity(0.15),
      blurRadius: 32,
      offset: const Offset(0, 12),
    ),
  ];
  
  static const double buttonPaddingH = 24.0;
  
  static const double buttonPaddingV = 16.0;
  
  static const double buttonPaddingHSM = 16.0;
  
  static const double buttonPaddingVSM = 12.0;
  
  static const double buttonPaddingHLG = 32.0;
  
  static const double buttonPaddingVLG = 20.0;
  
  static const double inputPaddingH = 20.0;
  
  static const double inputPaddingV = 16.0;
  
  static const double cardPadding = 20.0;
  
  static const double cardMarginBottom = 16.0;
  
  static const Color iconStroke = Color(0xFF5C4F3D);
  
  static const double iconXS = 16.0;
  
  static const double iconSM = 20.0;
  
  static const double iconMD = 24.0;
  
  static const double iconLG = 32.0;
  
  static const double iconXL = 48.0;
  
  static const double icon2XL = 56.0;
  
  static const Duration animationFast = Duration(milliseconds: 150);
  
  static const Duration animationNormal = Duration(milliseconds: 300);
  
  static const Duration animationSlow = Duration(milliseconds: 500);
  
  static const Duration animationExtraSlow = Duration(milliseconds: 800);
}

