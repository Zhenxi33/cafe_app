import 'package:flutter/material.dart';

import '../theme/brutalist_theme.dart';

enum BrutalistButtonVariant { primary, outlined, danger }

class BrutalistButton extends StatelessWidget {
  const BrutalistButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = BrutalistButtonVariant.primary,
    this.icon,
    this.fullWidth = true,
    this.padding = const EdgeInsets.symmetric(horizontal: 18, vertical: 15),
  });

  final String label;
  final VoidCallback? onPressed;
  final BrutalistButtonVariant variant;
  final IconData? icon;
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
            ? BrutalistColors.softSurface
            : BrutalistColors.espresso;
        foregroundColor = isDisabled
            ? BrutalistColors.taupe
            : BrutalistColors.surface;
        borderColor = fillColor;
      case BrutalistButtonVariant.outlined:
        fillColor = BrutalistColors.surface;
        foregroundColor = isDisabled
            ? BrutalistColors.taupe
            : BrutalistColors.espresso;
        borderColor = BrutalistColors.hairline;
      case BrutalistButtonVariant.danger:
        fillColor = isDisabled
            ? BrutalistColors.softSurface
            : BrutalistColors.danger;
        foregroundColor = isDisabled
            ? BrutalistColors.taupe
            : BrutalistColors.surface;
        borderColor = fillColor;
    }

    return Container(
      width: fullWidth ? double.infinity : null,
      decoration: BoxDecoration(
        color: fillColor,
        borderRadius: BorderRadius.circular(BrutalistTheme.controlRadius),
        border: Border.all(
          color: borderColor,
          width: BrutalistTheme.borderWidth,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(BrutalistTheme.controlRadius),
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(BrutalistTheme.controlRadius),
          child: Padding(
            padding: padding,
            child: Row(
              mainAxisSize: fullWidth ? MainAxisSize.max : MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (icon != null) ...[
                  Icon(icon, size: 18, color: foregroundColor),
                  const SizedBox(width: 8),
                ],
                Flexible(
                  child: Text(
                    label,
                    textAlign: TextAlign.center,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: foregroundColor,
                      fontSize: 14.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
