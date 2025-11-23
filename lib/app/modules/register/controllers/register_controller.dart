import 'package:bola_duwit/app/data/providers/api_provider.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class RegisterController extends GetxController {
  final ApiProvider apiProvider = Get.find<ApiProvider>();

  final formKey = GlobalKey<FormState>();
  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final phoneController = TextEditingController();

  var isLoading = false.obs;
  var selectedRole = 'guest'.obs;
  var isPasswordHidden = true.obs;
  var _isClosed = false;

  @override
  void onClose() {
    _isClosed = true;
    nameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    phoneController.dispose();
    super.onClose();
  }

  void register() async {
    if (formKey.currentState!.validate()) {
      isLoading.value = true;
      final response = await apiProvider.register(
        nameController.text,
        emailController.text,
        passwordController.text,
        selectedRole.value,
        phone: phoneController.text.isNotEmpty ? phoneController.text : null,
      );

      if (_isClosed) return; // Prevent UI updates if controller is disposed

      isLoading.value = false;

      if (response.isOk && response.body['success']) {
        Get.back();
        Get.snackbar('Sukses', 'Registrasi berhasil! Silakan masuk.', backgroundColor: Colors.green, colorText: Colors.white);
      } else {
        Get.snackbar('Gagal Mendaftar', response.body['message'] ?? 'Terjadi kesalahan', backgroundColor: Colors.red, colorText: Colors.white);
      }
    }
  }
}
