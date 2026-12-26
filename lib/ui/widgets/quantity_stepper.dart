import 'package:flutter/material.dart';

import '../theme/cafe_theme.dart';

class QuantityStepper extends StatelessWidget {
  const QuantityStepper({
    super.key,
    required this.quantity,
    required this.onIncrement,
    required this.onDecrement,
    this.compact = false,
  });

  final int quantity;
  final VoidCallback onIncrement;
  final VoidCallback? onDecrement;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final double size = compact ? 30 : 38;
    final double iconSize = compact ? 16 : 18;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        GestureDetector(
          onTap: onDecrement,
          child: Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              color: onDecrement == null
                  ? CafeColors.softSurface
                  : CafeColors.surface,
              shape: BoxShape.circle,
              border: Border.all(
                color: CafeColors.hairline,
                width: CafeTheme.borderWidth,
              ),
            ),
            child: Icon(
              Icons.remove_rounded,
              size: iconSize,
              color: onDecrement == null
                  ? CafeColors.taupe
                  : CafeColors.espresso,
            ),
          ),
        ),
        SizedBox(
          width: compact ? 30 : 40,
          child: Text(
            '$quantity',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontWeight: FontWeight.w700,
              fontSize: compact ? 14 : 16,
              color: CafeColors.espresso,
            ),
          ),
        ),
        GestureDetector(
          onTap: onIncrement,
          child: Container(
            width: size,
            height: size,
            decoration: const BoxDecoration(
              color: CafeColors.caramel,
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.add_rounded,
              size: iconSize,
              color: CafeColors.surface,
            ),
          ),
        ),
      ],
    );
  }
}
