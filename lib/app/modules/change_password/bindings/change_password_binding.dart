import 'package:bola_duwit/app/data/providers/api_provider.dart';
import 'package:get/get.dart';
import '../controllers/change_password_controller.dart';

class ChangePasswordBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ApiProvider>(() => ApiProvider());
    Get.lazyPut<ChangePasswordController>(() => ChangePasswordController());
  }
}
