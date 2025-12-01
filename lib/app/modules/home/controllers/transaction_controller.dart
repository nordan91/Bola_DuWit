import 'package:get/get.dart';
import 'package:bola_duwit/app/data/models/transaction_model.dart';
import 'package:bola_duwit/app/data/providers/api_provider.dart';
import 'package:url_launcher/url_launcher.dart';

class TransactionController extends GetxController {
  final ApiProvider apiProvider = Get.find<ApiProvider>();
  final transactions = <TransactionModel>[].obs;
  final isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    fetchTransactions();
  }

  Future<void> fetchTransactions() async {
    try {
      isLoading.value = true;
      final response = await apiProvider.getUserTransactions();
      print('Transaction Response: ${response.body}'); // Debug log

      if (response.isOk && response.body['success']) {
        final List<dynamic>? data = response.body['data'];
        if (data != null) {
          transactions.value =
              data.map((e) => TransactionModel.fromJson(e)).toList();
        } else {
          transactions.clear();
        }
      } else {
        final message = response.body['message'] ?? 'Gagal mengambil data';
        Get.snackbar(
            'Error ${response.statusCode}', '$message\n${response.body}');
        transactions.clear();
      }
    } catch (e) {
      print('Error fetching transactions: $e');
      Get.snackbar('Error', 'Terjadi kesalahan: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> resumePayment(String snapToken) async {
    final url =
        Uri.parse('https://app.sandbox.midtrans.com/snap/v2/vtweb/$snapToken');
    if (await canLaunchUrl(url)) {
      await launchUrl(url, mode: LaunchMode.externalApplication);
    } else {
      Get.snackbar('Error', 'Tidak dapat membuka halaman pembayaran');
    }
  }
}
