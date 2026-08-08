import 'package:flutter/material.dart';

import '../app/theme.dart';

/// Push-to-talk control: hold to talk, release to stop.
///
/// Clearly shows when the phone microphone is active.
class HoldToTalkButton extends StatefulWidget {
  const HoldToTalkButton({
    super.key,
    required this.onStart,
    required this.onStop,
    this.enabled = true,
    this.label = 'Hold to Talk',
  });

  final Future<void> Function() onStart;
  final Future<void> Function() onStop;
  final bool enabled;
  final String label;

  @override
  State<HoldToTalkButton> createState() => _HoldToTalkButtonState();
}

class _HoldToTalkButtonState extends State<HoldToTalkButton> {
  bool _pressed = false;
  bool _sending = false;

  Future<void> _handlePress() async {
    if (!widget.enabled || _pressed || _sending) return;
    setState(() {
      _pressed = true;
      _sending = true;
    });
    try {
      await widget.onStart();
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  Future<void> _handleRelease() async {
    if (!_pressed) return;
    setState(() => _pressed = false);
    await widget.onStop();
  }

  @override
  Widget build(BuildContext context) {
    final active = _pressed;
    final color = active ? Colors.white : Theme.of(context).colorScheme.primary;
    final background = active
        ? AppTheme.danger
        : Theme.of(context).colorScheme.primary;

    return Listener(
      onPointerDown: (_) => _handlePress(),
      onPointerUp: (_) => _handleRelease(),
      onPointerCancel: (_) => _handleRelease(),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 120),
        height: 64,
        decoration: BoxDecoration(
          color: widget.enabled ? background : Colors.grey.shade300,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              active ? Icons.mic : Icons.mic_none,
              color: widget.enabled ? color : Colors.grey.shade500,
              size: 26,
            ),
            const SizedBox(width: 10),
            Flexible(
              child: Text(
                active
                    ? 'Microphone Active\nSpeaking Through Robot'
                    : _sending
                        ? 'Connecting...'
                        : widget.label,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: widget.enabled ? color : Colors.grey.shade500,
                  fontWeight: FontWeight.w700,
                  fontSize: 14,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
