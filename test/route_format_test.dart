import 'package:flutter_test/flutter_test.dart';
import 'package:salonhub_v2/app/widgets/route_preview_page.dart';

void main() {
  test('formatRouteDistance memakai meter di bawah 1 km', () {
    expect(formatRouteDistance(0), '');
    expect(formatRouteDistance(420.4), '420 m');
    expect(formatRouteDistance(999), '999 m');
    expect(formatRouteDistance(1500), '1.5 km');
  });

  test('formatRouteDuration membulatkan menit dan memecah jam', () {
    expect(formatRouteDuration(0), '');
    expect(formatRouteDuration(30), '1 menit');
    expect(formatRouteDuration(600), '10 menit');
    expect(formatRouteDuration(3600), '1 jam 0 menit');
    expect(formatRouteDuration(5400), '1 jam 30 menit');
  });
}
