import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/constants/app_constants.dart';
import '../core/network/robot_config.dart';

/// Loads the robot endpoint configuration from persistent storage.
final robotConfigProvider = FutureProvider<RobotConfig>((ref) async {
  final prefs = await SharedPreferences.getInstance();
  final ip =
      prefs.getString(AppConstants.robotIpPrefsKey) ?? AppConstants.defaultRobotIp;
  final port =
      prefs.getInt(AppConstants.robotPortPrefsKey) ?? AppConstants.defaultRobotPort;
  return RobotConfig(ip: ip, port: port);
});

/// Whether commands are sent to a mock robot (development) or to the
/// real Raspberry Pi. Toggling rebuilds the API service provider.
class MockModeNotifier extends Notifier<bool> {
  @override
  bool build() {
    SharedPreferences.getInstance().then((prefs) {
      state = prefs.getBool(AppConstants.mockModePrefsKey) ??
          AppConstants.defaultMockMode;
    });
    return AppConstants.defaultMockMode;
  }

  Future<void> set(bool value) async {
    state = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(AppConstants.mockModePrefsKey, value);
  }
}

final mockModeProvider = NotifierProvider<MockModeNotifier, bool>(MockModeNotifier.new);

/// Whether Firebase Cloud Messaging has been configured. When off
/// (default for milestone 1), notifications are local only.
class FirebaseConfiguredNotifier extends Notifier<bool> {
  @override
  bool build() {
    SharedPreferences.getInstance().then((prefs) {
      state = prefs.getBool(AppConstants.firebaseConfiguredPrefsKey) ?? false;
    });
    return false;
  }

  Future<void> set(bool value) async {
    state = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(AppConstants.firebaseConfiguredPrefsKey, value);
  }
}

final firebaseConfiguredProvider =
    NotifierProvider<FirebaseConfiguredNotifier, bool>(FirebaseConfiguredNotifier.new);
