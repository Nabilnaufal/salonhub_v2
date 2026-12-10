import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:salonhub_v2/app/models/barber.dart';
import 'package:salonhub_v2/app/modules/explore_barbers/controllers/explore_barbers_controller.dart';
import 'package:salonhub_v2/app/services/catalog_service.dart';

void main() {
  test('pencarian explore mencocokkan nama toko', () {
    final catalog = Get.put(CatalogService());
    catalog.shops.assignAll(const [
      Barber(
        id: '1',
        name: 'Setiabudi Gentleman',
        description: 'Jl. Setiabudi No. 210',
        distance: '1.2 km',
        rating: '4.8',
        image: '',
      ),
      Barber(
        id: '2',
        name: 'Marelan Fade House',
        description: 'Jl. Marelan Raya',
        distance: '2.0 km',
        rating: '4.5',
        image: '',
      ),
    ]);

    final controller = ExploreBarbersController();
    controller.searchQuery.value = 'setiabudi';

    expect(controller.filteredBarbers.map((shop) => shop.name), [
      'Setiabudi Gentleman',
    ]);

    // Hint field menjanjikan pencarian layanan juga.
    catalog.serviceNamesByShop['2'] = {'basic haircut', 'cukur jenggot'};
    controller.searchQuery.value = 'cukur';
    expect(controller.filteredBarbers.map((shop) => shop.name), [
      'Marelan Fade House',
    ]);
    Get.reset();
  });
}
