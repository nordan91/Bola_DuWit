import 'package:bola_duwit/app/data/providers/api_provider.dart';
import 'package:bola_duwit/app/modules/home/controllers/home_controller.dart';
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
  var _isClosed = false;

  @override
  void onInit() {
    super.onInit();
    loadUserProfile();
  }

  @override
  void onClose() {
    _isClosed = true;
    nameC.dispose();
    emailC.dispose();
    phoneC.dispose();
    super.onClose();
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
    final body = {
      "nama": nameC.text,
      "nomor_hp": phoneC.text,
    };
    final response = await apiProvider.updateUserProfile(body);

    if (_isClosed) return; // Prevent UI updates if controller is disposed

    isLoading.value = false;

    if (response.isOk && response.body['success']) {
      // Update data lokal
      final newUser = response.body['data'];
      box.write('user', newUser);
      homeController.loadUserData(); // Panggil fungsi di HomeController untuk refresh

      Get.back();
      Get.snackbar("Sukses", "Profil berhasil diperbarui.");
    } else {
      Get.snackbar("Gagal", response.body['message'] ?? "Gagal memperbarui profil.");
    }
  }
}
