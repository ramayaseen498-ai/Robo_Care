import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mjpeg_stream/mjpeg_stream.dart';

import '../../app/theme.dart';
import '../../core/constants/app_constants.dart';
import '../../providers/camera_provider.dart';
import '../../providers/robot_provider.dart';
import '../../providers/service_providers.dart';
import '../../widgets/emergency_stop_button.dart';
import '../../widgets/hold_to_talk_button.dart';

/// Live camera view with talk, lullaby, full-screen,
/// manual movement controls, and emergency stop.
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
      ..showSnackBar(
        SnackBar(
          content: Text(message),
        ),
      );
  }

  // ============================================================
  // MANUAL MOVEMENT
  // ============================================================

  Future<void> _startManualMovement(String command) async {
    final robot = ref.read(robotProvider);

    if (!robot.isConnected) {
      _showSnack('Robot is offline.');
      return;
    }

    if (robot.status.state.isEmergency) {
      _showSnack(
        'Reset Emergency Stop before moving the robot.',
      );
      return;
    }

    await ref
        .read(robotProvider.notifier)
        .manualMove(command);
  }

  Future<void> _stopManualMovement() async {
    final robot = ref.read(robotProvider);

    if (!robot.isConnected) {
      return;
    }

    await ref
        .read(robotProvider.notifier)
        .manualMove('STOP');
  }

  // ============================================================
  // CLOSE CAMERA
  // ============================================================

  Future<void> _closeCamera() async {
    // Make sure the robot is not left moving.
    await _stopManualMovement();

    if (!mounted) return;

    Navigator.of(context).maybePop();
  }

  // ============================================================
  // MOVEMENT BUTTON
  // ============================================================

  Widget _movementButton({
    required IconData icon,
    required String command,
    required bool enabled,
  }) {
    return Listener(
      onPointerDown: enabled
          ? (_) {
        _startManualMovement(command);
      }
          : null,
      onPointerUp: enabled
          ? (_) {
        _stopManualMovement();
      }
          : null,
      onPointerCancel: enabled
          ? (_) {
        _stopManualMovement();
      }
          : null,
      child: Container(
        width: 48,
        height: 48,
        decoration: BoxDecoration(
          color: enabled
              ? AppTheme.seedColor
              : Colors.grey.shade600,
          borderRadius: BorderRadius.circular(12),
          boxShadow: const [
            BoxShadow(
              color: Colors.black26,
              blurRadius: 4,
            ),
          ],
        ),
        child: Icon(
          icon,
          color: Colors.white,
          size: 30,
        ),
      ),
    );
  }

  // ============================================================
  // MOVEMENT CONTROL LAYOUT
  // ============================================================

  Widget _buildMovementControls({
    required bool enabled,
  }) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // FORWARD
        _movementButton(
          icon: Icons.keyboard_arrow_up,
          command: 'FORWARD',
          enabled: enabled,
        ),

        const SizedBox(height: 4),

        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            // LEFT
            _movementButton(
              icon: Icons.keyboard_arrow_left,
              command: 'LEFT',
              enabled: enabled,
            ),

            const SizedBox(width: 52),

            // RIGHT
            _movementButton(
              icon: Icons.keyboard_arrow_right,
              command: 'RIGHT',
              enabled: enabled,
            ),
          ],
        ),

        const SizedBox(height: 4),

        // BACKWARD
        _movementButton(
          icon: Icons.keyboard_arrow_down,
          command: 'BACKWARD',
          enabled: enabled,
        ),
      ],
    );
  }

  // ============================================================
  // FULLSCREEN
  // ============================================================

  void _openFullscreen() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => const _FullscreenCamera(),
      ),
    );
  }

  // ============================================================
  // BUILD
  // ============================================================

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

          // Stop the robot before leaving.
          onPressed: _closeCamera,
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            // ====================================================
            // CAMERA + MOVEMENT CONTROLS
            // ====================================================

            Expanded(
              child: Stack(
                children: [
                  Positioned.fill(
                    child: _buildStreamArea(
                      camera,
                      robot,
                    ),
                  ),

                  // Movement buttons over camera.
                  Positioned(
                    right: 28,
                    bottom: 28,
                    child: _buildMovementControls(
                      enabled:
                      robot.isConnected &&
                          !emergency,
                    ),
                  ),
                ],
              ),
            ),

            // ====================================================
            // CAMERA ACTION BUTTONS
            // ====================================================

            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: FilledButton.icon(
                          onPressed: camera.active
                              ? _openFullscreen
                              : null,
                          icon: const Icon(
                            Icons.fullscreen,
                          ),
                          label: const Text(
                            'Full Screen',
                          ),
                        ),
                      ),

                      const SizedBox(width: 12),

                      Expanded(
                        child: lullabyActive
                            ? FilledButton.icon(
                          onPressed: emergency
                              ? null
                              : () => ref
                              .read(
                            robotProvider
                                .notifier,
                          )
                              .stopLullaby(),
                          icon: const Icon(
                            Icons.stop_circle,
                          ),
                          label: const Text(
                            'Stop Lullaby',
                          ),
                        )
                            : FilledButton.icon(
                          onPressed: emergency
                              ? null
                              : () => ref
                              .read(
                            robotProvider
                                .notifier,
                          )
                              .playLullaby(),
                          icon: const Icon(
                            Icons.music_note,
                          ),
                          label: const Text(
                            'Play Lullaby',
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 12),

                  // =================================================
                  // TALK TO BABY
                  // =================================================

                  HoldToTalkButton(
                    enabled:
                    !emergency &&
                        robot.isConnected,
                    onStart: _startTalk,
                    onStop: _stopTalk,
                  ),

                  const SizedBox(height: 16),

                  // =================================================
                  // EMERGENCY STOP
                  // =================================================

                  EmergencyStopButton(
                    busy: robot.pendingCommand ==
                        AppConstants.cmdEmergencyStop,
                    onPressed: robot.isConnected
                        ? () => ref
                        .read(
                      robotProvider.notifier,
                    )
                        .emergencyStop()
                        : () => _showSnack(
                      'Emergency stop could not be sent. '
                          'The robot is offline.',
                    ),
                  ),

                  if (emergency) ...[
                    const SizedBox(height: 8),

                    OutlinedButton.icon(
                      onPressed: robot.isConnected
                          ? () => ref
                          .read(
                        robotProvider.notifier,
                      )
                          .resetEmergency()
                          : null,
                      icon: const Icon(
                        Icons.restart_alt,
                      ),
                      label: const Text(
                        'Reset Emergency Stop',
                      ),
                      style: OutlinedButton.styleFrom(
                        minimumSize:
                        const Size.fromHeight(56),
                        foregroundColor:
                        AppTheme.danger,
                        shape: RoundedRectangleBorder(
                          borderRadius:
                          BorderRadius.circular(16),
                        ),
                      ),
                    ),
                  ],

                  const SizedBox(height: 12),

                  // =================================================
                  // CLOSE CAMERA
                  // =================================================

                  OutlinedButton.icon(
                    onPressed: _closeCamera,
                    icon: const Icon(
                      Icons.cameraswitch_outlined,
                    ),
                    label: const Text(
                      'Close Camera',
                    ),
                    style: OutlinedButton.styleFrom(
                      minimumSize:
                      const Size.fromHeight(56),
                      shape: RoundedRectangleBorder(
                        borderRadius:
                        BorderRadius.circular(16),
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

  // ============================================================
  // CAMERA STREAM
  // ============================================================

  Widget _buildStreamArea(
      CameraState camera,
      RobotUiState robot,
      ) {
    if (camera.loading) {
      return const _StreamContainer(
        child: Column(
          mainAxisAlignment:
          MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 16),
            Text(
              'Connecting to camera...',
            ),
          ],
        ),
      );
    }

    if (camera.error != null) {
      return _StreamContainer(
        child: Column(
          mainAxisAlignment:
          MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.error_outline,
              size: 48,
              color: AppTheme.danger,
            ),
            const SizedBox(height: 12),
            Text(
              camera.error!,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppTheme.danger,
              ),
            ),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: _startCamera,
              child: const Text('Retry'),
            ),
          ],
        ),
      );
    }

    if (!camera.active) {
      return const _StreamContainer(
        child: Column(
          mainAxisAlignment:
          MainAxisAlignment.center,
          children: [
            Icon(
              Icons.videocam_off,
              size: 48,
            ),
            SizedBox(height: 12),
            Text('Camera is off'),
          ],
        ),
      );
    }

    final streamUrl =
        ref.read(cameraServiceProvider).streamUrl;

    return _StreamContainer(
      child: ClipRRect(
        borderRadius:
        BorderRadius.circular(16),
        child: MJPEGStreamScreen(
          streamUrl: streamUrl,
          width: double.infinity,
          height: double.infinity,
          fit: BoxFit.contain,
          showLiveIcon: false,
        ),
      ),
    );
  }
}

// ================================================================
// STREAM CONTAINER
// ================================================================

class _StreamContainer extends StatelessWidget {
  const _StreamContainer({
    required this.child,
  });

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
          style: const TextStyle(
            color: Colors.white70,
          ),
          child: child,
        ),
      ),
    );
  }
}

// ================================================================
// FULLSCREEN CAMERA
// ================================================================

class _FullscreenCamera extends StatelessWidget {
  const _FullscreenCamera();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Stack(
          children: [
            const Center(
              child: Column(
                mainAxisAlignment:
                MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.videocam,
                    size: 72,
                    color: Colors.white54,
                  ),
                  SizedBox(height: 16),
                  Text(
                    'Live camera feed (full screen)',
                    style: TextStyle(
                      color: Colors.white70,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Stream placeholder (mock mode)',
                    style: TextStyle(
                      color: Colors.white38,
                    ),
                  ),
                ],
              ),
            ),
            Positioned(
              top: 8,
              right: 8,
              child: IconButton(
                icon: const Icon(
                  Icons.close,
                  color: Colors.white,
                ),
                onPressed: () =>
                    Navigator.of(context).maybePop(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}