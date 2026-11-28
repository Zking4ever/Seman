import 'package:material_ui/material_ui.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart' show LatLng;

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_theme.dart';
import '../../../core/models/safe_route.dart';
import '../../../core/models/seman_state_models.dart';
import '../../../core/state/seman_providers.dart';
import '../../../shared/widgets/app_header.dart';
import 'widgets/sos_dispatch_sheet.dart';

class MapScreen extends ConsumerStatefulWidget {
  const MapScreen({super.key});

  @override
  ConsumerState<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends ConsumerState<MapScreen>
    with TickerProviderStateMixin {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocus = FocusNode();
  late final AnimationController _beaconController;
  late final MapController _mapController;
  bool _showSuggestions = false;
  int _lastRecenterNonce = -1;

  @override
  void initState() {
    super.initState();
    _mapController = MapController();
    _beaconController = AnimationController(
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
    _beaconController.dispose();
    _mapController.dispose();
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
                    subtitle: 'Stream GPS to emergency contacts while routing',
                    value: prefs.shareLiveTelemetry,
                    onChanged: (v) => setModalState(
                      () => prefs = prefs.copyWith(shareLiveTelemetry: v),
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () {
                        ref
                            .read(mapProvider.notifier)
                            .updatePreferences(prefs);
                        Navigator.of(ctx).pop();
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: const Text(
                        'Apply Preferences',
                        style: TextStyle(
                          fontFamily: AppTheme.headingFont,
                          fontWeight: FontWeight.w700,
                        ),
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

  void _openSosSheet() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => const SosDispatchSheet(),
    );
  }

  Color _zoneColor(ZoneSafetyType type) {
    return switch (type) {
      ZoneSafetyType.safe => AppColors.safeGreen,
      ZoneSafetyType.caution => AppColors.wellLitAmber,
      ZoneSafetyType.danger => AppColors.sosRed,
    };
  }

  void _maybeRecenter(MapState mapState) {
    if (mapState.recenterNonce != _lastRecenterNonce) {
      _lastRecenterNonce = mapState.recenterNonce;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          _mapController.move(mapState.userLocation, 15.5);
        }
      });
    }
  }

  static const List<SearchDestination> _suggestions = [
    SearchDestination(
      id: 'dest_1',
      name: 'Central Station',
      subtitle: '0.8 km • 94% Safe Corridor',
      safetyPercent: 94,
      etaMinutes: 11,
      isHaven: false,
      location: LatLng(9.0208, 38.7678),
    ),
    SearchDestination(
      id: 'dest_2',
      name: 'University Medical Center',
      subtitle: '1.4 km • 88% Safe Corridor',
      safetyPercent: 88,
      etaMinutes: 18,
      isHaven: false,
      location: LatLng(9.0180, 38.7620),
    ),
    SearchDestination(
      id: 'dest_3',
      name: 'Merkato Haven Hub',
      subtitle: '24/7 Verified Safe Point',
      safetyPercent: 98,
      etaMinutes: 7,
      isHaven: true,
      location: LatLng(9.0130, 38.7500),
    ),
    SearchDestination(
      id: 'dest_4',
      name: 'Bole Road Police Station',
      subtitle: '2.1 km • Official Safe Point',
      safetyPercent: 99,
      etaMinutes: 25,
      isHaven: true,
      location: LatLng(9.0050, 38.7800),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final mapState = ref.watch(mapProvider);

    // Recenter map when nonce changes (GPS sync or destination selected)
    _maybeRecenter(mapState);

    return Scaffold(
      backgroundColor: Colors.white,
      body: Column(
        children: [
          AppHeader(
            subtitle: 'Route Safety Protocol',
            badgeText: 'Radar',
          ),
          Expanded(
            child: GestureDetector(
              onTap: () => _searchFocus.unfocus(),
              child: Stack(
                children: [
                  // ── Real flutter_map ──────────────────────────────────
                  FlutterMap(
                    mapController: _mapController,
                    options: MapOptions(
                      initialCenter: mapState.userLocation,
                      initialZoom: 15.5,
                      onTap: (_, _) => _searchFocus.unfocus(),
                    ),
                    children: [
                      // Base tile layer (OpenStreetMap)
                      TileLayer(
                        urlTemplate:
                            'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                        userAgentPackageName: 'com.seman.mobile',
                        tileBuilder: (ctx, child, tile) => ColorFiltered(
                          colorFilter: const ColorFilter.matrix([
                            0.9, 0, 0, 0, 10,
                            0, 0.88, 0, 0, 8,
                            0, 0, 0.84, 0, 5,
                            0, 0, 0, 1, 0,
                          ]),
                          child: child,
                        ),
                      ),

                      // Safety zones (polygon fill from server GeoJSON)
                      if (mapState.showSafetyLayers && mapState.zones.isNotEmpty)
                        PolygonLayer(
                          polygons: mapState.zones.map((z) {
                            final c = _zoneColor(z.zoneType);
                            return Polygon(
                              points: z.polygonPoints,
                              color: c.withValues(alpha: 0.14),
                              borderColor: c,
                              borderStrokeWidth: 1.5,
                            );
                          }).toList(),
                        ),

                      // Corridor polylines (lighting status from server)
                      if (mapState.showIlluminationLayer &&
                          mapState.corridors.isNotEmpty)
                        PolylineLayer(
                          polylines: mapState.corridors.map((c) {
                            final isDim = c.lightingStatus ==
                                CorridorLightingStatus.dimPath;
                            return Polyline(
                              points: c.polyline,
                              strokeWidth: 4,
                              color: isDim
                                  ? AppColors.sosRed.withValues(alpha: 0.75)
                                  : AppColors.wellLitAmber.withValues(
                                      alpha: 0.85,
                                    ),
                              pattern: isDim
                                  ? StrokePattern.dashed(
                                      segments: [10, 6],
                                    )
                                  : const StrokePattern.solid(),
                            );
                          }).toList(),
                        ),

                      // Active safe route — chocolate base + white dashed overlay
                      if (mapState.activeRoute.polyline.length >= 2) ...[
                        PolylineLayer(
                          polylines: [
                            Polyline(
                              points: mapState.activeRoute.polyline,
                              strokeWidth: 10,
                              color:
                                  AppColors.cocoaLight.withValues(alpha: 0.55),
                              strokeCap: StrokeCap.round,
                            ),
                          ],
                        ),
                        PolylineLayer(
                          polylines: [
                            Polyline(
                              points: mapState.activeRoute.polyline,
                              strokeWidth: 4,
                              color: AppColors.primary,
                              pattern: StrokePattern.dashed(
                                segments: [6, 8],
                              ),
                              strokeCap: StrokeCap.round,
                            ),
                          ],
                        ),
                      ],

                      // Safe haven markers
                      if (mapState.showSafetyLayers && mapState.havens.isNotEmpty)
                        MarkerLayer(
                          markers: mapState.havens.map((h) {
                            return Marker(
                              point: h.location,
                              width: 90,
                              height: 32,
                              child: _HavenBadge(haven: h),
                            );
                          }).toList(),
                        ),

                      // Destination marker
                      if (mapState.activeRoute.polyline.isNotEmpty)
                        MarkerLayer(
                          markers: [
                            Marker(
                              point: mapState.activeRoute.destination,
                              width: 24,
                              height: 24,
                              child: Container(
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: AppColors.primary,
                                  border: Border.all(
                                    color: Colors.white,
                                    width: 3,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: AppColors.primary
                                          .withValues(alpha: 0.4),
                                      blurRadius: 10,
                                      offset: const Offset(0, 3),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),

                      // User GPS beacon marker (always on top)
                      MarkerLayer(
                        markers: [
                          Marker(
                            point: mapState.userLocation,
                            width: 52,
                            height: 52,
                            child: _UserBeacon(
                              controller: _beaconController,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),

                  // ── Search bar ───────────────────────────────────────
                  Positioned(
                    top: 12,
                    left: 12,
                    right: 12,
                    child: Column(
                      children: [
                        Container(
                          height: 44,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(14),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.1),
                                blurRadius: 16,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Row(
                            children: [
                              const SizedBox(width: 12),
                              Icon(
                                Icons.search,
                                size: 20,
                                color: AppColors.cocoa,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: TextField(
                                  controller: _searchController,
                                  focusNode: _searchFocus,
                                  style: const TextStyle(
                                    fontFamily: AppTheme.bodyFont,
                                    fontSize: 14,
                                    color: AppColors.primary,
                                  ),
                                  decoration: InputDecoration(
                                    hintText: 'Search safe destination...',
                                    hintStyle: TextStyle(
                                      fontFamily: AppTheme.bodyFont,
                                      fontSize: 14,
                                      color:
                                          AppColors.cocoa.withValues(alpha: 0.6),
                                    ),
                                    border: InputBorder.none,
                                    isDense: true,
                                    contentPadding: EdgeInsets.zero,
                                  ),
                                  onChanged: (q) {
                                    ref
                                        .read(mapProvider.notifier)
                                        .setSearchQuery(q);
                                  },
                                ),
                              ),
                              if (mapState.searchQuery.isNotEmpty)
                                GestureDetector(
                                  onTap: () {
                                    _searchController.clear();
                                    ref
                                        .read(mapProvider.notifier)
                                        .setSearchQuery('');
                                  },
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                    ),
                                    child: Icon(
                                      Icons.close,
                                      size: 18,
                                      color: AppColors.cocoa,
                                    ),
                                  ),
                                )
                              else
                                const SizedBox(width: 10),
                            ],
                          ),
                        ),

                        // Search suggestions dropdown
                        if (_showSuggestions)
                          Container(
                            margin: const EdgeInsets.only(top: 6),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(14),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.08),
                                  blurRadius: 20,
                                  offset: const Offset(0, 6),
                                ),
                              ],
                            ),
                            child: ListView.separated(
                              shrinkWrap: true,
                              padding: const EdgeInsets.symmetric(vertical: 6),
                              itemCount: _suggestions.length,
                              separatorBuilder: (_, _) => const Divider(
                                height: 1,
                                indent: 48,
                                color: AppColors.outlineSoft,
                              ),
                              itemBuilder: (ctx, i) {
                                final dest = _suggestions[i];
                                return ListTile(
                                  dense: true,
                                  leading: Container(
                                    width: 32,
                                    height: 32,
                                    decoration: BoxDecoration(
                                      color: dest.isHaven
                                          ? AppColors.safeGreen
                                              .withValues(alpha: 0.12)
                                          : AppColors.cocoaSurface,
                                      shape: BoxShape.circle,
                                    ),
                                    child: Icon(
                                      dest.isHaven
                                          ? Icons.verified_outlined
                                          : Icons.place_outlined,
                                      size: 16,
                                      color: dest.isHaven
                                          ? AppColors.safeGreen
                                          : AppColors.cocoa,
                                    ),
                                  ),
                                  title: Text(
                                    dest.name,
                                    style: const TextStyle(
                                      fontFamily: AppTheme.headingFont,
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.primary,
                                    ),
                                  ),
                                  subtitle: Text(
                                    dest.subtitle,
                                    style: const TextStyle(
                                      fontSize: 11.5,
                                      color: AppColors.cocoa,
                                    ),
                                  ),
                                  onTap: () {
                                    _searchFocus.unfocus();
                                    _searchController.text = dest.name;
                                    ref
                                        .read(mapProvider.notifier)
                                        .selectDestination(dest);
                                  },
                                );
                              },
                            ),
                          ),
                      ],
                    ),
                  ),

                  // ── Right rail buttons ───────────────────────────────
                  Positioned(
                    top: 70,
                    right: 12,
                    child: Column(
                      children: [
                        _MapRailButton(
                          tooltip: 'GPS — Recenter',
                          onTap: () =>
                              ref.read(mapProvider.notifier).syncUserGpsLocation(),
                          child: const Icon(
                            Icons.my_location,
                            size: 20,
                            color: AppColors.primary,
                          ),
                        ),
                        const SizedBox(height: 8),
                        _MapRailButton(
                          tooltip: 'Safety Layers',
                          isActive: mapState.showSafetyLayers,
                          onTap: () {
                            ref.read(mapProvider.notifier).toggleSafetyLayers();
                            _showBadgeInfo(
                              'Safety Layers',
                              mapState.showSafetyLayers
                                  ? 'Zones hidden'
                                  : 'Showing safe/caution/danger zones',
                            );
                          },
                          child: Icon(
                            Icons.layers_outlined,
                            size: 20,
                            color: mapState.showSafetyLayers
                                ? AppColors.safeGreen
                                : AppColors.cocoa,
                          ),
                        ),
                        const SizedBox(height: 8),
                        _MapRailButton(
                          tooltip: 'Lighting Corridors',
                          isActive: mapState.showIlluminationLayer,
                          onTap: () {
                            ref
                                .read(mapProvider.notifier)
                                .toggleIlluminationLayer();
                            _showBadgeInfo(
                              'Lighting Corridors',
                              mapState.showIlluminationLayer
                                  ? 'Corridor lighting hidden'
                                  : 'Showing well-lit & dim corridors',
                            );
                          },
                          child: Icon(
                            Icons.lightbulb_outline,
                            size: 20,
                            color: mapState.showIlluminationLayer
                                ? AppColors.wellLitAmber
                                : AppColors.cocoa,
                          ),
                        ),
                        const SizedBox(height: 8),
                        _MapRailButton(
                          tooltip: 'Route Preferences',
                          onTap: () =>
                              _openRoutePreferencesSheet(mapState.preferences),
                          child: const Icon(
                            Icons.tune,
                            size: 20,
                            color: AppColors.cocoa,
                          ),
                        ),
                        const SizedBox(height: 8),
                        // Test alert button (dev tool)
                        _MapRailButton(
                          tooltip: 'Demo Server Alert',
                          onTap: () => ref
                              .read(serverAlertsProvider.notifier)
                              .triggerDemoServerAlert(),
                          child: const Icon(
                            Icons.notifications_active_outlined,
                            size: 20,
                            color: AppColors.sosRed,
                          ),
                        ),
                      ],
                    ),
                  ),

                  // ── Route summary card at the bottom ─────────────────
                  if (mapState.activeRoute.destinationName.isNotEmpty)
                    Positioned(
                      left: 12,
                      right: 12,
                      bottom: 90,
                      child: Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.1),
                              blurRadius: 20,
                              offset: const Offset(0, 6),
                            ),
                          ],
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                color: mapState.activeRoute.isLiveCorridorHealthy
                                    ? AppColors.safeGreen.withValues(alpha: 0.12)
                                    : AppColors.sosRed.withValues(alpha: 0.12),
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                mapState.activeRoute.isLiveCorridorHealthy
                                    ? Icons.shield_outlined
                                    : Icons.warning_amber_outlined,
                                size: 20,
                                color:
                                    mapState.activeRoute.isLiveCorridorHealthy
                                        ? AppColors.safeGreen
                                        : AppColors.sosRed,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    mapState.activeRoute.title,
                                    style: const TextStyle(
                                      fontFamily: AppTheme.headingFont,
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.primary,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    mapState.activeRoute.subtitle,
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: AppColors.cocoa,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 12),
                            // SOS button
                            GestureDetector(
                              onTap: _openSosSheet,
                              child: Container(
                                height: 40,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                ),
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
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── User GPS beacon widget ──────────────────────────────────────────────────

class _UserBeacon extends StatelessWidget {
  const _UserBeacon({required this.controller});
  final AnimationController controller;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (_, _) {
        final pulse = 0.5 + controller.value * 0.5;
        return Stack(
          alignment: Alignment.center,
          children: [
            // Outer pulse ring
            Container(
              width: 52 * pulse,
              height: 52 * pulse,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.primary.withValues(
                  alpha: (1 - controller.value) * 0.25,
                ),
              ),
            ),
            // Inner filled dot
            Container(
              width: 20,
              height: 20,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.primary,
                border: Border.all(color: Colors.white, width: 3),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primary.withValues(alpha: 0.5),
                    blurRadius: 10,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

// ── Safe haven badge marker ─────────────────────────────────────────────────

class _HavenBadge extends StatelessWidget {
  const _HavenBadge({required this.haven});
  final SafeHavenPin haven;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.safeGreen, width: 1.5),
        boxShadow: [
          BoxShadow(
            color: AppColors.safeGreen.withValues(alpha: 0.2),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.verified, size: 11, color: AppColors.safeGreen),
            const SizedBox(width: 3),
            Text(
              haven.code,
              style: const TextStyle(
                fontFamily: AppTheme.headingFont,
                fontSize: 10,
                fontWeight: FontWeight.w700,
                color: AppColors.primary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Map rail button ─────────────────────────────────────────────────────────

class _MapRailButton extends StatelessWidget {
  const _MapRailButton({
    required this.tooltip,
    required this.onTap,
    required this.child,
    this.isActive = false,
  });

  final String tooltip;
  final VoidCallback onTap;
  final Widget child;
  final bool isActive;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: isActive ? AppColors.cocoaSurface : Colors.white,
        shape: CircleBorder(
          side: BorderSide(
            color: isActive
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

// ── Pref switch tile ────────────────────────────────────────────────────────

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
