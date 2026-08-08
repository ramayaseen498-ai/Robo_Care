import 'cry_detection_mode.dart';

/// Status of the baby monitoring feature.
///
/// Baby cry detection itself runs on the Raspberry Pi; this model
/// reflects what the robot reports back to the app.
class BabyMonitorStatus {
  const BabyMonitorStatus({
    this.active = false,
    this.cryDetectionMode = CryDetectionMode.manual,
    this.cryingDetected = false,
    this.confidence,
    this.lastCryDetectedAt,
  });

  final bool active;
  final CryDetectionMode cryDetectionMode;

  /// Whether a confirmed cry event is currently being reported.
  final bool cryingDetected;

  /// Classifier confidence (0.0 - 1.0) for the latest confirmed cry.
  final double? confidence;

  final DateTime? lastCryDetectedAt;

  factory BabyMonitorStatus.fromJson(Map<String, dynamic> json) {
    return BabyMonitorStatus(
      active: json['active'] as bool? ?? false,
      cryDetectionMode:
          CryDetectionMode.fromString(json['cry_detection_mode'] as String?),
      cryingDetected: json['crying_detected'] as bool? ?? false,
      confidence: (json['confidence'] as num?)?.toDouble(),
      lastCryDetectedAt: json['last_cry_detected_at'] != null
          ? DateTime.tryParse(json['last_cry_detected_at'] as String)
          : null,
    );
  }

  BabyMonitorStatus copyWith({
    bool? active,
    CryDetectionMode? cryDetectionMode,
    bool? cryingDetected,
    double? confidence,
    DateTime? lastCryDetectedAt,
  }) {
    return BabyMonitorStatus(
      active: active ?? this.active,
      cryDetectionMode: cryDetectionMode ?? this.cryDetectionMode,
      cryingDetected: cryingDetected ?? this.cryingDetected,
      confidence: confidence ?? this.confidence,
      lastCryDetectedAt: lastCryDetectedAt ?? this.lastCryDetectedAt,
    );
  }
}
