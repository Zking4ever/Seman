import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_theme.dart';
import '../../../core/models/emergency_contact.dart';
import '../../../core/state/seman_providers.dart';
import '../../../shared/widgets/app_header.dart';

class ConfigScreen extends ConsumerStatefulWidget {
  const ConfigScreen({super.key});

  @override
  ConsumerState<ConfigScreen> createState() => _ConfigScreenState();
}

class _ConfigScreenState extends ConsumerState<ConfigScreen> {
  late final TextEditingController _sosController;
  final FocusNode _sosFocus = FocusNode();
  bool _textareaFocused = false;

  @override
  void initState() {
    super.initState();
    _sosController = TextEditingController(
      text: ref.read(configProvider).sosTemplate,
    );
    _sosFocus.addListener(() {
      if (mounted) {
        setState(() => _textareaFocused = _sosFocus.hasFocus);
      }
    });
  }

  @override
  void dispose() {
    _sosController.dispose();
    _sosFocus.dispose();
    super.dispose();
  }

  void _insertToken(String token) {
    final text = _sosController.text;
    final selection = _sosController.selection;
    final start = selection.isValid ? selection.start : text.length;
    final end = selection.isValid ? selection.end : text.length;
    final inserted = ' $token ';
    final updated = text.replaceRange(start, end, inserted);
    final clipped = updated.length > 320 ? updated.substring(0, 320) : updated;
    _sosController.value = TextEditingValue(
      text: clipped,
      selection: TextSelection.collapsed(
        offset: math.min(start + inserted.length, clipped.length),
      ),
    );
    ref.read(configProvider.notifier).updateTemplate(clipped);
    _sosFocus.requestFocus();
  }

  void _resetDefault() {
    ref.read(configProvider.notifier).resetTemplate();
    final template = ref.read(configProvider).sosTemplate;
    _sosController.value = TextEditingValue(
      text: template,
      selection: TextSelection.collapsed(offset: template.length),
    );
  }

