import 'package:bola_duwit/app/modules/home/controllers/home_controller.dart';
import 'package:bola_duwit/app/widgets/app_snackbar.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart' hide Response;
import '../../../data/providers/api_provider.dart';

import 'package:geolocator/geolocator.dart';

import 'package:image_picker/image_picker.dart';

class StoreProfileController extends GetxController {
  final ApiProvider apiProvider = Get.find<ApiProvider>();
  final HomeController homeController = Get.find<HomeController>();

  final nameController = TextEditingController();
  final addressController = TextEditingController();
  final rtController = TextEditingController();
  final rwController = TextEditingController();
  final whatsappController = TextEditingController();
  final descriptionController = TextEditingController();
  final latitudeController = TextEditingController();
  final longitudeController = TextEditingController();
  final bankAccountController = TextEditingController();
  final bankNameController = TextEditingController();

  final Rx<XFile?> ktpImage = Rx<XFile?>(null);
  final ImagePicker _picker = ImagePicker();

  final isLoading = false.obs;
  final isLocationLoading = false.obs;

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
      rtController.text = profile.rt ?? '';
      rwController.text = profile.rw ?? '';
      whatsappController.text = profile.kontakWa ?? '';
      descriptionController.text = profile.deskripsi ?? '';
      latitudeController.text = profile.lintang ?? '';
      longitudeController.text = profile.bujur ?? '';
      bankAccountController.text = profile.nomorRekening ?? '';
      bankNameController.text = profile.namaBank ?? '';
    }
  }

  Future<void> pickKtpImage() async {
    Get.bottomSheet(
      SafeArea(
        child: Container(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(20),
              topRight: Radius.circular(20),
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Handle bar
              Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const Text(
                "Pilih Sumber Foto",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1F2937),
                ),
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _buildImageSourceOption(
                    icon: Icons.camera_alt_rounded,
                    label: "Kamera",
                    color: const Color(0xFFD93636),
                    onTap: () {
                      Get.back();
                      _getImage(ImageSource.camera);
                    },
                  ),
                  _buildImageSourceOption(
                    icon: Icons.photo_library_rounded,
                    label: "Galeri",
                    color: const Color(0xFF3B82F6),
                    onTap: () {
                      Get.back();
                      _getImage(ImageSource.gallery);
                    },
                  ),
                ],
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildImageSourceOption({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 100,
        padding: const EdgeInsets.symmetric(vertical: 20),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withValues(alpha: 0.3)),
        ),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: Colors.white, size: 28),
            ),
            const SizedBox(height: 10),
            Text(
              label,
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _getImage(ImageSource source) async {
    final XFile? image = await _picker.pickImage(source: source);
    if (image != null) {
      ktpImage.value = image;
    }
  }

  Future<void> getCurrentLocation() async {
    isLocationLoading.value = true;
    bool serviceEnabled;
    LocationPermission permission;

    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      AppSnackbar.error('Layanan lokasi tidak aktif');
      isLocationLoading.value = false;
      return;
    }

    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        AppSnackbar.error('Izin lokasi ditolak');
        isLocationLoading.value = false;
        return;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      AppSnackbar.error('Izin lokasi ditolak permanen');
      isLocationLoading.value = false;
      return;
    }

    try {
      final position = await Geolocator.getCurrentPosition();
      latitudeController.text = position.latitude.toString();
      longitudeController.text = position.longitude.toString();
      AppSnackbar.success('Lokasi berhasil diambil!');
    } catch (e) {
      AppSnackbar.error('Gagal mengambil lokasi: $e');
    } finally {
      isLocationLoading.value = false;
    }
  }

  Future<void> saveProfile() async {
    if (nameController.text.isEmpty || addressController.text.isEmpty) {
      AppSnackbar.error('Nama Toko dan Alamat wajib diisi');
      return;
    }

    // Show blocking loading dialog
    Get.dialog(
      const Center(child: CircularProgressIndicator()),
      barrierDismissible: false,
    );

    isLoading.value = true;
    try {
      final body = {
        "nama_toko": nameController.text,
        "alamat": addressController.text,
        "rt": rtController.text,
        "rw": rwController.text,
        "kontak_wa": whatsappController.text,
        "deskripsi": descriptionController.text,
        "lintang": latitudeController.text,
        "bujur": longitudeController.text,
        "nomor_rekening": bankAccountController.text,
        "nama_bank": bankNameController.text,
      };

      Response response;
      if (homeController.umkmProfile.value == null) {
        response = await apiProvider.createUmkmProfile(body,
            imageFile: ktpImage.value);
      } else {
        response = await apiProvider.updateUmkmProfile(body,
            imageFile: ktpImage.value);
      }

      // Close loading dialog
      Navigator.pop(Get.context!);

      if (response.isOk && response.body['success']) {
        await homeController
            .fetchUmkmProfile(); // Refresh data in HomeController
        isLoading.value = false;

        // Show snackbar first
        AppSnackbar.success('Profil toko berhasil disimpan!');

        // Navigate back to profile page
        Navigator.of(Get.context!).pop(true);
      } else {
        AppSnackbar.error(
          response.body['message'] ?? 'Gagal menyimpan profil toko',
        );
      }
    } catch (e) {
      // Close loading dialog if open
      if (Get.isDialogOpen ?? false) {
        Navigator.pop(Get.context!);
      }

      AppSnackbar.error('Terjadi kesalahan: $e');
    } finally {
      isLoading.value = false;
    }
  }
}
