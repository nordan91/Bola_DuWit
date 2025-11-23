import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import '../../../routes/app_pages.dart';

class SplashController extends GetxController {
  final box = GetStorage();

  @override
  void onReady() {
    super.onReady();
    // Beri sedikit jeda agar splash screen terlihat
    Future.delayed(const Duration(seconds: 2), () {
      checkLoginStatus();
    });
  }

  void checkLoginStatus() {
    final token = box.read('token');
    if (token != null && token.isNotEmpty) {
      // Jika ada token, langsung ke halaman utama
      Get.offAllNamed(Routes.home);
    } else {
      // Jika tidak ada, ke halaman login
      Get.offAllNamed(Routes.login);
    }
  }
}
