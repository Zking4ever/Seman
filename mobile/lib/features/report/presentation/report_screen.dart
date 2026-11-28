import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_theme.dart';
import '../../../core/models/safety_report.dart';
import '../../../core/state/seman_providers.dart';
import '../../../shared/widgets/app_header.dart';

class ReportScreen extends ConsumerStatefulWidget {
  const ReportScreen({super.key});

  @override
  ConsumerState<ReportScreen> createState() => _ReportScreenState();
}

class _ReportScreenState extends ConsumerState<ReportScreen> {
  SafetyStatus? _selectedStatus;
  final Set<HazardTag> _selectedTags = {};
  final TextEditingController _noteController = TextEditingController();
  final FocusNode _noteFocus = FocusNode();
  bool _isSubmitted = false;
  bool _noteFocused = false;
  Timer? _resetTimer;

  static const _presetAreas = [
    '4th St & Oak Ave • Current Location',
    'Central Station Plaza • North Entrance',
    'Oak St & Pine Blvd • Transit Stop',
    'University Way • South Underpass',
  ];

  @override
  void initState() {
    super.initState();
    _noteFocus.addListener(() {
      if (mounted) {
        setState(() => _noteFocused = _noteFocus.hasFocus);
      }
    });
  }

  @override
  void dispose() {
    _resetTimer?.cancel();
    _noteController.dispose();
    _noteFocus.dispose();
    super.dispose();
  }

