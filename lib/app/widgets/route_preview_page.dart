import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:get/get.dart';
import 'package:latlong2/latlong.dart';
import 'package:salonhub_v2/app/constant/theme.dart';
import 'package:salonhub_v2/app/providers/routing_provider.dart';
import 'package:salonhub_v2/app/services/user_location.dart';
import 'package:salonhub_v2/app/widgets/current_location_marker.dart';

/// Rute jalan OSRM dari lokasi pengguna ke gerai, digambar di dalam aplikasi.
Future<void> showRoutePreview(
  BuildContext context, {
  required LatLng destination,
  String? label,
}) {
  return Navigator.of(context).push<void>(
    MaterialPageRoute(
      builder: (_) => _RoutePreviewPage(destination: destination, label: label),
    ),
  );
}

/// Jarak rute dalam satuan yang enak dibaca.
String formatRouteDistance(double meters) {
  if (meters <= 0) return '';
  if (meters < 1000) return '${meters.round()} m';
  return '${(meters / 1000).toStringAsFixed(1)} km';
}

/// Durasi rute; dibulatkan ke menit ke atas.
String formatRouteDuration(int seconds) {
  if (seconds <= 0) return '';
  final minutes = (seconds / 60).ceil();
  if (minutes < 60) return '$minutes menit';
  return '${minutes ~/ 60} jam ${minutes % 60} menit';
}

class _RoutePreviewPage extends StatefulWidget {
  const _RoutePreviewPage({required this.destination, this.label});

  final LatLng destination;
  final String? label;

  @override
  State<_RoutePreviewPage> createState() => _RoutePreviewPageState();
}

class _RoutePreviewPageState extends State<_RoutePreviewPage> {
  final _mapController = MapController();

  LatLng? _origin;
  List<LatLng> _route = const [];
  double _meters = 0;
  int _seconds = 0;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _mapController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() => _loading = true);

    final origin = await currentUserLocation();
    if (!mounted) return;
    if (origin == null) {
      setState(() => _loading = false);
      return;
    }

    _origin = origin;
    try {
      final route = await Get.find<RoutingProvider>().getDrivingRoute(
        origin: origin,
        destination: widget.destination,
      );
      if (!mounted) return;
      setState(() {
        _route = route.points;
        _meters = route.meters;
        _seconds = route.seconds;
      });
      _fitRoute();
    } catch (_) {
      // OSRM sedang tidak tersedia; peta tetap tampil tanpa garis rute.
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _fitRoute() {
    final points = [..._route, widget.destination, ?_origin];
    if (points.length < 2) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _mapController.fitCamera(
        CameraFit.bounds(
          bounds: LatLngBounds.fromPoints(points),
          padding: const EdgeInsets.fromLTRB(40, 40, 40, 160),
        ),
      );
    });
  }

  String get _distanceLabel => formatRouteDistance(_meters);

  String get _durationLabel => formatRouteDuration(_seconds);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.white,
        foregroundColor: AppColors.coolGray900,
        title: Text(
          widget.label?.isNotEmpty == true ? widget.label! : 'Rute ke gerai',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ),
      body: Stack(
        children: [
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: widget.destination,
              initialZoom: 14,
              interactionOptions: const InteractionOptions(
                flags: InteractiveFlag.all,
              ),
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.salonhub.salonhub_v2',
              ),
              if (_route.isNotEmpty)
                PolylineLayer(
                  polylines: [
                    Polyline(
                      points: _route,
                      color: AppColors.primary900,
                      strokeWidth: 4,
                      borderStrokeWidth: 2,
                      borderColor: AppColors.white.withValues(alpha: .82),
                      strokeCap: StrokeCap.round,
                      strokeJoin: StrokeJoin.round,
                    ),
                  ],
                ),
              MarkerLayer(
                markers: [
                  if (_origin != null)
                    Marker(
                      point: _origin!,
                      width: 24,
                      height: 24,
                      child: const CurrentLocationMarker(),
                    ),
                  Marker(
                    point: widget.destination,
                    width: 38,
                    height: 38,
                    child: Container(
                      decoration: BoxDecoration(
                        color: AppColors.secondary900,
                        shape: BoxShape.circle,
                        border: Border.all(color: AppColors.white, width: 2),
                      ),
                      child: const Icon(
                        Icons.storefront,
                        size: 20,
                        color: AppColors.white,
                      ),
                    ),
                  ),
                ],
              ),
              RichAttributionWidget(
                attributions: [
                  TextSourceAttribution('OpenStreetMap contributors'),
                ],
              ),
            ],
          ),
          if (_loading)
            const Positioned(
              top: 16,
              left: 0,
              right: 0,
              child: Center(child: CircularProgressIndicator()),
            ),
          Positioned(left: 16, right: 16, bottom: 16, child: _buildSummary()),
        ],
      ),
    );
  }

  Widget _buildSummary() {
    final hasRoute = _route.isNotEmpty;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: AppColors.blueGray900.withValues(alpha: .12),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (hasRoute)
            Row(
              children: [
                const Icon(Icons.route, size: 20, color: AppColors.primary900),
                const SizedBox(width: 8),
                Text(
                  '$_distanceLabel · $_durationLabel',
                  style: AppTextStyles.subHeadline3.copyWith(
                    color: AppColors.blueGray900,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            )
          else
            Text(
              _loading
                  ? 'Mencari rute…'
                  : 'Rute belum tersedia. Pastikan izin lokasi aktif dan internet terhubung.',
              style: AppTextStyles.body3.copyWith(color: AppColors.blueGray600),
            ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            height: 44,
            child: FilledButton(
              onPressed: _loading ? null : _load,
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.primary900,
                foregroundColor: AppColors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: Text(
                hasRoute ? 'Perbarui rute' : 'Coba lagi',
                style: AppTextStyles.subHeadline3.copyWith(
                  color: AppColors.white,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
