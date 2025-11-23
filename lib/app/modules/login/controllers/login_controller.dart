import 'package:bola_duwit/app/data/providers/api_provider.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import '../../../routes/app_pages.dart';

class LoginController extends GetxController {
  final ApiProvider apiProvider = Get.find<ApiProvider>();
  final box = GetStorage();

  final formKey = GlobalKey<FormState>();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  var isLoading = false.obs;
  var isPasswordHidden = true.obs;
  var _isClosed = false;

  @override
  void onClose() {
    _isClosed = true;
    emailController.dispose();
    passwordController.dispose();
    super.onClose();
  }

  void _showErrorSnackbar(String message) {
    String title = 'Gagal Masuk';
    Color backgroundColor = Colors.red;
    IconData icon = Icons.error_outline;
    Duration duration = const Duration(seconds: 4);

    // Check for specific error patterns and customize the snackbar
    final lowerMessage = message.toLowerCase();

    if (lowerMessage.contains('ditangguhkan') || lowerMessage.contains('suspended')) {
      title = 'Akun Ditangguhkan';
      backgroundColor = const Color(0xFFFF6B6B); // Soft red
      icon = Icons.block;
      duration = const Duration(seconds: 7);
    } else if (lowerMessage.contains('ditolak') || lowerMessage.contains('rejected')) {
      title = 'Akun Ditolak';
      backgroundColor = const Color(0xFFFF8E53); // Orange
      icon = Icons.cancel_outlined;
      duration = const Duration(seconds: 6);
    } else if (lowerMessage.contains('belum disetujui') || lowerMessage.contains('pending')) {
      title = 'Akun Belum Disetujui';
      backgroundColor = const Color(0xFFFFB74D); // Amber
      icon = Icons.hourglass_top;
      duration = const Duration(seconds: 5);
    } else if (lowerMessage.contains('password') || lowerMessage.contains('kata sandi')) {
      title = 'Kredensial Salah';
      backgroundColor = const Color(0xFF9575CD); // Purple
      icon = Icons.lock_outline;
      duration = const Duration(seconds: 4);
    } else if (lowerMessage.contains('tidak ditemukan') || lowerMessage.contains('not found')) {
      title = 'Akun Tidak Ditemukan';
      backgroundColor = const Color(0xFF90A4AE); // Blue Grey
      icon = Icons.person_off;
      duration = const Duration(seconds: 4);
    } else if (lowerMessage.contains('email') && lowerMessage.contains('sudah')) {
      title = 'Email Sudah Terdaftar';
      backgroundColor = const Color(0xFF4DB6AC); // Teal
      icon = Icons.email_outlined;
      duration = const Duration(seconds: 4);
    }

    Get.snackbar(
      title,
      message,
      backgroundColor: backgroundColor.withOpacity(0.95),
      colorText: Colors.white,
      icon: Icon(icon, color: Colors.white, size: 28),
      shouldIconPulse: false,
      margin: const EdgeInsets.all(16),
      borderRadius: 12,
      duration: duration,
      snackPosition: SnackPosition.TOP,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      boxShadows: [
        BoxShadow(
          color: backgroundColor.withOpacity(0.3),
          blurRadius: 8,
          offset: const Offset(0, 4),
        ),
      ],
    );
  }

  void login() async {
    if (formKey.currentState!.validate()) {
      isLoading.value = true;
      try {
        final response = await apiProvider.login(
          emailController.text,
          passwordController.text,
        );

        if (_isClosed) return; // Prevent UI updates if controller is disposed

        if (response.isOk && response.body['success']) {
          final data = response.body['data'];
          box.write('token', data['token']);
          box.write('user', data['user']);
          Get.offAllNamed(Routes.home);
        } else {
          _showErrorSnackbar(response.body['message'] ?? response.statusText ?? 'Terjadi kesalahan');
        }
      } catch (e) {
        if (!_isClosed) {
          Get.snackbar(
            'Error',
            'Terjadi kesalahan saat memproses: $e',
            backgroundColor: Colors.red.withOpacity(0.95),
            colorText: Colors.white,
            icon: const Icon(Icons.bug_report, color: Colors.white, size: 28),
            margin: const EdgeInsets.all(16),
            borderRadius: 12,
            duration: const Duration(seconds: 5),
            snackPosition: SnackPosition.TOP,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            boxShadows: [
              BoxShadow(
                color: Colors.red.withOpacity(0.3),
                blurRadius: 8,
                offset: const Offset(0, 4),
              ),
            ],
          );
        }
      } finally {
        if (!_isClosed) {
          isLoading.value = false;
        }
      }
    }
  }
}
