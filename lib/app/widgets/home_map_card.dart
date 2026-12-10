import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:latlong2/latlong.dart';
import 'package:salonhub_v2/app/constant/theme.dart';
import 'package:salonhub_v2/app/models/barber.dart';
import 'package:salonhub_v2/app/routes/app_pages.dart';
import 'package:salonhub_v2/app/services/user_location.dart';
import 'package:salonhub_v2/app/widgets/current_location_marker.dart';

class HomeMapCard extends StatefulWidget {
  const HomeMapCard({super.key, this.barbers = const []});

  final List<Barber> barbers;

  @override
  State<HomeMapCard> createState() => _HomeMapCardState();
}

class _HomeMapCardState extends State<HomeMapCard> with WidgetsBindingObserver {
  // Titik tengah awal dipakai sebelum izin lokasi diberikan.
  static const _fallback = LatLng(-7.7505, 110.3797);

  final _mapController = MapController();
  LatLng? _userLocation;
  bool _mapReady = false;

  Future<void> _focusOnUser() async {
    final location = await currentUserLocation();
    if (!mounted || location == null || !_mapReady) return;
    setState(() => _userLocation = location);
    _mapController.move(location, 14.5);
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // GPS baru dinyalakan/diizinkan: peta ikut fokus ke lokasi pengguna.
    if (state == AppLifecycleState.resumed) _focusOnUser();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _mapController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final shops = widget.barbers
        .where((barber) => barber.latitude != null && barber.longitude != null)
        .toList();

    return Container(
      height: 155,
      clipBehavior: Clip.hardEdge,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        color: AppColors.blueGray100,
      ),
      child: Stack(
        children: [
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: _fallback,
              initialZoom: 14.2,
              onMapReady: () {
                _mapReady = true;
                _focusOnUser();
              },
              interactionOptions: const InteractionOptions(
                flags: InteractiveFlag.all,
              ),
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.salonhub.salonhub_v2',
              ),
              MarkerLayer(
                markers: [
                  ...shops.map(
                    (barber) => Marker(
                      point: LatLng(barber.latitude!, barber.longitude!),
                      width: 150,
                      height: 36,
                      child: Stack(
                        clipBehavior: Clip.none,
                        alignment: Alignment.center,
                        children: [
                          GestureDetector(
                            onTap: () => Get.toNamed(
                              Routes.BARBER_DETAIL,
                              arguments: barber,
                            ),
                            child: const _MapMarker(),
                          ),
                          Positioned(
                            left: 0,
                            right: 0,
                            bottom: 40,
                            child: Text(
                              barber.name,
                              maxLines: 1,
                              textAlign: TextAlign.center,
                              overflow: TextOverflow.ellipsis,
                              style: AppTextStyles.caption2.copyWith(
                                color: AppColors.primary900,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (_userLocation != null)
                    Marker(
                      point: _userLocation!,
                      width: 22,
                      height: 22,
                      child: const CurrentLocationMarker(),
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
          Positioned(
            right: 0,
            bottom: 0,
            child: SizedBox(
              width: 134,
              height: 42,
              child: ElevatedButton(
                onPressed: () => Get.toNamed(Routes.FIND_BARBER),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary900,
                  foregroundColor: AppColors.white,
                  padding: EdgeInsets.zero,
                  elevation: 0,
                  shape: const RoundedRectangleBorder(
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(6),
                      bottomLeft: Radius.circular(6),
                    ),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'Cari sekarang',
                      style: AppTextStyles.caption1.copyWith(
                        color: AppColors.white,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(width: 8),
                    SvgPicture.asset(
                      'lib/assets/icons/search-normal-white.svg',
                      width: 16,
                      height: 16,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MapMarker extends StatelessWidget {
  const _MapMarker();

  @override
  Widget build(BuildContext context) {
    return Container(
      alignment: Alignment.center,
      decoration: const BoxDecoration(
        color: AppColors.secondary900,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: Color(0x330F172A),
            blurRadius: 3,
            offset: Offset(0, 1),
          ),
        ],
      ),
      child: SvgPicture.asset(
        'lib/assets/icons/Shop.svg',
        width: 21,
        height: 21,
      ),
    );
  }
}
