import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_theme.dart';
import '../../core/models/seman_state_models.dart';
import '../../core/services/sms_service.dart';
import '../../core/state/seman_providers.dart';

/// Top floating banner displayed whenever an unacknowledged server alert arrives.
/// Gives the user an immediate 1-tap "Send SOS" button that dispatches their
/// custom SOS message (direct SIM SMS on Android, pre-filled composer on iOS).
class ServerAlertBanner extends ConsumerStatefulWidget {
  const ServerAlertBanner({super.key});

  @override
  ConsumerState<ServerAlertBanner> createState() => _ServerAlertBannerState();
}

class _ServerAlertBannerState extends ConsumerState<ServerAlertBanner> {
  bool _sending = false;

  Future<void> _handleSendSos(ServerAlert alert) async {
    setState(() => _sending = true);
    final config = ref.read(configProvider);
    final reports = ref.read(reportsProvider);
    final message = config.renderPreview(
      address: reports.detectedArea,
      battery: '84%',
      mapLink:
          'https://seman.live/loc/${reports.latitude.toStringAsFixed(4)},${reports.longitude.toStringAsFixed(4)}',
    );

    final result = await SmsService.instance.sendEmergencySms(
      contacts: config.contacts,
      message: message,
    );

    if (!mounted) return;
    setState(() => _sending = false);

    if (result.isSuccess) {
      ref.read(mapProvider.notifier).setSosActive(true);
      ref.read(serverAlertsProvider.notifier).dismissAlert();
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor:
            result.isSuccess ? AppColors.primaryDark : AppColors.sosRed,
        content: Text(result.message),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final alert = ref.watch(serverAlertsProvider);
    if (alert == null || alert.acknowledged) {
      return const SizedBox.shrink();
    }

    return Positioned(
      top: MediaQuery.of(context).padding.top + 72,
      left: 16,
      right: 16,
      child: Material(
        color: Colors.transparent,
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AppColors.sosBorder, width: 1.5),
            boxShadow: [
              BoxShadow(
                color: AppColors.sosRed.withValues(alpha: 0.24),
                blurRadius: 28,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 34,
                    height: 34,
                    decoration: const BoxDecoration(
                      color: AppColors.sosSurface,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.notifications_active,
                      color: AppColors.sosRed,
                      size: 19,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          alert.title,
                          style: const TextStyle(
                            fontFamily: AppTheme.headingFont,
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                            color: AppColors.sosText,
                          ),
                        ),
                        Text(
                          alert.areaLabel,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 11.5,
                            color: AppColors.cocoa,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    visualDensity: VisualDensity.compact,
                    icon: const Icon(
                      Icons.close,
                      size: 18,
                      color: AppColors.stoneMuted,
                    ),
                    onPressed: () =>
                        ref.read(serverAlertsProvider.notifier).dismissAlert(),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                alert.body,
                style: const TextStyle(
                  fontFamily: AppTheme.bodyFont,
                  fontSize: 12.5,
                  height: 1.4,
                  color: AppColors.primaryDark,
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: _sending
                          ? null
                          : () => ref
                              .read(serverAlertsProvider.notifier)
                              .dismissAlert(),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.primary,
                        side: const BorderSide(color: AppColors.cocoaLight),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text(
                        "I'm Safe",
                        style: TextStyle(
                          fontFamily: AppTheme.headingFont,
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    flex: 2,
                    child: ElevatedButton.icon(
                      onPressed:
                          _sending ? null : () => _handleSendSos(alert),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.sosRed,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      icon: _sending
                          ? const SizedBox(
                              width: 14,
                              height: 14,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Icon(Icons.sos, size: 18),
                      label: Text(
                        _sending ? 'Sending...' : 'Send SOS',
                        style: const TextStyle(
                          fontFamily: AppTheme.headingFont,
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
