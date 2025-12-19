import 'package:flutter/material.dart';

class PrimaryButton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;
  final bool loading;
  final IconData? icon;
  final bool isSecondary;

  const PrimaryButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.loading = false,
    this.icon,
    this.isSecondary = false,
  });

  @override
  Widget build(BuildContext context) {
    final btnOnPressed = loading ? null : onPressed;

    final child = loading
        ? const SizedBox(
            width: 22,
            height: 22,
            child: CircularProgressIndicator(strokeWidth: 2),
          )
        : Text(text, textAlign: TextAlign.center);

    final style = isSecondary
        ? OutlinedButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            minimumSize: const Size.fromHeight(48),
          )
        : FilledButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            minimumSize: const Size.fromHeight(48),
          );

    if (isSecondary) {
      return icon == null
          ? OutlinedButton(onPressed: btnOnPressed, style: style, child: child)
          : OutlinedButton.icon(
              onPressed: btnOnPressed,
              style: style,
              icon: Icon(icon, size: 18),
              label: child,
            );
    }

    return icon == null
        ? FilledButton(onPressed: btnOnPressed, style: style, child: child)
        : FilledButton.icon(
            onPressed: btnOnPressed,
            style: style,
            icon: Icon(icon, size: 18),
            label: child,
          );
  }
}
