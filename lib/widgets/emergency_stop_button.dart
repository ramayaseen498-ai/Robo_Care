import 'package:flutter/material.dart';

import '../app/theme.dart';

/// Highly visible emergency stop control.
///
/// Always rendered in red and kept enabled so it can be pressed at any
/// time, even when the robot connection looks lost.
class EmergencyStopButton extends StatelessWidget {
  const EmergencyStopButton({
    super.key,
    required this.onPressed,
    this.busy = false,
    this.compact = false,
  });

  final VoidCallback? onPressed;
  final bool busy;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final active = busy || onPressed != null;
    final foreground = active ? Colors.white : AppTheme.danger;

    return SizedBox(
      width: double.infinity,
      height: compact ? 52 : 68,
      child: Material(
        color: active ? AppTheme.danger : AppTheme.danger.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: onPressed,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.stop_circle, color: foreground, size: compact ? 26 : 32),
              const SizedBox(width: 12),
              Text(
                busy ? 'SENDING EMERGENCY STOP...' : 'EMERGENCY STOP',
                style: TextStyle(
                  color: foreground,
                  fontWeight: FontWeight.w800,
                  fontSize: compact ? 15 : 17,
                  letterSpacing: 0.5,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
