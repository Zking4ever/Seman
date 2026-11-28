import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_theme.dart';
import '../../core/models/seman_state_models.dart';
import '../../core/services/backend_alert_client.dart';
import '../../core/services/sms_service.dart';
import '../../core/state/seman_providers.dart';

/// Floating in-app banner that appears whenever the backend pushes a
/// [ServerAlert] to the app (via FCM or HTTP poll).
///
/// Layout:
/// ┌────────────────────────────────────────┐
/// │ 🔔  TITLE — area label          [✕]   │
/// │  Alert body text…                      │
/// │  ┌──────────────┐  ┌────────────────┐  │
/// │  │  I'm Safe    │  │  🆘 Send SOS  │  │
/// │  └──────────────┘  └────────────────┘  │
/// └────────────────────────────────────────┘
///
/// Buttons:
/// - **I'm Safe** → dismisses the banner silently (no SMS sent).
/// - **Send SOS** → dispatches the user's custom SOS template via native
///   SIM SMS to all emergency contacts:
///     • Android: direct send via SmsManager (no SMS app opened).
///     • iOS: pre-fills the native Messages composer, user confirms send.
class ServerAlertBanner extends ConsumerStatefulWidget {
  const ServerAlertBanner({super.key});

  @override
  ConsumerState<ServerAlertBanner> createState() => _ServerAlertBannerState();
}

