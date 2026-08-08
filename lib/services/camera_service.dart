import '../core/network/robot_config.dart';

/// Contract for camera access.
///
/// Kept separate from the robot command service so the stream mechanism
/// (MJPEG, RTSP, WebRTC, ...) can be replaced without touching the UI.
abstract class CameraService {
  Future<void> start();
  Future<void> stop();
  bool get isActive;
  String get streamUrl;
}

/// Development camera that reports active state without a real stream.
class MockCameraService implements CameraService {
  bool _active = false;

  @override
  bool get isActive => _active;

  @override
  String get streamUrl => '';

  @override
  Future<void> start() async {
    _active = true;
  }

  @override
  Future<void> stop() async {
    _active = false;
  }
}

/// Camera stream from the Raspberry Pi. The stream URL is exposed so a
/// future streaming player can be attached without changes elsewhere.
class MjpegCameraService implements CameraService {
  MjpegCameraService({required this.config});

  final RobotConfig config;
  bool _active = false;

  @override
  bool get isActive => _active;

  @override
  String get streamUrl => config.cameraStreamUrl;

  @override
  Future<void> start() async {
    _active = true;
  }

  @override
  Future<void> stop() async {
    _active = false;
  }
}

/// Convenience factory used by the camera provider.
CameraService buildCameraService({
  required RobotConfig config,
  required bool mockMode,
}) {
  return mockMode ? MockCameraService() : MjpegCameraService(config: config);
}
