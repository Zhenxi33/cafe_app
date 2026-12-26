import 'package:flutter/material.dart';

import '../theme/brutalist_theme.dart';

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
    final double boxHeight = compact ? 28 : 38;
    final double buttonWidth = compact ? 28 : 42;
    final double valueWidth = compact ? 34 : 54;
    final double iconSize = compact ? 15 : 18;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        GestureDetector(
          onTap: onDecrement,
          child: Container(
            width: buttonWidth,
            height: boxHeight,
            decoration: BoxDecoration(
              color: onDecrement == null
                  ? BrutalistColors.concrete
                  : BrutalistColors.surface,
              border: Border.all(
                color: BrutalistColors.black,
                width: BrutalistTheme.borderWidth,
              ),
            ),
            child: Icon(
              Icons.remove_sharp,
              size: iconSize,
              color: onDecrement == null
                  ? BrutalistColors.textSecondary
                  : BrutalistColors.black,
            ),
          ),
        ),
        Container(
          width: valueWidth,
          height: boxHeight,
          alignment: Alignment.center,
          decoration: const BoxDecoration(
            color: BrutalistColors.concrete,
            border: Border.symmetric(
              horizontal: BorderSide(
                color: BrutalistColors.black,
                width: BrutalistTheme.borderWidth,
              ),
            ),
          ),
          child: Text(
            '$quantity',
            style: TextStyle(
              fontFamily: BrutalistTheme.monoFont,
              fontWeight: FontWeight.w900,
              fontSize: compact ? 12.5 : 14,
              color: BrutalistColors.black,
            ),
          ),
        ),
        GestureDetector(
          onTap: onIncrement,
          child: Container(
            width: buttonWidth,
            height: boxHeight,
            decoration: BoxDecoration(
              color: BrutalistColors.black,
              border: Border.all(
                color: BrutalistColors.black,
                width: BrutalistTheme.borderWidth,
              ),
            ),
            child: Icon(
              Icons.add_sharp,
              size: iconSize,
              color: BrutalistColors.background,
            ),
          ),
        ),
      ],
    );
  }
}
