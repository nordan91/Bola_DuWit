import 'package:bola_duwit/app/data/providers/api_provider.dart';
import 'package:bola_duwit/app/modules/home/controllers/home_controller.dart';
import 'package:bola_duwit/app/widgets/app_snackbar.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

class EditProfileController extends GetxController {
  final ApiProvider apiProvider = Get.find<ApiProvider>();
  final HomeController homeController = Get.find<HomeController>();
  final box = GetStorage();

  final nameC = TextEditingController();
  final emailC = TextEditingController();
  final phoneC = TextEditingController();
  final isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    loadUserProfile();
  }

  Future<void> loadUserProfile() async {
    isLoading.value = true;
    try {
      final response = await apiProvider.getUserProfile();
      if (response.isOk && response.body['success']) {
        final userData = response.body['data'];
        nameC.text = userData['nama'] ?? '';
        emailC.text = userData['email'] ?? '';
        phoneC.text = userData['nomor_hp'] ?? '';
      }
    } catch (e) {
      // Fallback to existing data if API fails
      nameC.text = homeController.userName.value;
      emailC.text = homeController.userEmail.value;
      phoneC.text = box.read('user')?['nomor_hp'] ?? '';
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> updateUserProfile() async {
    isLoading.value = true;

    try {
      final body = {
        "nama": nameC.text,
        "nomor_hp": phoneC.text,
      };
      final response = await apiProvider.updateUserProfile(body);

      isLoading.value = false;

      if (response.isOk && response.body['success']) {
        // Update data lokal
        final newUser = response.body['data'];
        box.write('user', newUser);
        homeController.loadUserData(); // Refresh

        // Show snackbar first
        AppSnackbar.success('Profil berhasil diperbarui.');
        // Then navigate back
        Navigator.of(Get.context!).pop();
      } else {
        AppSnackbar.error(
          response.body['message'] ?? 'Gagal memperbarui profil.',
        );
      }
    } catch (e) {
      isLoading.value = false;
      AppSnackbar.error('Terjadi kesalahan: $e');
    }
  }
}
