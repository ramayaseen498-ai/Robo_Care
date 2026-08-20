import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/network/robot_config.dart';
import '../services/audio_service.dart';
import 'settings_providers.dart';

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