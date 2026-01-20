import 'package:bola_duwit/app/data/providers/api_provider.dart';
import 'package:get/get.dart';
import 'package:bola_duwit/app/modules/home/controllers/home_controller.dart';
import '../controllers/transaction_controller.dart';
import '../../favorites/controllers/favorites_controller.dart';
import '../../cart/controllers/cart_controller.dart';

class HomeBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ApiProvider>(() => ApiProvider());
    Get.lazyPut<HomeController>(
      () => HomeController(),
    );
    Get.lazyPut<FavoritesController>(
      () => FavoritesController(),
    );
    Get.lazyPut<TransactionController>(
      () => TransactionController(),
    );
    Get.lazyPut<CartController>(
      () => CartController(),
    );
  }
}
