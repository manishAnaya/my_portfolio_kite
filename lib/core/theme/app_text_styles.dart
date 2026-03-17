import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_colors.dart';

/// Named text styles for monospaced numbers (prices, P&L, quantities)
/// and label text used across the app.
class AppTextStyles {
  AppTextStyles._();

  /// Large monospaced — portfolio value headline
  static TextStyle monoLg({Color? color}) => GoogleFonts.jetBrainsMono(
    fontSize: 22, fontWeight: FontWeight.w700,
    color: color ?? AppColors.textPrimary, letterSpacing: -0.5,
  );

  /// Medium monospaced — card values
  static TextStyle monoMd({Color? color}) => GoogleFonts.jetBrainsMono(
    fontSize: 14, fontWeight: FontWeight.w600,
    color: color ?? AppColors.textPrimary,
  );

  /// Small monospaced — table cells, secondary numbers
  static TextStyle monoSm({Color? color}) => GoogleFonts.jetBrainsMono(
    fontSize: 12, fontWeight: FontWeight.w500,
    color: color ?? AppColors.textSecondary,
  );

  /// Extra small monospaced — labels, timestamps
  static TextStyle monoXs({Color? color}) => GoogleFonts.jetBrainsMono(
    fontSize: 11,
    color: color ?? AppColors.textMuted,
  );
}

/// Extension so any widget can write:
///   style: AppFonts.mono(fontSize: 13, color: AppColors.profit)
class AppFonts {
  AppFonts._();

  static TextStyle sora({
    double fontSize = 13,
    FontWeight fontWeight = FontWeight.w400,
    Color color = AppColors.textSecondary,
    double? letterSpacing,
    double? height,
  }) =>
      GoogleFonts.sora(
        fontSize: fontSize,
        fontWeight: fontWeight,
        color: color,
        letterSpacing: letterSpacing,
        height: height,
      );

  static TextStyle mono({
    double fontSize = 13,
    FontWeight fontWeight = FontWeight.w500,
    Color color = AppColors.textSecondary,
  }) =>
      GoogleFonts.jetBrainsMono(
        fontSize: fontSize,
        fontWeight: fontWeight,
        color: color,
      );
}
