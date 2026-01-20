import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:bola_duwit/app/data/providers/api_provider.dart';
import 'package:bola_duwit/app/data/models/saved_address_model.dart';
import 'package:bola_duwit/app/modules/cart/controllers/cart_controller.dart';
import 'package:bola_duwit/app/modules/checkout/views/payment_view.dart';
import 'package:bola_duwit/app/modules/home/controllers/home_controller.dart';

import 'package:bola_duwit/app/widgets/app_snackbar.dart';

class CheckoutController extends GetxController {
  final ApiProvider apiProvider = Get.find<ApiProvider>();
  final CartController cartController = Get.find<CartController>();

  final addressController = TextEditingController();
  final selectedPaymentMethod = 'COD'.obs;
  final isLoading = false.obs;

  // Selected address
  final selectedAddress = Rx<SavedAddress?>(null);
  final isLoadingAddress = true.obs;

  @override
  void onInit() {
    super.onInit();
    loadSavedAddress();
  }

  Future<void> loadSavedAddress() async {
    isLoadingAddress.value = true;
    try {
      final response = await apiProvider.getAddresses();

      if (response.isOk && response.body != null) {
        final data = response.body['data'];
        if (data is List && data.isNotEmpty) {
          final addresses =
              data.map((json) => SavedAddress.fromJson(json)).toList();

          // Find primary address or use first
          final primaryAddress = addresses.firstWhere(
            (a) => a.isPrimary,
            orElse: () => addresses.first,
          );

          selectedAddress.value = primaryAddress;
          addressController.text = primaryAddress.fullAddress;
        }
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error loading address: $e');
      }
    } finally {
      isLoadingAddress.value = false;
    }
  }

  void updateSelectedAddress(SavedAddress address) {
    selectedAddress.value = address;
    addressController.text = address.fullAddress;
  }

  @override
  void onClose() {
    addressController.dispose();
    super.onClose();
  }

  Future<void> createTransaction() async {
    // Check if address is selected or entered
    if (selectedAddress.value == null && addressController.text.isEmpty) {
      AppSnackbar.error('Alamat pengiriman harus diisi');
      return;
    }

    // Use selected address or manual input
    final shippingAddress =
        selectedAddress.value?.fullAddress ?? addressController.text;

    // Extract lat/lng if available from selected address only
    double? latitude;
    double? longitude;

    if (selectedAddress.value != null) {
      latitude = selectedAddress.value!.latitude;
      longitude = selectedAddress.value!.longitude;
    }

    // Show blocking loading dialog
    Get.dialog(
      const Center(child: CircularProgressIndicator()),
      barrierDismissible: false,
    );

    try {
      isLoading.value = true;
      final response = await apiProvider.createTransaction(
        shippingAddress,
        selectedPaymentMethod.value,
        latitude: latitude,
        longitude: longitude,
      );

      // Close loading dialog safely
      if (Get.overlayContext != null) {
        Navigator.of(Get.overlayContext!).pop();
      }

      if (response.isOk && response.body['success']) {
        AppSnackbar.success('Pesanan berhasil dibuat');

        cartController.fetchCartItems(); // Clear cart in UI

        final data = response.body['data'];

        // Handle Split Transactions (Multiple UMKMs)
        if (data is List && data.length > 1) {
          AppSnackbar.info(
            'Pesanan dibuat untuk ${data.length} toko. Silakan bayar masing-masing di menu Transaksi.',
          );

          Get.offAllNamed('/home');
          _switchToTransactionsTab();
          return;
        }

        // Handle Single Transaction
        dynamic transactionData;
        if (data is List && data.isNotEmpty) {
          transactionData = data[0];
        } else if (data is Map) {
          transactionData = data;
        }

        // Handle Midtrans Payment for Single Transaction
        if (selectedPaymentMethod.value == 'Midtrans' &&
            transactionData != null) {
          final snapToken = transactionData['snap_token'];
          if (snapToken != null) {
            final url =
                'https://app.sandbox.midtrans.com/snap/v2/vtweb/$snapToken';
            final result = await Get.to(() => PaymentView(url: url));
            if (kDebugMode) {
              print('Payment Result: $result');
            }

            if (result != null && result is Map && result['success'] == true) {
              final status = result['status'];
              if (kDebugMode) {
                print('Payment Status from View: $status');
              }

              // Don't manually update status - the Midtrans webhook on backend
              // already handles updating status to 'diproses' when payment succeeds.
              if (status == 'settlement' || status == 'capture') {
                AppSnackbar.success(
                    'Pembayaran berhasil! Pesanan akan segera diproses.');
              } else if (status == 'expire') {
                AppSnackbar.error('Pembayaran kadaluarsa. Pesanan dibatalkan.');
              } else if (status == 'deny') {
                AppSnackbar.error(
                    'Pembayaran ditolak. Coba metode pembayaran lain.');
              } else if (status == 'cancel') {
                AppSnackbar.warning('Pembayaran dibatalkan.');
              } else if (status == 'pending') {
                AppSnackbar.info('Silakan selesaikan pembayaran.');
              }
            }
          }
        }

        Get.offAllNamed('/home'); // Navigate back to home
        _switchToTransactionsTab();
      } else {
        AppSnackbar.error(response.body['message'] ?? 'Gagal membuat pesanan');
      }
    } catch (e) {
      // Close loading dialog if open
      if (Get.overlayContext != null) {
        Navigator.of(Get.overlayContext!).pop();
      }

      AppSnackbar.error('Terjadi kesalahan: $e');
    } finally {
      isLoading.value = false;
    }
  }

  void _switchToTransactionsTab() {
    // Switch to Transactions tab (Index 3 for Guest)
    // We need to wait a bit for the controller to be ready if it was re-initialized
    Future.delayed(const Duration(milliseconds: 100), () {
      try {
        final homeController = Get.find<HomeController>();
        // Check if user is guest (role != umkm)
        if (homeController.userRole.value != 'umkm') {
          homeController.selectedPageIndex.value = 3;
        } else {
          // For UMKM, maybe Orders tab? (Index 2)
          homeController.selectedPageIndex.value = 2;
        }
      } catch (e) {
        if (kDebugMode) {
          print('Error switching tab: $e');
        }
      }
    });
  }
}
