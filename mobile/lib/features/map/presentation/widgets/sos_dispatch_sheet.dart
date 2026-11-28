import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_theme.dart';
import '../../../../core/services/sms_service.dart';
import '../../../../core/state/seman_providers.dart';

class SosDispatchSheet extends ConsumerStatefulWidget {
  const SosDispatchSheet({super.key});

  @override
  ConsumerState<SosDispatchSheet> createState() => _SosDispatchSheetState();
}

class _SosDispatchSheetState extends ConsumerState<SosDispatchSheet> {
  int _countdown = 3;
  bool _dispatched = false;
  bool _sending = false;
  String? _resultMessage;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _dispatched = ref.read(mapProvider).sosActive;
    if (!_dispatched) {
      _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
        if (!mounted) return;
        if (_countdown <= 1) {
          timer.cancel();
          _triggerSosNow();
        } else {
          setState(() => _countdown--);
        }
      });
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _triggerSosNow() async {
    _timer?.cancel();
    if (_sending) return;

    final config = ref.read(configProvider);
    final reportsState = ref.read(reportsProvider);
    final message = config.renderPreview(
      address: reportsState.detectedArea,
      battery: '84%',
      mapLink: 'https://seman.live/loc/8492',
    );

    setState(() => _sending = true);

    final result = await SmsService.instance.sendEmergencySms(
      contacts: config.contacts,
      message: message,
    );

    if (!mounted) return;

    ref.read(mapProvider.notifier).setSosActive(true);
    setState(() {
      _sending = false;
      _countdown = 0;
      _dispatched = true;
      _resultMessage = result.message;
    });
  }

  void _resolveSos() {
    _timer?.cancel();
    ref.read(mapProvider.notifier).setSosActive(false);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final config = ref.watch(configProvider);
    final reportsState = ref.watch(reportsProvider);
    final renderedMessage = config.renderPreview(
      address: reportsState.detectedArea,
      battery: '84%',
      mapLink: 'https://seman.live/loc/8492',
    );

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        boxShadow: [
          BoxShadow(
            color: AppColors.sosRed.withValues(alpha: 0.22),
            blurRadius: 48,
            offset: const Offset(0, -8),
          ),
        ],
      ),
      padding: EdgeInsets.fromLTRB(
        20,
        12,
        20,
        MediaQuery.of(context).padding.bottom + 20,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.cocoaLight,
                borderRadius: BorderRadius.circular(999),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: AppColors.sosRed,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.sosRed.withValues(alpha: 0.32),
                      blurRadius: 16,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: const Icon(Icons.sos, color: Colors.white, size: 26),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _dispatched
                          ? 'LEVEL 4 SOS DISPATCHED'
                          : 'DISPATCHING SOS IN ${_countdown}S',
                      style: const TextStyle(
                        fontFamily: AppTheme.headingFont,
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.4,
                        color: AppColors.sosRed,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      _dispatched
                          ? 'Live GPS telemetry streaming to ${config.contacts.length} emergency contacts.'
                          : 'Preparing encrypted beacon for your priority contacts...',
                      style: const TextStyle(
                        fontFamily: AppTheme.bodyFont,
                        fontSize: 12.5,
                        color: AppColors.primarySecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.cocoaSurface.withValues(alpha: 0.65),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: AppColors.cocoa.withValues(alpha: 0.2),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'BEACON PAYLOAD',
                  style: TextStyle(
                    fontFamily: AppTheme.headingFont,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.7,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '"$renderedMessage"',
                  style: const TextStyle(
                    fontFamily: AppTheme.bodyFont,
                    fontSize: 12.5,
                    fontStyle: FontStyle.italic,
                    color: AppColors.primaryDark,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final contact in config.contacts)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(color: AppColors.outlineSoft),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        _dispatched
                            ? Icons.check_circle
                            : Icons.schedule_send,
                        size: 14,
                        color: _dispatched
                            ? AppColors.safeGreen
                            : AppColors.sosRed,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        '${contact.rankBadge}: ${contact.name}',
                        style: const TextStyle(
                          fontFamily: AppTheme.headingFont,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppColors.primary,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
          const SizedBox(height: 18),
          if (!_dispatched) ...[
            ElevatedButton(
              onPressed: _sending ? null : _triggerSosNow,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.sosRed,
                foregroundColor: Colors.white,
                minimumSize: const Size.fromHeight(50),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: _sending
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.5,
                        color: Colors.white,
                      ),
                    )
                  : const Text(
                      'Send SOS Immediately',
                      style: TextStyle(
                        fontFamily: AppTheme.headingFont,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
            ),
            const SizedBox(height: 8),
          ],
          if (_resultMessage != null) ...[
            Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: AppColors.safeGreen.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: AppColors.safeGreen.withValues(alpha: 0.3),
                ),
              ),
              child: Text(
                _resultMessage!,
                style: const TextStyle(
                  fontFamily: AppTheme.bodyFont,
                  fontSize: 12,
                  color: AppColors.safeGreen,
                ),
              ),
            ),
          ],
          OutlinedButton(
            onPressed: _resolveSos,
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.primary,
              side: const BorderSide(color: AppColors.cocoaLight, width: 1.5),
              minimumSize: const Size.fromHeight(48),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            child: Text(
              _dispatched ? 'I Am Safe — End SOS Beacon' : 'Cancel SOS Alert',
              style: const TextStyle(
                fontFamily: AppTheme.headingFont,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
