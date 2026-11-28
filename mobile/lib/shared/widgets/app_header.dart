import 'package:flutter/material.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_theme.dart';

enum AppHeaderStatusStyle {
  radarActive,
  safeActive,
  shieldActive,
}

class AppHeader extends StatefulWidget {
  const AppHeader({
    super.key,
    required this.subtitle,
    this.badgeText,
    this.statusLabel = 'ACTIVE',
    this.statusStyle = AppHeaderStatusStyle.radarActive,
    this.uppercaseSubtitle = false,
  });

  final String subtitle;
  final String? badgeText;
  final String statusLabel;
  final AppHeaderStatusStyle statusStyle;
  final bool uppercaseSubtitle;

  @override
  State<AppHeader> createState() => _AppHeaderState();
}

class _AppHeaderState extends State<AppHeader>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulseController;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final (bgColor, borderColor, dotColor, textColor) = switch (widget.statusStyle) {
      AppHeaderStatusStyle.radarActive => (
          AppColors.pillNeutralBg,
          AppColors.cocoaLight.withValues(alpha: 0.6),
          AppColors.activeGreen,
          AppColors.primary,
        ),
      AppHeaderStatusStyle.safeActive => (
          AppColors.safeChipBg,
          AppColors.safeChipBorder.withValues(alpha: 0.7),
          AppColors.safeGreen,
          AppColors.safeChipText,
        ),
      AppHeaderStatusStyle.shieldActive => (
          AppColors.cocoaSurface,
          AppColors.cocoa.withValues(alpha: 0.2),
          AppColors.primary,
          AppColors.primary,
        ),
    };

    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.96),
        border: const Border(
          bottom: BorderSide(color: AppColors.headerBorder, width: 1),
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: SizedBox(
          height: 64,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Brand Emblem + Wordmark
                Flexible(
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: AppColors.logoCanvas,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: AppColors.cocoaLight.withValues(alpha: 0.65),
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.primary.withValues(alpha: 0.06),
                              blurRadius: 6,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: Image.asset(
                          'assets/images/seman_logo.png',
                          fit: BoxFit.contain,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Flexible(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  'SEMAN',
                                  style: Theme.of(context)
                                      .textTheme
                                      .headlineMedium
                                      ?.copyWith(
                                        color: AppColors.primary,
                                        height: 1.0,
                                      ),
                                ),
                                if (widget.badgeText != null) ...[
                                  const SizedBox(width: 6),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 6,
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColors.cocoaSurface,
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    child: Text(
                                      widget.badgeText!.toUpperCase(),
                                      style: const TextStyle(
                                        fontFamily: AppTheme.headingFont,
                                        fontSize: 10,
                                        fontWeight: FontWeight.w700,
                                        letterSpacing: 1.1,
                                        color: AppColors.primary,
                                        height: 1.1,
                                      ),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                            const SizedBox(height: 2),
                            Text(
                              widget.uppercaseSubtitle
                                  ? widget.subtitle.toUpperCase()
                                  : widget.subtitle,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontFamily: widget.uppercaseSubtitle
                                    ? AppTheme.headingFont
                                    : AppTheme.bodyFont,
                                fontSize: widget.uppercaseSubtitle ? 10.5 : 11,
                                fontWeight: widget.uppercaseSubtitle
                                    ? FontWeight.w600
                                    : FontWeight.w500,
                                letterSpacing:
                                    widget.uppercaseSubtitle ? 0.8 : 0.2,
                                color: AppColors.cocoa,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                // Live Active Status Pill
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: bgColor,
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(color: borderColor),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      FadeTransition(
                        opacity: Tween<double>(begin: 0.35, end: 1.0)
                            .animate(_pulseController),
                        child: Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: dotColor,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        widget.statusLabel,
                        softWrap: false,
                        style: TextStyle(
                          fontFamily: AppTheme.headingFont,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.7,
                          color: textColor,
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
    );
  }
}
