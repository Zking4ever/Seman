import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';

import '../config/backend_config.dart';
import '../models/seman_state_models.dart';

/// Client that manages communication with the SEMAN backend for:
/// - Real-time safety alert reception (auto-polling & inbound push handling)
/// - Alert acknowledgment when user dismisses or sends SOS
/// - Audit logging of emergency SOS dispatches
class BackendAlertClient {
  BackendAlertClient._();
  static final BackendAlertClient instance = BackendAlertClient._();

  Timer? _pollTimer;
  bool _isPolling = false;
  String? _lastAlertId;

  /// Callback fired whenever a new, unacknowledged alert is received.
  /// Bound by [ServerAlertsNotifier] in the app lifecycle.
  void Function(ServerAlert alert)? onAlertReceived;

  /// Starts polling the backend periodically (default: every 12 seconds).
  void startPolling({
    Duration interval = const Duration(seconds: 12),
    void Function(ServerAlert alert)? onAlert,
  }) {
    if (onAlert != null) onAlertReceived = onAlert;
    _pollTimer?.cancel();
    fetchActiveAlert();
    _pollTimer = Timer.periodic(interval, (_) => fetchActiveAlert());
  }

  /// Stops background polling.
  void stopPolling() {
    _pollTimer?.cancel();
    _pollTimer = null;
  }

  /// Polls the active alert endpoint `GET /alerts/active`.
  Future<ServerAlert?> fetchActiveAlert() async {
    if (_isPolling || kIsWeb) return null;
    _isPolling = true;

    HttpClient? client;
    try {
      final uri = Uri.parse(BackendConfig.alertsActive);
      client = HttpClient()..connectionTimeout = const Duration(seconds: 4);

      final request = await client.getUrl(uri);
      request.headers.set(HttpHeaders.acceptHeader, 'application/json');

      final response = await request.close().timeout(
            const Duration(seconds: 4),
          );

      if (response.statusCode == 200) {
        final bodyString = await response.transform(utf8.decoder).join();
        if (bodyString.trim().isEmpty) return null;

        final decoded = jsonDecode(bodyString);
        if (decoded is! Map<String, dynamic>) return null;

        final data = decoded['data'] ?? decoded['alert'] ?? decoded;
        if (data is Map<String, dynamic> && data['id'] != null) {
          final alert = ServerAlert.fromJson(data);
          // Only fire notification if this is a newly received unacknowledged alert.
          if (alert.id != _lastAlertId && !alert.acknowledged) {
            _lastAlertId = alert.id;
            onAlertReceived?.call(alert);
          }
          return alert;
        }
      }
    } catch (_) {
      // Safe no-op when backend server is temporarily unreachable or offline.
    } finally {
      client?.close();
      _isPolling = false;
    }
    return null;
  }

  /// Ingests a push notification payload directly (e.g. from Firebase Cloud Messaging).
  ServerAlert? handleInboundPush(Map<String, dynamic> data) {
    try {
      final alert = ServerAlert.fromJson(data);
      _lastAlertId = alert.id;
      onAlertReceived?.call(alert);
      return alert;
    } catch (_) {
      return null;
    }
  }

  /// Sends alert acknowledgment to backend: `POST /alerts/{id}/ack`.
  Future<bool> acknowledgeAlert(String alertId) async {
    if (kIsWeb) return true;
    HttpClient? client;
    try {
      final uri = Uri.parse(BackendConfig.alertAck(alertId));
      client = HttpClient()..connectionTimeout = const Duration(seconds: 4);

      final request = await client.postUrl(uri);
      request.headers.set(HttpHeaders.contentTypeHeader, 'application/json');
      request.add(utf8.encode(jsonEncode({'acknowledged': true})));

      final response = await request.close().timeout(
            const Duration(seconds: 4),
          );
      return response.statusCode >= 200 && response.statusCode < 300;
    } catch (_) {
      return false;
    } finally {
      client?.close();
    }
  }

  /// Sends SOS audit payload to backend: `POST /sos/trigger`.
  Future<bool> reportSosTrigger(Map<String, dynamic> payload) async {
    if (kIsWeb) return true;
    HttpClient? client;
    try {
      final uri = Uri.parse(BackendConfig.sosTrigger);
      client = HttpClient()..connectionTimeout = const Duration(seconds: 4);

      final request = await client.postUrl(uri);
      request.headers.set(HttpHeaders.contentTypeHeader, 'application/json');
      request.add(utf8.encode(jsonEncode(payload)));

      final response = await request.close().timeout(
            const Duration(seconds: 4),
          );
      return response.statusCode >= 200 && response.statusCode < 300;
    } catch (_) {
      return false;
    } finally {
      client?.close();
    }
  }
}