  void _openChangeAreaSheet(String currentArea) {
    final customController = TextEditingController();
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return Padding(
          padding: EdgeInsets.fromLTRB(
            20,
            14,
            20,
            MediaQuery.of(ctx).viewInsets.bottom +
                MediaQuery.of(ctx).padding.bottom +
                20,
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
              const Text(
                'Select Report Location',
                style: TextStyle(
                  fontFamily: AppTheme.headingFont,
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(height: 12),
              for (final area in _presetAreas)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(
                    Icons.my_location,
                    color: area == currentArea
                        ? AppColors.safeGreen
                        : AppColors.cocoa,
                  ),
                  title: Text(
                    area,
                    style: TextStyle(
                      fontFamily: AppTheme.bodyFont,
                      fontSize: 13.5,
                      fontWeight: area == currentArea
                          ? FontWeight.w700
                          : FontWeight.w500,
                      color: AppColors.stoneText,
                    ),
                  ),
                  onTap: () {
                    ref.read(reportsProvider.notifier).updateDetectedArea(area);
                    Navigator.of(ctx).pop();
                  },
                ),
              const SizedBox(height: 8),
              TextField(
                controller: customController,
                decoration: InputDecoration(
                  hintText: 'Or type street intersection / landmark...',
                  hintStyle: const TextStyle(
                    fontSize: 13,
                    color: AppColors.cocoa,
                  ),
                  filled: true,
                  fillColor: AppColors.pillNeutralBg,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: () {
                  final custom = customController.text.trim();
                  if (custom.isNotEmpty) {
                    ref
                        .read(reportsProvider.notifier)
                        .updateDetectedArea(custom);
                  }
                  Navigator.of(ctx).pop();
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  minimumSize: const Size.fromHeight(48),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: const Text(
                  'Use Custom Location',
                  style: TextStyle(
                    fontFamily: AppTheme.headingFont,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _submitReport() {
    if (_selectedStatus == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select Safe, Caution, or Unsafe first.'),
        ),
      );
      return;
    }

    ref.read(reportsProvider.notifier).submitReport(
          status: _selectedStatus!,
          hazardTags: _selectedTags.toList(),
          note: _noteController.text,
        );

    setState(() => _isSubmitted = true);
    _resetTimer?.cancel();
    _resetTimer = Timer(const Duration(milliseconds: 2400), () {
      if (!mounted) return;
      setState(() {
        _isSubmitted = false;
        _selectedStatus = null;
        _selectedTags.clear();
        _noteController.clear();
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final reportsState = ref.watch(reportsProvider);

    return Column(
      children: [
        const AppHeader(
          subtitle: 'Safety Radar',
          uppercaseSubtitle: true,
          statusLabel: 'ACTIVE',
          statusStyle: AppHeaderStatusStyle.safeActive,
        ),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 118),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 512),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // 1. Detected Area Pill Card
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: AppColors.stoneBorder.withValues(alpha: 0.9),
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.primary.withValues(alpha: 0.06),
                            blurRadius: 12,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 44,
                            height: 44,
                            decoration: const BoxDecoration(
                              color: AppColors.safeBg,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.my_location,
                              color: AppColors.safeChipText,
                              size: 22,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'DETECTED AREA',
                                  style: TextStyle(
                                    fontFamily: AppTheme.headingFont,
                                    fontSize: 10,
                                    fontWeight: FontWeight.w600,
                                    letterSpacing: 0.8,
                                    color: AppColors.stoneMuted,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  reportsState.detectedArea,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontFamily: AppTheme.bodyFont,
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.stoneText,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          Material(
                            color: AppColors.stoneSubtle,
                            borderRadius: BorderRadius.circular(999),
                            child: InkWell(
                              borderRadius: BorderRadius.circular(999),
                              onTap: () => _openChangeAreaSheet(
                                reportsState.detectedArea,
                              ),
                              child: const Padding(
                                padding: EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 7,
                                ),
                                child: Text(
                                  'Change',
                                  style: TextStyle(
                                    fontFamily: AppTheme.headingFont,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    letterSpacing: 0.3,
                                    color: AppColors.stoneText,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 20),

                    // 2. Area Safety Status Section
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'AREA SAFETY STATUS',
                            style: TextStyle(
                              fontFamily: AppTheme.headingFont,
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.8,
                              color: AppColors.stoneLabel,
                            ),
                          ),
                          Text(
                            _selectedStatus?.hintLabel ?? 'Tap to select',
                            style: TextStyle(
                              fontFamily: AppTheme.bodyFont,
                              fontSize: 12,
                              fontWeight: _selectedStatus != null
                                  ? FontWeight.w600
                                  : FontWeight.w400,
                              color: _selectedStatus != null
                                  ? AppColors.primary
                                  : AppColors.stoneMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: _StatusOptionCard(
                            label: 'Safe',
                            icon: Icons.verified_user,
                            badgeBg: AppColors.safeBg,
                            badgeBorder: AppColors.safeBorder,
                            iconColor: AppColors.safeGreen,
                            selected: _selectedStatus == SafetyStatus.safe,
                            onTap: () => setState(
                              () => _selectedStatus = SafetyStatus.safe,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _StatusOptionCard(
                            label: 'Caution',
                            icon: Icons.warning_rounded,
                            badgeBg: AppColors.cautionBg,
                            badgeBorder: AppColors.cautionBorder,
                            iconColor: AppColors.cautionAmber,
                            selected: _selectedStatus == SafetyStatus.caution,
                            onTap: () => setState(
                              () => _selectedStatus = SafetyStatus.caution,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _StatusOptionCard(
                            label: 'Unsafe',
                            icon: Icons.gpp_bad,
                            badgeBg: AppColors.unsafeBg,
                            badgeBorder: AppColors.unsafeBorder,
                            iconColor: AppColors.unsafeRed,
                            selected: _selectedStatus == SafetyStatus.unsafe,
                            onTap: () => setState(
                              () => _selectedStatus = SafetyStatus.unsafe,
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 20),

                    // 3. What's Happening? Quick Hazard Tags
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 4),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            "WHAT'S HAPPENING?",
                            style: TextStyle(
                              fontFamily: AppTheme.headingFont,
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.8,
                              color: AppColors.stoneLabel,
                            ),
                          ),
                          Text(
                            'Optional',
                            style: TextStyle(
                              fontFamily: AppTheme.bodyFont,
                              fontSize: 12,
                              color: AppColors.stoneMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final tag in HazardTag.values)
                          _HazardChip(
                            label: tag.label,
                            icon: _iconForHazard(tag),
                            selected: _selectedTags.contains(tag),
                            onTap: () {
                              setState(() {
                                if (_selectedTags.contains(tag)) {
                                  _selectedTags.remove(tag);
                                } else {
                                  _selectedTags.add(tag);
                                }
                              });
                            },
                          ),
                      ],
                    ),

                    const SizedBox(height: 20),

                    // 4. Additional Details Note Box
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'ADDITIONAL DETAILS',
                            style: TextStyle(
                              fontFamily: AppTheme.headingFont,
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.8,
                              color: AppColors.stoneLabel,
                            ),
                          ),
                          Text(
                            '${_noteController.text.length}/200',
                            style: const TextStyle(
                              fontFamily: AppTheme.bodyFont,
                              fontSize: 12,
                              color: AppColors.stoneMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 160),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: _noteFocused
                              ? AppColors.primary
                              : AppColors.stoneBorder,
                          width: _noteFocused ? 1.5 : 1,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: _noteFocused
                                ? AppColors.primary.withValues(alpha: 0.10)
                                : Colors.black.withValues(alpha: 0.03),
                            blurRadius: _noteFocused ? 10 : 6,
                            offset: const Offset(0, 1),
                          ),
                        ],
                      ),
                      child: TextField(
                        controller: _noteController,
                        focusNode: _noteFocus,
                        maxLength: 200,
                        maxLines: 3,
                        onChanged: (_) => setState(() {}),
                        style: const TextStyle(
                          fontFamily: AppTheme.bodyFont,
                          fontSize: 14,
                          height: 1.5,
                          color: AppColors.stoneText,
                        ),
                        decoration: const InputDecoration(
                          isDense: true,
                          contentPadding: EdgeInsets.zero,
                          border: InputBorder.none,
                          counterText: '',
                          hintText: 'Add a brief note about this area...',
                          hintStyle: TextStyle(
                            fontFamily: AppTheme.bodyFont,
                            fontSize: 14,
                            color: Color(0xFFA8A29E),
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 22),

                    // 5. Primary Action: Submit Safety Report Button
                    GestureDetector(
                      onTap: _submitReport,
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 220),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: 15,
                        ),
                        decoration: BoxDecoration(
                          color: _isSubmitted
                              ? const Color(0xFF047857)
                              : AppColors.primary,
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: (_isSubmitted
                                      ? const Color(0xFF047857)
                                      : AppColors.primary)
                                  .withValues(alpha: 0.25),
                              blurRadius: 12,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              _isSubmitted
                                  ? 'Report Submitted • Thank You'
                                  : 'Submit Safety Report',
                              style: const TextStyle(
                                fontFamily: AppTheme.headingFont,
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.3,
                                color: Colors.white,
                              ),
                            ),
                            Icon(
                              _isSubmitted
                                  ? Icons.check_circle
                                  : Icons.arrow_forward,
                              color: Colors.white,
                              size: 20,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  static IconData _iconForHazard(HazardTag tag) {
    return switch (tag) {
      HazardTag.poorLighting => Icons.lightbulb_outline,
      HazardTag.isolatedArea => Icons.person_off_outlined,
      HazardTag.suspiciousActivity => Icons.visibility_outlined,
      HazardTag.roadHazard => Icons.construction_outlined,
      HazardTag.highFootTraffic => Icons.groups_outlined,
    };
  }
}

class _StatusOptionCard extends StatelessWidget {
  const _StatusOptionCard({
    required this.label,
    required this.icon,
    required this.badgeBg,
    required this.badgeBorder,
    required this.iconColor,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final Color badgeBg;
  final Color badgeBorder;
  final Color iconColor;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 10),
        decoration: BoxDecoration(
          color: selected ? AppColors.primary : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: selected
                ? AppColors.primary
                : AppColors.stoneBorder.withValues(alpha: 0.85),
            width: 2,
          ),
          boxShadow: [
            BoxShadow(
              color: selected
                  ? AppColors.primary.withValues(alpha: 0.18)
                  : Colors.black.withValues(alpha: 0.03),
              blurRadius: selected ? 14 : 6,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: badgeBg,
                shape: BoxShape.circle,
                border: Border.all(color: badgeBorder),
              ),
              child: Icon(icon, size: 24, color: iconColor),
            ),
            const SizedBox(height: 10),
            Text(
              label,
              style: TextStyle(
                fontFamily: AppTheme.headingFont,
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: selected ? Colors.white : AppColors.stoneText,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HazardChip extends StatelessWidget {
  const _HazardChip({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? AppColors.primary : Colors.white,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: selected ? AppColors.primary : AppColors.stoneBorder,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.03),
              blurRadius: 4,
              offset: const Offset(0, 1),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 16,
              color: selected ? Colors.white : AppColors.stoneMuted,
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontFamily: AppTheme.headingFont,
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: selected ? Colors.white : AppColors.stoneText,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
