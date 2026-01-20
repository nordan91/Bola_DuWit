import 'package:bola_duwit/app/data/providers/api_provider.dart';
import 'package:bola_duwit/app/widgets/app_snackbar.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../routes/app_pages.dart';

class ResetPasswordController extends GetxController {
  final ApiProvider apiProvider = Get.find<ApiProvider>();

  final formKey = GlobalKey<FormState>();
  final emailC = TextEditingController();
  final tokenC = TextEditingController();
  final newPasswordC = TextEditingController();
  final isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    emailC.text = Get.arguments['email'] ?? '';
    tokenC.text = Get.arguments['token'] ?? '';
  }

  @override
  void onClose() {
    emailC.dispose();
    tokenC.dispose();
    newPasswordC.dispose();
    super.onClose();
  }

  Future<void> resetPassword() async {
    if (formKey.currentState!.validate()) {
      isLoading.value = true;
      try {
        final response = await apiProvider.resetPassword(
            emailC.text, tokenC.text, newPasswordC.text);
        isLoading.value = false;

        if (response.isOk && response.body['success']) {
          // Show snackbar before navigation
          AppSnackbar.success(
              'Password Anda berhasil diatur ulang. Silakan login.');
          Get.offAllNamed(Routes.login);
        } else {
          AppSnackbar.error(
            response.body['message'] ?? 'Gagal mengatur ulang password.',
          );
        }
      } catch (e) {
        isLoading.value = false;
        AppSnackbar.error('Terjadi kesalahan: $e');
      }
    }
  }
}
