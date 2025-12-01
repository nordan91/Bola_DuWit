import 'package:bola_duwit/app/data/models/product_model.dart';
import 'package:bola_duwit/app/data/providers/api_provider.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

class EditProductController extends GetxController {
  final ApiProvider apiProvider = Get.find<ApiProvider>();

  final formKey = GlobalKey<FormState>();
  late Product product;
  final nameC = TextEditingController();
  final descC = TextEditingController();
  final priceC = TextEditingController();
  final stockC = TextEditingController();
  final categoryC = TextEditingController();
  final isLoading = false.obs;
  final imageFile = Rx<XFile?>(null);

  @override
  void onInit() {
    super.onInit();
    product = Get.arguments as Product;

    nameC.text = product.namaProduk;
    descC.text = product.deskripsi ?? '';
    priceC.text = product.harga;
    stockC.text = product.stok.toString();
    categoryC.text = product.kategori ?? '';
    categoryC.text = product.kategori ?? '';
  }

  Future<void> pickImage() async {
    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.all(16),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(16),
            topRight: Radius.circular(16),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              "Pilih Sumber Foto",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            ListTile(
              leading: const Icon(Icons.camera_alt),
              title: const Text("Kamera"),
              onTap: () {
                Get.back();
                _getImage(ImageSource.camera);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text("Galeri"),
              onTap: () {
                Get.back();
                _getImage(ImageSource.gallery);
              },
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

      final response = await apiProvider.updateProduct(product.id, body,
          imageFile: imageFile.value);
      isLoading.value = false;

      if (response.isOk && response.body['success']) {
        Get.back(result: true);
        Get.snackbar("Sukses", "Produk berhasil diperbarui.");
      } else {
        Get.snackbar(
            "Gagal", response.body['message'] ?? "Gagal memperbarui produk.");
      }
    }
  }

  void confirmDelete() {
    Get.defaultDialog(
      title: "Hapus Produk",
      middleText:
          "Apakah Anda yakin ingin menghapus produk '${product.namaProduk}'?",
      textConfirm: "Ya, Hapus",
      textCancel: "Batal",
      confirmTextColor: Colors.white,
      onConfirm: () {
        Get.back();
        _deleteProduct();
      },
    );
  }

  Future<void> _deleteProduct() async {
    final response = await apiProvider.deleteProduct(product.id);
    if (response.isOk && response.body['success']) {
      Get.back(result: true);
      Get.snackbar("Sukses", "Produk berhasil dihapus.");
    } else {
      Get.snackbar(
          "Gagal", response.body['message'] ?? "Gagal menghapus produk.");
    }
  }
}
