import 'package:bola_duwit/app/modules/umkm_chatbot/controllers/umkm_chatbot_controller.dart';
import 'package:get/get.dart';

class UmkmChatbotBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<UmkmChatbotController>(
      () => UmkmChatbotController(),
    );
  }
}
