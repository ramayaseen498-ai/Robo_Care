import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/network/robot_config.dart';
import '../services/audio_service.dart';
import '../services/camera_service.dart';
import '../services/http_robot_api_service.dart';
import '../services/mock_robot_api_service.dart';
import '../services/robot_api_service.dart';
import '../services/robot_websocket_service.dart';
import 'settings_providers.dart';

/// Kept alive so the mock robot keeps its simulated state.
final mockRobotApiServiceProvider = Provider<MockRobotApiService>((ref) {
  final mock = MockRobotApiService();
  ref.onDispose(mock.dispose);
  return mock;
});

final robotWebSocketServiceProvider = Provider<RobotWebSocketService>((ref) {
  final config =
      ref.watch(robotConfigProvider).valueOrNull ?? RobotConfig.defaults();
  final service = RobotWebSocketService(config: config);
  ref.onDispose(service.dispose);
  return service;
});

/// The active robot API service. Switches between the mock robot and the
/// real Raspberry Pi based on mock mode and endpoint configuration.
final robotApiServiceProvider = Provider<RobotApiService>((ref) {
  final config =
      ref.watch(robotConfigProvider).valueOrNull ?? RobotConfig.defaults();
  final mockMode = ref.watch(mockModeProvider);
  if (mockMode) {
    return ref.watch(mockRobotApiServiceProvider);
  }
  return HttpRobotApiService(
    config: config,
    webSocket: ref.watch(robotWebSocketServiceProvider),
  );
});

final audioServiceProvider = Provider<AudioService>((ref) {
  final config =
      ref.watch(robotConfigProvider).valueOrNull ?? RobotConfig.defaults();

  final mockMode = ref.watch(mockModeProvider);

  final service = buildAudioService(
    config: config,
    mockMode: mockMode,
  );

  ref.onDispose(service.dispose);

  return service;
});
final cameraServiceProvider = Provider<CameraService>((ref) {
  final config =
      ref.watch(robotConfigProvider).valueOrNull ?? RobotConfig.defaults();
  final mockMode = ref.watch(mockModeProvider);
  return buildCameraService(config: config, mockMode: mockMode);
});
