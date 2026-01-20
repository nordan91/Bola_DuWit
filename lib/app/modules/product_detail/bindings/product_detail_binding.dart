import 'package:bola_duwit/app/data/providers/api_provider.dart';
import 'package:get/get.dart';
import '../controllers/product_detail_controller.dart';
import '../../cart/controllers/cart_controller.dart';

class ProductDetailBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ApiProvider>(() => ApiProvider());

    // Delete existing controller if any to ensure fresh data
    if (Get.isRegistered<ProductDetailController>()) {
      Get.delete<ProductDetailController>();
    }

    // Create new controller
    Get.put<ProductDetailController>(ProductDetailController());

    if (!Get.isRegistered<CartController>()) {
      Get.put(CartController());
    }
  }
}
