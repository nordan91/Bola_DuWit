import 'package:bola_duwit/app/data/providers/api_provider.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ForgotPasswordController extends GetxController {
  final ApiProvider apiProvider = Get.find<ApiProvider>();
  final emailC = TextEditingController();
  final isLoading = false.obs;

  @override
  void onClose() {
    emailC.dispose();
    super.onClose();
  }

  Future<void> sendResetLink() async {
    if (emailC.text.isEmpty || !GetUtils.isEmail(emailC.text)) {
      Get.snackbar("Error", "Silakan masukkan alamat email yang valid.");
      return;
    }
    
    isLoading.value = true;
    final response = await apiProvider.forgotPassword(emailC.text);
    isLoading.value = false;

    // Pengecekan 'success' yang aman
    if (response.isOk && response.body['success'] == true) {
      Get.back();
      Get.snackbar(
        "Sukses",
        response.body['message'] ?? "Link untuk mengatur ulang password telah dikirim.",
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );
    } else {
      Get.snackbar("Gagal", response.body['message'] ?? "Terjadi kesalahan yang tidak diketahui.");
    }
  }
}
