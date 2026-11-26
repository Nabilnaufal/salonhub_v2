import 'package:get/get.dart';

import '../controllers/find_barber_controller.dart';

class FindBarberBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<FindBarberController>(
      () => FindBarberController(routingProvider: Get.find()),
    );
  }
}
