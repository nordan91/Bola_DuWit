import 'package:bola_duwit/app/data/providers/api_provider.dart';
import 'package:bola_duwit/app/widgets/app_snackbar.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

class AddProductController extends GetxController {
  final ApiProvider apiProvider = Get.find<ApiProvider>();
  final formKey = GlobalKey<FormState>();

  final nameC = TextEditingController();
  final descC = TextEditingController();
  final priceC = TextEditingController();
  final stockC = TextEditingController();
  final categoryC = TextEditingController();

  final isLoading = false.obs;
  final imageFile = Rx<XFile?>(null);
  final selectedCategory = ''.obs;
  var _isClosed = false;

  @override
  void onClose() {
    _isClosed = true;
    nameC.dispose();
    descC.dispose();
    priceC.dispose();
    stockC.dispose();
    categoryC.dispose();
    super.onClose();
  }

  Future<void> pickImage() async {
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
    try {
      final picker = ImagePicker();
      final pickedFile = await picker.pickImage(source: source);
      if (pickedFile != null) {
        imageFile.value = pickedFile;
      }
    } catch (e) {
      AppSnackbar.error('Gagal mengambil gambar: $e');
    }
  }

  Future<void> createProduct() async {
    if (formKey.currentState!.validate()) {
      isLoading.value = true;
      final body = {
        "nama_produk": nameC.text,
        "deskripsi": descC.text,
        "harga": priceC.text,
        "stok": stockC.text,
        "kategori": categoryC.text,
      };

      try {
        final response =
            await apiProvider.createProduct(body, imageFile: imageFile.value);

        if (_isClosed) return;

        isLoading.value = false;

        if (response.isOk && response.body['success'] == true) {
          // Show snackbar first
          AppSnackbar.success('Produk berhasil ditambahkan.');
          // Then navigate back
          Navigator.of(Get.context!).pop(true);
        } else {
          String errorMessage = "Gagal menambahkan produk.";
          if (response.body != null && response.body['message'] != null) {
            errorMessage = response.body['message'];
          }
          AppSnackbar.error(errorMessage);
        }
      } catch (e) {
        isLoading.value = false;
        AppSnackbar.error('Terjadi kesalahan: $e');
      }
    } else {
      AppSnackbar.warning('Mohon lengkapi semua data yang wajib diisi');
    }
  }
}
