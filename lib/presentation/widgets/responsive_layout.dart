import 'package:flutter/material.dart';

/// Widget adaptativo para diseño responsive
class ResponsiveLayout extends StatelessWidget {
  final Widget mobile;
  final Widget? tablet;
  final Widget? desktop;

  const ResponsiveLayout({
    super.key,
    required this.mobile,
    this.tablet,
    this.desktop,
  });

  static bool isMobile(BuildContext context) =>
      MediaQuery.of(context).size.width < 600;

  static bool isTablet(BuildContext context) =>
      MediaQuery.of(context).size.width >= 600 &&
      MediaQuery.of(context).size.width < 1200;

  static bool isDesktop(BuildContext context) =>
      MediaQuery.of(context).size.width >= 1200;

  @override
  Widget build(BuildContext context) {
    if (isDesktop(context) && desktop != null) {
      return desktop!;
    }
    if (isTablet(context) && tablet != null) {
      return tablet!;
    }
    return mobile;
  }
}

/// Obtener padding responsive
class ResponsivePadding {
  static EdgeInsets page(BuildContext context) {
    if (ResponsiveLayout.isDesktop(context)) {
      return const EdgeInsets.all(32);
    } else if (ResponsiveLayout.isTablet(context)) {
      return const EdgeInsets.all(24);
    }
    return const EdgeInsets.all(16);
  }

  static EdgeInsets card(BuildContext context) {
    if (ResponsiveLayout.isDesktop(context)) {
      return const EdgeInsets.all(24);
    } else if (ResponsiveLayout.isTablet(context)) {
      return const EdgeInsets.all(20);
    }
    return const EdgeInsets.all(16);
  }
}

/// Obtener ancho máximo para contenido
class ResponsiveConstraints {
  static double maxWidth(BuildContext context) {
    if (ResponsiveLayout.isDesktop(context)) {
      return 1200;
    } else if (ResponsiveLayout.isTablet(context)) {
      return 800;
    }
    return double.infinity;
  }
}
