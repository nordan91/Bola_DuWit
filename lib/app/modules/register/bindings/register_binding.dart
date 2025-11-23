import 'package:bola_duwit/app/data/providers/api_provider.dart';
import 'package:get/get.dart';
import 'package:bola_duwit/app/modules/register/controllers/register_controller.dart';

class RegisterBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ApiProvider>(() => ApiProvider());
    Get.lazyPut<RegisterController>(() => RegisterController());
  }
}
