import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/cry_detection_mode.dart';
import 'robot_provider.dart';

/// Baby monitoring configuration.
///
/// The cry-response mode is the same value reported by the robot, so
/// this provider stays in sync with [robotProvider]. Changes are sent to
/// the Raspberry Pi through the robot API service.
class BabyMonitorNotifier extends Notifier<CryDetectionMode> {
  @override
  CryDetectionMode build() {
    final status = ref.watch(robotProvider.select((s) => s.status));
    return status.cryDetectionMode;
  }

  Future<void> setMode(CryDetectionMode mode) async {
    state = mode;
    await ref.read(robotProvider.notifier).setCryDetectionMode(mode);
  }
}

final babyMonitorProvider =
    NotifierProvider<BabyMonitorNotifier, CryDetectionMode>(BabyMonitorNotifier.new);
