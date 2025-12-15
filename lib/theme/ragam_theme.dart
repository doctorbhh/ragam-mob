import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class RagamTheme {
  // Converted from HSL variables in index.css
  static const Color background = Color(0xFF080808); // 0 0% 3%
  static const Color card = Color(0xFF121212); // 0 0% 7%
  static const Color primary = Color(0xFF22C55E); // 142 70% 45% (Green)
  static const Color accent = Color(0xFF22C55E);
  static const Color text = Color(0xFFF2F2F2); // 0 0% 95%
  static const Color muted = Color(0xFF262626); // 0 0% 15%
  static const Color mutedForeground = Color(0xFF999999); // 0 0% 60%
  static const Color playerBackground = Color(0xFF0D0D0D); // 0 0% 5%

  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: background,
      primaryColor: primary,

      // Font Setup
      textTheme: GoogleFonts.interTextTheme().apply(
        bodyColor: text,
        displayColor: text,
      ),

      // Card Theme
      // FIX: Using CardThemeData instead of CardTheme
      cardTheme: CardThemeData(
        color: card,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        elevation: 0,
      ),

      // Slider Theme
      sliderTheme: SliderThemeData(
        activeTrackColor: primary,
        inactiveTrackColor: muted,
        thumbColor: Colors.white,
        trackHeight: 4.0,
        thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6.0),
        overlayShape: const RoundSliderOverlayShape(overlayRadius: 12.0),
      ),

      // Bottom Sheet
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: playerBackground,
        modalBackgroundColor: playerBackground,
      ),
    );
  }
}
