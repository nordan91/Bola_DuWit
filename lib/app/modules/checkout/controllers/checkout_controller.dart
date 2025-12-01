import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:get/get.dart';
import 'package:bola_duwit/app/data/providers/api_provider.dart';
import 'package:bola_duwit/app/modules/cart/controllers/cart_controller.dart';

class CheckoutController extends GetxController {
  final ApiProvider apiProvider = Get.find<ApiProvider>();
  final CartController cartController = Get.find<CartController>();

  final addressController = TextEditingController();
  final selectedPaymentMethod = 'COD'.obs;
  final isLoading = false.obs;

  @override
  void onClose() {
    addressController.dispose();
    super.onClose();
  }

  Future<void> createTransaction() async {
    if (addressController.text.isEmpty) {
      Get.snackbar('Error', 'Alamat pengiriman harus diisi');
      return;
    }

    try {
      isLoading.value = true;
      final response = await apiProvider.createTransaction(
        addressController.text,
        selectedPaymentMethod.value,
      );

      if (response.isOk && response.body['success']) {
        Get.snackbar('Sukses', 'Pesanan berhasil dibuat');
        cartController.fetchCartItems(); // Clear cart in UI

        // Handle Midtrans Payment
        if (selectedPaymentMethod.value == 'Midtrans') {
          final snapToken = response.body['data']['snap_token'];
          if (snapToken != null) {
            final url = Uri.parse(
                'https://app.sandbox.midtrans.com/snap/v2/vtweb/$snapToken');
            if (await canLaunchUrl(url)) {
              await launchUrl(url, mode: LaunchMode.externalApplication);
            } else {
              Get.snackbar('Error', 'Tidak dapat membuka halaman pembayaran');
            }
          }
        }

        Get.offAllNamed('/home'); // Navigate back to home
      } else {
        Get.snackbar(
            'Error', response.body['message'] ?? 'Gagal membuat pesanan');
      }
    } catch (e) {
      Get.snackbar('Error', 'Terjadi kesalahan: $e');
    } finally {
      isLoading.value = false;
    }
  }
}
