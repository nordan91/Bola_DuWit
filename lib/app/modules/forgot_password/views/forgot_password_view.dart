import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/forgot_password_controller.dart';

class ForgotPasswordView extends GetView<ForgotPasswordController> {
  const ForgotPasswordView({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Lupa Password")),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          const Text(
              "Masukkan email akun Anda. Kami akan mengirimkan link untuk mengatur ulang password Anda."),
          const SizedBox(height: 24),
          TextField(
            controller: controller.emailC,
            decoration: const InputDecoration(
                labelText: "Email", prefixIcon: Icon(Icons.email_outlined)),
            keyboardType: TextInputType.emailAddress,
          ),
          const SizedBox(height: 32),
          Obx(() => controller.isLoading.value
              ? const Center(child: CircularProgressIndicator())
              : ElevatedButton(
                  onPressed: controller.sendResetLink,
                  child: const Text("Kirim Link"))),
        ],
      ),
    );
  }
}