  void _openAddContactSheet() {
    final nameCtrl = TextEditingController();
    final phoneCtrl = TextEditingController();
    final roleCtrl = TextEditingController();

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
                'Add Emergency Contact',
                style: TextStyle(
                  fontFamily: AppTheme.headingFont,
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                'Added contacts receive automated Level 4 SOS dispatches.',
                style: TextStyle(fontSize: 12.5, color: AppColors.cocoa),
              ),
              const SizedBox(height: 14),
              _DialogField(
                controller: nameCtrl,
                label: 'Contact Name',
                hint: 'e.g., Sara (Sister)',
              ),
              const SizedBox(height: 10),
              _DialogField(
                controller: phoneCtrl,
                label: 'Phone Number',
                hint: 'e.g., +1 (555) 201-8843',
                keyboardType: TextInputType.phone,
              ),
              const SizedBox(height: 10),
              _DialogField(
                controller: roleCtrl,
                label: 'Relationship / Role (Optional)',
                hint: 'e.g., Guardian',
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () {
                  if (nameCtrl.text.trim().isEmpty ||
                      phoneCtrl.text.trim().isEmpty) {
                    return;
                  }
                  ref.read(configProvider.notifier).addContact(
                        name: nameCtrl.text,
                        phone: phoneCtrl.text,
                        roleLabel: roleCtrl.text,
                      );
                  Navigator.of(ctx).pop();
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  minimumSize: const Size.fromHeight(50),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: const Text(
                  'Save Emergency Contact',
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

  @override
  Widget build(BuildContext context) {
    final config = ref.watch(configProvider);
    final contacts = config.contacts;
    final previewText = config.renderPreview();

    return Column(
      children: [
        const AppHeader(
          subtitle: 'CONFIG & PROTOCOLS',
          uppercaseSubtitle: true,
          statusLabel: 'Active Shield',
          statusStyle: AppHeaderStatusStyle.shieldActive,
        ),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 128),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 512),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Section 1: Priority Emergency Contacts
                    _SectionCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Container(
                            padding: const EdgeInsets.only(bottom: 12),
                            decoration: const BoxDecoration(
                              border: Border(
                                bottom: BorderSide(
                                  color: AppColors.stoneSubtle,
                                ),
                              ),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Row(
                                    children: [
                                      Container(
                                        width: 32,
                                        height: 32,
                                        decoration: const BoxDecoration(
                                          color: AppColors.cocoaSurface,
                                          shape: BoxShape.circle,
                                        ),
                                        child: const Icon(
                                          Icons.contact_emergency_outlined,
                                          size: 18,
                                          color: AppColors.primary,
                                        ),
                                      ),
                                      const SizedBox(width: 10),
                                      const Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              'Emergency Contacts',
                                              style: TextStyle(
                                                fontFamily:
                                                    AppTheme.headingFont,
                                                fontSize: 16,
                                                fontWeight: FontWeight.w700,
                                                color: AppColors.primary,
                                              ),
                                            ),
                                            Text(
                                              'Alerted automatically in Level 4 SOS',
                                              style: TextStyle(
                                                fontFamily: AppTheme.bodyFont,
                                                fontSize: 12,
                                                color: AppColors.stoneMuted,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.stoneSubtle,
                                    borderRadius: BorderRadius.circular(999),
                                  ),
                                  child: Text(
                                    '${contacts.length} Active',
                                    style: const TextStyle(
                                      fontFamily: AppTheme.headingFont,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.stoneLabel,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 14),
                          for (final contact in contacts) ...[
                            _ContactRow(
                              contact: contact,
                              onCall: () {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      'Dialing ${contact.name} (${contact.phone})...',
                                    ),
                                  ),
                                );
                              },
                              onDelete: () {
                                ref
                                    .read(configProvider.notifier)
                                    .removeContact(contact.id);
                              },
                            ),
                            const SizedBox(height: 12),
                          ],
                          // Dashed Add Emergency Contact button
                          GestureDetector(
                            onTap: _openAddContactSheet,
                            child: CustomPaint(
                              painter: _DashedRoundedPainter(
                                color: AppColors.cocoa.withValues(alpha: 0.45),
                                radius: 12,
                              ),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 12,
                                  horizontal: 16,
                                ),
                                alignment: Alignment.center,
                                child: const Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      Icons.add_circle_outline,
                                      size: 18,
                                      color: AppColors.primary,
                                    ),
                                    SizedBox(width: 8),
                                    Text(
                                      'Add Emergency Contact',
                                      style: TextStyle(
                                        fontFamily: AppTheme.headingFont,
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.primary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 20),

                    // Section 2: Custom SOS Payload Editor
                    _SectionCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Container(
                            padding: const EdgeInsets.only(bottom: 12),
                            decoration: const BoxDecoration(
                              border: Border(
                                bottom: BorderSide(
                                  color: AppColors.stoneSubtle,
                                ),
                              ),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Row(
                                    children: [
                                      Container(
                                        width: 32,
                                        height: 32,
                                        decoration: const BoxDecoration(
                                          color: AppColors.cocoaSurface,
                                          shape: BoxShape.circle,
                                        ),
                                        child: const Icon(
                                          Icons.chat_bubble_outline,
                                          size: 18,
                                          color: AppColors.primary,
                                        ),
                                      ),
                                      const SizedBox(width: 10),
                                      const Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              'Custom SOS Payload',
                                              style: TextStyle(
                                                fontFamily:
                                                    AppTheme.headingFont,
                                                fontSize: 16,
                                                fontWeight: FontWeight.w700,
                                                color: AppColors.primary,
                                              ),
                                            ),
                                            Text(
                                              'Dispatched upon distress trigger',
                                              style: TextStyle(
                                                fontFamily: AppTheme.bodyFont,
                                                fontSize: 12,
                                                color: AppColors.stoneMuted,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                TextButton(
                                  onPressed: _resetDefault,
                                  style: TextButton.styleFrom(
                                    foregroundColor: AppColors.cocoa,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 4,
                                    ),
                                    minimumSize: Size.zero,
                                    tapTargetSize:
                                        MaterialTapTargetSize.shrinkWrap,
                                  ),
                                  child: const Text(
                                    'Reset Default',
                                    style: TextStyle(
                                      fontFamily: AppTheme.headingFont,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 14),
                          const Text(
                            'INJECT DYNAMIC TELEMETRY TOKENS',
                            style: TextStyle(
                              fontFamily: AppTheme.headingFont,
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.8,
                              color: AppColors.cocoa,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              _TokenChip(
                                token: '{Current_Address}',
                                icon: Icons.pin_drop_outlined,
                                onTap: () => _insertToken('{Current_Address}'),
                              ),
                              _TokenChip(
                                token: '{Battery_Level}',
                                icon: Icons.battery_alert_outlined,
                                onTap: () => _insertToken('{Battery_Level}'),
                              ),
                              _TokenChip(
                                token: '{Map_Link}',
                                icon: Icons.link,
                                onTap: () => _insertToken('{Map_Link}'),
                              ),
                            ],
                          ),
                          const SizedBox(height: 14),

                          // Textarea Card
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 160),
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: _textareaFocused
                                    ? AppColors.primary
                                    : AppColors.stoneBorder,
                                width: _textareaFocused ? 1.5 : 1,
                              ),
                            ),
                            child: Column(
                              children: [
                                TextField(
                                  controller: _sosController,
                                  focusNode: _sosFocus,
                                  maxLength: 320,
                                  maxLines: 4,
                                  onChanged: (v) => ref
                                      .read(configProvider.notifier)
                                      .updateTemplate(v),
                                  style: const TextStyle(
                                    fontFamily: AppTheme.bodyFont,
                                    fontSize: 13.5,
                                    height: 1.5,
                                    color: AppColors.stoneText,
                                  ),
                                  decoration: const InputDecoration(
                                    isDense: true,
                                    contentPadding: EdgeInsets.zero,
                                    border: InputBorder.none,
                                    counterText: '',
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Container(
                                  padding: const EdgeInsets.only(top: 8),
                                  decoration: const BoxDecoration(
                                    border: Border(
                                      top: BorderSide(
                                        color: AppColors.stoneSubtle,
                                      ),
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Row(
                                        children: [
                                          Icon(
                                            config.isValidBeaconFormat
                                                ? Icons.verified_outlined
                                                : Icons.info_outline,
                                            size: 15,
                                            color: config.isValidBeaconFormat
                                                ? AppColors.primary
                                                : AppColors.sosRed,
                                          ),
                                          const SizedBox(width: 6),
                                          Text(
                                            config.isValidBeaconFormat
                                                ? 'Valid beacon format'
                                                : 'Add location or map link token',
                                            style: TextStyle(
                                              fontFamily: AppTheme.bodyFont,
                                              fontSize: 12,
                                              fontWeight: FontWeight.w500,
                                              color: config.isValidBeaconFormat
                                                  ? AppColors.stoneLabel
                                                  : AppColors.sosRed,
                                            ),
                                          ),
                                        ],
                                      ),
                                      Text(
                                        '${_sosController.text.length} / 320',
                                        style: const TextStyle(
                                          fontFamily: AppTheme.headingFont,
                                          fontSize: 11,
                                          fontWeight: FontWeight.w600,
                                          color: AppColors.stoneMuted,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: 14),

                          // Live Message Preview Card
                          Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color:
                                  AppColors.cocoaSurface.withValues(alpha: 0.6),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: AppColors.cocoa.withValues(alpha: 0.2),
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Row(
                                  children: [
                                    Icon(
                                      Icons.visibility_outlined,
                                      size: 15,
                                      color: AppColors.primary,
                                    ),
                                    SizedBox(width: 6),
                                    Text(
                                      'LIVE MESSAGE PREVIEW',
                                      style: TextStyle(
                                        fontFamily: AppTheme.headingFont,
                                        fontSize: 12,
                                        fontWeight: FontWeight.w700,
                                        letterSpacing: 0.7,
                                        color: AppColors.primary,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                Container(
                                  width: double.infinity,
                                  padding: const EdgeInsets.all(10),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withValues(alpha: 0.72),
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(
                                      color: AppColors.cocoa
                                          .withValues(alpha: 0.15),
                                    ),
                                  ),
                                  child: Text(
                                    '"$previewText"',
                                    style: const TextStyle(
                                      fontFamily: AppTheme.bodyFont,
                                      fontSize: 12,
                                      fontStyle: FontStyle.italic,
                                      height: 1.45,
                                      color: AppColors.stoneLabel,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 20),

                    // Save Action Pill Button
                    GestureDetector(
                      onTap: config.isSaving
                          ? null
                          : () => ref
                              .read(configProvider.notifier)
                              .saveConfiguration(),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: 16,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.primary,
                          borderRadius: BorderRadius.circular(999),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.primary.withValues(alpha: 0.4),
                              blurRadius: 28,
                              offset: const Offset(0, 12),
                            ),
                          ],
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            if (config.isSaving) ...[
                              const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: AppColors.cocoaSurface,
                                ),
                              ),
                              const SizedBox(width: 10),
                              const Text(
                                'Saving Encrypted SOS Beacon...',
                                style: TextStyle(
                                  fontFamily: AppTheme.headingFont,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
                                ),
                              ),
                            ] else if (config.savedRecently) ...[
                              const Icon(
                                Icons.verified,
                                size: 20,
                                color: AppColors.cocoaSurface,
                              ),
                              const SizedBox(width: 10),
                              const Text(
                                'Configuration Saved & Active!',
                                style: TextStyle(
                                  fontFamily: AppTheme.headingFont,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
                                ),
                              ),
                            ] else ...[
                              const Icon(
                                Icons.check_circle_outline,
                                size: 20,
                                color: AppColors.cocoaSurface,
                              ),
                              const SizedBox(width: 10),
                              const Text(
                                'Save Configuration',
                                style: TextStyle(
                                  fontFamily: AppTheme.headingFont,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 0.3,
                                  color: Colors.white,
                                ),
                              ),
                              const SizedBox(width: 8),
                              const Icon(
                                Icons.arrow_forward,
                                size: 18,
                                color: Colors.white,
                              ),
                            ],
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
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.stoneSubtle),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.06),
            blurRadius: 24,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: child,
    );
  }
}

class _ContactRow extends StatelessWidget {
  const _ContactRow({
    required this.contact,
    required this.onCall,
    required this.onDelete,
  });

  final EmergencyContact contact;
  final VoidCallback onCall;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final isPrimary = contact.priorityRank == 1;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.stoneSubtle),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 6,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: isPrimary ? AppColors.cocoaSurface : AppColors.stoneSubtle,
              shape: BoxShape.circle,
              border: Border.all(
                color: isPrimary
                    ? AppColors.cocoa.withValues(alpha: 0.2)
                    : AppColors.stoneBorder,
              ),
            ),
            alignment: Alignment.center,
            child: Text(
              contact.rankBadge,
              style: TextStyle(
                fontFamily: AppTheme.headingFont,
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: isPrimary ? AppColors.primary : AppColors.stoneLabel,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        contact.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontFamily: AppTheme.headingFont,
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: AppColors.stoneText,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: isPrimary
                            ? AppColors.cocoaSurface
                            : AppColors.stoneSubtle,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        contact.roleLabel,
                        style: TextStyle(
                          fontFamily: AppTheme.headingFont,
                          fontSize: 10,
                          fontWeight:
                              isPrimary ? FontWeight.w700 : FontWeight.w600,
                          color: isPrimary
                              ? AppColors.primary
                              : AppColors.stoneLabel,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  contact.phone,
                  style: const TextStyle(
                    fontFamily: AppTheme.bodyFont,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: AppColors.stoneMuted,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          _CircleActionButton(
            icon: Icons.call_outlined,
            color: AppColors.primary,
            onTap: onCall,
          ),
          const SizedBox(width: 6),
          _CircleActionButton(
            icon: Icons.delete_outline,
            color: const Color(0xFFA8A29E),
            onTap: onDelete,
          ),
        ],
      ),
    );
  }
}

class _CircleActionButton extends StatelessWidget {
  const _CircleActionButton({
    required this.icon,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      shape: const CircleBorder(
        side: BorderSide(color: AppColors.stoneBorder),
      ),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
          width: 32,
          height: 32,
          child: Icon(icon, size: 17, color: color),
        ),
      ),
    );
  }
}

class _TokenChip extends StatelessWidget {
  const _TokenChip({
    required this.token,
    required this.icon,
    required this.onTap,
  });

  final String token;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: AppColors.cocoa.withValues(alpha: 0.3)),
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
            Icon(icon, size: 14, color: AppColors.primary),
            const SizedBox(width: 4),
            Text(
              token,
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
    );
  }
}

class _DialogField extends StatelessWidget {
  const _DialogField({
    required this.controller,
    required this.label,
    required this.hint,
    this.keyboardType,
  });

  final TextEditingController controller;
  final String label;
  final String hint;
  final TextInputType? keyboardType;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontFamily: AppTheme.headingFont,
            fontSize: 11.5,
            fontWeight: FontWeight.w700,
            color: AppColors.primary,
          ),
        ),
        const SizedBox(height: 5),
        TextField(
          controller: controller,
          keyboardType: keyboardType,
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(fontSize: 13, color: AppColors.cocoa),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 12,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppColors.stoneBorder),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(
                color: AppColors.primary,
                width: 1.5,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _DashedRoundedPainter extends CustomPainter {
  const _DashedRoundedPainter({required this.color, required this.radius});

  final Color color;
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    final rrect = RRect.fromRectAndRadius(
      Offset.zero & size,
      Radius.circular(radius),
    );
    final path = Path()..addRRect(rrect);
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.2
      ..style = PaintingStyle.stroke;

    const dash = 5.0;
    const gap = 4.0;
    for (final metric in path.computeMetrics()) {
      double distance = 0;
      while (distance < metric.length) {
        final next = math.min(distance + dash, metric.length);
        canvas.drawPath(metric.extractPath(distance, next), paint);
        distance += dash + gap;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DashedRoundedPainter oldDelegate) {
    return oldDelegate.color != color || oldDelegate.radius != radius;
  }
}
