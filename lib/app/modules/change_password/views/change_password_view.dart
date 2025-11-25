import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/change_password_controller.dart';

class ChangePasswordView extends GetView<ChangePasswordController> {
  const ChangePasswordView({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Ubah Password")),
      body: Form(
        key: controller.formKey,
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            TextFormField(
                controller: controller.currentPasswordC,
                obscureText: true,
                decoration:
                    const InputDecoration(labelText: 'Password Saat Ini'),
                validator: (v) => v!.isEmpty ? 'Tidak boleh kosong' : null),
            const SizedBox(height: 16),
            TextFormField(
                controller: controller.newPasswordC,
                obscureText: true,
                decoration: const InputDecoration(labelText: 'Password Baru'),
                validator: (v) => v!.length < 8 ? 'Minimal 8 karakter' : null),
            const SizedBox(height: 16),
            TextFormField(
                controller: controller.confirmPasswordC,
                obscureText: true,
                decoration: const InputDecoration(
                    labelText: 'Konfirmasi Password Baru'),
                validator: (v) {
                  if (v != controller.newPasswordC.text) {
                    return 'Konfirmasi password tidak cocok';
                  }
                  return null;
                }),
            const SizedBox(height: 32),
            Obx(() => controller.isLoading.value
                ? const Center(child: CircularProgressIndicator())
                : ElevatedButton(
                    onPressed: controller.changePassword,
                    child: const Text("Simpan Perubahan")))
          ],
        ),
      ),
    );
  }
}
