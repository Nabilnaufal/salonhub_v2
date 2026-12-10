import 'package:flutter_test/flutter_test.dart';
import 'package:salonhub_v2/app/services/user_location.dart';

void main() {
  test('kecamatan dan kota diambil dari alamat Nominatim', () {
    expect(
      regionFromAddress({
        'suburb': 'Pulo Brayan Bengkel',
        'city_district': 'Medan Timur',
        'city': 'Kota Medan',
        'state': 'Sumatera Utara',
      }),
      'Medan Timur, Kota Medan',
    );
  });

  test('pakai nama kota bila kecamatan tidak ada', () {
    expect(regionFromAddress({'town': 'Berastagi'}), 'Berastagi');
    expect(regionFromAddress({'county': 'Karo'}), 'Karo');
  });

  test('null bila alamat kosong', () {
    expect(regionFromAddress(const {}), isNull);
  });
}
