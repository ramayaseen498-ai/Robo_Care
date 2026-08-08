import 'package:flutter/foundation.dart';

import '../constants/app_constants.dart';

/// Network configuration for the Raspberry Pi.
///
/// The IP and port are user-configurable from the Settings screen and
/// are never hard-coded inside widgets.
@immutable
class RobotConfig {
  const RobotConfig({
    required this.ip,
    required this.port,
  });

  final String ip;
  final int port;

  factory RobotConfig.defaults() =>
      const RobotConfig(ip: AppConstants.defaultRobotIp, port: AppConstants.defaultRobotPort);

  String get baseUrl => 'http://$ip:$port/api';
  String get wsUrl => 'ws://$ip:$port/ws';
  String get cameraStreamUrl => '$baseUrl/camera/stream';

  RobotConfig copyWith({String? ip, int? port}) {
    return RobotConfig(
      ip: ip ?? this.ip,
      port: port ?? this.port,
    );
  }

  Map<String, dynamic> toJson() => {'ip': ip, 'port': port};
}
