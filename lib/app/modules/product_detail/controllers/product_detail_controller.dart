import 'package:bola_duwit/app/data/providers/api_provider.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../routes/app_pages.dart';
import '../../../data/models/product_model.dart';
import '../../cart/controllers/cart_controller.dart';

class ProductDetailController extends GetxController {
  final ApiProvider apiProvider = Get.find<ApiProvider>();
  final box = GetStorage();

  final product = Rx<Product?>(null);
  final isLoading = true.obs;
  final isFavorite = false.obs;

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
        checkFavoriteStatus();
      } else {
        Get.back();
        Get.snackbar('Gagal Memuat',
            response.body['message'] ?? 'Tidak bisa mengambil data produk.');
      }
    } catch (e) {
      Get.back();
      Get.snackbar('Error', 'Terjadi kesalahan: $e');
    } finally {
      isLoading.value = false;
    }
  }

  void checkFavoriteStatus() {
    if (product.value == null) return;
    final List<dynamic>? favorites = box.read<List<dynamic>>('favorites');
    if (favorites != null) {
      isFavorite.value =
          favorites.any((item) => item['id'] == product.value!.id);
    }
  }

  void toggleWishlist() {
    if (product.value == null) return;

    List<dynamic> favorites = box.read<List<dynamic>>('favorites') ?? [];

    if (isFavorite.value) {
      favorites.removeWhere((item) => item['id'] == product.value!.id);
      isFavorite.value = false;
      Get.snackbar('Sukses', 'Produk dihapus dari wishlist');
    } else {
      favorites.add(product.value!.toJson());
      isFavorite.value = true;
      Get.snackbar('Sukses', 'Produk ditambahkan ke wishlist');
    }

    box.write('favorites', favorites);
  }

  Future<void> addToCart() async {
    if (product.value == null) return;

    // Cek apakah user sudah login
    if (!box.hasData('token')) {
      Get.snackbar('Info', 'Silakan login terlebih dahulu untuk berbelanja.');
      Get.toNamed(Routes.login);
      return;
    }

    try {
      final response = await apiProvider.addToCart(product.value!.id, 1);
      if (response.isOk && response.body['status'] == 'success') {
        Get.snackbar('Sukses', 'Produk berhasil ditambahkan ke keranjang');
        // Refresh cart items to update badge
        if (Get.isRegistered<CartController>()) {
          Get.find<CartController>().fetchCartItems();
        }
      } else {
        Get.snackbar('Gagal',
            response.body['message'] ?? 'Gagal menambahkan ke keranjang');
      }
    } catch (e) {
      Get.snackbar('Error', 'Terjadi kesalahan: $e');
    }
  }

  Future<void> openWhatsApp() async {
    if (product.value == null || product.value!.umkmProfile == null) {
      Get.snackbar('Info', 'Informasi toko tidak tersedia');
      return;
    }

    final store = product.value!.umkmProfile!;
    if (store.kontakWa == null || store.kontakWa!.isEmpty) {
      Get.snackbar('Info', 'Nomor WhatsApp toko tidak tersedia');
      return;
    }

    // Format phone number (remove leading 0 or +, ensure 62 prefix)
    String phone = store.kontakWa!.replaceAll(RegExp(r'\D'), '');
    if (phone.startsWith('0')) {
      phone = '62${phone.substring(1)}';
    } else if (!phone.startsWith('62')) {
      phone = '62$phone';
    }

    final message = Uri.encodeComponent(
        'Halo ${store.namaToko}, saya tertarik dengan produk ${product.value!.namaProduk} di Bola DuWit.');
    final url = Uri.parse('https://wa.me/$phone?text=$message');

    if (await canLaunchUrl(url)) {
      await launchUrl(url, mode: LaunchMode.externalApplication);
    } else {
      Get.snackbar('Error', 'Tidak dapat membuka WhatsApp');
    }
  }
}
