import 'package:flutter/material.dart';

/// A large command button with loading and disabled states.
class CommandButton extends StatelessWidget {
  const CommandButton({
    super.key,
    required this.label,
    required this.icon,
    required this.onPressed,
    this.enabled = true,
    this.busy = false,
    this.style,
    this.outlined = false,
  });

  final String label;
  final IconData icon;
  final VoidCallback? onPressed;
  final bool enabled;
  final bool busy;
  final ButtonStyle? style;
  final bool outlined;

  @override
  Widget build(BuildContext context) {
    final canTap = enabled && !busy && onPressed != null;
    final child = busy
        ? const SizedBox(
            width: 22,
            height: 22,
            child: CircularProgressIndicator(strokeWidth: 2.5),
          )
        : Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 22),
              const SizedBox(width: 10),
              Flexible(child: Text(label, textAlign: TextAlign.center)),
            ],
          );

    if (outlined) {
      return OutlinedButton(
        onPressed: canTap ? onPressed : null,
        style: style,
        child: child,
      );
    }
    return FilledButton(
      onPressed: canTap ? onPressed : null,
      style: style,
      child: child,
    );
  }
}
