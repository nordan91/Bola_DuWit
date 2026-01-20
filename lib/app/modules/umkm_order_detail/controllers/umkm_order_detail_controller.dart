import 'package:bola_duwit/app/data/models/transaction_model.dart';
import 'package:bola_duwit/app/data/providers/api_provider.dart';
import 'package:bola_duwit/app/widgets/app_snackbar.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:flutter/material.dart';

class UmkmOrderDetailController extends GetxController {
  final ApiProvider apiProvider = Get.find<ApiProvider>();
  final transaction = Rx<TransactionModel?>(null);
  final isLoading = false.obs;
  final currentUmkmId = ''.obs;

  /// Flag to track if any changes were made (e.g., status update)
  bool hasChanges = false;

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments;
    if (args != null && args is Map) {
      // Receive TransactionModel directly from navigation arguments
      if (args['order'] != null && args['order'] is TransactionModel) {
        transaction.value = args['order'] as TransactionModel;
      }
      currentUmkmId.value = args['umkmId'] ?? '';
    }
  }

  Future<void> contactBuyer() async {
    final buyer = transaction.value?.user;
    if (buyer?.nomorHp == null) {
      AppSnackbar.error('Nomor HP pembeli tidak tersedia');
      return;
    }

    String phone = buyer!.nomorHp!;
    if (phone.startsWith('0')) {
      phone = '62${phone.substring(1)}';
    }

    final storeName = 'Bola DuWit';
    final message = Uri.encodeComponent(
        'Halo Kak ${buyer.nama ?? 'Pelanggan'}, saya dari $storeName ingin konfirmasi pesanan Anda...');

    final url = 'https://wa.me/$phone?text=$message';
    final uri = Uri.parse(url);

    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else {
      AppSnackbar.error('Tidak dapat membuka WhatsApp');
    }
  }

  Future<void> updateStatus(String newStatus) async {
    final transactionId = transaction.value?.id;
    if (transactionId == null) {
      AppSnackbar.error('ID Transaksi tidak ditemukan');
      return;
    }

    Get.dialog(
      const Center(child: CircularProgressIndicator()),
      barrierDismissible: false,
    );

    try {
      final response = await apiProvider.updateUmkmTransactionStatus(
          transactionId, newStatus.toLowerCase());

      if (Get.overlayContext != null) {
        Navigator.of(Get.overlayContext!).pop();
      }

      if (response.isOk && response.body['success']) {
        // Update local status immediately
        transaction.value?.statusTransaksi = newStatus.toLowerCase();
        transaction.refresh();
        hasChanges = true; // Mark that changes were made

        // Show snackbar first
        AppSnackbar.success('Status pesanan berhasil diperbarui.');

        // Then navigate back
        Navigator.of(Get.context!).pop(true);
      } else {
        AppSnackbar.error(
          response.body['message'] ?? 'Tidak dapat memperbarui status.',
        );
      }
    } catch (e) {
      if (Get.overlayContext != null) {
        Navigator.of(Get.overlayContext!).pop();
      }
      if (kDebugMode) {
        print("Error updating status: $e");
      }
      AppSnackbar.error('Terjadi kesalahan: $e');
    }
  }
}
