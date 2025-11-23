import 'package:bola_duwit/app/data/providers/api_provider.dart';
import 'package:get/get.dart';
import '../controllers/login_controller.dart';

class LoginBinding extends Bindings {
  @override
  void dependencies() {
    // Daftarkan ApiProvider terlebih dahulu
    Get.lazyPut<ApiProvider>(() => ApiProvider());
    
    // Kemudian daftarkan LoginController yang bergantung padanya
    Get.lazyPut<LoginController>(
      () => LoginController(),
    );
  }
}
