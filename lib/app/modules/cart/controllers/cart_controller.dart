import 'dart:async';
import 'package:get/get.dart';
import 'package:bola_duwit/app/data/providers/api_provider.dart';

class CartController extends GetxController {
  final ApiProvider apiProvider = Get.find<ApiProvider>();
  final isLoading = true.obs;
  final cartItems = <dynamic>[].obs;
  final totalPrice = 0.0.obs;

  @override
  void onInit() {
    super.onInit();
    fetchCartItems();
  }

  Future<void> fetchCartItems() async {
    try {
      isLoading.value = true;
      final response = await apiProvider.getCartItems();
      if (response.isOk && response.body['status'] == 'success') {
        cartItems.assignAll(response.body['data']['items']);
        totalPrice.value = (response.body['data']['total'] as num).toDouble();
      } else {
        Get.snackbar(
            'Error', response.body['message'] ?? 'Gagal memuat keranjang');
      }
    } catch (e) {
      Get.snackbar('Error', 'Terjadi kesalahan: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Timer? _debounce;

  Future<void> updateCartItem(String id, int quantity) async {
    // Optimistic Update
    final index = cartItems.indexWhere((item) => item['id'].toString() == id);
    if (index != -1) {
      // Update local state immediately
      final item = cartItems[index];
      item['quantity'] = quantity;
      cartItems[index] = item;

      // Recalculate total price locally
      double newTotal = 0;
      for (var i in cartItems) {
        double price = double.tryParse(i['produk']['harga'].toString()) ?? 0;
        int qty = int.tryParse(i['quantity'].toString()) ?? 0;
        newTotal += price * qty;
      }
      totalPrice.value = newTotal;
      cartItems.refresh(); // Notify listeners
    }

    // Debounce API call
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), () async {
      try {
        final response = await apiProvider.updateCartItem(id, quantity);
        if (!response.isOk || response.body['status'] != 'success') {
          // Revert on failure (optional: fetchCartItems to sync with server)
          fetchCartItems();
          Get.snackbar(
              'Error', response.body['message'] ?? 'Gagal update keranjang');
        }
      } catch (e) {
        fetchCartItems();
        Get.snackbar('Error', 'Terjadi kesalahan: $e');
      }
    });
  }

  Future<void> removeCartItem(String id) async {
    try {
      final response = await apiProvider.removeCartItem(id);
      if (response.isOk && response.body['status'] == 'success') {
        fetchCartItems(); // Refresh cart
        Get.snackbar('Sukses', 'Produk dihapus dari keranjang');
      } else {
        Get.snackbar('Error', response.body['message'] ?? 'Gagal hapus produk');
      }
    } catch (e) {
      Get.snackbar('Error', 'Terjadi kesalahan: $e');
    }
  }
}
