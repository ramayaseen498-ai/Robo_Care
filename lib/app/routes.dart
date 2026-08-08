import 'package:flutter/material.dart';

import '../screens/baby_monitor/baby_monitor_screen.dart';
import '../screens/camera/camera_screen.dart';
import '../screens/home/home_screen.dart';
import '../screens/robot_status/robot_status_screen.dart';
import '../screens/settings/settings_screen.dart';
import '../screens/splash/splash_screen.dart';

/// Named routes used by the app and by notification deep-links.
class AppRoutes {
  AppRoutes._();

  static const String splash = '/splash';
  static const String home = '/';
  static const String camera = '/camera';
  static const String robotStatus = '/robot-status';
  static const String babyMonitor = '/baby-monitor';
  static const String settings = '/settings';

  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case AppRoutes.splash:
        return MaterialPageRoute(
          builder: (_) => const SplashScreen(),
          settings: settings,
        );
      case AppRoutes.camera:
        return MaterialPageRoute(
          builder: (_) => const CameraScreen(),
          settings: settings,
        );
      case AppRoutes.robotStatus:
        return MaterialPageRoute(
          builder: (_) => const RobotStatusScreen(),
          settings: settings,
        );
      case AppRoutes.babyMonitor:
        return MaterialPageRoute(
          builder: (_) => const BabyMonitorScreen(),
          settings: settings,
        );
      case AppRoutes.settings:
        return MaterialPageRoute(
          builder: (_) => const SettingsScreen(),
          settings: settings,
        );
      default:
        return MaterialPageRoute(
          builder: (_) => const HomeScreen(),
          settings: settings,
        );
    }
  }
}
