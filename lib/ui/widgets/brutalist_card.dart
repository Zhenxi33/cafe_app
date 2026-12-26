import 'package:flutter/material.dart';

import '../theme/brutalist_theme.dart';

class BrutalistCard extends StatelessWidget {
  const BrutalistCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(14),
    this.color,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: color ?? BrutalistColors.surface,
        border: Border.all(
          color: BrutalistColors.black,
          width: BrutalistTheme.borderWidth,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: Padding(padding: padding, child: child),
      ),
    );
  }
}
