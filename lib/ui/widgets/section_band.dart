import 'package:flutter/material.dart';

import '../theme/brutalist_theme.dart';

class SectionBand extends StatelessWidget {
  const SectionBand({
    super.key,
    required this.title,
    this.trailing,
    this.topBorder = true,
  });

  final String title;
  final String? trailing;
  final bool topBorder;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: BrutalistColors.concrete,
        border: Border(
          top: topBorder
              ? const BorderSide(
                  color: BrutalistColors.black,
                  width: BrutalistTheme.borderWidth,
                )
              : BorderSide.none,
          bottom: const BorderSide(
            color: BrutalistColors.black,
            width: BrutalistTheme.borderWidth,
          ),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title.toUpperCase(),
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.labelLarge,
            ),
          ),
          if (trailing != null) ...[
            const SizedBox(width: 8),
            Text(trailing!, style: Theme.of(context).textTheme.labelLarge),
          ],
        ],
      ),
    );
  }
}
