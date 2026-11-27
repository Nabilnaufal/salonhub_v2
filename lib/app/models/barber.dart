import 'dart:math' as math;

import 'package:latlong2/latlong.dart';

/// Jarak (km) dari [origin] ke koordinat toko. 0 bila salah satu kosong.
double distanceInKm(double? lat, double? lng, {LatLng? origin}) {
  if (lat == null || lng == null || origin == null) return 0;

  const earthRadius = 6371.0;
  final dLat = _degreesToRadians(lat - origin.latitude);
  final dLng = _degreesToRadians(lng - origin.longitude);
  final a =
      math.sin(dLat / 2) * math.sin(dLat / 2) +
      math.cos(_degreesToRadians(origin.latitude)) *
          math.cos(_degreesToRadians(lat)) *
          math.sin(dLng / 2) *
          math.sin(dLng / 2);
  return earthRadius * 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
}

double _degreesToRadians(double degrees) => degrees * math.pi / 180;

class Barber {
  const Barber({
    this.id = '',
    required this.name,
    required this.description,
    required this.distance,
    required this.rating,
    required this.image,
    this.latitude,
    this.longitude,
    this.origin,
  });

  final String id;
  final String name;
  final String description;
  final String distance;
  final String rating;
  final String image;
  final double? latitude;
  final double? longitude;

  /// Lokasi pengguna saat data dimuat; dasar perhitungan jarak.
  final LatLng? origin;

  /// Alamat plus jarak bila koordinat tersedia.
  String get locationLabel =>
      distance.isEmpty ? description : '$description ($distance)';

  double get distanceKm => distanceInKm(latitude, longitude, origin: origin);

  factory Barber.fromShop(Map<String, dynamic> shop, {LatLng? origin}) {
    final latitude = (shop['latitude'] as num?)?.toDouble();
    final longitude = (shop['longitude'] as num?)?.toDouble();
    final km = distanceInKm(latitude, longitude, origin: origin);

    return Barber(
      id: shop['id'] as String,
      name: shop['name'] as String,
      description: shop['address'] as String? ?? '',
      distance: km > 0 ? '${km.toStringAsFixed(1)} km' : '',
      rating: ((shop['rating'] as num?)?.toDouble() ?? 0).toStringAsFixed(1),
      image: shop['image_url'] as String? ?? '',
      latitude: latitude,
      longitude: longitude,
      origin: origin,
    );
  }
}
