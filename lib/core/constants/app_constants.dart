/// App-wide constants for RoboCare.
///
/// Robot command strings and endpoints are defined here so that
/// networking code stays out of the UI layer.
class AppConstants {
  AppConstants._();

  static const String appName = 'RoboCare';
  static const String appTagline = 'Smart Robot Control and Baby Monitoring';

  // Persisted preference keys.
  static const String robotIpPrefsKey = 'robot_ip';
  static const String robotPortPrefsKey = 'robot_port';
  static const String mockModePrefsKey = 'mock_mode_enabled';
  static const String firebaseConfiguredPrefsKey = 'firebase_configured';

  // Default robot endpoint configuration.
  static const String defaultRobotIp = '172.23.113.158';
  static const int defaultRobotPort = 5000;
  static const bool defaultMockMode = false;

  // Robot command strings (used by the Raspberry Pi protocol).
  static const String cmdStartCleaning = 'START_CLEANING';
  static const String cmdStartDeepCleaning = 'START_DEEP_CLEANING';
  static const String cmdStop = 'STOP';
  static const String cmdCameraOn = 'CAMERA_ON';
  static const String cmdCameraOff = 'CAMERA_OFF';
  static const String cmdStartTalk = 'START_TALK';
  static const String cmdStopTalk = 'STOP_TALK';
  static const String cmdPlayLullaby = 'PLAY_LULLABY';
  static const String cmdStopLullaby = 'STOP_LULLABY';
  static const String cmdGetStatus = 'GET_STATUS';
  static const String cmdEmergencyStop = 'EMERGENCY_STOP';
  static const String cmdResetEmergency = 'RESET_EMERGENCY_STOP';

  // Network timeouts.
  static const Duration requestTimeout = Duration(seconds: 8);
  static const Duration emergencyStopTimeout = Duration(seconds: 3);

  // Push notification channel used for baby-cry alerts.
  static const String cryNotificationChannelId = 'baby_cry_alerts';
  static const String cryNotificationChannelName = 'Baby Cry Alerts';
  static const String cryNotificationChannelDescription =
      'Notifications when RoboCare detects possible baby crying.';

  static const String disclaimer =
      'RoboCare baby monitoring features are designed to assist caregivers and '
      'may not detect every cry or event. They are not a replacement for direct '
      'adult supervision.';
}
