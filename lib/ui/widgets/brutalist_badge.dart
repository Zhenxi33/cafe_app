import 'package:flutter/material.dart';

import '../theme/brutalist_theme.dart';

class BrutalistBadge extends StatelessWidget {
  const BrutalistBadge({
    super.key,
    required this.label,
    this.highlighted = false,
    this.inverted = false,
  });

  final String label;
  final bool highlighted;
  final bool inverted;

  factory BrutalistBadge.forTag(String tag, {Key? key}) {
    final normalized = tag.toUpperCase();
    final isHighlight = normalized == 'BEST SELLER' || normalized == 'NEW';
    final isDone = normalized == 'COMPLETED' || normalized == 'READY';
    final display = _toTitleCase(tag);
    return BrutalistBadge(
      key: key,
      label: isHighlight ? '★ $display' : display,
      highlighted: isHighlight,
      inverted: isDone,
    );
  }

  static String _toTitleCase(String text) {
    return text
        .toLowerCase()
        .split(' ')
        .map(
          (word) => word.isEmpty
              ? word
              : '${word[0].toUpperCase()}${word.substring(1)}',
        )
        .join(' ');
  }

  @override
  Widget build(BuildContext context) {
    final Color bg;
    final Color fg;

    if (inverted) {
      bg = BrutalistColors.espresso;
      fg = BrutalistColors.surface;
    } else if (highlighted) {
      bg = BrutalistColors.softSurface;
      fg = BrutalistColors.caramel;
    } else {
      bg = BrutalistColors.softSurface;
      fg = BrutalistColors.taupe;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(BrutalistTheme.pillRadius),
      ),
      child: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          color: fg,
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
