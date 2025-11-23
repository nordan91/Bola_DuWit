import 'package:bola_duwit/app/data/providers/api_provider.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ChangePasswordController extends GetxController {
  final ApiProvider apiProvider = Get.find<ApiProvider>();
  final formKey = GlobalKey<FormState>();

  final currentPasswordC = TextEditingController();
  final newPasswordC = TextEditingController();
  final confirmPasswordC = TextEditingController();
  final isLoading = false.obs;

  Future<void> changePassword() async {
    if (formKey.currentState!.validate()) {
      isLoading.value = true;
      final response = await apiProvider.changePassword(currentPasswordC.text, newPasswordC.text);
      isLoading.value = false;

      if (response.isOk && response.body['success']) {
        Get.back();
        Get.snackbar("Sukses", "Password Anda berhasil diubah.");
      } else {
        Get.snackbar("Gagal", response.body['message'] ?? "Gagal mengubah password.");
      }
    }
  }
}
