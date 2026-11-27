import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';
import 'package:salonhub_v2/app/models/barber.dart';

void main() {
  test('distanceInKm dihitung dari lokasi pengguna', () {
    const user = LatLng(3.5952, 98.6722); // Medan
    const shop = LatLng(3.7045, 98.6543); // Marelan, ±12 km

    final km = distanceInKm(shop.latitude, shop.longitude, origin: user);
    expect(km, greaterThan(11));
    expect(km, lessThan(13));
  });

  test('distanceInKm kosong tanpa origin atau koordinat', () {
    expect(distanceInKm(3.7, 98.6), 0);
    expect(distanceInKm(null, null, origin: const LatLng(3.5, 98.6)), 0);
  });

  test('Barber.fromShop memakai origin untuk label jarak', () {
    final barber = Barber.fromShop({
      'id': 'x',
      'name': 'Toko',
      'address': 'Jl. Test',
      'rating': 4.5,
      'latitude': 3.7045,
      'longitude': 98.6543,
    }, origin: const LatLng(3.5651, 98.6549));

    expect(barber.distance, endsWith(' km'));
    expect(barber.distanceKm, greaterThan(15));
  });
}
