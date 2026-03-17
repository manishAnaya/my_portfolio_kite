import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/theme/app_colors.dart';

/// Two-letter avatar derived from a stock symbol.
class StockAvatar extends StatelessWidget {
  final String symbol;
  final double size;
  const StockAvatar({super.key, required this.symbol, this.size = 42});

  @override
  Widget build(BuildContext context) {
    final letters = symbol.length >= 2 ? symbol.substring(0, 2) : symbol;
    return Container(
      width:  size,
      height: size,
      decoration: BoxDecoration(
        color:        AppColors.bg3,
        borderRadius: BorderRadius.circular(size * 0.24),
        border:       Border.all(color: AppColors.border),
      ),
      child: Center(
        child: Text(
          letters,
          style: GoogleFonts.sora(
            fontSize:   size * 0.30,
            fontWeight: FontWeight.w700,
            color:      AppColors.accent,
          ),
        ),
      ),
    );
  }
}
