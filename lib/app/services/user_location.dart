import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';

/// Lokasi GPS pengguna. Null bila izin ditolak atau layanan lokasi mati.
Future<LatLng?> currentUserLocation() async {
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
