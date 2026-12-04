import 'package:flutter/material.dart';

/// Shared cream playground popup theme used across the whole app.
class KidDialog {
  static const Color background = Color(0xFFFFF8E1);
  static const Color titleColor = Color(0xFF0F172A);
  static const Color bodyColor = Color(0xFF4E342E);
  static const Color buttonText = Color(0xFF422006);
  static const Color secondaryText = Color(0xFF9A3412);
  static const Color accent = Color(0xFFFBBF24);
  static const Color buttonFill = Color(0xFFFFFFF8);

  static const TextStyle titleStyle = TextStyle(
    fontWeight: FontWeight.w900,
    color: titleColor,
    fontSize: 20,
  );

  static const TextStyle bodyStyle = TextStyle(
    fontSize: 16,
    height: 1.4,
    fontWeight: FontWeight.w700,
    color: bodyColor,
  );

  static ButtonStyle get secondaryButtonStyle => OutlinedButton.styleFrom(
        foregroundColor: secondaryText,
        side: const BorderSide(color: accent, width: 2),
        backgroundColor: buttonFill,
        padding: const EdgeInsets.symmetric(vertical: 12),
        textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w900),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      );

  static ButtonStyle get primaryButtonStyle => ElevatedButton.styleFrom(
        foregroundColor: buttonText,
        backgroundColor: accent,
        elevation: 0,
        padding: const EdgeInsets.symmetric(vertical: 12),
        textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w900),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      );

  /// Confirm dialog: [secondaryLabel] (outline) + [primaryLabel] (amber fill).
  /// Returns `true` when primary is pressed, `false` for secondary, `null` if dismissed.
  static Future<bool?> confirm({
    required BuildContext context,
    required String title,
    required String message,
    required String primaryLabel,
    required String secondaryLabel,
    bool barrierDismissible = true,
  }) {
    return showDialog<bool>(
      context: context,
      barrierDismissible: barrierDismissible,
      builder: (dialogContext) => _KidAlertShell(
        title: title,
        message: message,
        actions: Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: () => Navigator.pop(dialogContext, false),
                style: secondaryButtonStyle,
                child: Text(secondaryLabel),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: ElevatedButton(
                onPressed: () => Navigator.pop(dialogContext, true),
                style: primaryButtonStyle,
                child: Text(primaryLabel),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Single-action info dialog (e.g. "Got it").
  static Future<void> info({
    required BuildContext context,
    required String title,
    required String message,
    String primaryLabel = 'Got it',
  }) {
    return showDialog<void>(
      context: context,
      builder: (dialogContext) => _KidAlertShell(
        title: title,
        message: message,
        actions: SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: () => Navigator.pop(dialogContext),
            style: primaryButtonStyle,
            child: Text(primaryLabel),
          ),
        ),
      ),
    );
  }
}

class _KidAlertShell extends StatelessWidget {
  final String title;
  final String message;
  final Widget actions;

  const _KidAlertShell({
    required this.title,
    required this.message,
    required this.actions,
  });

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: KidDialog.background,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      title: Text(title, style: KidDialog.titleStyle),
      content: Text(message, style: KidDialog.bodyStyle),
      actionsAlignment: MainAxisAlignment.center,
      actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      actions: [actions],
    );
  }
}
