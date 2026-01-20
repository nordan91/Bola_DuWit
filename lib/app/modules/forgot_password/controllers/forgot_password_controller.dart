import 'package:bola_duwit/app/data/providers/api_provider.dart';
import 'package:bola_duwit/app/widgets/app_snackbar.dart';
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
    String email = emailC.text.trim();
    if (email.isEmpty || !GetUtils.isEmail(email)) {
      AppSnackbar.error('Silakan masukkan alamat email yang valid.');
      return;
    }

    isLoading.value = true;
    try {
      final response = await apiProvider.forgotPassword(email);

      // Null-safe access untuk response body
      final body = response.body;
      final bool isSuccess =
          body != null && body is Map && body['success'] == true;
      final String message =
          (body != null && body is Map && body['message'] != null)
              ? body['message'].toString()
              : '';

      if (response.isOk && isSuccess) {
        // Show snackbar first, then navigate
        AppSnackbar.success(
          message.isNotEmpty
              ? message
              : 'Link untuk mengatur ulang password telah dikirim ke email Anda.',
        );
        // Navigate back
        Navigator.of(Get.context!).pop();
      } else {
        // Gagal: handle berbagai status code
        String errorMessage;

        switch (response.statusCode) {
          case 422:
            // Validation error: email tidak valid atau tidak ditemukan
            errorMessage = message.isNotEmpty
                ? message
                : "Email tidak ditemukan atau tidak valid.";
            break;
          case 500:
            // Server error: email gagal dikirim
            errorMessage = message.isNotEmpty
                ? message
                : "Gagal mengirim email. Silakan coba lagi nanti.";
            break;
          case 408:
            // Timeout
            errorMessage = "Server tidak merespons. Silakan coba lagi.";
            break;
          case 503:
            // No internet
            errorMessage = "Tidak ada koneksi internet.";
            break;
          default:
            errorMessage = message.isNotEmpty
                ? message
                : "Terjadi kesalahan. Silakan coba lagi.";
            if (response.statusCode != 200) {
              errorMessage += " (Kode: ${response.statusCode})";
            }
        }

        AppSnackbar.error(errorMessage);
      }
    } catch (e) {
      AppSnackbar.error('Terjadi kesalahan aplikasi: $e');
    } finally {
      isLoading.value = false;
    }
  }
}
