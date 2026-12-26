import 'package:flutter/material.dart';

import '../theme/brutalist_theme.dart';

class BrutalistBadge extends StatelessWidget {
  const BrutalistBadge({
    super.key,
    required this.label,
    this.inverted = false,
    this.accentRed = false,
  });

  final String label;
  final bool inverted;
  final bool accentRed;

  factory BrutalistBadge.forTag(String tag, {Key? key}) {
    final normalized = tag.toUpperCase();
    final isAlert = normalized == 'BEST SELLER' || normalized == 'NEW';
    final isDone = normalized == 'COMPLETED' || normalized == 'READY';
    return BrutalistBadge(
      key: key,
      label: normalized,
      inverted: isDone,
      accentRed: isAlert,
    );
  }

  @override
  Widget build(BuildContext context) {
    final Color bg;
    final Color fg;
    final Color border;

    if (accentRed) {
      bg = BrutalistColors.red;
      fg = BrutalistColors.background;
      border = BrutalistColors.red;
    } else if (inverted) {
      bg = BrutalistColors.black;
      fg = BrutalistColors.background;
      border = BrutalistColors.black;
    } else {
      bg = BrutalistColors.concrete;
      fg = BrutalistColors.black;
      border = BrutalistColors.black;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        border: Border.all(color: border, width: BrutalistTheme.borderWidth),
      ),
      child: Text(
        '[ ${label.toUpperCase()} ]',
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          fontFamily: BrutalistTheme.monoFont,
          color: fg,
          fontSize: 10,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.7,
        ),
      ),
    );
  }
}
