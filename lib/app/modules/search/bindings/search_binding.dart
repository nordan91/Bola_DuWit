import 'package:get/get.dart';
import 'package:bola_duwit/app/modules/home/controllers/home_controller.dart';

class SearchBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<HomeController>(() => HomeController());
  }
}