class _ServerAlertBannerState extends ConsumerState<ServerAlertBanner>
    with SingleTickerProviderStateMixin {
  late final AnimationController _slideController;
  late final Animation<Offset> _slideAnim;
  late final Animation<double> _fadeAnim;

  bool _sending = false;
  String? _feedbackMessage;
  bool _feedbackIsError = false;

  @override
  void initState() {
    super.initState();
    _slideController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 340),
    );
    _slideAnim = Tween<Offset>(
      begin: const Offset(0, -1),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _slideController, curve: Curves.easeOut));
    _fadeAnim = CurvedAnimation(parent: _slideController, curve: Curves.easeIn);
    _slideController.forward();
  }

  @override
  void dispose() {
    _slideController.dispose();
    super.dispose();
  }

  // ── Colors by severity ─────────────────────────────────────────────────────

  Color _accentColor(AlertSeverity severity) => switch (severity) {
        AlertSeverity.critical => AppColors.sosRed,
        AlertSeverity.warning => AppColors.wellLitAmber,
        AlertSeverity.info => AppColors.safeGreen,
      };

  Color _surfaceColor(AlertSeverity severity) => switch (severity) {
        AlertSeverity.critical => const Color(0xFFFFF1F1),
        AlertSeverity.warning => const Color(0xFFFFFBEE),
        AlertSeverity.info => const Color(0xFFF1FAF3),
      };

  IconData _severityIcon(AlertSeverity severity) => switch (severity) {
        AlertSeverity.critical => Icons.warning_rounded,
        AlertSeverity.warning => Icons.report_problem_outlined,
        AlertSeverity.info => Icons.info_outline_rounded,
      };

  // ── SOS dispatch ───────────────────────────────────────────────────────────

  Future<void> _sendSos(ServerAlert alert) async {
    if (_sending) return;
    setState(() {
      _sending = true;
      _feedbackMessage = null;
    });

    final config = ref.read(configProvider);
    final reports = ref.read(reportsProvider);

    // Build the SOS message from the user's custom template.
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

    if (result.isSuccess) {
      // Mark SOS active in map state so the map UI reflects it.
      ref.read(mapProvider.notifier).setSosActive(true);
      // Report SOS audit and acknowledge alert to backend server
      BackendAlertClient.instance.acknowledgeAlert(alert.id);
      BackendAlertClient.instance.reportSosTrigger({
        'alert_id': alert.id,
        'latitude': reports.latitude,
        'longitude': reports.longitude,
        'area_label': reports.detectedArea,
        'triggered_at': DateTime.now().toUtc().toIso8601String(),
      });
      // Dismiss the banner — the SOS has been dispatched.
      await _animateDismiss();
      ref.read(serverAlertsProvider.notifier).dismissAlert();
    }

    setState(() {
      _sending = false;
      _feedbackMessage = result.message;
      _feedbackIsError = !result.isSuccess;
    });
  }

  Future<void> _animateDismiss() async {
    await _slideController.reverse();
  }

  Future<void> _dismiss() async {
    await _animateDismiss();
    if (mounted) {
      ref.read(serverAlertsProvider.notifier).dismissAlert();
    }
  }

  // ── Build ──────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final alert = ref.watch(serverAlertsProvider);
    if (alert == null || alert.acknowledged) return const SizedBox.shrink();

    final accent = _accentColor(alert.severity);
    final surface = _surfaceColor(alert.severity);

    return Positioned(
      // Sit just below the AppHeader (which is 64 px + safe-area top).
      top: MediaQuery.of(context).padding.top + 68,
      left: 12,
      right: 12,
      child: SlideTransition(
        position: _slideAnim,
        child: FadeTransition(
          opacity: _fadeAnim,
          child: Material(
            color: Colors.transparent,
            child: Container(
              decoration: BoxDecoration(
                color: surface,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: accent.withValues(alpha: 0.45), width: 1.5),
                boxShadow: [
                  BoxShadow(
                    color: accent.withValues(alpha: 0.22),
                    blurRadius: 32,
                    spreadRadius: 0,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // ── Header row ──────────────────────────────────────
                  Padding(
                    padding: const EdgeInsets.fromLTRB(14, 12, 6, 0),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Severity icon badge
                        Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: accent.withValues(alpha: 0.14),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            _severityIcon(alert.severity),
                            color: accent,
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: 10),
                        // Title + area label
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                alert.title,
                                style: TextStyle(
                                  fontFamily: AppTheme.headingFont,
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w700,
                                  color: accent,
                                  height: 1.2,
                                ),
                              ),
                              if (alert.areaLabel.isNotEmpty) ...[
                                const SizedBox(height: 2),
                                Row(
                                  children: [
                                    Icon(
                                      Icons.location_on_outlined,
                                      size: 11,
                                      color: AppColors.cocoa,
                                    ),
                                    const SizedBox(width: 3),
                                    Expanded(
                                      child: Text(
                                        alert.areaLabel,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontSize: 11,
                                          color: AppColors.cocoa,
                                          fontFamily: AppTheme.bodyFont,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ],
                          ),
                        ),
                        // Dismiss X button
                        SizedBox(
                          width: 32,
                          height: 32,
                          child: IconButton(
                            padding: EdgeInsets.zero,
                            icon: const Icon(
                              Icons.close_rounded,
                              size: 18,
                              color: AppColors.stoneMuted,
                            ),
                            onPressed: _sending ? null : _dismiss,
                          ),
                        ),
                      ],
                    ),
                  ),

                  // ── Alert body ──────────────────────────────────────
                  Padding(
                    padding: const EdgeInsets.fromLTRB(14, 8, 14, 0),
                    child: Text(
                      alert.body,
                      style: const TextStyle(
                        fontFamily: AppTheme.bodyFont,
                        fontSize: 12.5,
                        height: 1.45,
                        color: AppColors.primaryDark,
                      ),
                    ),
                  ),

                  // ── Feedback message (after SMS attempt) ────────────
                  if (_feedbackMessage != null)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(14, 6, 14, 0),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 7,
                        ),
                        decoration: BoxDecoration(
                          color: (_feedbackIsError ? AppColors.sosRed : AppColors.safeGreen)
                              .withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              _feedbackIsError
                                  ? Icons.error_outline
                                  : Icons.check_circle_outline,
                              size: 13,
                              color: _feedbackIsError
                                  ? AppColors.sosRed
                                  : AppColors.safeGreen,
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                _feedbackMessage!,
                                style: TextStyle(
                                  fontFamily: AppTheme.bodyFont,
                                  fontSize: 11.5,
                                  color: _feedbackIsError
                                      ? AppColors.sosRed
                                      : AppColors.safeGreen,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                  // ── Action buttons ──────────────────────────────────
                  Padding(
                    padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
                    child: Row(
                      children: [
                        // "I'm Safe" — silent dismiss
                        Expanded(
                          child: OutlinedButton(
                            onPressed: _sending ? null : _dismiss,
                            style: OutlinedButton.styleFrom(
                              foregroundColor: AppColors.primary,
                              side: BorderSide(
                                color: AppColors.cocoaLight.withValues(alpha: 0.6),
                              ),
                              padding: const EdgeInsets.symmetric(vertical: 11),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: const Text(
                              "I'm Safe",
                              style: TextStyle(
                                fontFamily: AppTheme.headingFont,
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        // "Send SOS" — native SIM SMS dispatch
                        Expanded(
                          flex: 2,
                          child: ElevatedButton(
                            onPressed: _sending ? null : () => _sendSos(alert),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: accent,
                              foregroundColor: Colors.white,
                              elevation: 0,
                              padding: const EdgeInsets.symmetric(vertical: 11),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: _sending
                                ? const SizedBox(
                                    width: 16,
                                    height: 16,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Colors.white,
                                    ),
                                  )
                                : Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Icon(Icons.sos_rounded, size: 18),
                                      const SizedBox(width: 6),
                                      const Text(
                                        'Send SOS',
                                        style: TextStyle(
                                          fontFamily: AppTheme.headingFont,
                                          fontSize: 13,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ],
                                  ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
