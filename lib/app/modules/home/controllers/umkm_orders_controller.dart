import 'package:bola_duwit/app/modules/home/controllers/home_controller.dart';
import 'package:bola_duwit/app/data/models/transaction_model.dart';
import 'package:bola_duwit/app/data/providers/api_provider.dart';
import 'package:bola_duwit/app/widgets/app_snackbar.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class UmkmOrdersController extends GetxController {
  final ApiProvider apiProvider = Get.find<ApiProvider>();
  final HomeController homeController = Get.find<HomeController>();
  final orders = <TransactionModel>[].obs;
  final isLoading = false.obs;
  final searchQuery = ''.obs;
  final selectedStatus = 'Semua Status'.obs;

  String? get currentUmkmId => homeController.umkmProfile.value?.id;

  List<TransactionModel> get filteredOrders {
    var list = orders.toList();

    // Filter by status
    if (selectedStatus.value != 'Semua Status') {
      list = list
          .where((t) =>
              t.statusTransaksi?.toLowerCase() ==
              selectedStatus.value.toLowerCase())
          .toList();
    }

    // Filter by search query
    if (searchQuery.value.isNotEmpty) {
      final query = searchQuery.value.toLowerCase();
      list = list.where((t) {
        final idMatch = t.id?.toLowerCase().contains(query) ?? false;
        final productMatch = t.details?.any((d) =>
                d.produk?.namaProduk?.toLowerCase().contains(query) ?? false) ??
            false;
        final userMatch = t.user?.nama?.toLowerCase().contains(query) ?? false;
        return idMatch || productMatch || userMatch;
      }).toList();
    }

    return list;
  }

  @override
  void onInit() {
    super.onInit();
    fetchOrders();
  }

  Future<void> fetchOrders() async {
    try {
      isLoading.value = true;
      final response = await apiProvider.getUmkmOrders();

      if (response.isOk && response.body['success']) {
        final List<dynamic>? data = response.body['data'];
        if (data != null) {
          orders.value = data.map((e) => TransactionModel.fromJson(e)).toList();
        } else {
          orders.clear();
        }
      } else {
        AppSnackbar.error(
          response.body['message'] ?? 'Gagal mengambil data pesanan.',
        );
      }
    } catch (e) {
      AppSnackbar.error('Terjadi kesalahan: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> updateStatus(String id, String newStatus) async {
    Get.dialog(
      const Center(child: CircularProgressIndicator()),
      barrierDismissible: false,
    );

    try {
      final response = await apiProvider.updateUmkmTransactionStatus(
          id, newStatus.toLowerCase());

      // Force close the dialog using Navigator to avoid closing Snackbar by mistake
      if (Get.overlayContext != null) {
        Navigator.of(Get.overlayContext!).pop();
      }

      if (response.isOk && response.body['success']) {
        AppSnackbar.success('Status pesanan berhasil diperbarui.');
        fetchOrders();
      } else {
        AppSnackbar.error(
          response.body['message'] ?? 'Tidak dapat memperbarui status.',
        );
      }
    } catch (e) {
      // Force close the dialog on error too
      if (Get.overlayContext != null) {
        Navigator.of(Get.overlayContext!).pop();
      }
      if (kDebugMode) {
        print("Error updating status: $e");
      }
      AppSnackbar.error('Terjadi kesalahan: $e');
    }
  }

  Color getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'menunggu':
        return Colors.orange;
      case 'diproses':
        return Colors.blue;
      case 'dikirim':
        return Colors.purple;
      case 'selesai':
        return Colors.green;
      case 'dibatalkan':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }
}
