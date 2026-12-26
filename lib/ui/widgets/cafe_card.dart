import 'package:flutter/material.dart';

import '../theme/cafe_theme.dart';

class CafeCard extends StatelessWidget {
  const CafeCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.color,
    this.radius = CafeTheme.cardRadius,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color? color;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: color ?? CafeColors.surface,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(
          color: CafeColors.hairline,
          width: CafeTheme.borderWidth,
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
