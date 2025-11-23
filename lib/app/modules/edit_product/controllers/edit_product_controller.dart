import 'package:bola_duwit/app/data/models/product_model.dart';
import 'package:bola_duwit/app/data/providers/api_provider.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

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

  @override
  void onInit() {
    super.onInit();
    product = Get.arguments as Product;
    
    nameC.text = product.namaProduk;
    descC.text = product.deskripsi ?? '';
    priceC.text = product.harga;
    stockC.text = product.stok.toString();
    categoryC.text = product.kategori ?? '';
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
      
      final response = await apiProvider.updateProduct(product.id, body);
      isLoading.value = false;

      if (response.isOk && response.body['success']) {
        Get.back(result: true);
        Get.snackbar("Sukses", "Produk berhasil diperbarui.");
      } else {
        Get.snackbar("Gagal", response.body['message'] ?? "Gagal memperbarui produk.");
      }
    }
  }

  void confirmDelete() {
    Get.defaultDialog(
      title: "Hapus Produk",
      middleText: "Apakah Anda yakin ingin menghapus produk '${product.namaProduk}'?",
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
      Get.snackbar("Gagal", response.body['message'] ?? "Gagal menghapus produk.");
    }
  }
}
