import 'package:flutter/material.dart';

import '../theme/cafe_theme.dart';

class CafeBadge extends StatelessWidget {
  const CafeBadge({
    super.key,
    required this.label,
    this.highlighted = false,
    this.inverted = false,
  });

  final String label;
  final bool highlighted;
  final bool inverted;

  factory CafeBadge.forTag(String tag, {Key? key}) {
    final normalized = tag.toUpperCase();
    final isHighlight = normalized == 'BEST SELLER' || normalized == 'NEW';
    final isDone = normalized == 'COMPLETED' || normalized == 'READY';
    final display = _toTitleCase(tag);
    return CafeBadge(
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
      bg = CafeColors.espresso;
      fg = CafeColors.surface;
    } else if (highlighted) {
      bg = CafeColors.softSurface;
      fg = CafeColors.caramel;
    } else {
      bg = CafeColors.softSurface;
      fg = CafeColors.taupe;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(CafeTheme.pillRadius),
      ),
      child: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(color: fg, fontSize: 11, fontWeight: FontWeight.w600),
      ),
    );
  }
}
