/// The type of cleaning routine currently active on the robot.
enum CleaningMode {
  none,
  normal,
  deep;

  static CleaningMode fromString(String? value) {
    if (value == null) return CleaningMode.none;
    switch (value.toUpperCase()) {
      case 'NORMAL':
        return CleaningMode.normal;
      case 'DEEP':
        return CleaningMode.deep;
      default:
        return CleaningMode.none;
    }
  }

  String get wireValue {
    switch (this) {
      case CleaningMode.none:
        return 'NONE';
      case CleaningMode.normal:
        return 'NORMAL';
      case CleaningMode.deep:
        return 'DEEP';
    }
  }

  String get label {
    switch (this) {
      case CleaningMode.none:
        return 'None';
      case CleaningMode.normal:
        return 'Cleaning';
      case CleaningMode.deep:
        return 'Deep Cleaning';
    }
  }
}
