import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme.dart';
import '../../core/constants/app_constants.dart';
import '../../providers/camera_provider.dart';
import '../../providers/robot_provider.dart';
import '../../providers/service_providers.dart';
import '../../widgets/emergency_stop_button.dart';
import '../../widgets/hold_to_talk_button.dart';

/// Live camera view with talk, lullaby, full-screen and emergency stop.
///
/// In mock mode the stream area is a clearly-labelled placeholder; the
/// streaming mechanism itself lives behind [CameraService].
class CameraScreen extends ConsumerStatefulWidget {
  const CameraScreen({super.key});

  @override
  ConsumerState<CameraScreen> createState() => _CameraScreenState();
}

class _CameraScreenState extends ConsumerState<CameraScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _startCamera();
    });
  }

  Future<void> _startCamera() async {
    try {
      await ref.read(cameraProvider.notifier).start();
    } on Exception catch (_) {
      // Shown through the camera provider's error state.
    }
  }

  Future<void> _startTalk() async {
    final audio = ref.read(audioServiceProvider);
    final allowed = await audio.requestMicrophonePermission();
    if (!allowed) {
      _showSnack('Microphone permission is required to talk.');
      return;
    }
    await ref.read(robotProvider.notifier).startTalk();
  }

  Future<void> _stopTalk() =>
      ref.read(robotProvider.notifier).stopTalk();

  void _showSnack(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  void _openFullscreen() {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const _FullscreenCamera()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final camera = ref.watch(cameraProvider);
    final robot = ref.watch(robotProvider);
    final status = robot.status;
    final emergency = status.state.isEmergency;
    final lullabyActive = status.lullabyActive;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Camera'),
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => Navigator.of(context).maybePop(),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(child: _buildStreamArea(camera, robot)),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: FilledButton.icon(
                          onPressed: camera.active ? _openFullscreen : null,
                          icon: const Icon(Icons.fullscreen),
                          label: const Text('Full Screen'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: lullabyActive
                            ? FilledButton.icon(
                                onPressed: emergency
                                    ? null
                                    : () => ref
                                        .read(robotProvider.notifier)
                                        .stopLullaby(),
                                icon: const Icon(Icons.stop_circle),
                                label: const Text('Stop Lullaby'),
                              )
                            : FilledButton.icon(
                                onPressed: emergency
                                    ? null
                                    : () => ref
                                        .read(robotProvider.notifier)
                                        .playLullaby(),
                                icon: const Icon(Icons.music_note),
                                label: const Text('Play Lullaby'),
                              ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  HoldToTalkButton(
                    enabled: !emergency && robot.isConnected,
                    onStart: _startTalk,
                    onStop: _stopTalk,
                  ),
                  const SizedBox(height: 16),
                  EmergencyStopButton(
                    busy: robot.pendingCommand == AppConstants.cmdEmergencyStop,
                    onPressed: robot.isConnected
                        ? () => ref.read(robotProvider.notifier).emergencyStop()
                        : () => _showSnack(
                            'Emergency stop could not be sent. The robot is offline.'),
                  ),
                  if (emergency) ...[
                    const SizedBox(height: 8),
                    OutlinedButton.icon(
                      onPressed: robot.isConnected
                          ? () => ref.read(robotProvider.notifier).resetEmergency()
                          : null,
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
                  ],
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    onPressed: () => Navigator.of(context).maybePop(),
                    icon: const Icon(Icons.cameraswitch_outlined),
                    label: const Text('Close Camera'),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size.fromHeight(56),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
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

  Widget _buildStreamArea(CameraState camera, RobotUiState robot) {
    if (camera.loading) {
      return const _StreamContainer(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 16),
            Text('Connecting to camera...'),
          ],
        ),
      );
    }
    if (camera.error != null) {
      return _StreamContainer(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 48, color: AppTheme.danger),
            const SizedBox(height: 12),
            Text(
              camera.error!,
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppTheme.danger),
            ),
            const SizedBox(height: 12),
            FilledButton(onPressed: _startCamera, child: const Text('Retry')),
          ],
        ),
      );
    }
    if (!camera.active) {
      return const _StreamContainer(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.videocam_off, size: 48),
            SizedBox(height: 12),
            Text('Camera is off'),
          ],
        ),
      );
    }
    return _StreamContainer(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.videocam, size: 56),
          const SizedBox(height: 12),
          const Text(
            'Live camera feed',
            style: TextStyle(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 4),
          Text(
            'Stream placeholder (mock mode)',
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: 8),
          Text(
            'Connection state: ${robot.isConnected ? 'Connected' : 'Disconnected'}',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}

class _StreamContainer extends StatelessWidget {
  const _StreamContainer({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(16),
      width: double.infinity,
      decoration: BoxDecoration(
        color: const Color(0xFF121212),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Center(
        child: DefaultTextStyle(
          style: const TextStyle(color: Colors.white70),
          child: child,
        ),
      ),
    );
  }
}

class _FullscreenCamera extends StatelessWidget {
  const _FullscreenCamera();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Stack(
          children: [
            Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: const [
                  Icon(Icons.videocam, size: 72, color: Colors.white54),
                  SizedBox(height: 16),
                  Text(
                    'Live camera feed (full screen)',
                    style: TextStyle(color: Colors.white70),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Stream placeholder (mock mode)',
                    style: TextStyle(color: Colors.white38),
                  ),
                ],
              ),
            ),
            Positioned(
              top: 8,
              right: 8,
              child: IconButton(
                icon: const Icon(Icons.close, color: Colors.white),
                onPressed: () => Navigator.of(context).maybePop(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
