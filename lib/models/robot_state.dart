/// Robot state reported by the Raspberry Pi.
enum RobotState {
  offline,
  ready,
  searching,
  approachingObject,
  pickingUp,
  returningHome,
  searchingBin,
  approachingBin,
  releasingObject,
  deepCleaning,
  stopped,
  emergencyStop,
  error;

  static RobotState fromString(String? value) {
    if (value == null) return RobotState.offline;
    switch (value.toUpperCase()) {
      case 'OFFLINE':
        return RobotState.offline;
      case 'READY':
        return RobotState.ready;
      case 'CLEANING':
      case 'SEARCHING':
        return RobotState.searching;
      case 'APPROACHING_OBJECT':
        return RobotState.approachingObject;
      case 'PICKING_UP':
        return RobotState.pickingUp;
      case 'RETURNING_HOME':
        return RobotState.returningHome;
      case 'SEARCHING_BIN':
        return RobotState.searchingBin;
      case 'APPROACHING_BIN':
        return RobotState.approachingBin;
      case 'RELEASING_OBJECT':
        return RobotState.releasingObject;
      case 'DEEP_CLEANING':
        return RobotState.deepCleaning;
      case 'STOPPED':
        return RobotState.stopped;
      case 'EMERGENCY_STOP':
        return RobotState.emergencyStop;
      case 'ERROR':
        return RobotState.error;
      default:
        return RobotState.error;
    }
  }

  /// True while the robot is running an autonomous cleaning sequence.
  bool get isCleaning {
    switch (this) {
      case RobotState.searching:
      case RobotState.approachingObject:
      case RobotState.pickingUp:
      case RobotState.returningHome:
      case RobotState.searchingBin:
      case RobotState.approachingBin:
      case RobotState.releasingObject:
      case RobotState.deepCleaning:
        return true;
      default:
        return false;
    }
  }

  /// True when the robot can start a new task.
  bool get isIdle =>
      this == RobotState.ready || this == RobotState.stopped || this == RobotState.offline;

  bool get isEmergency => this == RobotState.emergencyStop;

  String get label {
    switch (this) {
      case RobotState.offline:
        return 'Offline';
      case RobotState.ready:
        return 'Ready';
      case RobotState.searching:
        return 'Searching';
      case RobotState.approachingObject:
        return 'Approaching Object';
      case RobotState.pickingUp:
        return 'Picking Up';
      case RobotState.returningHome:
        return 'Returning Home';
      case RobotState.searchingBin:
        return 'Searching Bin';
      case RobotState.approachingBin:
        return 'Approaching Bin';
      case RobotState.releasingObject:
        return 'Releasing Object';
      case RobotState.deepCleaning:
        return 'Deep Cleaning';
      case RobotState.stopped:
        return 'Stopped';
      case RobotState.emergencyStop:
        return 'Emergency Stop';
      case RobotState.error:
        return 'Error';
    }
  }
}
