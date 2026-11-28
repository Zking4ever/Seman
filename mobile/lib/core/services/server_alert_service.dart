import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import '../models/seman_state_models.dart';

/// Displays local high-priority notifications whenever a server safety alert
/// arrives and routes notification taps into the in-app SOS alert responder.
class ServerAlertService {
  ServerAlertService._();

  static final ServerAlertService instance = ServerAlertService._();
  static const String _channelId = 'seman_server_alerts';
  static const String _channelName = 'SEMAN Safety Alerts';

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  bool _initialized = false;
  void Function(String alertId)? onAlertNotificationTapped;

  Future<void> initialize() async {
    if (_initialized || kIsWeb) return;
    try {
      const androidSettings =
          AndroidInitializationSettings('@mipmap/ic_launcher');
      const iosSettings = DarwinInitializationSettings(
        requestAlertPermission: true,
        requestBadgePermission: true,
        requestSoundPermission: true,
      );
      const settings = InitializationSettings(
        android: androidSettings,
        iOS: iosSettings,
      );
      await _plugin.initialize(
        settings: settings,
        onDidReceiveNotificationResponse: (response) {
          final payload = response.payload;
          if (payload != null && payload.isNotEmpty) {
            onAlertNotificationTapped?.call(payload);
          }
        },
      );
      _initialized = true;
    } on MissingPluginException {
      // Safe no-op in widget tests / unsupported host targets.
    } catch (_) {
      // Safe no-op if notification channel cannot initialize.
    }
  }

  Future<bool> requestPermission() async {
    if (kIsWeb) return false;
    try {
      await initialize();
      if (defaultTargetPlatform == TargetPlatform.android) {
        final android = _plugin.resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();
        return (await android?.requestNotificationsPermission()) ?? false;
      }
      if (defaultTargetPlatform == TargetPlatform.iOS) {
        final ios = _plugin.resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin>();
        return (await ios?.requestPermissions(
              alert: true,
              badge: true,
              sound: true,
            )) ??
            false;
      }
      return true;
    } on MissingPluginException {
      return false;
    } catch (_) {
      return false;
    }
  }

  Future<void> showServerAlertNotification(ServerAlert alert) async {
    if (kIsWeb) return;
    try {
      await initialize();
      const androidDetails = AndroidNotificationDetails(
        _channelId,
        _channelName,
        channelDescription:
            'Urgent safety alerts pushed from the SEMAN backend server.',
        importance: Importance.max,
        priority: Priority.high,
        ticker: 'SEMAN Safety Alert',
      );
      const iosDetails = DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
        interruptionLevel: InterruptionLevel.timeSensitive,
      );
      const details = NotificationDetails(
        android: androidDetails,
        iOS: iosDetails,
      );
      await _plugin.show(
        id: alert.id.hashCode & 0x7fffffff,
        title: alert.title,
        body: '${alert.body} — Tap to Send SOS',
        notificationDetails: details,
        payload: alert.id,
      );
    } on MissingPluginException {
      // Ignore in widget test harness.
    } catch (_) {
      // Ignore on unsupported desktop targets.
    }
  }
}
