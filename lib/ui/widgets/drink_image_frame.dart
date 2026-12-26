import 'package:flutter/material.dart';

import '../theme/brutalist_theme.dart';

class DrinkImageFrame extends StatelessWidget {
  const DrinkImageFrame({
    super.key,
    required this.imageUrl,
    this.assetPath,
    this.width,
    this.height,
  });

  final String imageUrl;
  final String? assetPath;
  final double? width;
  final double? height;

  @override
  Widget build(BuildContext context) {
    final Widget imageWidget;
    if (assetPath != null && assetPath!.isNotEmpty) {
      imageWidget = Image.asset(
        assetPath!,
        width: width,
        height: height,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => _buildFallback(),
      );
    } else {
      imageWidget = Image.network(
        imageUrl,
        width: width,
        height: height,
        fit: BoxFit.cover,
        loadingBuilder: (context, child, loadingProgress) {
          if (loadingProgress == null) return child;
          return Container(
            width: width,
            height: height,
            color: BrutalistColors.concrete,
            alignment: Alignment.center,
            child: const SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: BrutalistColors.black,
              ),
            ),
          );
        },
        errorBuilder: (_, _, _) => _buildFallback(),
      );
    }

    return Container(
      width: width,
      height: height,
      color: BrutalistColors.concrete,
      child: imageWidget,
    );
  }

  Widget _buildFallback() {
    return Container(
      width: width,
      height: height,
      color: BrutalistColors.concrete,
      alignment: Alignment.center,
      child: const Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.local_cafe_outlined,
            size: 28,
            color: BrutalistColors.black,
          ),
          SizedBox(height: 4),
          Text(
            '[ NO IMAGE ]',
            style: TextStyle(
              fontFamily: BrutalistTheme.monoFont,
              fontSize: 9.5,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.7,
              color: BrutalistColors.black,
            ),
          ),
        ],
      ),
    );
  }
}
