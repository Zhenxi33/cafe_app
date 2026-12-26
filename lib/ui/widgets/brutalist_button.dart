import 'package:flutter/material.dart';

import '../theme/brutalist_theme.dart';

enum BrutalistButtonVariant { primary, outlined, danger }

class BrutalistButton extends StatelessWidget {
  const BrutalistButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = BrutalistButtonVariant.primary,
    this.fullWidth = true,
    this.padding = const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
  });

  final String label;
  final VoidCallback? onPressed;
  final BrutalistButtonVariant variant;
  final bool fullWidth;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final isDisabled = onPressed == null;

    final Color fillColor;
    final Color foregroundColor;
    final Color borderColor;

    switch (variant) {
      case BrutalistButtonVariant.primary:
        fillColor = isDisabled
            ? BrutalistColors.concrete
            : BrutalistColors.black;
        foregroundColor = isDisabled
            ? BrutalistColors.textSecondary
            : BrutalistColors.background;
        borderColor = BrutalistColors.black;
      case BrutalistButtonVariant.outlined:
        fillColor = BrutalistColors.surface;
        foregroundColor = isDisabled
            ? BrutalistColors.textSecondary
            : BrutalistColors.black;
        borderColor = BrutalistColors.black;
      case BrutalistButtonVariant.danger:
        fillColor = isDisabled ? BrutalistColors.concrete : BrutalistColors.red;
        foregroundColor = isDisabled
            ? BrutalistColors.textSecondary
            : BrutalistColors.background;
        borderColor = isDisabled ? BrutalistColors.black : BrutalistColors.red;
    }

    return Container(
      width: fullWidth ? double.infinity : null,
      decoration: BoxDecoration(
        color: fillColor,
        border: Border.all(
          color: borderColor,
          width: BrutalistTheme.borderWidth,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onPressed,
          child: Padding(
            padding: padding,
            child: Text(
              label.toUpperCase(),
              textAlign: TextAlign.center,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontFamily: BrutalistTheme.monoFont,
                color: foregroundColor,
                fontSize: 13,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.9,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
