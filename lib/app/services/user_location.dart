import 'dart:convert';

import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';

LatLng? _cached;
Future<LatLng?>? _pending;
String? _cachedRegion;

/// Lokasi GPS pengguna. Null bila izin ditolak atau layanan lokasi mati.
///
/// Hasil di-cache dan permintaan bersamaan memakai satu panggilan supaya
/// dialog izin tidak muncul dua kali (peta + daftar jarak memanggil ini).
Future<LatLng?> currentUserLocation() async {
  if (_cached != null) return _cached;
  return _pending ??= _locate().then((value) {
    if (value != null) _cached = value;
    _pending = null;
    return value;
  });
}

Future<LatLng?> _locate() async {
  try {
    if (!await Geolocator.isLocationServiceEnabled()) return null;

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      return null;
    }

    final position = await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.medium,
        timeLimit: Duration(seconds: 15),
      ),
    );
    return LatLng(position.latitude, position.longitude);
  } catch (_) {
    // GPS lambat/mati: peta tetap jalan tanpa titik pengguna.
    return null;
  }
}

/// Kecamatan dan kota dari posisi GPS saat ini, mis. "Medan Timur, Kota Medan".
Future<String?> currentUserRegion() async {
  if (_cachedRegion != null) return _cachedRegion;

  final location = await currentUserLocation();
  if (location == null) return null;

  try {
    final uri = Uri.parse(
      'https://nominatim.openstreetmap.org/reverse?format=jsonv2'
      '&lat=${location.latitude}&lon=${location.longitude}&accept-language=id',
    );
    final response = await http
        .get(
          uri,
          headers: const {
            'User-Agent': 'SalonHub/1.0 (support@salonhub.id)',
            'Accept': 'application/json',
          },
        )
        .timeout(const Duration(seconds: 8));
    if (response.statusCode != 200) return null;

    final address =
        (jsonDecode(response.body) as Map)['address'] as Map? ?? const {};
    return _cachedRegion = regionFromAddress(address);
  } catch (_) {
    return null;
  }
}

/// Buka setelan yang diperlukan supaya lokasi bisa dipakai, atau minta izin
/// ulang. Setelah pengguna kembali, Home memuat ulang lokasi otomatis.
Future<void> requestLocationAccess() async {
  try {
    if (!await Geolocator.isLocationServiceEnabled()) {
      await Geolocator.openLocationSettings();
      return;
    }

    final permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      await Geolocator.requestPermission();
    } else if (permission == LocationPermission.deniedForever) {
      await Geolocator.openAppSettings();
    } else {
      await Geolocator.openLocationSettings();
    }
  } catch (_) {
    // Perangkat tanpa setelan lokasi: abaikan.
  }
}

/// Ambil kecamatan + kota dari `address` Nominatim.
String? regionFromAddress(Map<dynamic, dynamic> address) {
  final district =
      address['city_district'] ??
      address['suburb'] ??
      address['village'] ??
      address['municipality'];
  final city = address['city'] ?? address['town'] ?? address['county'];

  final parts = {
    if (district is String && district.isNotEmpty) district,
    if (city is String && city.isNotEmpty) city,
  };
  if (parts.isEmpty) return null;
  return parts.join(', ');
}
