import 'cry_detection_mode.dart';
import 'cleaning_mode.dart';
import 'robot_state.dart';

/// The full state of the robot as reported by the Raspberry Pi.
class RobotStatus {
  const RobotStatus({
    required this.connected,
    required this.state,
    this.currentTask,
    this.batteryPercent,
    this.cleaningMode = CleaningMode.none,
    this.cameraActive = false,
    this.talkActive = false,
    this.lullabyActive = false,
    this.babyMonitorActive = false,
    this.cryDetectionMode = CryDetectionMode.manual,
    this.lastError,
    this.deepCleaningZone,
    this.objectsCollected,
    this.progressPercent,
  });

  final bool connected;
  final RobotState state;
  final String? currentTask;
  final int? batteryPercent;
  final CleaningMode cleaningMode;
  final bool cameraActive;
  final bool talkActive;
  final bool lullabyActive;
  final bool babyMonitorActive;
  final CryDetectionMode cryDetectionMode;
  final String? lastError;

  // Deep cleaning extras (only populated while deep cleaning is active).
  final String? deepCleaningZone;
  final int? objectsCollected;
  final int? progressPercent;

  factory RobotStatus.fromJson(Map<String, dynamic> json) {
    return RobotStatus(
      connected: json['connected'] as bool? ?? false,
      state: RobotState.fromString(json['state'] as String?),
      currentTask: json['current_task'] as String?,
      batteryPercent: json['battery_percent'] as int?,
      cleaningMode: CleaningMode.fromString(json['cleaning_mode'] as String?),
      cameraActive: json['camera_active'] as bool? ?? false,
      talkActive: json['talk_active'] as bool? ?? false,
      lullabyActive: json['lullaby_active'] as bool? ?? false,
      babyMonitorActive: json['baby_monitor_active'] as bool? ?? false,
      cryDetectionMode:
          CryDetectionMode.fromString(json['cry_detection_mode'] as String?),
      lastError: json['last_error'] as String?,
      deepCleaningZone: json['deep_cleaning_zone'] as String?,
      objectsCollected: json['objects_collected'] as int?,
      progressPercent: json['progress_percent'] as int?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'connected': connected,
      'state': _stateWire(),
      'current_task': currentTask,
      'battery_percent': batteryPercent,
      'cleaning_mode': cleaningMode.wireValue,
      'camera_active': cameraActive,
      'talk_active': talkActive,
      'lullaby_active': lullabyActive,
      'baby_monitor_active': babyMonitorActive,
      'cry_detection_mode': cryDetectionMode.wireValue,
      'last_error': lastError,
      'deep_cleaning_zone': deepCleaningZone,
      'objects_collected': objectsCollected,
      'progress_percent': progressPercent,
    };
  }

  String _stateWire() {
    switch (state) {
      case RobotState.searching:
      case RobotState.approachingObject:
      case RobotState.pickingUp:
      case RobotState.returningHome:
      case RobotState.searchingBin:
      case RobotState.approachingBin:
      case RobotState.releasingObject:
        return 'CLEANING';
      default:
        return state.name.toUpperCase();
    }
  }

  RobotStatus copyWith({
    bool? connected,
    RobotState? state,
    String? currentTask,
    bool clearTask = false,
    int? batteryPercent,
    CleaningMode? cleaningMode,
    bool? cameraActive,
    bool? talkActive,
    bool? lullabyActive,
    bool? babyMonitorActive,
    CryDetectionMode? cryDetectionMode,
    String? lastError,
    bool clearError = false,
    String? deepCleaningZone,
    int? objectsCollected,
    int? progressPercent,
  }) {
    return RobotStatus(
      connected: connected ?? this.connected,
      state: state ?? this.state,
      currentTask: clearTask ? null : (currentTask ?? this.currentTask),
      batteryPercent: batteryPercent ?? this.batteryPercent,
      cleaningMode: cleaningMode ?? this.cleaningMode,
      cameraActive: cameraActive ?? this.cameraActive,
      talkActive: talkActive ?? this.talkActive,
      lullabyActive: lullabyActive ?? this.lullabyActive,
      babyMonitorActive: babyMonitorActive ?? this.babyMonitorActive,
      cryDetectionMode: cryDetectionMode ?? this.cryDetectionMode,
      lastError: clearError ? null : (lastError ?? this.lastError),
      deepCleaningZone: deepCleaningZone ?? this.deepCleaningZone,
      objectsCollected: objectsCollected ?? this.objectsCollected,
      progressPercent: progressPercent ?? this.progressPercent,
    );
  }
}
