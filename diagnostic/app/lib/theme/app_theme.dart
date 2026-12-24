
import 'package:flutter/material.dart';

class Neon {
  static const cyan = Color(0xFF22E5FF);
  static const pink = Color(0xFFFF3D8B);
  static const orange = Color(0xFFFFA726);
  static const green = Color(0xFF2DE6A8);
  static const surface = Color(0xFF0E1630);
  static const dim = Color(0xFF8FA3C7);
}

ThemeData neonTheme() {
  final cs = ColorScheme.fromSeed(
    seedColor: Neon.cyan,
    brightness: Brightness.dark,
  ).copyWith(
    primary: Neon.cyan,
    secondary: Neon.pink,
    surface: Neon.surface,
    onSurface: Colors.white,
  );

  return ThemeData(
    useMaterial3: true,
    colorScheme: cs,

    scaffoldBackgroundColor: Colors.transparent,

    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleTextStyle: TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.w700,
        letterSpacing: 1,
        color: Colors.white,
      ),
    ),

    navigationBarTheme: NavigationBarThemeData(
      backgroundColor:
          const Color(0xFF0A1128).withValues(alpha: 0.92),
      indicatorColor: Neon.cyan.withValues(alpha: 0.2),
      labelTextStyle: const WidgetStatePropertyAll(
        TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    ),

    floatingActionButtonTheme:
        const FloatingActionButtonThemeData(
      backgroundColor: Neon.cyan,
      foregroundColor: Color(0xFF04101F),
    ),

    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: Neon.cyan,
        foregroundColor: const Color(0xFF04101F),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
        padding: const EdgeInsets.symmetric(vertical: 14),
      ),
    ),

    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white.withValues(alpha: 0.06),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(
          color: Neon.cyan.withValues(alpha: 0.3),
        ),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(
          color: Neon.cyan.withValues(alpha: 0.3),
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(
          color: Neon.cyan,
          width: 1.5,
        ),
      ),
    ),

    chipTheme: ChipThemeData(
      backgroundColor: Colors.white.withValues(alpha: 0.06),
      selectedColor: Neon.cyan.withValues(alpha: 0.25),
      side: BorderSide(
        color: Neon.cyan.withValues(alpha: 0.35),
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
    ),

    dialogTheme: DialogThemeData(
      backgroundColor: Neon.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(22),
      ),
    ),

    cardTheme: CardThemeData(
      color: Colors.white.withValues(alpha: 0.06),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
    ),
  );
}

/// Fond dégradé sombre avec lueurs néon.
Widget neonBackground(BuildContext context, Widget? child) {
  Widget glow(Color color, double size) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: [
            color.withValues(alpha: 0.22),
            Colors.transparent,
          ],
        ),
      ),
    );
  }

  return Container(
    decoration: const BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Color(0xFF050914),
          Color(0xFF0B1433),
          Color(0xFF1A0B2E),
        ],
      ),
    ),

    child: Stack(
      children: [
        Positioned(
          top: -120,
          right: -100,
          child: glow(Neon.cyan, 340),
        ),

        Positioned(
          bottom: -140,
          left: -120,
          child: glow(Neon.pink, 360),
        ),

        if (child != null) child,
      ],
    ),
  );
}
