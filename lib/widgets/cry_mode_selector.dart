import 'package:flutter/material.dart';

import '../models/cry_detection_mode.dart';

/// Radio selector for the baby-cry response mode with explanations.
class CryModeSelector extends StatelessWidget {
  const CryModeSelector({
    super.key,
    required this.mode,
    required this.onChanged,
    this.enabled = true,
  });

  final CryDetectionMode mode;
  final ValueChanged<CryDetectionMode>? onChanged;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _CryModeTile(
          mode: CryDetectionMode.manual,
          selected: mode == CryDetectionMode.manual,
          enabled: enabled,
          onChanged: onChanged,
        ),
        const SizedBox(height: 8),
        _CryModeTile(
          mode: CryDetectionMode.autoLullaby,
          selected: mode == CryDetectionMode.autoLullaby,
          enabled: enabled,
          onChanged: onChanged,
        ),
      ],
    );
  }
}

class _CryModeTile extends StatelessWidget {
  const _CryModeTile({
    required this.mode,
    required this.selected,
    required this.enabled,
    required this.onChanged,
  });

  final CryDetectionMode mode;
  final bool selected;
  final bool enabled;
  final ValueChanged<CryDetectionMode>? onChanged;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;

    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: enabled && onChanged != null ? () => onChanged!(mode) : null,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: selected ? scheme.primary : scheme.outlineVariant,
            width: selected ? 2 : 1,
          ),
          color: selected ? scheme.primary.withValues(alpha: 0.08) : null,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              selected ? Icons.radio_button_checked : Icons.radio_button_off,
              color: enabled
                  ? (selected ? scheme.primary : scheme.outline)
                  : scheme.outlineVariant,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    mode.label,
                    style: textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: enabled ? null : scheme.outline,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    mode.explanation,
                    style: textTheme.bodySmall?.copyWith(
                      color: enabled ? null : scheme.outline,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
