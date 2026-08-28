import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/constants/app_constants.dart';
import '../core/errors/robot_exception.dart';
import '../models/cry_detection_mode.dart';
import '../models/robot_event.dart';
import '../models/robot_state.dart';
import '../models/robot_status.dart';
import '../services/robot_api_service.dart';
import 'notification_provider.dart';
import 'service_providers.dart';

/// Connection state of the app to the robot.
enum RobotConnection {
  connecting,
  connected,
  disconnected,
  offline,
}

/// The full UI-facing robot state, including transient command feedback.
class RobotUiState {
  const RobotUiState({
    required this.status,
    this.connection = RobotConnection.connecting,
    this.pendingCommand,
    this.lastCommandFailed = false,
    this.lastError,
    this.cryingDetected = false,
    this.cryConfidence,
    this.lastCryDetectedAt,
  });

  final RobotStatus status;
  final RobotConnection connection;
  final String? pendingCommand;
  final bool lastCommandFailed;
  final String? lastError;
  final bool cryingDetected;
  final double? cryConfidence;
  final DateTime? lastCryDetectedAt;

  bool get isBusy => pendingCommand != null;

  bool get isConnected => connection == RobotConnection.connected;

  RobotUiState copyWith({
    RobotStatus? status,
    RobotConnection? connection,
    String? pendingCommand,
    bool clearPending = false,
    bool? lastCommandFailed,
    String? lastError,
    bool clearError = false,
    bool? cryingDetected,
    double? cryConfidence,
    DateTime? lastCryDetectedAt,
  }) {
    return RobotUiState(
      status: status ?? this.status,
      connection: connection ?? this.connection,
      pendingCommand: clearPending ? null : (pendingCommand ?? this.pendingCommand),
      lastCommandFailed: lastCommandFailed ?? this.lastCommandFailed,
      lastError: clearError ? null : (lastError ?? this.lastError),
      cryingDetected: cryingDetected ?? this.cryingDetected,
      cryConfidence: cryConfidence ?? this.cryConfidence,
      lastCryDetectedAt: lastCryDetectedAt ?? this.lastCryDetectedAt,
    );
  }
}

/// Central state notifier for the robot.
///
/// Owns connection handling, command dispatch (with clear
/// Sending / Accepted / Failed feedback), and reacts to real-time events
/// from [RobotApiService.events].
class RobotNotifier extends Notifier<RobotUiState> {
  StreamSubscription<RobotEvent>? _subscription;
  Timer? _cryClearTimer;

  @override
  RobotUiState build() {
    final api = ref.watch(robotApiServiceProvider);
    _subscription?.cancel();
    _subscription = api.events.listen(
      _onRobotEvent,
      onError: (Object e) => _onStreamError(e),
    );
    ref.onDispose(() {
      _subscription?.cancel();
      _cryClearTimer?.cancel();
    });
    Future<void>.microtask(connect);
    return const RobotUiState(
      status: RobotStatus(connected: false, state: RobotState.offline),
      connection: RobotConnection.connecting,
    );
  }

  Future<void> connect() async {
    final api = ref.read(robotApiServiceProvider);
    state = state.copyWith(connection: RobotConnection.connecting, clearError: true);
    try {
      await api.connect();
      final status = await api.getStatus();
      _applyStatus(status);
      state = state.copyWith(connection: RobotConnection.connected);
    } on RobotException catch (e) {
      state = state.copyWith(
        connection: RobotConnection.offline,
        lastError: e.message,
      );
    } catch (e) {
      state = state.copyWith(
        connection: RobotConnection.disconnected,
        lastError: 'Connection failed: $e',
      );
    }
  }

  Future<void> reconnect() => connect();

  Future<void> disconnect() async {
    try {
      await ref.read(robotApiServiceProvider).disconnect();
    } catch (_) {}
    state = state.copyWith(connection: RobotConnection.disconnected);
  }

  Future<void> _onRobotEvent(RobotEvent event) async {
    switch (event.type) {
      case RobotEventType.statusChanged:
        final statusJson = event.data['status'];
        if (statusJson is Map<String, dynamic>) {
          _applyStatus(RobotStatus.fromJson(statusJson));
        }
        break;
      case RobotEventType.babyCryDetected:
        await _onBabyCryDetected(event);
        break;
      case RobotEventType.lullabyStarted:
        _applyStatus(state.status.copyWith(lullabyActive: true));
        break;
      case RobotEventType.lullabyStopped:
        _applyStatus(state.status.copyWith(lullabyActive: false));
        break;
      case RobotEventType.emergencyStop:
        _applyStatus(state.status.copyWith(state: RobotState.emergencyStop));
        break;
      case RobotEventType.robotError:
        final message =
            event.data['message'] as String? ?? 'Robot reported an error.';
        state = state.copyWith(lastError: message);
        _applyStatus(state.status.copyWith(lastError: message));
        break;
      case RobotEventType.connected:
        state = state.copyWith(connection: RobotConnection.connected);
        break;
      case RobotEventType.disconnected:
        state = state.copyWith(connection: RobotConnection.disconnected);
        break;
    }
  }

