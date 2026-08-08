/// How RoboCare responds when baby crying is detected.
///
/// Decisions about responding to a cry are made on the Raspberry Pi,
/// but the mode itself is chosen by the parent in the app and sent to
/// the robot.
enum CryDetectionMode {
  manual,
  autoLullaby;

  static CryDetectionMode fromString(String? value) {
    if (value == null) return CryDetectionMode.manual;
    switch (value.toUpperCase()) {
      case 'AUTO_LULLABY':
        return CryDetectionMode.autoLullaby;
      default:
        return CryDetectionMode.manual;
    }
  }

  /// Wire value used in robot commands and status payloads.
  String get wireValue {
    switch (this) {
      case CryDetectionMode.manual:
        return 'MANUAL';
      case CryDetectionMode.autoLullaby:
        return 'AUTO_LULLABY';
    }
  }

  String get label {
    switch (this) {
      case CryDetectionMode.manual:
        return 'Manual Mode';
      case CryDetectionMode.autoLullaby:
        return 'Automatic Lullaby Mode';
    }
  }

  String get shortLabel {
    switch (this) {
      case CryDetectionMode.manual:
        return 'Manual';
      case CryDetectionMode.autoLullaby:
        return 'Auto Lullaby';
    }
  }

  String get explanation {
    switch (this) {
      case CryDetectionMode.manual:
        return 'When crying is detected, RoboCare sends a notification and '
            'waits for you to choose an action.';
      case CryDetectionMode.autoLullaby:
        return 'When crying is detected, RoboCare sends a notification and '
            'automatically starts the selected lullaby.';
    }
  }
}
