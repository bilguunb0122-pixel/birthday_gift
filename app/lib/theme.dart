import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

extension ColorOpacity on Color {
  /// Opacity helper that works on every Flutter version.
  Color o(double v) => withAlpha((v.clamp(0.0, 1.0) * 255).round());
}

class Palette {
  static const navy = Color(0xFF0B1437);
  static const navy2 = Color(0xFF1B2A6B);
  static const plum = Color(0xFF2A1450);
  static const pink = Color(0xFFFF2D78);
  static const rose = Color(0xFFFF6B9D);
  static const gold = Color(0xFFFFC857);
  static const cream = Color(0xFFFFF4DC);
  static const blush = Color(0xFFFFF3F6);
  static const ink = Color(0xFF2B1B3D);
}

ThemeData buildTheme() {
  final base = ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(seedColor: Palette.pink),
  );
  return base.copyWith(textTheme: GoogleFonts.poppinsTextTheme(base.textTheme));
}

TextStyle serif(double size, Color color, {FontWeight w = FontWeight.w700, double? h}) =>
    GoogleFonts.playfairDisplay(fontSize: size, color: color, fontWeight: w, height: h);

TextStyle sans(double size, Color color, {FontWeight w = FontWeight.w500, double? h}) =>
    GoogleFonts.poppins(fontSize: size, color: color, fontWeight: w, height: h);

TextStyle script(double size, Color color, {FontWeight w = FontWeight.w600, double? h}) =>
    GoogleFonts.caveat(fontSize: size, color: color, fontWeight: w, height: h);
