import '../models/cry_detection_mode.dart';
import '../models/robot_event.dart';
import '../models/robot_status.dart';

/// Contract for robot commands.
///
/// All robot commands flow through this service - the UI never talks to
/// the Raspberry Pi or Arduino directly. During development a
/// [MockRobotApiService] simulates the robot; in production
/// [HttpRobotApiService] talks to the Raspberry Pi over REST.
abstract class RobotApiService {
  /// Stream of real-time robot events (WebSocket in production).
  Stream<RobotEvent> get events;

  Future<RobotStatus> getStatus();

  Future<void> startCleaning();

  Future<void> startDeepCleaning();

  Future<void> stop();

  Future<void> manualMove(String command);

  Future<void> emergencyStop();

  Future<void> resetEmergency();

  Future<void> cameraOn();

  Future<void> cameraOff();

  Future<void> startTalk();

  Future<void> stopTalk();

  Future<void> playLullaby();

  Future<void> stopLullaby();

  Future<void> setCryDetectionMode(CryDetectionMode mode);

  Future<void> setBabyMonitorActive(bool active);

  /// Developer / mock helper: triggers a simulated baby cry.
  Future<void> simulateBabyCry();

  Future<void> connect();

  Future<void> disconnect();
}
