import 'package:flutter/material.dart';

import '../theme/brutalist_theme.dart';
import 'brutalist_button.dart';

Future<bool> showBrutalistConfirmDialog({
  required BuildContext context,
  required String title,
  required String message,
  required String confirmLabel,
  String cancelLabel = '[ CANCEL ]',
  bool isDanger = false,
}) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (dialogContext) {
      return Dialog(
        backgroundColor: BrutalistColors.surface,
        elevation: 0,
        shape: const RoundedRectangleBorder(
          side: BorderSide(
            color: BrutalistColors.black,
            width: BrutalistTheme.borderWidth,
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: isDanger ? BrutalistColors.red : BrutalistColors.black,
                border: const Border(
                  bottom: BorderSide(
                    color: BrutalistColors.black,
                    width: BrutalistTheme.borderWidth,
                  ),
                ),
              ),
              child: Text(
                title.toUpperCase(),
                style: const TextStyle(
                  fontFamily: BrutalistTheme.monoFont,
                  color: BrutalistColors.background,
                  fontSize: 13,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 0.9,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    message,
                    style: Theme.of(dialogContext).textTheme.bodyLarge,
                  ),
                  const SizedBox(height: 18),
                  Row(
                    children: [
                      Expanded(
                        child: BrutalistButton(
                          label: cancelLabel,
                          variant: BrutalistButtonVariant.outlined,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 11,
                          ),
                          onPressed: () =>
                              Navigator.of(dialogContext).pop(false),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: BrutalistButton(
                          label: confirmLabel,
                          variant: isDanger
                              ? BrutalistButtonVariant.danger
                              : BrutalistButtonVariant.primary,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 11,
                          ),
                          onPressed: () =>
                              Navigator.of(dialogContext).pop(true),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    },
  );
  return result ?? false;
}
