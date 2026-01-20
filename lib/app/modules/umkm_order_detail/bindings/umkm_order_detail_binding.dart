import 'package:get/get.dart';
import '../controllers/umkm_order_detail_controller.dart';

class UmkmOrderDetailBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<UmkmOrderDetailController>(
      () => UmkmOrderDetailController(),
    );
  }
}
