import 'package:bola_duwit/app/data/providers/api_provider.dart';
import 'package:get/get.dart';
import '../controllers/add_product_controller.dart';

class AddProductBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ApiProvider>(() => ApiProvider());
    Get.lazyPut<AddProductController>(() => AddProductController());
  }
}
