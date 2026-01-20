import 'package:bola_duwit/app/data/providers/api_provider.dart';
import 'package:get/get.dart';
import '../controllers/edit_product_controller.dart';

class EditProductBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ApiProvider>(() => ApiProvider());
    Get.lazyPut<EditProductController>(() => EditProductController());
  }
}
