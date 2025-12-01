import 'package:bola_duwit/app/data/providers/api_provider.dart';
import 'package:get/get.dart';
import '../controllers/product_detail_controller.dart';
import '../../cart/controllers/cart_controller.dart';

class ProductDetailBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ApiProvider>(() => ApiProvider());
    Get.lazyPut<ProductDetailController>(
      () => ProductDetailController(),
    );
    Get.put(CartController());
  }
}
