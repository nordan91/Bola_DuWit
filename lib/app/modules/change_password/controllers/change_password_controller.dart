import 'package:bola_duwit/app/data/providers/api_provider.dart';
import 'package:bola_duwit/app/widgets/app_snackbar.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ChangePasswordController extends GetxController {
  final ApiProvider apiProvider = Get.find<ApiProvider>();
  final formKey = GlobalKey<FormState>();

  final currentPasswordC = TextEditingController();
  final newPasswordC = TextEditingController();
  final confirmPasswordC = TextEditingController();
  final isLoading = false.obs;

  @override
  void onClose() {
    currentPasswordC.dispose();
    newPasswordC.dispose();
    confirmPasswordC.dispose();
    super.onClose();
  }

  Future<void> changePassword() async {
    if (formKey.currentState!.validate()) {
      isLoading.value = true;
      try {
        final response = await apiProvider.changePassword(
            currentPasswordC.text, newPasswordC.text);
        isLoading.value = false;

        if (response.isOk && response.body['success']) {
          // Show snackbar first
          AppSnackbar.success('Password Anda berhasil diubah.');
          // Then navigate back
          Navigator.of(Get.context!).pop();
        } else {
          AppSnackbar.error(
            response.body['message'] ?? 'Gagal mengubah password.',
          );
        }
      } catch (e) {
        isLoading.value = false;
        AppSnackbar.error('Terjadi kesalahan: $e');
      }
    }
  }
}
