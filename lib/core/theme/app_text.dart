import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';

/// Space Grotesk for headings, Inter for body, Noto Sans Devanagari for Hindi.
abstract final class AppText {
  static final List<String> _fallback = [
    GoogleFonts.notoSansDevanagari().fontFamily!,
  ];

  static TextStyle heading(double size, {Color color = AppColors.ink}) =>
      GoogleFonts.spaceGrotesk(
        fontSize: size,
        fontWeight: FontWeight.w700,
        height: 1.15,
        color: color,
      ).copyWith(fontFamilyFallback: _fallback);

  static TextStyle body(
    double size, {
    FontWeight weight = FontWeight.w400,
    Color color = AppColors.ink,
    double height = 1.45,
  }) => GoogleFonts.inter(
    fontSize: size,
    fontWeight: weight,
    color: color,
    height: height,
  ).copyWith(fontFamilyFallback: _fallback);

  static TextStyle label(double size, {Color color = AppColors.muted}) =>
      body(size, weight: FontWeight.w600, color: color);

  static TextStyle caps({Color color = AppColors.muted}) => body(
    11,
    weight: FontWeight.w600,
    color: color,
  ).copyWith(letterSpacing: 0.6);

  static TextStyle devanagari(
    double size, {
    FontWeight weight = FontWeight.w400,
    Color color = AppColors.ink,
  }) => GoogleFonts.notoSansDevanagari(
    fontSize: size,
    fontWeight: weight,
    color: color,
    height: 1.45,
  );
}
