import 'package:flutter/material.dart';

import '../theme/brutalist_theme.dart';

class DrinkImageFrame extends StatelessWidget {
  const DrinkImageFrame({
    super.key,
    required this.assetPath,
    this.width,
    this.height,
    this.radius = BrutalistTheme.imageRadius,
  });

  final String assetPath;
  final double? width;
  final double? height;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: Container(
        width: width,
        height: height,
        color: BrutalistColors.softSurface,
        child: Image.asset(
          assetPath,
          width: width,
          height: height,
          fit: BoxFit.cover,
          errorBuilder: (_, _, _) => const Center(
            child: Icon(
              Icons.local_cafe_outlined,
              size: 28,
              color: BrutalistColors.taupe,
            ),
          ),
        ),
      ),
    );
  }
}
