import 'package:bola_duwit/app/data/providers/api_provider.dart';
import 'package:bola_duwit/app/modules/favorites/controllers/favorites_controller.dart';
import 'package:bola_duwit/app/widgets/app_snackbar.dart';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:intl/intl.dart';
import 'package:share_plus/share_plus.dart';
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
      AppSnackbar.error('ID produk tidak valid.');
      Navigator.of(Get.context!).pop();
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

        // Track product view for statistics
        _trackProductView(productId);
      } else {
        AppSnackbar.error(
            response.body['message'] ?? 'Tidak bisa mengambil data produk.');
        Navigator.of(Get.context!).pop();
      }
    } catch (e) {
      AppSnackbar.error('Terjadi kesalahan: $e');
      Navigator.of(Get.context!).pop();
    } finally {
      isLoading.value = false;
    }
  }

  /// Track product view (for UMKM statistics)
  Future<void> _trackProductView(String productId) async {
    try {
      final response = await apiProvider.incrementProductView(productId);
      if (kDebugMode) {
        print('[Analytics] Product view tracked: $productId');
        print('[Analytics] View Response: ${response.body}');
        print('[Analytics] View Status Code: ${response.statusCode}');
      }
    } catch (e) {
      // Silently fail - view tracking should not affect user experience
      if (kDebugMode) {
        print('[Analytics] Failed to track view: $e');
      }
    }
  }

  void checkFavoriteStatus() {
    if (product.value == null) return;
    if (Get.isRegistered<FavoritesController>()) {
      final favController = Get.find<FavoritesController>();
      isFavorite.value = favController.isFavorite(product.value!.id);
    }
  }

  void toggleWishlist() {
    if (product.value == null) return;

    if (Get.isRegistered<FavoritesController>()) {
      final favController = Get.find<FavoritesController>();
      favController.toggleFavorite(product.value!);
      // Update local state to match controller
      isFavorite.value = favController.isFavorite(product.value!.id);
    }
  }

  Future<void> addToCart({bool goToCart = false}) async {
    if (product.value == null) return;

    // Cek apakah user sudah login
    if (!box.hasData('token')) {
      AppSnackbar.info('Silakan login terlebih dahulu untuk berbelanja.');
      Get.toNamed(Routes.login);
      return;
    }

    // Show blocking loading dialog
    Get.dialog(
      const Center(child: CircularProgressIndicator()),
      barrierDismissible: false,
    );

    try {
      final response = await apiProvider.addToCart(product.value!.id, 1);

      // Close loading dialog safely
      if (Get.overlayContext != null) {
        Navigator.of(Get.overlayContext!).pop();
      }

      if (response.isOk && response.body['status'] == 'success') {
        AppSnackbar.success('Produk berhasil ditambahkan ke keranjang');

        // Refresh cart items to update badge
        if (Get.isRegistered<CartController>()) {
          Get.find<CartController>().fetchCartItems();
        }
        if (goToCart) {
          Get.toNamed(Routes.cart);
        }
      } else {
        AppSnackbar.error(
            response.body['message'] ?? 'Gagal menambahkan ke keranjang');
      }
    } catch (e) {
      // Close loading dialog if open
      if (Get.overlayContext != null) {
        Navigator.of(Get.overlayContext!).pop();
      }

      AppSnackbar.error('Terjadi kesalahan: $e');
    }
  }

  void buyNow() {
    addToCart(goToCart: true);
  }

  Future<void> openWhatsApp() async {
    if (product.value == null || product.value!.umkmProfile == null) {
      AppSnackbar.info('Informasi toko tidak tersedia');
      return;
    }

    final store = product.value!.umkmProfile!;
    if (store.kontakWa == null || store.kontakWa!.isEmpty) {
      AppSnackbar.info('Nomor WhatsApp toko tidak tersedia');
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
      AppSnackbar.error('Tidak dapat membuka WhatsApp');
    }
  }

  void shareProduct() {
    if (product.value == null) return;

    final p = product.value!;
    final price = double.tryParse(p.harga) ?? 0.0;
    final currencyFormatter =
        NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);
    final formattedPrice = currencyFormatter.format(price);

    final message = "🔥 Cek produk keren ini: ${p.namaProduk}!\n"
        "Harganya cuma $formattedPrice lho!\n"
        "Buruan beli sebelum kehabisan! 🚀\n\n"
        "Temukan di aplikasi Bola DuWit!";

    SharePlus.instance.share(ShareParams(text: message));
  }
}
