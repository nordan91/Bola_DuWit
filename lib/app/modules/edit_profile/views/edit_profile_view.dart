import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/edit_profile_controller.dart';

class EditProfileView extends GetView<EditProfileController> {
  const EditProfileView({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Edit Profil')),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          TextField(
              controller: controller.nameC,
              decoration: const InputDecoration(labelText: 'Nama')),
          const SizedBox(height: 16),
          TextField(
            controller: controller.emailC,
            decoration: const InputDecoration(labelText: 'Email'),
            readOnly: true,
            enabled: false,
          ),
          const SizedBox(height: 16),
          TextField(
              controller: controller.phoneC,
              decoration: const InputDecoration(labelText: 'Nomor HP')),
          const SizedBox(height: 32),
          Obx(() => controller.isLoading.value
              ? const Center(child: CircularProgressIndicator())
              : ElevatedButton(
                  onPressed: controller.updateUserProfile,
                  child: const Text("Simpan Perubahan"))),
        ],
      ),
    );
  }
}
