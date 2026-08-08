import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/routes.dart';
import '../../app/theme.dart';
import '../../core/constants/app_constants.dart';
import '../../providers/baby_monitor_provider.dart';
import '../../providers/robot_provider.dart';
import '../../providers/service_providers.dart';
import '../../widgets/cry_mode_selector.dart';
import '../../widgets/hold_to_talk_button.dart';

/// Baby monitor settings: cry-response mode, monitoring state, cry event
/// history, the developer-only "Simulate Baby Cry" control and the
/// monitoring disclaimer.
class BabyMonitorScreen extends ConsumerWidget {
  const BabyMonitorScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final robot = ref.watch(robotProvider);
    final status = robot.status;
    final mode = ref.watch(babyMonitorProvider);
    final canOperate = robot.isConnected && !robot.isBusy && !status.state.isEmergency;

    void showSnack(String message) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(message)));
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Baby Monitor')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: SwitchListTile(
              value: status.babyMonitorActive,
              onChanged: canOperate
                  ? (value) =>
                      ref.read(robotProvider.notifier).setBabyMonitorActive(value)
                  : null,
              title: const Text('Baby cry monitoring'),
              subtitle: const Text(
                  'RoboCare listens for crying while monitoring is on.'),
              secondary: const Icon(Icons.child_care),
            ),
          ),
          const SizedBox(height: 16),

          Text(
            'Baby Cry Response',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
          ),
          const SizedBox(height: 8),
          CryModeSelector(
            mode: mode,
            enabled: canOperate,
            onChanged: (value) =>
                ref.read(babyMonitorProvider.notifier).setMode(value),
          ),
          const SizedBox(height: 16),

          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Latest detection',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  if (robot.cryingDetected)
                    Row(
                      children: [
                        const Icon(Icons.warning_amber, color: AppTheme.danger),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Crying detected${robot.cryConfidence != null ? ' (${(robot.cryConfidence! * 100).round()}% confidence)' : ''} '
                            '${robot.lastCryDetectedAt != null ? 'at ${_formatTime(robot.lastCryDetectedAt!)}' : ''}',
                            style: const TextStyle(
                              color: AppTheme.danger,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    )
                  else
                    const Text(
                      'No recent crying detected.',
                      style: TextStyle(color: Colors.black54),
                    ),
                  const SizedBox(height: 8),
                  Text(
                    'Status: ${status.babyMonitorActive ? 'Monitoring active' : 'Monitoring off'}'
                    ' · Response: ${status.cryDetectionMode.label}',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          Card(
            color: Theme.of(context).colorScheme.surfaceContainerHighest,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.developer_mode, size: 20),
                      const SizedBox(width: 8),
                      Text(
                        'Developer',
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Simulates a confirmed baby-cry event so the full '
                    'notification flow can be tested without the Raspberry Pi.',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.tonalIcon(
                      onPressed: canOperate
                          ? () =>
                              ref.read(robotProvider.notifier).simulateBabyCry()
                          : null,
                      icon: const Icon(Icons.hearing),
                      label: const Text('Simulate Baby Cry'),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () =>
                      Navigator.pushNamed(context, AppRoutes.camera),
                  icon: const Icon(Icons.videocam),
                  label: const Text('Open Camera'),
                  style: OutlinedButton.styleFrom(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: status.lullabyActive
                    ? OutlinedButton.icon(
                        onPressed: canOperate
                            ? () => ref
                                .read(robotProvider.notifier)
                                .stopLullaby()
                            : null,
                        icon: const Icon(Icons.stop_circle),
                        label: const Text('Stop Lullaby'),
                        style: OutlinedButton.styleFrom(
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                      )
                    : OutlinedButton.icon(
                        onPressed: canOperate
                            ? () => ref
                                .read(robotProvider.notifier)
                                .playLullaby()
                            : null,
                        icon: const Icon(Icons.music_note),
                        label: const Text('Play Lullaby'),
                        style: OutlinedButton.styleFrom(
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                      ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          HoldToTalkButton(
            enabled: canOperate,
            onStart: () async {
              final audio = ref.read(audioServiceProvider);
              final allowed = await audio.requestMicrophonePermission();
              if (!allowed) {
                showSnack('Microphone permission is required to talk.');
                return;
              }
              await ref.read(robotProvider.notifier).startTalk();
            },
            onStop: () => ref.read(robotProvider.notifier).stopTalk(),
          ),
          const SizedBox(height: 24),

          Text(
            AppConstants.disclaimer,
            style: Theme.of(context)
                .textTheme
                .bodySmall
                ?.copyWith(color: Theme.of(context).colorScheme.outline),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  String _formatTime(DateTime time) {
    final local = time.toLocal();
    String two(int v) => v.toString().padLeft(2, '0');
    return '${two(local.hour)}:${two(local.minute)}:${two(local.second)}';
  }
}
