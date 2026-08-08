import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/constants/app_constants.dart';
import '../core/navigation/app_navigator.dart';
import '../providers/notification_provider.dart';
import 'routes.dart';
import 'theme.dart';

/// Root widget for RoboCare.
class RoboCareApp extends ConsumerWidget {
  const RoboCareApp({super.key, this.initialRoute = AppRoutes.splash});

  final String initialRoute;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Keep the notification service initialized for the whole session.
    ref.watch(notificationServiceProvider);

    return MaterialApp(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      navigatorKey: appNavigatorKey,
      initialRoute: initialRoute,
      onGenerateRoute: AppRoutes.onGenerateRoute,
    );
  }
}
