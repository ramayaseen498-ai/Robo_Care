import 'package:flutter/material.dart';

import '../app/theme.dart';

class HoldToTalkButton extends StatefulWidget {
  const HoldToTalkButton({
    super.key,
    required this.onStart,
    required this.onStop,
    this.enabled = true,
    this.label = 'Talk to Baby',
  });

  final Future<void> Function() onStart;
  final Future<void> Function() onStop;
  final bool enabled;
  final String label;

  @override
  State<HoldToTalkButton> createState() => _HoldToTalkButtonState();
}

class _HoldToTalkButtonState extends State<HoldToTalkButton> {
  bool _talking = false;
  bool _busy = false;

  Future<void> _toggleTalk() async {
    if (!widget.enabled || _busy) return;

    setState(() {
      _busy = true;
    });

    try {
      if (_talking) {
        await widget.onStop();

        if (mounted) {
          setState(() {
            _talking = false;
          });
        }
      } else {
        await widget.onStart();

        if (mounted) {
          setState(() {
            _talking = true;
          });
        }
      }
    } finally {
      if (mounted) {
        setState(() {
          _busy = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final background = _talking
        ? AppTheme.danger
        : Theme.of(context).colorScheme.primary;

    return SizedBox(
      height: 64,
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed: widget.enabled ? _toggleTalk : null,
        style: ElevatedButton.styleFrom(
          backgroundColor: background,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
        ),
        icon: Icon(
          _talking ? Icons.mic : Icons.mic_none,
          size: 26,
        ),
        label: Text(
          _busy
              ? 'Connecting...'
              : _talking
              ? 'Talking Through Robot\nTap to Stop'
              : '${widget.label}\nTap to Start',
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: 14,
          ),
        ),
      ),
    );
  }
}