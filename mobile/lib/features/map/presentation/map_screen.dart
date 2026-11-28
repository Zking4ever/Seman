import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_theme.dart';
import '../../../core/models/safe_route.dart';
import '../../../core/models/seman_state_models.dart';
import '../../../core/state/seman_providers.dart';
import '../../../shared/widgets/app_header.dart';
import 'widgets/sos_dispatch_sheet.dart';
import 'widgets/tactical_map_canvas.dart';

class MapScreen extends ConsumerStatefulWidget {
  const MapScreen({super.key});

  @override
  ConsumerState<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends ConsumerState<MapScreen>
    with SingleTickerProviderStateMixin {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocus = FocusNode();
  late final AnimationController _routeDotController;
  bool _showSuggestions = false;

  @override
  void initState() {
    super.initState();
    _routeDotController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);

    _searchFocus.addListener(() {
      if (mounted) {
        setState(() => _showSuggestions = _searchFocus.hasFocus);
      }
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocus.dispose();
    _routeDotController.dispose();
    super.dispose();
  }

  void _showBadgeInfo(String title, String detail) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(
                fontFamily: AppTheme.headingFont,
                fontWeight: FontWeight.w700,
                fontSize: 13,
              ),
            ),
            const SizedBox(height: 2),
            Text(detail, style: const TextStyle(fontSize: 12)),
          ],
        ),
      ),
    );
  }

  void _openRoutePreferencesSheet(RoutePreferences current) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        var prefs = current;
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            return Padding(
              padding: EdgeInsets.fromLTRB(
                20,
                14,
                20,
                MediaQuery.of(ctx).padding.bottom + 20,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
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
                    'Route Safety Preferences',
                    style: TextStyle(
                      fontFamily: AppTheme.headingFont,
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Customize how SEMAN prioritizes safe corridors.',
                    style: TextStyle(
                      fontSize: 12.5,
                      color: AppColors.cocoa,
                    ),
                  ),
                  const SizedBox(height: 12),
                  _PrefSwitchTile(
                    title: 'Prefer Well-Lit Streets',
                    subtitle: 'Route along verified streetlamps & open venues',
                    value: prefs.preferWellLit,
                    onChanged: (v) => setModalState(
                      () => prefs = prefs.copyWith(preferWellLit: v),
                    ),
                  ),
                  _PrefSwitchTile(
                    title: 'Avoid Dim Corridors',
                    subtitle: 'Bypass low-visibility alleys & caution segments',
                    value: prefs.avoidDimCorridors,
                    onChanged: (v) => setModalState(
                      () => prefs = prefs.copyWith(avoidDimCorridors: v),
                    ),
                  ),
                  _PrefSwitchTile(
                    title: 'Include Verified Havens',
                    subtitle: 'Keep 24/7 safe checkpoints along route',
                    value: prefs.includeVerifiedHavens,
                    onChanged: (v) => setModalState(
                      () => prefs = prefs.copyWith(includeVerifiedHavens: v),
                    ),
                  ),
                  _PrefSwitchTile(
                    title: 'Share Live Telemetry',
                    subtitle: 'Stream route progress to Primary contact',
                    value: prefs.shareLiveTelemetry,
                    onChanged: (v) => setModalState(
                      () => prefs = prefs.copyWith(shareLiveTelemetry: v),
                    ),
                  ),
                  const SizedBox(height: 12),
                  ElevatedButton(
                    onPressed: () {
                      ref.read(mapProvider.notifier).updatePreferences(prefs);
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
                      'Apply Route Preferences',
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
      },
    );
  }

  void _openLayersSheet(MapState mapState) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return Consumer(
          builder: (ctx, modalRef, _) {
            final state = modalRef.watch(mapProvider);
            return Padding(
              padding: EdgeInsets.fromLTRB(
                20,
                14,
                20,
                MediaQuery.of(ctx).padding.bottom + 20,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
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
                    'Safety Radar Layers',
                    style: TextStyle(
                      fontFamily: AppTheme.headingFont,
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(height: 12),
                  _PrefSwitchTile(
                    title: 'Haven & Caution Badges',
                    subtitle: 'Show Haven 04, Well-Lit, and Dim Path markers',
                    value: state.showSafetyBadges,
                    onChanged: (_) =>
                        modalRef.read(mapProvider.notifier).toggleSafetyBadges(),
                  ),
                  _PrefSwitchTile(
                    title: 'Street Illumination Overlay',
                    subtitle: 'Highlight well-lit vs dim corridors',
                    value: state.showIlluminationLayer,
                    onChanged: (_) => modalRef
                        .read(mapProvider.notifier)
                        .toggleIlluminationLayer(),
                  ),
                  _PrefSwitchTile(
                    title: 'OpenStreetMap Tile Backdrop',
                    subtitle: 'Overlay live street map tiles beneath radar',
                    value: state.showStreetTilesLayer,
                    onChanged: (_) => modalRef
                        .read(mapProvider.notifier)
                        .toggleStreetTilesLayer(),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _openSosSheet() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const SosDispatchSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final mapState = ref.watch(mapProvider);
    final reportsState = ref.watch(reportsProvider);
    final query = mapState.searchQuery.trim().toLowerCase();
    final filteredDestinations = MapNotifier.presetDestinations.where((d) {
      if (query.isEmpty) return true;
      return d.name.toLowerCase().contains(query) ||
          d.subtitle.toLowerCase().contains(query);
    }).toList();

    return Column(
      children: [
        const AppHeader(
          subtitle: 'Route Safety Protocol',
          badgeText: 'Radar',
          statusLabel: 'ACTIVE',
          statusStyle: AppHeaderStatusStyle.radarActive,
        ),
        Expanded(
          child: Stack(
            children: [
              // 1. Tactical Map Viewport
              Positioned.fill(
                child: GestureDetector(
                  onTap: () => _searchFocus.unfocus(),
                  child: TacticalMapCanvas(
                    is3dEnabled: mapState.is3dEnabled,
                    showIlluminationLayer: mapState.showIlluminationLayer,
                    showStreetTilesLayer: mapState.showStreetTilesLayer,
                    showSafetyBadges: mapState.showSafetyBadges,
                    recenterNonce: mapState.recenterNonce,
                    submittedReports: reportsState.submittedReports,
                    onBadgeTap: _showBadgeInfo,
                  ),
                ),
              ),

              // 2. Floating Pill Search Bar + Autocomplete Suggestions
              Positioned(
                top: 12,
                left: 16,
                right: 16,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(color: AppColors.outlineSoft),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.primary.withValues(alpha: 0.08),
                            blurRadius: 20,
                            offset: const Offset(0, 6),
                          ),
                        ],
                      ),
                      padding: const EdgeInsets.fromLTRB(16, 6, 8, 6),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.search,
                            color: AppColors.cocoa,
                            size: 20,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: TextField(
                              controller: _searchController,
                              focusNode: _searchFocus,
                              onChanged: (val) => ref
                                  .read(mapProvider.notifier)
                                  .setSearchQuery(val),
                              style: const TextStyle(
                                fontFamily: AppTheme.bodyFont,
                                fontSize: 14,
                                color: AppColors.primary,
                              ),
                              decoration: InputDecoration(
                                isDense: true,
                                border: InputBorder.none,
                                hintText:
                                    'Search destination, havens, or addresses...',
                                hintStyle: TextStyle(
                                  fontFamily: AppTheme.bodyFont,
                                  fontSize: 14,
                                  color: AppColors.cocoa.withValues(alpha: 0.72),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          Material(
                            color: AppColors.cocoaSurface,
                            shape: const CircleBorder(),
                            child: InkWell(
                              customBorder: const CircleBorder(),
                              onTap: () => _openRoutePreferencesSheet(
                                mapState.preferences,
                              ),
                              child: const SizedBox(
                                width: 34,
                                height: 34,
                                child: Icon(
                                  Icons.tune,
                                  color: AppColors.primary,
                                  size: 18,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (_showSuggestions && filteredDestinations.isNotEmpty)
                      Container(
                        margin: const EdgeInsets.only(top: 8),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: AppColors.outlineSoft),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.primary.withValues(alpha: 0.12),
                              blurRadius: 24,
                              offset: const Offset(0, 8),
                            ),
                          ],
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            for (var i = 0;
                                i < filteredDestinations.length;
                                i++) ...[
                              if (i > 0)
                                const Divider(
                                  height: 1,
                                  color: AppColors.outlineSoft,
                                ),
                              ListTile(
                                dense: true,
                                leading: CircleAvatar(
                                  radius: 16,
                                  backgroundColor:
                                      filteredDestinations[i].isHaven
                                          ? AppColors.cocoaSurface
                                          : AppColors.pillNeutralBg,
                                  child: Icon(
                                    filteredDestinations[i].isHaven
                                        ? Icons.shield
                                        : Icons.directions_walk,
                                    size: 16,
                                    color: AppColors.primary,
                                  ),
                                ),
                                title: Text(
                                  filteredDestinations[i].name,
                                  style: const TextStyle(
                                    fontFamily: AppTheme.headingFont,
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.primary,
                                  ),
                                ),
                                subtitle: Text(
                                  filteredDestinations[i].subtitle,
                                  style: const TextStyle(
                                    fontSize: 11.5,
                                    color: AppColors.cocoa,
                                  ),
                                ),
                                trailing: Text(
                                  '${filteredDestinations[i].safetyPercent}%',
                                  style: const TextStyle(
                                    fontFamily: AppTheme.headingFont,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.activeGreen,
                                  ),
                                ),
                                onTap: () {
                                  ref
                                      .read(mapProvider.notifier)
                                      .selectDestination(
                                          filteredDestinations[i]);
                                  _searchController.text =
                                      filteredDestinations[i].name;
                                  _searchFocus.unfocus();
                                },
                              ),
                            ],
                          ],
                        ),
                      ),
                  ],
                ),
              ),

              // 3. Floating Map Control Rail on Right Edge
              Positioned(
                right: 16,
                top: 80,
                child: Column(
                  children: [
                    _MapRailButton(
                      tooltip: 'Recenter My Location',
                      onTap: () {
                        ref.read(mapProvider.notifier).recenter();
                        _showBadgeInfo(
                          'Location Recentered',
                          'Map centered on your live GPS beacon.',
                        );
                      },
                      child: const Icon(
                        Icons.my_location,
                        size: 20,
                        color: AppColors.primary,
                      ),
                    ),
                    const SizedBox(height: 10),
                    _MapRailButton(
                      tooltip: 'Toggle 3D View',
                      isActive: mapState.is3dEnabled,
                      onTap: () => ref.read(mapProvider.notifier).toggle3d(),
                      child: const Text(
                        '3D',
                        style: TextStyle(
                          fontFamily: AppTheme.headingFont,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    _MapRailButton(
                      tooltip: 'Safety Layers',
                      isActive: mapState.showStreetTilesLayer,
                      onTap: () => _openLayersSheet(mapState),
                      child: const Icon(
                        Icons.layers_outlined,
                        size: 20,
                        color: AppColors.primary,
                      ),
                    ),
                    const SizedBox(height: 10),
                    _MapRailButton(
                      tooltip: 'Street Illumination Layer',
                      isActive: mapState.showIlluminationLayer,
                      filledStyle: mapState.showIlluminationLayer,
                      onTap: () => ref
                          .read(mapProvider.notifier)
                          .toggleIlluminationLayer(),
                      child: Icon(
                        mapState.showIlluminationLayer
                            ? Icons.wb_incandescent
                            : Icons.wb_incandescent_outlined,
                        size: 20,
                        color: AppColors.primary,
                      ),
                    ),
                  ],
                ),
              ),

              // 4. Floating Route Summary Card with Emergency SOS
              Positioned(
                left: 16,
                right: 16,
                bottom: 92,
                child: SafeArea(
                  top: false,
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 448),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: AppColors.outlineSoft),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.primary.withValues(alpha: 0.12),
                              blurRadius: 32,
                              offset: const Offset(0, 12),
                            ),
                          ],
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Row(
                                children: [
                                  FadeTransition(
                                    opacity: Tween<double>(begin: 0.4, end: 1.0)
                                        .animate(_routeDotController),
                                    child: Container(
                                      width: 10,
                                      height: 10,
                                      decoration: BoxDecoration(
                                        color: mapState.sosActive
                                            ? AppColors.sosRed
                                            : AppColors.activeGreen,
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text(
                                          mapState.activeRoute.title,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            fontFamily: AppTheme.headingFont,
                                            fontSize: 13.5,
                                            fontWeight: FontWeight.w700,
                                            color: AppColors.primary,
                                            height: 1.2,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          mapState.sosActive
                                              ? 'SOS Beacon Active • Streaming GPS'
                                              : mapState.activeRoute.subtitle,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            fontFamily: AppTheme.bodyFont,
                                            fontSize: 12,
                                            fontWeight: FontWeight.w500,
                                            color: mapState.sosActive
                                                ? AppColors.sosRed
                                                : AppColors.cocoa,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 12),
                            // Vivid Warm Emergency SOS Button
                            GestureDetector(
                              onTap: _openSosSheet,
                              child: Container(
                                height: 40,
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 14),
                                decoration: BoxDecoration(
                                  color: AppColors.sosRed,
                                  borderRadius: BorderRadius.circular(12),
                                  boxShadow: [
                                    BoxShadow(
                                      color: AppColors.sosRed
                                          .withValues(alpha: 0.35),
                                      blurRadius: 14,
                                      offset: const Offset(0, 4),
                                    ),
                                  ],
                                ),
                                child: const Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.sos,
                                      color: Colors.white,
                                      size: 18,
                                    ),
                                    SizedBox(width: 5),
                                    Text(
                                      'SOS',
                                      style: TextStyle(
                                        fontFamily: AppTheme.headingFont,
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w700,
                                        letterSpacing: 0.8,
                                        color: Colors.white,
                                      ),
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
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _MapRailButton extends StatelessWidget {
  const _MapRailButton({
    required this.tooltip,
    required this.onTap,
    required this.child,
    this.isActive = false,
    this.filledStyle = false,
  });

  final String tooltip;
  final VoidCallback onTap;
  final Widget child;
  final bool isActive;
  final bool filledStyle;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: filledStyle ? AppColors.cocoaSurface : Colors.white,
        shape: CircleBorder(
          side: BorderSide(
            color: filledStyle
                ? AppColors.cocoaLight.withValues(alpha: 0.65)
                : AppColors.outlineSoft,
          ),
        ),
        elevation: 0,
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: AppColors.primary.withValues(alpha: 0.08),
                  blurRadius: 14,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            alignment: Alignment.center,
            child: child,
          ),
        ),
      ),
    );
  }
}

class _PrefSwitchTile extends StatelessWidget {
  const _PrefSwitchTile({
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return SwitchListTile.adaptive(
      contentPadding: EdgeInsets.zero,
      activeTrackColor: AppColors.primary,
      title: Text(
        title,
        style: const TextStyle(
          fontFamily: AppTheme.headingFont,
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: AppColors.primary,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: const TextStyle(
          fontSize: 12,
          color: AppColors.cocoa,
        ),
      ),
      value: value,
      onChanged: onChanged,
    );
  }
}
