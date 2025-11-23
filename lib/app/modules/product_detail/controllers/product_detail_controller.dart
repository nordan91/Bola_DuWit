import 'package:bola_duwit/app/data/providers/api_provider.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import '../../../data/models/product_model.dart';

class ProductDetailController extends GetxController {
  final ApiProvider apiProvider = Get.find<ApiProvider>();

  final product = Rx<Product?>(null);
  final isLoading = true.obs;

  @override
  void onInit() {
    super.onInit();
    final String? productId = Get.arguments as String?;
    if (productId != null) {
      fetchProductDetail(productId);
    } else {
      Get.back();
      Get.snackbar('Error', 'ID produk tidak valid.');
    }
  }

  Future<void> fetchProductDetail(String productId) async {
    try {
      isLoading.value = true;
      final response = await apiProvider.getProductDetail(productId);

      // --- DEBUGGING LINE ---
      // Cetak seluruh body respons ke konsol untuk diperiksa.
      if (kDebugMode) {
        print("===== RESPONSE FROM GET /api/produk/$productId =====");
        print(response.body);
        print("==============================================");
      }
      // --- END DEBUGGING ---

      if (response.isOk && response.body['success']) {
        product.value = Product.fromJson(response.body['data']);
      } else {
        Get.back();
        Get.snackbar('Gagal Memuat', response.body['message'] ?? 'Tidak bisa mengambil data produk.');
      }
    } catch (e) {
      Get.back();
      Get.snackbar('Error', 'Terjadi kesalahan: $e');
    } finally {
      isLoading.value = false;
    }
  }
}
