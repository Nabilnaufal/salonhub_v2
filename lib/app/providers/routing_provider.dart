import 'package:get/get.dart';
import 'package:latlong2/latlong.dart';

/// Ringkasan rute OSRM: titik-titik jalan plus jarak dan durasi.
typedef DrivingRoute = ({List<LatLng> points, double meters, int seconds});

class RoutingProvider extends GetConnect {
  @override
  void onInit() {
    httpClient.baseUrl = 'https://router.project-osrm.org';
    httpClient.timeout = const Duration(seconds: 12);
    httpClient.userAgent = 'SalonHub/1.0';
    super.onInit();
  }

  Future<DrivingRoute> getDrivingRoute({
    required LatLng origin,
    required LatLng destination,
  }) async {
    final response = await get<Map<String, dynamic>>(
      '/route/v1/driving/'
      '${origin.longitude},${origin.latitude};'
      '${destination.longitude},${destination.latitude}',
      query: const {'overview': 'full', 'geometries': 'geojson'},
      headers: const {'Accept': 'application/json'},
    );

    if (!response.isOk || response.body == null) {
      throw Exception('Gagal mengambil rute jalan.');
    }

    final payload = response.body!;
    if (payload['code'] != 'Ok') {
      throw Exception('Rute jalan tidak ditemukan.');
    }

    final routes = payload['routes'] as List<dynamic>?;
    final route = routes?.isNotEmpty == true ? routes!.first : null;
    final geometry = route?['geometry'] as Map<String, dynamic>?;
    final coordinates = geometry?['coordinates'] as List<dynamic>?;

    if (coordinates == null || coordinates.isEmpty) {
      throw Exception('Geometry rute kosong.');
    }

    return (
      points: coordinates.map((coordinate) {
        final point = coordinate as List<dynamic>;
        return LatLng(
          (point[1] as num).toDouble(),
          (point[0] as num).toDouble(),
        );
      }).toList(),
      meters: (route?['distance'] as num?)?.toDouble() ?? 0,
      seconds: ((route?['duration'] as num?) ?? 0).round(),
    );
  }
}
