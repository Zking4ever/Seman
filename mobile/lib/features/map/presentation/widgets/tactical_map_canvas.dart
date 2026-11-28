import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart' show LatLng;

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_theme.dart';
import '../../../../core/models/safety_report.dart';

class TacticalMapCanvas extends StatefulWidget {
  const TacticalMapCanvas({
    super.key,
    required this.is3dEnabled,
    required this.showIlluminationLayer,
    required this.showStreetTilesLayer,
    required this.showSafetyBadges,
    required this.recenterNonce,
    required this.submittedReports,
    required this.onBadgeTap,
  });

  final bool is3dEnabled;
  final bool showIlluminationLayer;
  final bool showStreetTilesLayer;
  final bool showSafetyBadges;
  final int recenterNonce;
  final List<SafetyReport> submittedReports;
  final void Function(String title, String detail) onBadgeTap;

  @override
  State<TacticalMapCanvas> createState() => _TacticalMapCanvasState();
}

class _TacticalMapCanvasState extends State<TacticalMapCanvas>
    with SingleTickerProviderStateMixin {
  late final AnimationController _beaconController;
  final TransformationController _transformController =
      TransformationController();

  @override
  void initState() {
    super.initState();
    _beaconController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat();
  }

  @override
  void didUpdateWidget(covariant TacticalMapCanvas oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.recenterNonce != widget.recenterNonce) {
      _transformController.value = Matrix4.identity();
    }
  }

  @override
  void dispose() {
    _beaconController.dispose();
    _transformController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.mapCanvas,
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (widget.showStreetTilesLayer)
            Opacity(
              opacity: 0.35,
              child: FlutterMap(
                options: const MapOptions(
                  initialCenter: LatLng(9.0108, 38.7613),
                  initialZoom: 15.5,
                  interactionOptions: InteractionOptions(
                    flags: InteractiveFlag.none,
                  ),
                ),
                children: [
                  TileLayer(
                    urlTemplate:
                        'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                    userAgentPackageName: 'com.seman.mobile',
                  ),
                ],
              ),
            ),
          InteractiveViewer(
            transformationController: _transformController,
            minScale: 0.85,
            maxScale: 2.8,
            boundaryMargin: const EdgeInsets.all(80),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final width = constraints.maxWidth;
                final height = constraints.maxHeight;
                // Map the 390x580 reference coordinate frame proportionally
                final sx = width / 390.0;
                final sy = height / 620.0;

                Offset pt(double x, double y) => Offset(x * sx, y * sy);

                final userPos = pt(68, 420);
                final wp1 = pt(145, 345);
                final havenPos = pt(152, 250);
                final wp2 = pt(195, 210);

                return Stack(
                  clipBehavior: Clip.none,
                  children: [
                    // Grid + 3D Isometric Buildings + Corridors + Waypoints
                    Positioned.fill(
                      child: CustomPaint(
                        painter: _TacticalCityPainter(
                          is3dEnabled: widget.is3dEnabled,
                          showIlluminationLayer: widget.showIlluminationLayer,
                          showStreetTilesLayer: widget.showStreetTilesLayer,
                          scaleX: sx,
                          scaleY: sy,
                        ),
                      ),
                    ),

                    // User Real-Time GPS Location Beacon
                    Positioned(
                      left: userPos.dx - 24,
                      top: userPos.dy - 24,
                      width: 48,
                      height: 48,
                      child: AnimatedBuilder(
                        animation: _beaconController,
                        builder: (context, child) {
                          final t = _beaconController.value;
                          final scale = 0.55 + (t * 0.75);
                          final opacity = (1.0 - t).clamp(0.0, 1.0) * 0.30;
                          return Stack(
                            alignment: Alignment.center,
                            children: [
                              Transform.scale(
                                scale: scale,
                                child: Container(
                                  width: 44,
                                  height: 44,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: AppColors.primary
                                        .withValues(alpha: opacity),
                                  ),
                                ),
                              ),
                              Container(
                                width: 28,
                                height: 28,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color:
                                      AppColors.primary.withValues(alpha: 0.25),
                                ),
                              ),
                              Container(
                                width: 16,
                                height: 16,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: AppColors.primary,
                                  border: Border.all(
                                    color: Colors.white,
                                    width: 2.2,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: AppColors.primary
                                          .withValues(alpha: 0.3),
                                      blurRadius: 6,
                                      offset: const Offset(0, 2),
                                    ),
                                  ],
                                ),
                                child: Center(
                                  child: Container(
                                    width: 5,
                                    height: 5,
                                    decoration: const BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                    ),

                    if (widget.showSafetyBadges) ...[
                      // Waypoint Badge: Verified Haven Checkpoint
                      Positioned(
                        left: havenPos.dx - 52,
                        top: havenPos.dy - 40,
                        child: _MapPinBadge(
                          label: 'Haven 04',
                          icon: Icons.shield,
                          iconColor: AppColors.cocoa,
                          textColor: AppColors.primary,
                          bgColor: Colors.white,
                          borderColor: AppColors.cocoaLight,
                          shadowColor: AppColors.primary.withValues(alpha: 0.08),
                          onTap: () => widget.onBadgeTap(
                            'Haven 04 • Oak St Pharmacy',
                            'Verified 24/7 Safe Haven • 180m ahead along corridor.',
                          ),
                        ),
                      ),

                      // Waypoint Badge: High-Visibility Spot (shown with lighting layer)
                      if (widget.showIlluminationLayer)
                        Positioned(
                          left: wp2.dx - 40,
                          top: wp2.dy - 36,
                          child: _MapPinBadge(
                            label: 'Well-Lit',
                            icon: Icons.light_mode,
                            iconColor: AppColors.wellLitAmber,
                            textColor: AppColors.primary,
                            bgColor: Colors.white,
                            borderColor:
                                AppColors.cocoaLight.withValues(alpha: 0.85),
                            shadowColor: Colors.black.withValues(alpha: 0.06),
                            compact: true,
                            onTap: () => widget.onBadgeTap(
                              'Well-Lit Segment',
                              'High streetlamp coverage & active storefront visibility.',
                            ),
                          ),
                        ),

                      // Waypoint Badge: Caution Corridor (Dim Path)
                      Positioned(
                        left: pt(282, 150).dx - 44,
                        top: pt(282, 150).dy - 38,
                        child: _MapPinBadge(
                          label: 'Dim Path',
                          icon: Icons.warning_rounded,
                          iconColor: AppColors.sosRed,
                          textColor: AppColors.sosText,
                          bgColor: AppColors.sosSurface,
                          borderColor: AppColors.sosBorder,
                          shadowColor: AppColors.sosRed.withValues(alpha: 0.14),
                          onTap: () => widget.onBadgeTap(
                            'Dim Path Corridor',
                            'Low lighting reported off-route. Your active path bypasses this alley.',
                          ),
                        ),
                      ),
                    ],

                    // User-submitted live community report badges
                    for (var i = 0;
                        i < math.min(widget.submittedReports.length, 3);
                        i++)
                      Positioned(
                        left: wp1.dx - 38 + (i * 22),
                        top: wp1.dy - 46 - (i * 18),
                        child: _SubmittedReportBadge(
                          report: widget.submittedReports[i],
                          onTap: () {
                            final r = widget.submittedReports[i];
                            widget.onBadgeTap(
                              'Community Report • ${r.status.label}',
                              '${r.areaLabel}${r.note.isNotEmpty ? "\n${r.note}" : ""}',
                            );
                          },
                        ),
                      ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _MapPinBadge extends StatelessWidget {
  const _MapPinBadge({
    required this.label,
    required this.icon,
    required this.iconColor,
    required this.textColor,
    required this.bgColor,
    required this.borderColor,
    required this.shadowColor,
    required this.onTap,
    this.compact = false,
  });

  final String label;
  final IconData icon;
  final Color iconColor;
  final Color textColor;
  final Color bgColor;
  final Color borderColor;
  final Color shadowColor;
  final VoidCallback onTap;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: EdgeInsets.symmetric(
              horizontal: compact ? 8 : 10,
              vertical: compact ? 3 : 4.5,
            ),
            decoration: BoxDecoration(
              color: bgColor,
              borderRadius: BorderRadius.circular(999),
              border: Border.all(color: borderColor, width: 1),
              boxShadow: [
                BoxShadow(
                  color: shadowColor,
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: compact ? 13 : 14, color: iconColor),
                const SizedBox(width: 4),
                Text(
                  label,
                  softWrap: false,
                  style: TextStyle(
                    fontFamily: AppTheme.headingFont,
                    fontSize: compact ? 9.5 : 10.5,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.1,
                    color: textColor,
                  ),
                ),
              ],
            ),
          ),
          Transform.translate(
            offset: const Offset(0, -3),
            child: Transform.rotate(
              angle: math.pi / 4,
              child: Container(
                width: compact ? 6 : 8,
                height: compact ? 6 : 8,
                decoration: BoxDecoration(
                  color: bgColor,
                  border: Border(
                    right: BorderSide(color: borderColor, width: 1),
                    bottom: BorderSide(color: borderColor, width: 1),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SubmittedReportBadge extends StatelessWidget {
  const _SubmittedReportBadge({
    required this.report,
    required this.onTap,
  });

  final SafetyReport report;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final (bg, border, iconColor, icon) = switch (report.status) {
      SafetyStatus.safe => (
          AppColors.safeBg,
          AppColors.safeBorder,
          AppColors.safeGreen,
          Icons.verified_user,
        ),
      SafetyStatus.caution => (
          AppColors.cautionBg,
          AppColors.cautionBorder,
          AppColors.cautionAmber,
          Icons.warning_rounded,
        ),
      SafetyStatus.unsafe => (
          AppColors.unsafeBg,
          AppColors.unsafeBorder,
          AppColors.unsafeRed,
          Icons.gpp_bad,
        ),
    };

    return _MapPinBadge(
      label: report.status.label,
      icon: icon,
      iconColor: iconColor,
      textColor: AppColors.primaryDark,
      bgColor: bg,
      borderColor: border,
      shadowColor: AppColors.primary.withValues(alpha: 0.12),
      compact: true,
      onTap: onTap,
    );
  }
}

class _TacticalCityPainter extends CustomPainter {
  const _TacticalCityPainter({
    required this.is3dEnabled,
    required this.showIlluminationLayer,
    required this.showStreetTilesLayer,
    required this.scaleX,
    required this.scaleY,
  });

  final bool is3dEnabled;
  final bool showIlluminationLayer;
  final bool showStreetTilesLayer;
  final double scaleX;
  final double scaleY;

  Offset _p(double x, double y) => Offset(x * scaleX, y * scaleY);

  @override
  void paint(Canvas canvas, Size size) {
    // 1. Subtle 64px dashed city grid (hidden if live tiles dominate, or kept soft)
    final gridPaint = Paint()
      ..color = AppColors.mapGrid.withValues(
        alpha: showStreetTilesLayer ? 0.45 : 1.0,
      )
      ..strokeWidth = 0.75
      ..style = PaintingStyle.stroke;

    const step = 64.0;
    for (double x = 0; x <= size.width; x += step) {
      _drawDashedLine(canvas, Offset(x, 0), Offset(x, size.height), gridPaint,
          dash: 3, gap: 3);
    }
    for (double y = 0; y <= size.height; y += step) {
      _drawDashedLine(canvas, Offset(0, y), Offset(size.width, y), gridPaint,
          dash: 3, gap: 3);
    }

    // 2. Clean Urban 3D Building Blocks (from code.html SVG polygons)
    if (!showStreetTilesLayer) {
      _drawIsoBlock(
        canvas,
        top: [_p(32, 82), _p(108, 47), _p(152, 69), _p(76, 105)],
        depth: 56 * scaleY,
      );
      _drawIsoBlock(
        canvas,
        top: [_p(180, 55), _p(260, 19), _p(300, 39), _p(220, 75)],
        depth: 50 * scaleY,
      );
      _drawIsoBlock(
        canvas,
        top: [_p(40, 218), _p(125, 178), _p(170, 203), _p(85, 243)],
        depth: 70 * scaleY,
      );
      _drawIsoBlock(
        canvas,
        top: [_p(280, 168), _p(360, 128), _p(400, 151), _p(320, 191)],
        depth: 66 * scaleY,
      );
      _drawIsoBlock(
        canvas,
        top: [_p(220, 285), _p(295, 248), _p(338, 270), _p(263, 308)],
        depth: 66 * scaleY,
      );
    }

    // 3. Cautionary Corridor: Dim Path Alert Line
    final dimPath = Path()
      ..moveTo(_p(235, 210).dx, _p(235, 210).dy)
      ..quadraticBezierTo(
        _p(255, 160).dx,
        _p(255, 160).dy,
        _p(280, 120).dx,
        _p(280, 120).dy,
      );

    final dimHaloPaint = Paint()
      ..color = AppColors.sosBorder
          .withValues(alpha: showIlluminationLayer ? 0.72 : 0.45)
      ..strokeWidth = 12
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    canvas.drawPath(dimPath, dimHaloPaint);

    final dimDashPaint = Paint()
      ..color = AppColors.sosRed
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    _drawDashedPath(canvas, dimPath, dimDashPaint, dash: 4, gap: 6);

    // 4. Primary Safe Corridor Route
    final routePoints = [
      _p(68, 420),
      _p(145, 345),
      _p(152, 250),
      _p(195, 210),
      _p(225, 155),
      _p(265, 95),
    ];
    final routePath = Path()..moveTo(routePoints[0].dx, routePoints[0].dy);
    for (var i = 1; i < routePoints.length; i++) {
      routePath.lineTo(routePoints[i].dx, routePoints[i].dy);
    }

    // Outer cocoa-light glow
    canvas.drawPath(
      routePath,
      Paint()
        ..color = AppColors.cocoaLight.withValues(alpha: 0.75)
        ..strokeWidth = 10
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..style = PaintingStyle.stroke,
    );

    // Primary Deep Chocolate path
    canvas.drawPath(
      routePath,
      Paint()
        ..color = AppColors.primary
        ..strokeWidth = 5
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..style = PaintingStyle.stroke,
    );

    // Crisp inner white dashed centerline
    _drawDashedPath(
      canvas,
      routePath,
      Paint()
        ..color = Colors.white
        ..strokeWidth = 2
        ..strokeCap = StrokeCap.round
        ..style = PaintingStyle.stroke,
      dash: 5,
      gap: 7,
    );

    // 5. Intermediate Waypoints
    for (final wp in [routePoints[1], routePoints[3]]) {
      canvas.drawCircle(wp, 6, Paint()..color = AppColors.primary);
      canvas.drawCircle(wp, 2.5, Paint()..color = Colors.white);
    }

    // 6. Destination Target: Central Station
    final dest = routePoints.last;
    canvas.drawCircle(
      dest,
      18,
      Paint()..color = AppColors.primary.withValues(alpha: 0.10),
    );
    canvas.drawCircle(dest, 10, Paint()..color = AppColors.primary);
    canvas.drawCircle(dest, 4, Paint()..color = Colors.white);
  }

  void _drawIsoBlock(
    Canvas canvas, {
    required List<Offset> top,
    required double depth,
  }) {
    final effectiveDepth = is3dEnabled ? depth : 4.0;
    final p0 = top[0];
    final p1 = top[1];
    final p2 = top[2];
    final p3 = top[3];

    final b0 = p0.translate(0, effectiveDepth);
    final b2 = p2.translate(0, effectiveDepth);
    final b3 = p3.translate(0, effectiveDepth);

    final outlinePath = Path()
      ..moveTo(p0.dx, p0.dy)
      ..lineTo(p1.dx, p1.dy)
      ..lineTo(p2.dx, p2.dy)
      ..lineTo(b2.dx, b2.dy)
      ..lineTo(b3.dx, b3.dy)
      ..lineTo(b0.dx, b0.dy)
      ..close();

    canvas.drawShadow(
      outlinePath,
      AppColors.primary.withValues(alpha: 0.14),
      6,
      false,
    );

    // Top roof face
    final topPath = Path()
      ..moveTo(p0.dx, p0.dy)
      ..lineTo(p1.dx, p1.dy)
      ..lineTo(p2.dx, p2.dy)
      ..lineTo(p3.dx, p3.dy)
      ..close();
    canvas.drawPath(topPath, Paint()..color = AppColors.buildingTop);

    // Right wall face
    final rightPath = Path()
      ..moveTo(p3.dx, p3.dy)
      ..lineTo(p2.dx, p2.dy)
      ..lineTo(b2.dx, b2.dy)
      ..lineTo(b3.dx, b3.dy)
      ..close();
    canvas.drawPath(rightPath, Paint()..color = AppColors.buildingRight);

    // Left wall face
    final leftPath = Path()
      ..moveTo(p0.dx, p0.dy)
      ..lineTo(p3.dx, p3.dy)
      ..lineTo(b3.dx, b3.dy)
      ..lineTo(b0.dx, b0.dy)
      ..close();
    canvas.drawPath(leftPath, Paint()..color = AppColors.buildingLeft);
  }

  void _drawDashedLine(
    Canvas canvas,
    Offset start,
    Offset end,
    Paint paint, {
    required double dash,
    required double gap,
  }) {
    final path = Path()
      ..moveTo(start.dx, start.dy)
      ..lineTo(end.dx, end.dy);
    _drawDashedPath(canvas, path, paint, dash: dash, gap: gap);
  }

  void _drawDashedPath(
    Canvas canvas,
    Path path,
    Paint paint, {
    required double dash,
    required double gap,
  }) {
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
  bool shouldRepaint(covariant _TacticalCityPainter oldDelegate) {
    return oldDelegate.is3dEnabled != is3dEnabled ||
        oldDelegate.showIlluminationLayer != showIlluminationLayer ||
        oldDelegate.showStreetTilesLayer != showStreetTilesLayer ||
        oldDelegate.scaleX != scaleX ||
        oldDelegate.scaleY != scaleY;
  }
}
