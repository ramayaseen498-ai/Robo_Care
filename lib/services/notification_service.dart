import 'dart:async';
import 'dart:convert';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';


import '../app/routes.dart';
import '../core/constants/app_constants.dart';
import '../core/navigation/app_navigator.dart';
import 'package:flutter/material.dart';
/// Handles all notifications.
///
/// Local notifications (via flutter_local_notifications) power the
/// milestone-1 "Simulate Baby Cry" flow. Firebase Cloud Messaging is
/// used for real push notifications once the Raspberry Pi backend and
/// Firebase are configured - it initializes lazily and never breaks the
/// app when Firebase is not configured yet.
class NotificationService {
  final FlutterLocalNotificationsPlugin _local =
  FlutterLocalNotificationsPlugin();
  bool _localReady = false;
  bool _firebaseReady = false;

  /// Initializes notification channels and (optionally) Firebase.
  /// Safe to call repeatedly; never throws.
  Future<void> initialize() async {
    await _initializeLocal();
    await requestPermission();
    await _initializeFirebase();
  }

  Future<void> _initializeLocal() async {
    try {
      const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
      const darwinInit = DarwinInitializationSettings(
        requestAlertPermission: false,
        requestBadgePermission: false,
        requestSoundPermission: false,
      );
      await _local.initialize(
        const InitializationSettings(android: androidInit, iOS: darwinInit),
        onDidReceiveNotificationResponse: _onNotificationResponse,
      );
      _localReady = true;
    } catch (e) {
      debugPrint('Local notifications unavailable: $e');
    }
  }

  Future<void> _initializeFirebase() async {
    try {
      await Firebase.initializeApp();

      final messaging = FirebaseMessaging.instance;
      final token = await messaging.getToken();
      debugPrint('FCM TOKEN: $token');
      await messaging.requestPermission(
        alert: true,
        badge: true,
        sound: true,
      );

      FirebaseMessaging.onMessage.listen(_handleFcmMessage);

      FirebaseMessaging.onMessageOpenedApp.listen((message) {
        _handleFcmMessage(
          message,
          openedFromBackground: true,
        );
      });

      _firebaseReady = true;

      debugPrint('Firebase messaging enabled.');
    } catch (e) {
      debugPrint('Firebase not configured: $e');
    }
  }

  bool get isFirebaseEnabled => _firebaseReady;

  Future<void> requestPermission() async {
    try {
      await _local
          .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>()
          ?.requestNotificationsPermission();
      await _local
          .resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin>()
          ?.requestPermissions(alert: true, badge: true, sound: true);
    } catch (e) {
      debugPrint('Notification permission request failed: $e');
    }
  }

  /// Shows the baby-cry alert. In AUTO_LULLABY mode the message reflects
  /// that a lullaby was started automatically.
  Future<void> showBabyCryDetected({required bool autoLullaby}) async {
    if (!_localReady) return;
    final actions = autoLullaby
        ? <AndroidNotificationAction>[
      const AndroidNotificationAction(
        'open_camera',
        'Open Camera',
        showsUserInterface: true,
      ),
      const AndroidNotificationAction('stop_lullaby', 'Stop Lullaby'),
    ]
        : <AndroidNotificationAction>[
      const AndroidNotificationAction(
        'open_camera',
        'Open Camera',
        showsUserInterface: true,
      ),
      const AndroidNotificationAction('talk', 'Talk'),
      const AndroidNotificationAction('play_lullaby', 'Play Lullaby'),
    ];
    final details = AndroidNotificationDetails(
      AppConstants.cryNotificationChannelId,
      AppConstants.cryNotificationChannelName,
      channelDescription: AppConstants.cryNotificationChannelDescription,
      importance: Importance.high,
      priority: Priority.high,
      category: AndroidNotificationCategory.alarm,
      actions: actions,
    );
    await _local.show(
      1,
      'Baby Cry Detected',
      autoLullaby
          ? 'RoboCare detected possible crying.\nA lullaby has been started '
          'automatically.'
          : 'RoboCare detected possible crying.',
      NotificationDetails(
        android: details,
        iOS: const DarwinNotificationDetails(),
      ),
      payload: jsonEncode({
        'route': AppRoutes.camera,
        'type': 'BABY_CRY_DETECTED',
      }),
    );
  }

  void _onNotificationResponse(NotificationResponse response) {
    _openRoute(response.payload);
  }

  void _handleFcmMessage(
      RemoteMessage message, {
        bool openedFromBackground = false,
      }) {
    final data = message.data;

    if (openedFromBackground) {
      _openRoute(
        jsonEncode({
          'route': AppRoutes.camera,
          'type': data['type'] ?? 'BABY_CRY_DETECTED',
        }),
      );
      return;
    }

    final isBabyCry =
        data['type'] == 'BABY_CRY_DETECTED' ||
            message.notification?.title == 'Baby Cry Detected';

    if (!isBabyCry) return;

    final autoLullaby =
        data['mode'] == 'AUTO_LULLABY';

    // Android system notification.
    showBabyCryDetected(
      autoLullaby: autoLullaby,
    );

    // Notification banner inside RoboCare.
    _showInAppCryBanner();
  }

  void _openRoute(String? payload) {
    String route = AppRoutes.camera;
    if (payload != null) {
      try {
        final decoded = jsonDecode(payload);
        if (decoded is Map && decoded['route'] is String) {
          route = decoded['route'] as String;
        }
      } on FormatException {
        route = payload;
      }
    }
    final navigator = appNavigatorKey.currentState;
    if (navigator == null) return;
    navigator.pushNamed(route);
  }
  void _showInAppCryBanner() {
    final context = appNavigatorKey.currentState?.overlay?.context;

    if (context == null) return;

    final messenger = ScaffoldMessenger.of(context);

    messenger.hideCurrentMaterialBanner();

    messenger.showMaterialBanner(
      MaterialBanner(
        leading: const Icon(
          Icons.child_care,
          color: Colors.red,
          size: 32,
        ),
        content: const Text(
          'Baby Cry Detected\n'
              'RoboCare detected possible crying.',
          style: TextStyle(
            fontWeight: FontWeight.w600,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              messenger.hideCurrentMaterialBanner();
            },
            child: const Text('Dismiss'),
          ),
          TextButton(
            onPressed: () {
              messenger.hideCurrentMaterialBanner();

              appNavigatorKey.currentState?.pushNamed(
                AppRoutes.camera,
              );
            },
            child: const Text('Open Camera'),
          ),
        ],
      ),
    );
  }
  void dispose() {}
}
