import 'package:flutter/material.dart';

/// All color tokens for Kite Portfolio.
/// Dark trading-terminal aesthetic — deep blacks, teal accent, semantic P&L colors.
class AppColors {
  AppColors._();

  // ── Background layers ──────────────────────────────────────────────────────
  static const Color bg0 = Color(0xFF0A0C0F);   // Deepest background
  static const Color bg1 = Color(0xFF0F1218);   // Card background
  static const Color bg2 = Color(0xFF151920);   // Elevated card / input fill
  static const Color bg3 = Color(0xFF1C2028);   // Hover / pressed state

  // ── Brand accent (Zerodha teal) ────────────────────────────────────────────
  static const Color accent     = Color(0xFF00D4AA);
  static const Color accentDim  = Color(0x3300D4AA); // 20% opacity
  static const Color accentGlow = Color(0x6600D4AA); // 40% opacity

  // ── Semantic ───────────────────────────────────────────────────────────────
  static const Color profit  = Color(0xFF00C896);
  static const Color loss    = Color(0xFFFF4D6D);
  static const Color warning = Color(0xFFFFB347);
  static const Color neutral = Color(0xFF8A93A2);

  // ── Text ───────────────────────────────────────────────────────────────────
  static const Color textPrimary   = Color(0xFFF0F4F8);
  static const Color textSecondary = Color(0xFF8A93A2);
  static const Color textMuted     = Color(0xFF4A5568);

  // ── Borders ────────────────────────────────────────────────────────────────
  static const Color border       = Color(0xFF1E2430);
  static const Color borderAccent = Color(0x4400D4AA); // 27% accent
}
