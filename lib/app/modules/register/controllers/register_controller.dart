import 'package:bola_duwit/app/data/providers/api_provider.dart';
import 'package:bola_duwit/app/widgets/app_snackbar.dart';
import 'package:flutter/foundation.dart';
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

      try {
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
          // Show snackbar first
          AppSnackbar.success('Registrasi berhasil! Silakan masuk.');
          // Then navigate back
          Navigator.of(Get.context!).pop();
        } else {
          AppSnackbar.error(
            response.body['message'] ?? 'Terjadi kesalahan',
          );
        }
      } catch (e) {
        if (_isClosed) return;
        isLoading.value = false;
        AppSnackbar.error(
          'Tidak dapat terhubung ke server. Periksa koneksi internet Anda.',
        );
        if (kDebugMode) {
          print('Register error: $e');
        }
      }
    }
  }
}
