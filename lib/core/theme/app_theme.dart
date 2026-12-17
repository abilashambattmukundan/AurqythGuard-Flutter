import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';

class AppColors {
  AppColors._();
  static const bg = Color(0xFF080D18);
  static const surface = Color(0xFF111B2B);
  static const surfaceAlt = Color(0xFF15243A);
  static const line = Color(0x263A526C);
  static const cyan = Color(0xFF56DCE9);
  static const cyanBright = Color(0xFF79F0ED);
  static const violet = Color(0xFFA78BFA);
  static const green = Color(0xFF58D6A1);
  static const amber = Color(0xFFF4BD67);
  static const red = Color(0xFFFF7B87);
  static const muted = Color(0xFF8291A8);
  static const text = Color(0xFFEAF1FB);
}

ThemeData buildAppTheme() {
  final scheme = ColorScheme.fromSeed(
    seedColor: AppColors.cyan,
    brightness: Brightness.dark,
    surface: AppColors.surface,
  );
  return ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    colorScheme: scheme,
    scaffoldBackgroundColor: AppColors.bg,
    fontFamily: GoogleFonts.dmSans().fontFamily,
    textTheme: ThemeData.dark().textTheme.copyWith(
      displayLarge: ThemeData.dark().textTheme.displayLarge?.copyWith(fontFamily: GoogleFonts.spaceGrotesk().fontFamily, fontSize: 32, fontWeight: FontWeight.w700, letterSpacing: -1.1, color: AppColors.text),
      headlineLarge: ThemeData.dark().textTheme.headlineLarge?.copyWith(fontFamily: GoogleFonts.spaceGrotesk().fontFamily, fontSize: 28, fontWeight: FontWeight.w700, letterSpacing: -.8, color: AppColors.text),
      titleLarge: ThemeData.dark().textTheme.titleLarge?.copyWith(fontFamily: GoogleFonts.spaceGrotesk().fontFamily, fontSize: 19, fontWeight: FontWeight.w700, color: AppColors.text),
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.bg,
      foregroundColor: AppColors.text,
      elevation: 0,
      centerTitle: false,
    ),
    cardTheme: CardThemeData(
      color: AppColors.surface.withValues(alpha: .92),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(color: AppColors.line),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white.withValues(alpha: .035),
      hintStyle: const TextStyle(color: AppColors.muted),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.line),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.line),
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.cyan,
        foregroundColor: AppColors.bg,
        minimumSize: const Size(48, 48),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        textStyle: const TextStyle(fontWeight: FontWeight.w700),
      ),
    ),
  );
}
