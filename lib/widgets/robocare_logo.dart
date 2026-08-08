import 'package:flutter/material.dart';

import '../app/theme.dart';

/// Stylised RoboCare logo: a rounded robot tile with the wordmark.
///
/// [light] renders the logo in white for use on the brand-coloured
/// splash background.
class RoboCareLogo extends StatelessWidget {
  const RoboCareLogo({super.key, this.size = 120, this.light = false});

  final double size;
  final bool light;

  @override
  Widget build(BuildContext context) {
    final foreground = light ? Colors.white : Theme.of(context).colorScheme.primary;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            gradient: light
                ? LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Colors.white.withValues(alpha: 0.28),
                      Colors.white.withValues(alpha: 0.10),
                    ],
                  )
                : LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Theme.of(context).colorScheme.primary,
                      AppTheme.seedColor,
                    ],
                  ),
            borderRadius: BorderRadius.circular(size * 0.28),
            boxShadow: light
                ? [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.12),
                      blurRadius: 20,
                      offset: const Offset(0, 8),
                    ),
                  ]
                : null,
          ),
          child: Icon(Icons.smart_toy, size: size * 0.55, color: foreground),
        ),
        const SizedBox(height: 20),
        Text(
          'RoboCare',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: size * 0.24,
            fontWeight: FontWeight.w800,
            letterSpacing: 1.2,
            color: light
                ? Colors.white
                : Theme.of(context).colorScheme.onSurface,
          ),
        ),
      ],
    );
  }
}