  Future<void> _onBabyCryDetected(RobotEvent event) async {
    final mode = CryDetectionMode.fromString(
      event.data['mode'] as String? ?? state.status.cryDetectionMode.wireValue,
    );
    final confidence = (event.data['confidence'] as num?)?.toDouble();

    _cryClearTimer?.cancel();
    state = state.copyWith(
      cryingDetected: true,
      cryConfidence: confidence,
      lastCryDetectedAt: event.timestamp,
    );
    if (mode != state.status.cryDetectionMode) {
      _applyStatus(state.status.copyWith(cryDetectionMode: mode));
    }

    final autoLullaby = mode == CryDetectionMode.autoLullaby;
    try {
      await ref.read(notificationServiceProvider).showBabyCryDetected(autoLullaby: autoLullaby);
    } catch (e) {
      debugPrint('Failed to show cry notification: $e');
    }

    _cryClearTimer = Timer(const Duration(seconds: 20), () {
      state = state.copyWith(cryingDetected: false);
    });
  }

  void _onStreamError(Object e) {
    state = state.copyWith(
      connection: RobotConnection.disconnected,
      lastError: '$e',
    );
  }

  void _applyStatus(RobotStatus status) {
    state = state.copyWith(status: status);
  }

  Future<void> _runCommand(
    String wire,
    Future<void> Function() action,
  ) async {
    if (state.connection == RobotConnection.offline ||
        state.connection == RobotConnection.disconnected) {
      state = state.copyWith(lastError: 'Robot is offline.');
      return;
    }
    state = state.copyWith(
      pendingCommand: wire,
      lastCommandFailed: false,
      clearError: true,
    );
    try {
      await action();
      state = state.copyWith(clearPending: true);
    } on RobotException catch (e) {
      state = state.copyWith(
        clearPending: true,
        lastCommandFailed: true,
        lastError: e.message,
      );
    } catch (e) {
      state = state.copyWith(
        clearPending: true,
        lastCommandFailed: true,
        lastError: 'Command failed: $e',
      );
    }
  }

  Future<void> startCleaning() => _runCommand(
        AppConstants.cmdStartCleaning,
        () => ref.read(robotApiServiceProvider).startCleaning(),
      );

  Future<void> startDeepCleaning() => _runCommand(
        AppConstants.cmdStartDeepCleaning,
        () => ref.read(robotApiServiceProvider).startDeepCleaning(),
      );

  Future<void> stop() => _runCommand(
        AppConstants.cmdStop,
        () => ref.read(robotApiServiceProvider).stop(),
      );
  Future<void> manualMove(String command) => _runCommand(
    command,
        () => ref.read(robotApiServiceProvider).manualMove(command),
  );
  Future<void> cameraOn() => _runCommand(
        AppConstants.cmdCameraOn,
        () => ref.read(robotApiServiceProvider).cameraOn(),
      );

  Future<void> cameraOff() => _runCommand(
        AppConstants.cmdCameraOff,
        () => ref.read(robotApiServiceProvider).cameraOff(),
      );

  Future<void> startTalk() async {
    try {
      await ref.read(audioServiceProvider).startTalk();
    } catch (e) {
      state = state.copyWith(
        lastError: 'Talk failed: $e',
        lastCommandFailed: true,
      );

      rethrow;
    }
  }

  Future<void> stopTalk() async {
    try {
      await ref.read(audioServiceProvider).stopTalk();
    } catch (e) {
      state = state.copyWith(
        lastError: 'Stop talk failed: $e',
        lastCommandFailed: true,
      );
    }
  }
  Future<void> playLullaby() => _runCommand(
        AppConstants.cmdPlayLullaby,
        () => ref.read(robotApiServiceProvider).playLullaby(),
      );

  Future<void> stopLullaby() => _runCommand(
        AppConstants.cmdStopLullaby,
        () => ref.read(robotApiServiceProvider).stopLullaby(),
      );

  Future<void> setCryDetectionMode(CryDetectionMode mode) => _runCommand(
        mode.wireValue,
        () => ref.read(robotApiServiceProvider).setCryDetectionMode(mode),
      );

  Future<void> setBabyMonitorActive(bool active) => _runCommand(
        active ? 'BABY_MONITOR_ON' : 'BABY_MONITOR_OFF',
        () => ref.read(robotApiServiceProvider).setBabyMonitorActive(active),
      );

  /// Emergency stop is sent immediately and retried once if it fails.
  Future<void> emergencyStop() async {
    final api = ref.read(robotApiServiceProvider);
    state = state.copyWith(
      pendingCommand: AppConstants.cmdEmergencyStop,
      lastCommandFailed: false,
      clearError: true,
    );
    var succeeded = false;
    for (var attempt = 0; attempt < 2 && !succeeded; attempt++) {
      try {
        await api
            .emergencyStop()
            .timeout(AppConstants.emergencyStopTimeout);
        succeeded = true;
      } catch (_) {}
    }
    state = state.copyWith(
      clearPending: true,
      lastCommandFailed: !succeeded,
      lastError: succeeded
          ? null
          : 'Emergency stop could not be sent. Check the connection.',
    );
  }

  Future<void> resetEmergency() => _runCommand(
        AppConstants.cmdResetEmergency,
        () => ref.read(robotApiServiceProvider).resetEmergency(),
      );

  Future<void> simulateBabyCry() => _runCommand(
        'SIMULATE_BABY_CRY',
        () => ref.read(robotApiServiceProvider).simulateBabyCry(),
      );
}

final robotProvider = NotifierProvider<RobotNotifier, RobotUiState>(RobotNotifier.new);

