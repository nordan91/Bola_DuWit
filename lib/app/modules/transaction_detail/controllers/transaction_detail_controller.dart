import 'package:bola_duwit/app/data/models/transaction_model.dart';
import 'package:bola_duwit/app/data/providers/api_provider.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';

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
        Get.snackbar('Error', 'Gagal memuat detail transaksi');
      }
    } catch (e) {
      Get.snackbar('Error', 'Terjadi kesalahan: $e');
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
      print('Error fetching WA links: $e');
    }
  }

  Future<void> resumePayment() async {
    if (transaction.value?.snapToken == null) return;
    final url = Uri.parse(
        'https://app.sandbox.midtrans.com/snap/v2/vtweb/${transaction.value!.snapToken}');
    if (await canLaunchUrl(url)) {
      await launchUrl(url, mode: LaunchMode.externalApplication);
    } else {
      Get.snackbar('Error', 'Tidak dapat membuka halaman pembayaran');
    }
  }

  Future<void> contactSeller(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else {
      Get.snackbar('Error', 'Tidak dapat membuka WhatsApp');
    }
  }
}
