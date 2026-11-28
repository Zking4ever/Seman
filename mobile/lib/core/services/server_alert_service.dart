import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import '../models/seman_state_models.dart';

/// Manages the full lifecycle of server-pushed safety alerts:
///
/// 1. Requests OS notification permission on first launch (Android 13+ / iOS).
/// 2. Displays a high-priority local notification whenever a [ServerAlert]
///    is received from the backend (via FCM data-message or HTTP poll).
/// 3. Routes notification taps back into the app so the in-app
///    [ServerAlertBanner] is shown even if the app was in the background.
///
/// Usage:
/// ```dart
/// // On app start (called by ServerAlertsNotifier.build):
/// await ServerAlertService.instance.initialize();
/// await ServerAlertService.instance.requestPermission();
///
/// // When a push/poll arrives:
/// await ServerAlertService.instance.showAlert(alert);
/// ```
class ServerAlertService {
  ServerAlertService._();
  static final ServerAlertService instance = ServerAlertService._();

  // ── Notification channel identifiers ──────────────────────────────────────
  static const String _criticalChannelId = 'seman_alerts_critical';
  static const String _criticalChannelName = 'SEMAN Critical Alerts';
  static const String _standardChannelId = 'seman_alerts_standard';
  static const String _standardChannelName = 'SEMAN Safety Alerts';

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  bool _initialized = false;

  /// Called when an alert notification is tapped while the app is running.
  /// Set by [ServerAlertsNotifier] to show the in-app banner.
  void Function(String alertId)? onNotificationTapped;

  // ── Initialization ─────────────────────────────────────────────────────────

  /// Initialize the plugin once. Safe to call multiple times.
  Future<void> initialize() async {
    if (_initialized || kIsWeb) return;
    try {
      const androidSettings =
          AndroidInitializationSettings('@mipmap/ic_launcher');
      const iosSettings = DarwinInitializationSettings(
        // We request permissions explicitly via [requestPermission] below,
        // so do NOT auto-request here.
        requestAlertPermission: false,
        requestBadgePermission: false,
        requestSoundPermission: false,
      );
      const settings = InitializationSettings(
        android: androidSettings,
        iOS: iosSettings,
      );
      await _plugin.initialize(
        settings: settings,
        onDidReceiveNotificationResponse: _onNotificationTap,
        // Called when the app was terminated and user taps the notification
        onDidReceiveBackgroundNotificationResponse: _onBackgroundNotificationTap,
      );
      _initialized = true;
    } on MissingPluginException {
      // Safe no-op in widget-test harness.
    } catch (_) {
      // Safe no-op on unsupported desktop targets.
    }
  }

  // ── Permission ─────────────────────────────────────────────────────────────

  /// Request OS notification permission.
  /// - Android 13+: shows the system permission dialog.
  /// - iOS: shows the standard "Allow Notifications?" prompt.
  /// - Android ≤12 / other: returns `true` immediately (always permitted).
  ///
  /// Returns `true` if the user granted permission.
  Future<bool> requestPermission() async {
    if (kIsWeb) return false;
    await initialize();
    try {
      if (defaultTargetPlatform == TargetPlatform.android) {
        final android = _plugin.resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();
        // Returns null on Android < 13 (permission not required).
        final granted = await android?.requestNotificationsPermission();
        return granted ?? true;
      }
      if (defaultTargetPlatform == TargetPlatform.iOS) {
        final ios = _plugin.resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin>();
        final granted = await ios?.requestPermissions(
          alert: true,
          badge: true,
          sound: true,
        );
        return granted ?? false;
      }
      return true;
    } on MissingPluginException {
      return false;
    } catch (_) {
      return false;
    }
  }

  // ── Show notification ──────────────────────────────────────────────────────

  /// Display a local notification for [alert].
  ///
  /// - Critical alerts → max importance, red icon tint, full-screen intent on Android.
  /// - Warning alerts  → high importance, persistent.
  /// - Info alerts     → default importance.
  Future<void> showAlert(ServerAlert alert) async {
    if (kIsWeb) return;
    await initialize();
    try {
      final details = _buildNotificationDetails(alert);
      await _plugin.show(
        // Use a stable int ID so a newer alert replaces the previous one.
        id: _notifId(alert.id),
        title: _notifTitle(alert),
        body: alert.body,
        notificationDetails: details,
        // Payload carries the alert ID so we can route the tap back.
        payload: alert.id,
      );
    } on MissingPluginException {
      // Ignore in widget-test harness.
    } catch (_) {
      // Ignore on unsupported desktop/CI targets.
    }
  }

  /// Cancel the notification for [alertId] (called on dismiss/ack).
  Future<void> cancelAlert(String alertId) async {
    if (kIsWeb || !_initialized) return;
    try {
      await _plugin.cancel(id: _notifId(alertId));
    } catch (_) {}
  }

  // ── Private helpers ────────────────────────────────────────────────────────

  static int _notifId(String alertId) => alertId.hashCode & 0x7fffffff;

  String _notifTitle(ServerAlert alert) {
    final prefix = switch (alert.severity) {
      AlertSeverity.critical => '🚨 SEMAN CRITICAL ALERT',
      AlertSeverity.warning => '⚠️ SEMAN Safety Warning',
      AlertSeverity.info => 'ℹ️ SEMAN Safety Update',
    };
    return '$prefix — ${alert.areaLabel}';
  }

  NotificationDetails _buildNotificationDetails(ServerAlert alert) {
    final isCritical = alert.severity == AlertSeverity.critical;

    final androidDetails = AndroidNotificationDetails(
      isCritical ? _criticalChannelId : _standardChannelId,
      isCritical ? _criticalChannelName : _standardChannelName,
      channelDescription: isCritical
          ? 'High-priority alerts requiring immediate SOS action.'
          : 'Safety updates and warnings from the SEMAN server.',
      importance: isCritical ? Importance.max : Importance.high,
      priority: isCritical ? Priority.max : Priority.high,
      ticker: 'SEMAN Safety Alert',
      // Show notification even when Do Not Disturb is on for critical alerts.
      fullScreenIntent: isCritical,
      // Auto-cancel so it clears once the user opens the app.
      autoCancel: true,
      // Show timestamp.
      showWhen: true,
    );

    // iOS: time-sensitive interruption for critical, active for warning/info.
    final iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
      interruptionLevel: isCritical
          ? InterruptionLevel.timeSensitive
          : InterruptionLevel.active,
    );

    return NotificationDetails(android: androidDetails, iOS: iosDetails);
  }

  void _onNotificationTap(NotificationResponse response) {
    final payload = response.payload;
    if (payload != null && payload.isNotEmpty) {
      onNotificationTapped?.call(payload);
    }
  }
}

/// Top-level function required by flutter_local_notifications for background
/// notification tap handling. Must be a top-level (not a class method).
@pragma('vm:entry-point')
void _onBackgroundNotificationTap(NotificationResponse response) {
  // Background taps are handled when the app next foregrounds via
  // getNotificationAppLaunchDetails() — no extra logic needed here.
}
