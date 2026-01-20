import 'package:bola_duwit/app/data/models/transaction_model.dart';
import 'package:bola_duwit/app/data/providers/api_provider.dart';
import 'package:bola_duwit/app/widgets/app_snackbar.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:flutter/material.dart';
import 'package:bola_duwit/app/modules/checkout/views/payment_view.dart';

class TransactionDetailController extends GetxController {
  final ApiProvider apiProvider = Get.find<ApiProvider>();
  final transactionId = ''.obs;
  final transaction = Rx<TransactionModel?>(null);
  final isLoading = true.obs;
  final whatsappLinks = <Map<String, dynamic>>[].obs;

  @override
  void onInit() {
    super.onInit();
    transactionId.value = Get.arguments as String;
    fetchTransactionDetail();
    fetchWhatsappLinks();
  }

  Future<void> fetchTransactionDetail() async {
    try {
      isLoading.value = true;
      final response =
          await apiProvider.getTransactionDetail(transactionId.value);
      if (response.isOk && response.body['success']) {
        transaction.value = TransactionModel.fromJson(response.body['data']);
      } else {
        AppSnackbar.error('Gagal memuat detail transaksi');
      }
    } catch (e) {
      AppSnackbar.error('Terjadi kesalahan: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> fetchWhatsappLinks() async {
    try {
      final response =
          await apiProvider.getTransactionWhatsapp(transactionId.value);
      if (response.isOk && response.body['success']) {
        final List<dynamic> data = response.body['data'];
        whatsappLinks.assignAll(data.cast<Map<String, dynamic>>());
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error fetching WA links: $e');
      }
    }
  }

  Future<void> resumePayment() async {
    if (transaction.value?.snapToken == null) return;
    final url =
        'https://app.sandbox.midtrans.com/snap/v2/vtweb/${transaction.value!.snapToken}';
    final result = await Get.to(() => PaymentView(url: url));

    if (result != null && result is Map && result['success'] == true) {
      final status = result['status'];
      if (status == 'settlement' || status == 'capture') {
        // Don't manually update status - the Midtrans webhook on backend
        // already handles updating status to 'diproses' when payment succeeds.
        AppSnackbar.success(
            'Pembayaran berhasil! Pesanan akan segera diproses.');
      } else if (status == 'expire') {
        AppSnackbar.error('Pembayaran kadaluarsa. Pesanan dibatalkan.');
      } else if (status == 'deny') {
        AppSnackbar.error(
            'Pembayaran ditolak. Silakan coba metode pembayaran lain.');
      } else if (status == 'cancel') {
        AppSnackbar.warning('Pembayaran dibatalkan.');
      } else if (status == 'pending') {
        AppSnackbar.info(
            'Pembayaran dalam proses. Silakan selesaikan pembayaran.');
      }
    }

    // Always refresh to get the latest status from server (updated by webhook)
    await fetchTransactionDetail();
  }

  Future<void> contactSeller(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else {
      AppSnackbar.error('Tidak dapat membuka WhatsApp');
    }
  }

  Future<void> updateStatus(String newStatus) async {
    Get.dialog(
      const Center(child: CircularProgressIndicator()),
      barrierDismissible: false,
    );

    try {
      final response = await apiProvider.updateGuestTransactionStatus(
          transactionId.value, newStatus.toLowerCase());

      if (Get.overlayContext != null) {
        Navigator.of(Get.overlayContext!).pop();
      }

      if (response.isOk && response.body['success']) {
        AppSnackbar.success('Status pesanan berhasil diperbarui.');
        fetchTransactionDetail();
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
