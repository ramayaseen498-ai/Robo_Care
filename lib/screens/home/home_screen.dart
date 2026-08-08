import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/routes.dart';
import '../../app/theme.dart';
import '../../core/constants/app_constants.dart';
import '../../providers/robot_provider.dart';
import '../../widgets/command_button.dart';
import '../../widgets/connection_indicator.dart';
import '../../widgets/emergency_stop_button.dart';
import '../../widgets/hold_to_talk_button.dart';
import '../../widgets/robot_status_card.dart';

/// Main dashboard: robot status, cleaning controls, emergency stop and
/// quick access to camera, talk, lullaby and status screens.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final robot = ref.watch(robotProvider);
    final status = robot.status;
    final busy = robot.isBusy;
    final connected = robot.isConnected;

    ref.listen<RobotUiState>(robotProvider, (previous, next) {
      if (previous == null) return;
      if (next.lastCommandFailed && !previous.lastCommandFailed) {
        _showSnack(context, next.lastError ?? 'Command failed.');
      } else if (previous.pendingCommand != null &&
          next.pendingCommand == null &&
          !next.lastCommandFailed) {
        _showSnack(context, 'Command accepted.');
      }
    });

    final emergency = status.state.isEmergency;
    final cleaning = status.state.isCleaning;
    final idle = status.state.isIdle;
    final lullabyActive = status.lullabyActive;
    final offline = !connected;

    final canOperate = connected && !busy && !emergency;
    final canStartCleaning = canOperate && idle;
    final canStop = canOperate && cleaning;
    final canPlayLullaby = canOperate && !lullabyActive;
    final canStopLullaby = canOperate && lullabyActive;
    final canResetEmergency = emergency && connected && !busy;

    final notifier = ref.read(robotProvider.notifier);

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'RoboCare',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
        actions: [
          IconButton(
            tooltip: 'Baby Monitor',
            onPressed: () => Navigator.pushNamed(context, AppRoutes.babyMonitor),
            icon: const Icon(Icons.child_care),
          ),
          IconButton(
            tooltip: 'Settings',
            onPressed: () => Navigator.pushNamed(context, AppRoutes.settings),
            icon: const Icon(Icons.settings),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(
              AppConstants.appTagline,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.outline,
                  ),
            ),
            const SizedBox(height: 12),
            ConnectionIndicator(
              connection: robot.connection,
              error: robot.lastError,
            ),
            const SizedBox(height: 12),
            if (busy)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Row(
                  children: [
                    const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Sending ${robot.pendingCommand}...',
                      style: Theme.of(context)
                          .textTheme
                          .bodyMedium
                          ?.copyWith(color: AppTheme.warning),
                    ),
                  ],
                ),
              ),
            GestureDetector(
              onTap: () => Navigator.pushNamed(context, AppRoutes.robotStatus),
              child: RobotStatusCard(status: status),
            ),
            const SizedBox(height: 16),

            if (emergency) ...[
              const _EmergencyBanner(),
              const SizedBox(height: 16),
            ],

            CommandButton(
              label: 'Start Cleaning',
              icon: Icons.cleaning_services,
              enabled: canStartCleaning,
              busy: robot.pendingCommand == AppConstants.cmdStartCleaning,
              onPressed: notifier.startCleaning,
            ),
            const SizedBox(height: 12),
            CommandButton(
              label: 'Deep Cleaning',
              icon: Icons.auto_awesome,
              enabled: canStartCleaning,
              busy: robot.pendingCommand == AppConstants.cmdStartDeepCleaning,
              onPressed: notifier.startDeepCleaning,
            ),
            if (canStop || cleaning) ...[
              const SizedBox(height: 12),
              CommandButton(
                label: 'Stop',
                icon: Icons.stop,
                enabled: canStop,
                busy: robot.pendingCommand == AppConstants.cmdStop,
                onPressed: notifier.stop,
              ),
            ],
            const SizedBox(height: 16),

            Row(
              children: [
                Expanded(
                  child: CommandButton(
                    label: 'Camera',
                    icon: Icons.videocam,
                    enabled: canOperate || emergency,
                    busy: false,
                    onPressed: () =>
                        Navigator.pushNamed(context, AppRoutes.camera),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: lullabyActive
                      ? CommandButton(
                          label: 'Stop Lullaby',
                          icon: Icons.stop_circle,
                          enabled: canStopLullaby,
                          busy: robot.pendingCommand == AppConstants.cmdStopLullaby,
                          onPressed: notifier.stopLullaby,
                        )
                      : CommandButton(
                          label: 'Play Lullaby',
                          icon: Icons.music_note,
                          enabled: canPlayLullaby,
                          busy:
                              robot.pendingCommand == AppConstants.cmdPlayLullaby,
                          onPressed: notifier.playLullaby,
                        ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            HoldToTalkButton(
              enabled: canOperate,
              onStart: notifier.startTalk,
              onStop: notifier.stopTalk,
            ),
            const SizedBox(height: 16),

            EmergencyStopButton(
              busy: robot.pendingCommand == AppConstants.cmdEmergencyStop,
              onPressed: connected
                  ? notifier.emergencyStop
                  : () {
                      _showSnack(context,
                          'Emergency stop could not be sent. The robot is offline.');
                    },
            ),

            if (emergency) ...[
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: canResetEmergency ? notifier.resetEmergency : null,
                icon: const Icon(Icons.restart_alt),
                label: const Text('Reset Emergency Stop'),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(56),
                  foregroundColor: AppTheme.danger,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Movement and task controls stay disabled until you reset the '
                'robot.',
                textAlign: TextAlign.center,
                style: Theme.of(context)
                    .textTheme
                    .bodySmall
                    ?.copyWith(color: AppTheme.danger),
              ),
            ],

            if (offline && !emergency) ...[
              const SizedBox(height: 16),
              Text(
                'Robot movement commands are disabled while offline.',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.outline,
                    ),
              ),
            ],
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  void _showSnack(BuildContext context, String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }
}

class _EmergencyBanner extends StatelessWidget {
  const _EmergencyBanner();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppTheme.danger,
        borderRadius: BorderRadius.circular(12),
      ),
      child: const Row(
        children: [
          Icon(Icons.warning_amber_rounded, color: Colors.white),
          SizedBox(width: 10),
          Expanded(
            child: Text(
              'EMERGENCY STOP ACTIVE\nMovement and task controls are disabled.',
              style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
}
