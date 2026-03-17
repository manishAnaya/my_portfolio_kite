import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/theme/app_colors.dart';

/// Generic rounded container used across multiple screens.
class KiteCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final Color? borderColor;
  final Gradient? gradient;

  const KiteCard({
    super.key,
    required this.child,
    this.padding,
    this.borderColor,
    this.gradient,
  });

  @override
  Widget build(BuildContext context) => Container(
    padding: padding ?? const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color:        gradient == null ? AppColors.bg1 : null,
      gradient:     gradient,
      borderRadius: BorderRadius.circular(16),
      border:       Border.all(color: borderColor ?? AppColors.border),
    ),
    child: child,
  );
}

/// A labelled value row inside a card.
class KiteCardRow extends StatelessWidget {
  final String   label;
  final String   value;
  final Color?   valueColor;
  final IconData? icon;

  const KiteCardRow({
    super.key,
    required this.label,
    required this.value,
    this.valueColor,
    this.icon,
  });

  @override
  Widget build(BuildContext context) => Row(
    children: [
      if (icon != null) ...[
        Icon(icon, size: 16, color: AppColors.textMuted),
        const SizedBox(width: 10),
      ],
      Expanded(
        child: Text(label,
            style: Theme.of(context)
                .textTheme
                .bodyMedium
                ?.copyWith(color: AppColors.textSecondary)),
      ),
      Text(value,
          style: GoogleFonts.jetBrainsMono(
            fontSize:   12,
            fontWeight: FontWeight.w500,
            color:      valueColor ?? AppColors.textSecondary,
          )),
    ],
  );
}
