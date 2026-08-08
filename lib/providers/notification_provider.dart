import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../services/notification_service.dart';

/// Notification service singleton.
///
/// Also used by the robot notifier to surface baby-cry alerts. Watching
/// this provider in [RoboCareApp] keeps it initialized for the whole
/// app lifetime.
final notificationServiceProvider = Provider<NotificationService>((ref) {
  final service = NotificationService();
  service.initialize();
  return service;
});
