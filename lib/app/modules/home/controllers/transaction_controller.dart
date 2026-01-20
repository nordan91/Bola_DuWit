import 'package:get/get.dart';
import 'package:bola_duwit/app/data/models/transaction_model.dart';
import 'package:bola_duwit/app/data/providers/api_provider.dart';
import 'package:bola_duwit/app/widgets/app_snackbar.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:bola_duwit/app/modules/checkout/views/payment_view.dart';

class TransactionController extends GetxController {
  final ApiProvider apiProvider = Get.find<ApiProvider>();
  final transactions = <TransactionModel>[].obs;
  final isLoading = false.obs;

  final searchQuery = ''.obs;
  final selectedStatus = 'Semua Status'.obs;

  List<TransactionModel> get filteredTransactions {
    return transactions.where((transaction) {
      // Filter by status
      if (selectedStatus.value != 'Semua Status') {
        if (transaction.statusTransaksi?.toLowerCase() !=
            selectedStatus.value.toLowerCase()) {
          return false;
        }
      }

      // Filter by search query
      if (searchQuery.value.isNotEmpty) {
        final query = searchQuery.value.toLowerCase();
        final idMatch = transaction.id?.toLowerCase().contains(query) ?? false;
        final productMatch = transaction.details?.any((detail) =>
                detail.produk?.namaProduk?.toLowerCase().contains(query) ??
                false) ??
            false;
        return idMatch || productMatch;
      }

      return true;
    }).toList();
  }

  @override
  void onInit() {
    super.onInit();
    fetchTransactions();
  }

  Future<void> fetchTransactions() async {
    try {
      isLoading.value = true;
      final response = await apiProvider.getUserTransactions();
      if (kDebugMode) {
        print('Transaction Response: ${response.body}');
      }

      if (response.isOk && response.body['success']) {
        final List<dynamic>? data = response.body['data'];
        if (data != null) {
          transactions.value =
              data.map((e) => TransactionModel.fromJson(e)).toList();
        } else {
          transactions.clear();
        }
      } else {
        AppSnackbar.error(
          response.body['message'] ?? 'Gagal mengambil data transaksi',
        );
        transactions.clear();
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error fetching transactions: $e');
      }
      AppSnackbar.error('Terjadi kesalahan: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> resumePayment(String snapToken) async {
    final url = 'https://app.sandbox.midtrans.com/snap/v2/vtweb/$snapToken';
    final result = await Get.to(() => PaymentView(url: url));
    if (kDebugMode) {
      print('Resume Payment Result: $result');
    }

    if (result != null && result is Map && result['success'] == true) {
      final status = result['status'];
      final orderId = result['orderId'];
      if (kDebugMode) {
        print('Resume Payment Status: $status, Order ID: $orderId');
      }

      if ((status == 'settlement' || status == 'capture') && orderId != null) {
        if (kDebugMode) {
          print('Payment successful for Order ID: $orderId');
        }
        // Don't manually update status - the Midtrans webhook on backend
        // already handles updating status to 'diproses' when payment succeeds.
        // Just show success message and refresh to get updated status from server.
        AppSnackbar.success(
            'Pembayaran berhasil! Pesanan akan segera diproses.');
      } else if (status == 'expire') {
        // Payment expired - webhook will update status to 'dibatalkan'
        AppSnackbar.error('Pembayaran kadaluarsa. Pesanan dibatalkan.');
      } else if (status == 'deny') {
        // Payment denied
        AppSnackbar.error(
            'Pembayaran ditolak. Silakan coba metode pembayaran lain.');
      } else if (status == 'cancel') {
        // Payment cancelled by user
        AppSnackbar.warning('Pembayaran dibatalkan.');
      } else if (status == 'pending') {
        // Payment still pending
        AppSnackbar.info(
            'Pembayaran dalam proses. Silakan selesaikan pembayaran.');
      }
    }

    // Always refresh transactions after returning from payment
    // to get the latest status updated by webhook
    await fetchTransactions();
  }

  Future<void> updateStatus(String id, String newStatus) async {
    Get.dialog(
      const Center(child: CircularProgressIndicator()),
      barrierDismissible: false,
    );

    try {
      final response = await apiProvider.updateGuestTransactionStatus(
          id, newStatus.toLowerCase());

      if (Get.overlayContext != null) {
        Navigator.of(Get.overlayContext!).pop();
      }

      if (response.isOk && response.body['success']) {
        AppSnackbar.success('Status pesanan berhasil diperbarui.');
        fetchTransactions();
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
