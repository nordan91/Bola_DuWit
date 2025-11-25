import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/reset_password_controller.dart';

class ResetPasswordView extends GetView<ResetPasswordController> {
  const ResetPasswordView({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Atur Ulang Password")),
      body: Form(
        key: controller.formKey,
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            TextFormField(
                controller: controller.emailC,
                readOnly: true,
                decoration: const InputDecoration(labelText: 'Email')),
            const SizedBox(height: 16),
            TextFormField(
                controller: controller.tokenC,
                decoration: const InputDecoration(labelText: 'Token Reset'),
                validator: (v) => v!.isEmpty ? 'Tidak boleh kosong' : null),
            const SizedBox(height: 16),
            TextFormField(
                controller: controller.newPasswordC,
                obscureText: true,
                decoration: const InputDecoration(labelText: 'Password Baru'),
                validator: (v) => v!.length < 8 ? 'Minimal 8 karakter' : null),
            const SizedBox(height: 32),
            Obx(() => controller.isLoading.value
                ? const Center(child: CircularProgressIndicator())
                : ElevatedButton(
                    onPressed: controller.resetPassword,
                    child: const Text("Simpan Password Baru")))
          ],
        ),
      ),
    );
  }
}
