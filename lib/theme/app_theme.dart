import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';

import '../utils/spanish.dart';

/// Verde "portal" inspirado en la serie.
const Color kPortalGreen = Color(0xFF97CE4C);
const Color kBackground = Color(0xFF0E1116);

Color statusColor(LifeStatus status) => switch (status) {
      LifeStatus.alive => const Color(0xFF55CC44),
      LifeStatus.dead => const Color(0xFFE5484D),
      LifeStatus.unknown => const Color(0xFF8B8D98),
    };

ThemeData buildAppTheme() {
  final colors = ColorScheme.fromSeed(
    seedColor: kPortalGreen,
    brightness: Brightness.dark,
  ).copyWith(
    primary: kPortalGreen,
    surface: kBackground,
  );

  final base = ThemeData(colorScheme: colors, useMaterial3: true);

  return base.copyWith(
    scaffoldBackgroundColor: kBackground,
    appBarTheme: AppBarTheme(
      backgroundColor: kBackground,
      surfaceTintColor: Colors.transparent,
      scrolledUnderElevation: 0,
      titleTextStyle: base.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
    ),
    cardTheme: CardThemeData(
      color: colors.surfaceContainerLow,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: colors.outlineVariant.withValues(alpha: 0.35)),
      ),
    ),
    snackBarTheme: const SnackBarThemeData(behavior: SnackBarBehavior.floating),
    pageTransitionsTheme: _pageTransitions(),
  );
}

/// En web y escritorio las páginas cambian sin animación;
/// en móvil se mantienen las transiciones nativas.
PageTransitionsTheme _pageTransitions() {
  const none = _NoTransitionsBuilder();
  const defaults = PageTransitionsTheme();

  if (kIsWeb) {
    return PageTransitionsTheme(
      builders: {for (final platform in TargetPlatform.values) platform: none},
    );
  }

  return PageTransitionsTheme(
    builders: {
      ...defaults.builders,
      TargetPlatform.windows: none,
      TargetPlatform.macOS: none,
      TargetPlatform.linux: none,
    },
  );
}

class _NoTransitionsBuilder extends PageTransitionsBuilder {
  const _NoTransitionsBuilder();

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) =>
      child;
}

/// Barra de desplazamiento en todas las listas verticales de la app
/// y arrastre con mouse (útil para "tirar para recargar" en escritorio).
class AppScrollBehavior extends MaterialScrollBehavior {
  const AppScrollBehavior();

  @override
  Set<PointerDeviceKind> get dragDevices => {
        PointerDeviceKind.touch,
        PointerDeviceKind.mouse,
        PointerDeviceKind.trackpad,
        PointerDeviceKind.stylus,
      };

  @override
  Widget buildScrollbar(BuildContext context, Widget child, ScrollableDetails details) {
    if (axisDirectionToAxis(details.direction) == Axis.vertical) {
      return Scrollbar(controller: details.controller, child: child);
    }
    return super.buildScrollbar(context, child, details);
  }
}
