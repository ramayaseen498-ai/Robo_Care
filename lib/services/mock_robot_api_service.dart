import 'dart:async';
import 'dart:math';

import '../models/cleaning_mode.dart';
import '../models/cry_detection_mode.dart';
import '../models/robot_event.dart';
import '../models/robot_state.dart';
import '../models/robot_status.dart';
import 'robot_api_service.dart';

/// Development implementation of [RobotApiService].
///
/// Simulates a connected robot without needing the Raspberry Pi so the
/// complete Flutter UI can be tested. It responds to every command with
/// realistic state transitions and emits live [RobotEvent]s.
class MockRobotApiService implements RobotApiService {
  MockRobotApiService() {
    _status = const RobotStatus(
      connected: true,
      state: RobotState.ready,
      batteryPercent: 82,
      cleaningMode: CleaningMode.none,
      babyMonitorActive: true,
      cryDetectionMode: CryDetectionMode.manual,
    );
  }

  final StreamController<RobotEvent> _controller =
      StreamController<RobotEvent>.broadcast();
  RobotStatus _status = const RobotStatus(connected: false, state: RobotState.offline);
  Timer? _sequenceTimer;
  bool _disposed = false;

  @override
  Stream<RobotEvent> get events => _controller.stream;

  void _emit(RobotEventType type, [Map<String, dynamic> data = const {}]) {
    if (_disposed) return;
    _controller.add(RobotEvent(type, data: data));
  }

  void _emitStatus() {
    _emit(RobotEventType.statusChanged, {'status': _status.toJson()});
  }

  Future<void> _networkDelay() =>
      Future<void>.delayed(const Duration(milliseconds: 350));

  void _cancelSequence() {
    _sequenceTimer?.cancel();
    _sequenceTimer = null;
  }

  @override
  Future<void> connect() async {
    _status = _status.copyWith(connected: true);
    if (_status.state == RobotState.offline) {
      _status = _status.copyWith(state: RobotState.ready);
    }
    _emit(RobotEventType.connected);
    _emitStatus();
  }

  @override
  Future<void> disconnect() async {
    _cancelSequence();
    _status = _status.copyWith(connected: false, state: RobotState.offline);
    _emit(RobotEventType.disconnected);
    _emitStatus();
  }

  @override
  Future<RobotStatus> getStatus() async {
    await _networkDelay();
    return _status;
  }

  @override
  Future<void> startCleaning() async {
    await _networkDelay();
    if (_status.state.isEmergency || _status.state.isCleaning) return;
    _cancelSequence();
    _status = _status.copyWith(
      connected: true,
      state: RobotState.searching,
      cleaningMode: CleaningMode.normal,
      currentTask: 'Toy sorting',
      clearError: true,
    );
    _emitStatus();
    _runCleaningSequence();
  }

  void _runCleaningSequence() {
    const phases = <RobotState>[
      RobotState.searching,
      RobotState.approachingObject,
      RobotState.pickingUp,
      RobotState.returningHome,
      RobotState.searchingBin,
      RobotState.approachingBin,
      RobotState.releasingObject,
    ];
    var index = 0;
    _sequenceTimer = Timer.periodic(const Duration(milliseconds: 1200), (timer) {
      if (index < phases.length) {
        _status = _status.copyWith(state: phases[index]);
        _emitStatus();
        index++;
      } else {
        timer.cancel();
        _sequenceTimer = null;
        _status = _status.copyWith(
          state: RobotState.ready,
          currentTask: null,
          cleaningMode: CleaningMode.none,
          clearTask: true,
        );
        _emitStatus();
      }
    });
  }

  @override
  Future<void> startDeepCleaning() async {
    await _networkDelay();
    if (_status.state.isEmergency || _status.state.isCleaning) return;
    _cancelSequence();
    _status = _status.copyWith(
      connected: true,
      state: RobotState.deepCleaning,
      cleaningMode: CleaningMode.deep,
      currentTask: 'Deep cleaning area',
      deepCleaningZone: 'Zone 1',
      objectsCollected: 0,
      progressPercent: 0,
      clearError: true,
    );
    _emitStatus();
    _runDeepCleaningSequence();
  }

