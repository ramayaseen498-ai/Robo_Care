import 'package:flutter/material.dart';

import '../app/theme.dart';
import '../models/cleaning_mode.dart';
import '../models/robot_state.dart';
import '../models/robot_status.dart';

/// Compact summary card shown on the home dashboard.
class RobotStatusCard extends StatelessWidget {
  const RobotStatusCard({super.key, required this.status});

  final RobotStatus status;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    final stateColor = status.state.isEmergency
        ? AppTheme.danger
        : status.state.isCleaning
            ? AppTheme.warning
            : status.connected
                ? AppTheme.success
                : AppTheme.danger;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.smart_toy, color: stateColor),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Status: ${status.state.label}',
                    style: textTheme.titleMedium?.copyWith(
                      color: stateColor,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                if (status.batteryPercent != null)
                  Row(
                    children: [
                      const Icon(Icons.battery_full, size: 18),
                      const SizedBox(width: 4),
                      Text('${status.batteryPercent}%',
                          style: textTheme.bodyMedium),
                    ],
                  ),
              ],
            ),
            const SizedBox(height: 12),
            _InfoRow(
              icon: Icons.cleaning_services,
              label: 'Current task',
              value: status.currentTask ??
                  (status.cleaningMode == CleaningMode.deep
                      ? 'Deep cleaning'
                      : status.state.isCleaning
                          ? 'Cleaning'
                          : 'None'),
            ),
            _InfoRow(
              icon: Icons.child_care,
              label: 'Baby monitor',
              value: status.babyMonitorActive ? 'Active' : 'Off',
              valueColor: status.babyMonitorActive
                  ? AppTheme.success
                  : textTheme.bodyMedium?.color,
            ),
            _InfoRow(
              icon: Icons.music_note,
              label: 'Lullaby',
              value: status.lullabyActive ? 'Playing' : 'Off',
              valueColor: status.lullabyActive
                  ? Theme.of(context).colorScheme.primary
                  : textTheme.bodyMedium?.color,
            ),
            if (status.state == RobotState.deepCleaning &&
                status.progressPercent != null) ...[
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: (status.progressPercent ?? 0) / 100,
                  minHeight: 8,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Zone ${status.deepCleaningZone ?? '-'} · '
                '${status.objectsCollected ?? 0} objects · '
                '${status.progressPercent}%',
                style: textTheme.bodySmall,
              ),
            ],
            if (status.lastError != null) ...[
              const SizedBox(height: 8),
              Text(
                status.lastError!,
                style: textTheme.bodySmall?.copyWith(color: AppTheme.danger),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
    this.valueColor,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          Icon(icon, size: 18, color: textTheme.bodySmall?.color),
          const SizedBox(width: 8),
          Text(label, style: textTheme.bodyMedium),
          const Spacer(),
          Text(
            value,
            style: textTheme.bodyMedium
                ?.copyWith(color: valueColor, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}
