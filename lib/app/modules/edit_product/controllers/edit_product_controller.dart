import 'package:bola_duwit/app/data/models/product_model.dart';
import 'package:bola_duwit/app/data/providers/api_provider.dart';
import 'package:bola_duwit/app/widgets/app_snackbar.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

class EditProductController extends GetxController {
  final ApiProvider apiProvider = Get.find<ApiProvider>();

  late GlobalKey<FormState> formKey;
  late Product product;
  final nameC = TextEditingController();
  final descC = TextEditingController();
  final priceC = TextEditingController();
  final stockC = TextEditingController();
  final categoryC = TextEditingController();
  final isLoading = false.obs;
  final imageFile = Rx<XFile?>(null);
  final selectedCategory = ''.obs;

  @override
  void onInit() {
    super.onInit();
    formKey = GlobalKey<FormState>();
    product = Get.arguments as Product;

    nameC.text = product.namaProduk;
    descC.text = product.deskripsi ?? '';
    // Remove decimal from price (17000.00 -> 17000)
    final priceNumber = double.tryParse(product.harga);
    priceC.text =
        priceNumber != null ? priceNumber.toInt().toString() : product.harga;
    stockC.text = product.stok.toString();
    categoryC.text = product.kategori ?? '';
    selectedCategory.value = product.kategori ?? '';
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
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: source);
    if (pickedFile != null) {
      imageFile.value = pickedFile;
    }
  }

  Future<void> updateProduct() async {
    if (formKey.currentState == null) {
      AppSnackbar.error(
          'Terjadi kesalahan internal (Form Key). Silakan coba lagi.');
      return;
    }
    if (formKey.currentState!.validate()) {
      isLoading.value = true;
      // Mengubah tipe body menjadi Map<String, String>
      final Map<String, String> body = {
        "nama_produk": nameC.text,
        "deskripsi": descC.text,
        "harga": priceC.text,
        "stok": stockC.text,
        "kategori": categoryC.text,
      };

      try {
        final response = await apiProvider.updateProduct(product.id, body,
            imageFile: imageFile.value);

        if (response.isOk && response.body['success'] == true) {
          isLoading.value = false;
          // Show snackbar first
          AppSnackbar.success('Produk berhasil diperbarui.');
          // Then navigate back
          Navigator.of(Get.context!).pop(true);
        } else {
          AppSnackbar.error(
            response.body['message'] ?? 'Gagal memperbarui produk.',
          );
        }
      } catch (e) {
        AppSnackbar.error('Terjadi kesalahan: $e');
      } finally {
        isLoading.value = false;
      }
    } else {
      AppSnackbar.warning('Mohon lengkapi semua data yang wajib diisi');
    }
  }

  void confirmDelete() {
    Get.dialog(
      AlertDialog(
        title: const Text("Hapus Produk"),
        content: Text(
            "Apakah Anda yakin ingin menghapus produk '${product.namaProduk}'?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(Get.context!),
            child: const Text("Batal", style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(Get.context!); // Close confirmation dialog
              _deleteProduct();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFE57373),
              foregroundColor: Colors.white,
            ),
            child: const Text("Ya, Hapus"),
          ),
        ],
      ),
    );
  }

  Future<void> _deleteProduct() async {
    // Show loading dialog
    Get.dialog(
      const Center(child: CircularProgressIndicator()),
      barrierDismissible: false,
    );

    try {
      final response = await apiProvider.deleteProduct(product.id);

      // Close loading dialog
      Navigator.pop(Get.context!);

      if (response.isOk && response.body['success'] == true) {
        // Show snackbar first
        AppSnackbar.success('Produk berhasil dihapus.');
        // Then navigate back
        Navigator.pop(Get.context!, true);
      } else {
        AppSnackbar.error(
          response.body['message'] ?? 'Gagal menghapus produk.',
        );
      }
    } catch (e) {
      // Close loading dialog if open
      if (Get.isDialogOpen ?? false) Navigator.pop(Get.context!);

      AppSnackbar.error('Terjadi kesalahan: $e');
    }
  }
}
