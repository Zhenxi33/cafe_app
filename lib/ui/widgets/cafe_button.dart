import 'package:flutter/material.dart';

import '../theme/cafe_theme.dart';

enum CafeButtonVariant { primary, outlined, danger }

class CafeButton extends StatelessWidget {
  const CafeButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = CafeButtonVariant.primary,
    this.icon,
    this.fullWidth = true,
    this.padding = const EdgeInsets.symmetric(horizontal: 18, vertical: 15),
  });

  final String label;
  final VoidCallback? onPressed;
  final CafeButtonVariant variant;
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
      case CafeButtonVariant.primary:
        fillColor = isDisabled ? CafeColors.softSurface : CafeColors.espresso;
        foregroundColor = isDisabled ? CafeColors.taupe : CafeColors.surface;
        borderColor = fillColor;
      case CafeButtonVariant.outlined:
        fillColor = CafeColors.surface;
        foregroundColor = isDisabled ? CafeColors.taupe : CafeColors.espresso;
        borderColor = CafeColors.hairline;
      case CafeButtonVariant.danger:
        fillColor = isDisabled ? CafeColors.softSurface : CafeColors.danger;
        foregroundColor = isDisabled ? CafeColors.taupe : CafeColors.surface;
        borderColor = fillColor;
    }

    return Container(
      width: fullWidth ? double.infinity : null,
      decoration: BoxDecoration(
        color: fillColor,
        borderRadius: BorderRadius.circular(CafeTheme.controlRadius),
        border: Border.all(color: borderColor, width: CafeTheme.borderWidth),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(CafeTheme.controlRadius),
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(CafeTheme.controlRadius),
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
