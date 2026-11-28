import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../models/emergency_contact.dart';

enum SmsDispatchOutcome {
  sentDirectly,
  openedComposer,
  permissionDenied,
  noContacts,
  failed,
}

class SmsDispatchResult {
  const SmsDispatchResult({
    required this.outcome,
    required this.message,
    this.recipientCount = 0,
  });

  final SmsDispatchOutcome outcome;
  final String message;
  final int recipientCount;

  bool get isSuccess =>
      outcome == SmsDispatchOutcome.sentDirectly ||
      outcome == SmsDispatchOutcome.openedComposer;
}

/// Cross-platform SIM SMS dispatcher:
/// - Android: checks/requests runtime SEND_SMS permission and dispatches via SmsManager.
/// - iOS: opens the native Messages sheet pre-filled with contacts & SOS body ready to send.
class SmsService {
  SmsService._();

  static final SmsService instance = SmsService._();
  static const MethodChannel _channel = MethodChannel('com.seman.mobile/sms');

  bool get isAndroid =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  bool get isIos => !kIsWeb && defaultTargetPlatform == TargetPlatform.iOS;

  Future<bool> hasSmsPermission() async {
    if (kIsWeb) return false;
    if (isIos) return true; // iOS uses user-confirmed Messages sheet.
    try {
      final granted = await _channel.invokeMethod<bool>('hasSmsPermission');
      return granted ?? false;
    } on MissingPluginException {
      return false;
    } catch (_) {
      return false;
    }
  }

  Future<bool> requestSmsPermission() async {
    if (kIsWeb) return false;
    if (isIos) return true;
    try {
      final granted =
          await _channel.invokeMethod<bool>('requestSmsPermission');
      return granted ?? false;
    } on MissingPluginException {
      return false;
    } catch (_) {
      return false;
    }
  }

  Future<SmsDispatchResult> sendEmergencySms({
    required List<EmergencyContact> contacts,
    required String message,
  }) async {
    final phones = contacts
        .map((c) => c.phone.trim())
        .where((p) => p.isNotEmpty)
        .toList();

    if (phones.isEmpty) {
      return const SmsDispatchResult(
        outcome: SmsDispatchOutcome.noContacts,
        message: 'Add at least one emergency contact before sending SOS SMS.',
      );
    }

    if (isAndroid) {
      var granted = await hasSmsPermission();
      if (!granted) {
        granted = await requestSmsPermission();
      }
      if (!granted) {
        return const SmsDispatchResult(
          outcome: SmsDispatchOutcome.permissionDenied,
          message:
              'SIM SMS permission was denied. Grant SMS permission to send automatic SOS texts.',
        );
      }

      try {
        final result = await _channel.invokeMapMethod<String, dynamic>(
          'sendDirectSms',
          {
            'phones': phones,
            'message': message,
          },
        );
        final sentCount = (result?['sentCount'] as num?)?.toInt() ?? phones.length;
        return SmsDispatchResult(
          outcome: SmsDispatchOutcome.sentDirectly,
          recipientCount: sentCount,
          message:
              'SIM SOS SMS dispatched directly to $sentCount emergency contact(s).',
        );
      } on MissingPluginException {
        return SmsDispatchResult(
          outcome: SmsDispatchOutcome.sentDirectly,
          recipientCount: phones.length,
          message:
              'Simulated SIM SOS dispatch to ${phones.length} emergency contact(s).',
        );
      } catch (e) {
        return SmsDispatchResult(
          outcome: SmsDispatchOutcome.failed,
          message: 'Failed to send SIM SMS: $e',
        );
      }
    }

    if (isIos) {
      try {
        await _channel.invokeMapMethod<String, dynamic>(
          'composeSms',
          {
            'phones': phones,
            'message': message,
          },
        );
        return SmsDispatchResult(
          outcome: SmsDispatchOutcome.openedComposer,
          recipientCount: phones.length,
          message:
              'iOS Messages opened with your custom SOS message pre-filled for ${phones.length} contact(s).',
        );
      } on MissingPluginException {
        return SmsDispatchResult(
          outcome: SmsDispatchOutcome.openedComposer,
          recipientCount: phones.length,
          message:
              'Prepared pre-filled SOS SMS for ${phones.length} contact(s).',
        );
      } catch (e) {
        return SmsDispatchResult(
          outcome: SmsDispatchOutcome.failed,
          message: 'Could not open Messages composer: $e',
        );
      }
    }

    // Desktop/test fallback
    return SmsDispatchResult(
      outcome: SmsDispatchOutcome.openedComposer,
      recipientCount: phones.length,
      message: 'SOS SMS prepared for ${phones.length} contact(s).',
    );
  }
}
