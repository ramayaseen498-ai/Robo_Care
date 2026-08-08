import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../models/robot_state.dart';
import '../../providers/robot_provider.dart';
import '../../widgets/connection_indicator.dart';

/// Detailed read-only view of the robot status reported by the
/// Raspberry Pi.
class RobotStatusScreen extends ConsumerWidget {
  const RobotStatusScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final robot = ref.watch(robotProvider);
    final status = robot.status;

    return Scaffold(
      appBar: AppBar(title: const Text('Robot Status')),
      body: RefreshIndicator(
        onRefresh: () => ref.read(robotProvider.notifier).reconnect(),
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            ConnectionIndicator(connection: robot.connection),
            const SizedBox(height: 16),
            Card(
              child: Column(
                children: [
                  _StatusRow(
                    label: 'State',
                    value: status.state.label,
                    valueColor: _stateColor(context, status.state),
                  ),
                  _StatusRow(
                    label: 'Connection',
                    value: status.connected ? 'Connected' : 'Offline',
                  ),
                  _StatusRow(label: 'Current task', value: status.currentTask ?? 'None'),
                  _StatusRow(
                    label: 'Cleaning mode',
                    value: status.cleaningMode.label,
                  ),
                  if (status.batteryPercent != null)
                    _StatusRow(
                      label: 'Battery',
                      value: '${status.batteryPercent}%',
                    ),
                  _StatusRow(
                    label: 'Camera',
                    value: status.cameraActive ? 'Active' : 'Off',
                  ),
                  _StatusRow(
                    label: 'Talk',
                    value: status.talkActive ? 'Active' : 'Off',
                  ),
                  _StatusRow(
                    label: 'Lullaby',
                    value: status.lullabyActive ? 'Playing' : 'Off',
                  ),
                  _StatusRow(
                    label: 'Baby monitor',
                    value: status.babyMonitorActive ? 'Active' : 'Off',
                  ),
                  _StatusRow(
                    label: 'Cry response',
                    value: status.cryDetectionMode.shortLabel,
                  ),
                  if (status.lastError != null)
                    _StatusRow(
                      label: 'Last error',
                      value: status.lastError!,
                      valueColor: Theme.of(context).colorScheme.error,
                    ),
                ],
              ),
            ),
            if (status.state == RobotState.deepCleaning) ...[
              const SizedBox(height: 16),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Deep Cleaning Progress',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 8),
                      LinearProgressIndicator(
                        value: (status.progressPercent ?? 0) / 100,
                        minHeight: 8,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Zone: ${status.deepCleaningZone ?? '-'}\n'
                        'Objects collected: ${status.objectsCollected ?? 0}\n'
                        'Progress: ${status.progressPercent ?? 0}%',
                      ),
                    ],
                  ),
                ),
              ),
            ],
            const SizedBox(height: 16),
            const _StateLegend(),
          ],
        ),
      ),
    );
  }

  Color? _stateColor(BuildContext context, RobotState state) {
    final scheme = Theme.of(context).colorScheme;
    if (state.isEmergency) return scheme.error;
    if (state.isCleaning) return scheme.tertiary;
    if (state == RobotState.ready) return scheme.primary;
    return null;
  }
}

class _StatusRow extends StatelessWidget {
  const _StatusRow({required this.label, required this.value, this.valueColor});

  final String label;
  final String value;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return ListTile(
      dense: true,
      leading: const Icon(Icons.circle, size: 10),
      title: Text(label, style: textTheme.bodyMedium),
      trailing: Text(
        value,
        style: textTheme.bodyMedium?.copyWith(
          fontWeight: FontWeight.w700,
          color: valueColor,
        ),
      ),
    );
  }
}

class _StateLegend extends StatelessWidget {
  const _StateLegend();

  @override
  Widget build(BuildContext context) {
    const states = [
      'OFFLINE', 'READY', 'SEARCHING', 'APPROACHING_OBJECT', 'PICKING_UP',
      'RETURNING_HOME', 'SEARCHING_BIN', 'APPROACHING_BIN', 'RELEASING_OBJECT',
      'DEEP_CLEANING', 'STOPPED', 'EMERGENCY_STOP', 'ERROR',
    ];
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Possible robot states',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Text(
              states.join(' · '),
              style: Theme.of(context)
                  .textTheme
                  .bodySmall
                  ?.copyWith(color: Theme.of(context).colorScheme.outline),
            ),
          ],
        ),
      ),
    );
  }
}
