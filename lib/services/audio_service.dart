import 'package:permission_handler/permission_handler.dart';

import '../core/network/robot_config.dart';

/// Contract for audio features: push-to-talk and lullaby playback.
///
/// Basic talk/lullaby commands are handled by the robot API service.
/// This service is the seam where real microphone/speaker streaming will
/// be integrated on a future milestone.
abstract class AudioService {
  Future<bool> requestMicrophonePermission();
  Future<void> startTalk();
  Future<void> stopTalk();
  Future<void> playLullaby();
  Future<void> stopLullaby();
  void dispose();
}

/// Development audio service - always "allowed" with no real streaming.
class MockAudioService implements AudioService {
  @override
  Future<bool> requestMicrophonePermission() async => true;

  @override
  Future<void> startTalk() async {}

  @override
  Future<void> stopTalk() async {}

  @override
  Future<void> playLullaby() async {}

  @override
  Future<void> stopLullaby() async {}

  @override
  void dispose() {}
}

/// Requests microphone permission and will host the real streaming
/// implementation on a future milestone.
class RobotAudioService implements AudioService {
  RobotAudioService({required this.config});

  final RobotConfig config;

  @override
  Future<bool> requestMicrophonePermission() async {
    final status = await Permission.microphone.request();
    return status.isGranted;
  }

  @override
  Future<void> startTalk() async {
    // Two-way voice streaming integration lands here.
    throw UnimplementedError('Two-way audio streaming is not implemented yet.');
  }

  @override
  Future<void> stopTalk() async {}

  @override
  Future<void> playLullaby() async {}

  @override
  Future<void> stopLullaby() async {}

  @override
  void dispose() {}
}

/// Convenience factory used by providers.
AudioService buildAudioService({
  required RobotConfig config,
  required bool mockMode,
}) {
  return mockMode ? MockAudioService() : RobotAudioService(config: config);
}
