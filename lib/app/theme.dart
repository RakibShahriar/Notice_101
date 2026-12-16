import 'package:material_ui/material_ui.dart';

abstract final class AppSpacing {
  static const tiny = 4.0, chip = 6.0, gap = 10.0, inset = 12.0, card = 14.0;
  static const small = 8.0;
  static const medium = 16.0;
  static const large = 24.0;
}

ThemeData noticeTheme(Brightness brightness) {
  const cyan = Color(0xFF0891B2);
  final colors = ColorScheme.fromSeed(seedColor: cyan, brightness: brightness);
  final scheme = brightness == Brightness.light
      ? colors.copyWith(
          surface: Colors.white,
          onSurface: const Color(0xFF0F2530),
          primaryContainer: const Color(0xFFE6F6FA),
        )
      : colors;
  return ThemeData(
    colorScheme: scheme,
    scaffoldBackgroundColor: scheme.surface,
    appBarTheme: const AppBarThemeData(centerTitle: false),
  );
}
