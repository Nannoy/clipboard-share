import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'presentation/screens/home_screen.dart';

void main() {
  runApp(const ProviderScope(child: ClipShareApp()));
}

class ClipShareApp extends StatelessWidget {
  const ClipShareApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ClipShare',
      debugShowCheckedModeBanner: false,
      theme: _theme(Brightness.light),
      themeMode: ThemeMode.light,
      home: const HomeScreen(),
    );
  }

  ThemeData _theme(Brightness brightness) {
    // Pure monochrome — seed with black so M3 generates a greyscale palette.
    final scheme = ColorScheme.fromSeed(
      seedColor: Colors.black,
      brightness: brightness,
    ).copyWith(
      // Force truly neutral black/white primaries.
      primary: brightness == Brightness.light ? Colors.black : Colors.white,
      onPrimary: brightness == Brightness.light ? Colors.white : Colors.black,
      primaryContainer: brightness == Brightness.light
          ? const Color(0xFFEEEEEE)
          : const Color(0xFF222222),
      onPrimaryContainer:
          brightness == Brightness.light ? Colors.black : Colors.white,
    );

    return ThemeData(
      colorScheme: scheme,
      useMaterial3: true,
      scaffoldBackgroundColor: scheme.surface,
      cardColor: scheme.surface,
      splashColor: scheme.onSurface.withValues(alpha: 0.04),
      highlightColor: scheme.onSurface.withValues(alpha: 0.03),
      appBarTheme: AppBarTheme(
        backgroundColor: scheme.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        titleTextStyle: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          letterSpacing: -0.2,
          color: scheme.onSurface,
        ),
        iconTheme: IconThemeData(color: scheme.onSurface, size: 20),
      ),
      textTheme: TextTheme(
        bodyLarge: TextStyle(
            fontSize: 14, height: 1.6, color: scheme.onSurface),
        bodyMedium: TextStyle(
            fontSize: 13, height: 1.6, color: scheme.onSurface),
        bodySmall: TextStyle(
            fontSize: 11, height: 1.5, color: scheme.onSurfaceVariant),
        labelSmall: TextStyle(
            fontSize: 11,
            letterSpacing: 0,
            color: scheme.onSurfaceVariant),
      ),
      dividerTheme: DividerThemeData(
        color: scheme.outlineVariant,
        thickness: 1,
        space: 1,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: scheme.surfaceContainerLow,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: scheme.onSurface, width: 1.5),
        ),
        hintStyle: TextStyle(color: scheme.onSurfaceVariant),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      ),
      dialogTheme: DialogThemeData(
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20)),
        backgroundColor: scheme.surface,
        elevation: 8,
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(foregroundColor: scheme.onSurface),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: scheme.onSurface,
          foregroundColor: scheme.surface,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          padding:
              const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        ),
      ),
    );
  }
}
