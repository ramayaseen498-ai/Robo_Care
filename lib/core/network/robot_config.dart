import 'package:flutter/foundation.dart';

import '../constants/app_constants.dart';

/// Network configuration for the Raspberry Pi.
@immutable
class RobotConfig {
  const RobotConfig({
    required this.ip,
    required this.port,
  });

  final String ip;
  final int port;

  factory RobotConfig.defaults() => const RobotConfig(
    ip: AppConstants.defaultRobotIp,
    port: AppConstants.defaultRobotPort,
  );


  String get baseUrl => 'http://$ip:$port';


  String get wsUrl => 'ws://$ip:$port/ws';


  String get cameraStreamUrl => '$baseUrl/video';

  RobotConfig copyWith({
    String? ip,
    int? port,
  }) {
    return RobotConfig(
      ip: ip ?? this.ip,
      port: port ?? this.port,
    );
  }

  Map<String, dynamic> toJson() => {
    'ip': ip,
    'port': port,
  };
}