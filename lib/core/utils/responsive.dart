import 'package:flutter/material.dart';

class Responsive {
  final BuildContext context;
  final MediaQueryData mediaQuery;

  Responsive(this.context) : mediaQuery = MediaQuery.of(context);

  double get width => mediaQuery.size.width;

  double get height => mediaQuery.size.height;

  bool get isPortrait => mediaQuery.orientation == Orientation.portrait;
  bool get isLandscape => mediaQuery.orientation == Orientation.landscape;

  static const double mobileBreakpoint = 600;
  static const double tabletBreakpoint = 1024;
  static const double desktopBreakpoint = 1440;

  bool get isMobile => width < mobileBreakpoint;
  bool get isTablet => width >= mobileBreakpoint && width < tabletBreakpoint;
  bool get isDesktop => width >= tabletBreakpoint;

  EdgeInsets get screenPadding {
    if (isMobile) {
      return const EdgeInsets.symmetric(horizontal: 16, vertical: 8);
    } else if (isTablet) {
      return const EdgeInsets.symmetric(horizontal: 32, vertical: 16);
    } else {
      return const EdgeInsets.symmetric(horizontal: 48, vertical: 24);
    }
  }

  double getResponsiveFontSize(double mobile, {double? tablet, double? desktop}) {
    if (isMobile) return mobile;
    if (isTablet) return tablet ?? mobile * 1.2;
    return desktop ?? tablet ?? mobile * 1.4;
  }

  double getResponsiveSpacing(double mobile, {double? tablet, double? desktop}) {
    if (isMobile) return mobile;
    if (isTablet) return tablet ?? mobile * 1.3;
    return desktop ?? tablet ?? mobile * 1.6;
  }

  double widthPercent(double percent) => width * (percent / 100);

  double heightPercent(double percent) => height * (percent / 100);

  double get maxContentWidth {
    if (isMobile) return width;
    if (isTablet) return 800;
    return 1200;
  }
}

extension ResponsiveExtension on BuildContext {
  Responsive get responsive => Responsive(this);
}

