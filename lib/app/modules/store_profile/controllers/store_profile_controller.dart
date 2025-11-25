import 'package:bola_duwit/app/modules/home/controllers/home_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart' hide Response;
import '../../../data/providers/api_provider.dart';

class StoreProfileController extends GetxController {
  final ApiProvider apiProvider = Get.find<ApiProvider>();
  final HomeController homeController = Get.find<HomeController>();

  final nameController = TextEditingController();
  final addressController = TextEditingController();
  final whatsappController = TextEditingController();
  final descriptionController = TextEditingController();

  final isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    _loadInitialData();
  }

  void _loadInitialData() {
    final profile = homeController.umkmProfile.value;
    if (profile != null) {
      nameController.text = profile.namaToko;
      addressController.text = profile.alamat;
      whatsappController.text = profile.kontakWa ?? '';
      descriptionController.text = profile.deskripsi ?? '';
    }
  }

  Future<void> saveProfile() async {
    if (nameController.text.isEmpty || addressController.text.isEmpty) {
      Get.snackbar('Error', 'Nama Toko dan Alamat wajib diisi',
          backgroundColor: Colors.red, colorText: Colors.white);
      return;
    }

    isLoading.value = true;
    try {
      final body = {
        "nama_toko": nameController.text,
        "alamat": addressController.text,
        "kontak_wa": whatsappController.text,
        "deskripsi": descriptionController.text,
      };

      Response response;
      if (homeController.umkmProfile.value == null) {
        response = await apiProvider.createUmkmProfile(body);
      } else {
        response = await apiProvider.updateUmkmProfile(body);
      }

      if (response.isOk && response.body['success']) {
        await homeController
            .fetchUmkmProfile(); // Refresh data in HomeController
        Get.back(); // Close the page
        Get.snackbar(
          "Sukses",
          "Profil toko berhasil disimpan!",
          backgroundColor: Colors.green,
          colorText: Colors.white,
        );
      } else {
        Get.snackbar(
          "Gagal",
          response.body['message'] ?? "Gagal menyimpan profil toko",
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
      }
    } catch (e) {
      Get.snackbar('Error', 'Terjadi kesalahan: $e',
          backgroundColor: Colors.red, colorText: Colors.white);
    } finally {
      isLoading.value = false;
    }
  }
}