  void _runDeepCleaningSequence() {
    var progress = 0;
    _sequenceTimer = Timer.periodic(const Duration(milliseconds: 1400), (timer) {
      progress += 20;
      if (progress < 100) {
        _status = _status.copyWith(
          state: RobotState.deepCleaning,
          deepCleaningZone: 'Zone ${progress ~/ 40 + 1}',
          objectsCollected: progress ~/ 10,
          progressPercent: progress,
        );
        _emitStatus();
      } else {
        timer.cancel();
        _sequenceTimer = null;
        _status = _status.copyWith(
          state: RobotState.ready,
          currentTask: null,
          cleaningMode: CleaningMode.none,
          deepCleaningZone: null,
          objectsCollected: null,
          progressPercent: null,
          clearTask: true,
        );
        _emitStatus();
      }
    });
  }

  @override
  Future<void> stop() async {
    await _networkDelay();
    if (_status.state.isEmergency) return;
    _cancelSequence();
    _status = _status.copyWith(
      state: RobotState.stopped,
      currentTask: null,
      cleaningMode: CleaningMode.none,
      clearTask: true,
    );
    _emitStatus();
    Timer(const Duration(milliseconds: 900), () {
      if (_status.state == RobotState.stopped) {
        _status = _status.copyWith(state: RobotState.ready);
        _emitStatus();
      }
    });
  }
  @override
  Future<void> manualMove(String command) async {
    await _networkDelay();
  }
  @override
  Future<void> emergencyStop() async {
    _cancelSequence();
    _status = _status.copyWith(
      state: RobotState.emergencyStop,
      currentTask: null,
      cleaningMode: CleaningMode.none,
      clearTask: true,
      clearError: true,
    );
    _emit(RobotEventType.emergencyStop, {'status': _status.toJson()});
    _emitStatus();
  }

  @override
  Future<void> resetEmergency() async {
    await _networkDelay();
    _status = _status.copyWith(state: RobotState.ready, clearError: true);
    _emitStatus();
  }

  @override
  Future<void> cameraOn() async {
    await _networkDelay();
    _status = _status.copyWith(cameraActive: true);
    _emitStatus();
  }

  @override
  Future<void> cameraOff() async {
    await _networkDelay();
    _status = _status.copyWith(cameraActive: false);
    _emitStatus();
  }

  @override
  Future<void> startTalk() async {
    await _networkDelay();
    _status = _status.copyWith(talkActive: true);
    _emitStatus();
  }

  @override
  Future<void> stopTalk() async {
    await _networkDelay();
    _status = _status.copyWith(talkActive: false);
    _emitStatus();
  }

  @override
  Future<void> playLullaby() async {
    await _networkDelay();
    _status = _status.copyWith(lullabyActive: true);
    _emit(RobotEventType.lullabyStarted);
    _emitStatus();
  }

  @override
  Future<void> stopLullaby() async {
    await _networkDelay();
    _status = _status.copyWith(lullabyActive: false);
    _emit(RobotEventType.lullabyStopped);
    _emitStatus();
  }

  @override
  Future<void> setCryDetectionMode(CryDetectionMode mode) async {
    await _networkDelay();
    _status = _status.copyWith(cryDetectionMode: mode);
    _emitStatus();
  }

  @override
  Future<void> setBabyMonitorActive(bool active) async {
    await _networkDelay();
    _status = _status.copyWith(babyMonitorActive: active);
    _emitStatus();
  }

  @override
  Future<void> simulateBabyCry() async {
    await _networkDelay();
    final confidence =
        (0.86 + Random().nextDouble() * 0.12).clamp(0.0, 1.0).toDouble();
    final mode = _status.cryDetectionMode;
    final autoLullaby = mode == CryDetectionMode.autoLullaby;
    _emit(RobotEventType.babyCryDetected, {
      'type': 'BABY_CRY_DETECTED',
      'confidence': confidence,
      'mode': mode.wireValue,
      'lullaby_active': autoLullaby,
      'camera_available': true,
      'timestamp': DateTime.now().toIso8601String(),
    });
    if (autoLullaby) {
      _status = _status.copyWith(lullabyActive: true);
      _emit(RobotEventType.lullabyStarted);
      _emitStatus();
    }
  }

  void dispose() {
    _disposed = true;
    _cancelSequence();
    _controller.close();
  }
}
