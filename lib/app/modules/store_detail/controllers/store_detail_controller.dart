import 'package:bola_duwit/app/data/models/product_model.dart';
import 'package:bola_duwit/app/data/models/umkm_profile_model.dart';
import 'package:bola_duwit/app/data/providers/api_provider.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class StoreDetailController extends GetxController {
  final ApiProvider apiProvider = Get.find<ApiProvider>();

  final umkmProfile = Rx<UmkmProfile?>(null);
  final products = <Product>[].obs;
  final filteredProducts = <Product>[].obs;
  final isLoading = true.obs;
  
  late TextEditingController searchController;

  @override
  void onInit() {
    super.onInit();
    searchController = TextEditingController();
    final argument = Get.arguments;

    if (kDebugMode) {
      print("== Halaman Store Detail di-Init ==");
      print("Menerima argumen: $argument");
      print("Tipe argumen: ${argument.runtimeType}");
    }

    if (argument != null && argument is UmkmProfile) {
      if (kDebugMode) print("Argumen valid. Memuat data produk toko...");
      umkmProfile.value = argument;
      fetchStoreProducts(argument.id);
    } else {
      if (kDebugMode) print("Argumen TIDAK VALID atau null.");
      Get.back();
      Get.snackbar('Error', 'Gagal memuat data toko.');
    }

    searchController.addListener(() {
      filterProducts(searchController.text);
    });
  }

  @override
  void onClose() {
    searchController.dispose();
    super.onClose();
  }

  Future<void> fetchStoreProducts(String umkmId) async {
    try {
      isLoading.value = true;
      final response = await apiProvider.getProductsByStore(umkmId);
      if (response.isOk && response.body['success']) {
        final List<dynamic> productData = response.body['data'];
        products.assignAll(productData.map((data) => Product.fromJson(data)));
        filteredProducts.assignAll(products);
      } else {
        Get.snackbar('Gagal', response.body['message'] ?? 'Tidak bisa mengambil produk toko.');
      }
    } finally {
      isLoading.value = false;
    }
  }

  void filterProducts(String query) {
    if (query.isEmpty) {
      filteredProducts.assignAll(products);
    } else {
      filteredProducts.assignAll(products.where((product) =>
          product.namaProduk.toLowerCase().contains(query.toLowerCase())));
    }
  }
}
