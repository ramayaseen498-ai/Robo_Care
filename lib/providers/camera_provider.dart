import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/errors/robot_exception.dart';
import 'robot_provider.dart';
import 'service_providers.dart';

/// Camera screen state (loading / active / error).
class CameraState {
  const CameraState({
    this.active = false,
    this.loading = false,
    this.error,
  });

  final bool active;
  final bool loading;
  final String? error;

  CameraState copyWith({
    bool? active,
    bool? loading,
    String? error,
    bool clearError = false,
  }) {
    return CameraState(
      active: active ?? this.active,
      loading: loading ?? this.loading,
      error: clearError ? null : (error ?? this.error),
    );
  }
}

class CameraNotifier extends Notifier<CameraState> {
  @override
  CameraState build() => const CameraState();

  Future<void> start() async {
    state = const CameraState(loading: true);
    try {
      if (!ref.read(robotProvider).isConnected) {
        throw const RobotOfflineException();
      }
      await ref.read(robotProvider.notifier).cameraOn();
      await ref.read(cameraServiceProvider).start();
      state = const CameraState(active: true, loading: false);
    } on RobotException catch (e) {
      state = CameraState(loading: false, error: e.message);
      rethrow;
    } on Exception catch (e) {
      state = CameraState(loading: false, error: 'Camera failed to start: $e');
      rethrow;
    }
  }

  Future<void> stop() async {
    state = const CameraState(loading: true);
    try {
      await ref.read(cameraServiceProvider).stop();
      await ref.read(robotProvider.notifier).cameraOff();
      state = const CameraState();
    } on Exception catch (e) {
      state = CameraState(loading: false, error: 'Camera failed to stop: $e');
      rethrow;
    }
  }

  void clearError() => state = state.copyWith(clearError: true);
}

final cameraProvider = NotifierProvider<CameraNotifier, CameraState>(CameraNotifier.new);
