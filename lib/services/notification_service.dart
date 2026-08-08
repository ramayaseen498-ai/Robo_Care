import 'dart:async';
import 'dart:convert';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../app/routes.dart';
import '../core/constants/app_constants.dart';
import '../core/navigation/app_navigator.dart';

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
      final prefs = await SharedPreferences.getInstance();
      final configured =
          prefs.getBool(AppConstants.firebaseConfiguredPrefsKey) ?? false;
      if (!configured) return;
      await Firebase.initializeApp();
      final messaging = FirebaseMessaging.instance;
      await messaging.requestPermission(alert: true, badge: true, sound: true);
      FirebaseMessaging.onMessage.listen(_handleFcmMessage);
      FirebaseMessaging.onMessageOpenedApp.listen((message) {
        _handleFcmMessage(message, openedFromBackground: true);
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

  void _handleFcmMessage(RemoteMessage message, {bool openedFromBackground = false}) {
    final data = message.data;
    if (data['type'] == 'BABY_CRY_DETECTED' && !openedFromBackground) {
      final autoLullaby = data['mode'] == 'AUTO_LULLABY';
      showBabyCryDetected(autoLullaby: autoLullaby);
      return;
    }
    if (openedFromBackground) {
      _openRoute(jsonEncode({
        'route': AppRoutes.camera,
        'type': data['type'] ?? 'BABY_CRY_DETECTED',
      }));
    }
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

  void dispose() {}
}
