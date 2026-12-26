import 'package:flutter/material.dart';

import '../theme/brutalist_theme.dart';

class BrutalistCard extends StatelessWidget {
  const BrutalistCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.color,
    this.radius = BrutalistTheme.cardRadius,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color? color;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: color ?? BrutalistColors.surface,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(
          color: BrutalistColors.hairline,
          width: BrutalistTheme.borderWidth,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(radius),
        child: Padding(padding: padding, child: child),
      ),
    );
  }
}
