import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';

LatLng? _cached;
Future<LatLng?>? _pending;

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
