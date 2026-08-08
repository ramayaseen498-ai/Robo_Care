import 'package:flutter/material.dart';

import '../app/theme.dart';
import '../providers/robot_provider.dart';

/// Shows the current connection state to the robot with a clear colour.
class ConnectionIndicator extends StatelessWidget {
  const ConnectionIndicator({super.key, required this.connection, this.error});

  final RobotConnection connection;
  final String? error;

  @override
  Widget build(BuildContext context) {
    final (label, color, icon) = switch (connection) {
      RobotConnection.connected => ('Connected', AppTheme.success, Icons.check_circle),
      RobotConnection.connecting => ('Connecting', AppTheme.warning, Icons.hourglass_top),
      RobotConnection.disconnected => ('Disconnected', AppTheme.danger, Icons.link_off),
      RobotConnection.offline => ('Robot Offline', AppTheme.danger, Icons.cloud_off),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: Theme.of(context)
                      .textTheme
                      .titleMedium
                      ?.copyWith(color: color, fontWeight: FontWeight.w700),
                ),
                if (error != null && connection != RobotConnection.connected) ...[
                  const SizedBox(height: 2),
                  Text(
                    error!,
                    style: Theme.of(context)
                        .textTheme
                        .bodySmall
                        ?.copyWith(color: color),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
