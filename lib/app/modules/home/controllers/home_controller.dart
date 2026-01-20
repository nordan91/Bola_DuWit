import 'package:bola_duwit/app/data/models/product_model.dart';
import 'package:bola_duwit/app/data/models/umkm_profile_model.dart';
import 'package:bola_duwit/app/data/providers/api_provider.dart';
import 'package:bola_duwit/app/modules/home/views/tabs/home_tab_view.dart';
import 'package:bola_duwit/app/modules/home/views/tabs/map_tab_view.dart';
import 'package:bola_duwit/app/modules/home/views/tabs/profile_tab_view.dart';
import 'package:bola_duwit/app/modules/home/views/tabs/transactions_tab_view.dart';
import 'package:bola_duwit/app/modules/home/views/tabs/umkm/umkm_dashboard_tab_view.dart';
import 'package:bola_duwit/app/modules/home/views/tabs/umkm/umkm_products_tab_view.dart';
import 'package:bola_duwit/app/modules/home/views/tabs/umkm/umkm_orders_view.dart';
import 'package:bola_duwit/app/modules/home/views/tabs/umkm/umkm_profile_tab_view.dart';
import 'package:bola_duwit/app/modules/favorites/views/favorites_view.dart';
import 'package:bola_duwit/app/widgets/app_snackbar.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import '../../../routes/app_pages.dart';

class HomeController extends GetxController {
  final ApiProvider apiProvider = Get.find<ApiProvider>();
  final box = GetStorage();

  // --- COMMON STATE ---
  final selectedPageIndex = 0.obs;
  final RxString userName = 'Guest'.obs;
  final RxString userEmail = 'No email'.obs;
  final RxString userRole = 'guest'.obs;
  final RxString userStatus = 'pending'.obs;

  // --- GUEST STATE ---
  final isProductLoading = true.obs;
  final products = <Product>[].obs;
  final searchedProducts = <Product>[].obs;

  // --- UMKM STATE ---
  final isUmkmProfileLoading = true.obs;
  final umkmProfile = Rx<UmkmProfile?>(null);
  final isUmkmProductsLoading = true.obs;
  final umkmProducts = <Product>[].obs;

  // --- UI DATA ---
  late List<Widget> pages;
  late List<BottomNavigationBarItem> navbarItems;

  // --- SEARCH HISTORY ---
  final searchHistory = <String>[].obs;
  final searchText = ''.obs;

  @override
  void onInit() {
    super.onInit();
    loadUserData();
    loadSearchHistory();
    _setupUIBasedOnRole();

    // Check agreement after a short delay to ensure UI is ready
    Future.delayed(const Duration(milliseconds: 500), () {
      _checkAgreement();
    });
  }

  void _checkAgreement() {
    final email = userEmail.value;
    if (email == 'No email') return;

    final hasAccepted = box.read('agreement_accepted_$email') ?? false;
    if (!hasAccepted) {
      showAgreementDialog(false); // false = not read only (must accept)
    }
  }

  void showAgreementDialog(bool isReadOnly) {
    String title = '';
    String content = '';

    if (userRole.value == 'umkm') {
      title = 'Syarat & Ketentuan Mitra UMKM';
      content = '''
Selamat bergabung di Bola DuWit!

Sebagai Mitra UMKM, Anda setuju untuk:
1. Menjual produk yang halal, legal, dan sesuai deskripsi.
2. Menjaga kualitas pelayanan kepada pelanggan.
3. Memproses pesanan dengan segera.
4. Tidak melakukan transaksi fiktif atau penipuan.
5. Mematuhi standar komunitas Bola DuWit.
''';
    } else {
      title = 'Syarat & Ketentuan Pengguna';
      content = '''
Selamat datang di Bola DuWit!

Sebagai Pengguna, Anda setuju untuk:
1. Bertransaksi dengan jujur dan sopan.
2. Menghormati hak-hak penjual UMKM.
3. Tidak menyalahgunakan platform untuk kegiatan ilegal.
4. Memberikan ulasan yang objektif dan tidak mengandung SARA.
5. Menjaga kerahasiaan akun Anda.
''';
    }

    Get.dialog(
      PopScope(
        canPop: isReadOnly,
        child: AlertDialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Padding(
            padding: const EdgeInsets.only(top: 8.0),
            child: Text(
              title,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
              textAlign: TextAlign.center,
            ),
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Divider(),
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8.0),
                  child: Text(
                    content,
                    textAlign: TextAlign.justify,
                    style: const TextStyle(fontSize: 14, height: 1.5),
                  ),
                ),
                if (!isReadOnly)
                  const Padding(
                    padding: EdgeInsets.only(top: 16.0),
                    child: Text(
                      'Dengan melanjutkan, Anda menyetujui semua poin di atas.',
                      style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey,
                          fontStyle: FontStyle.italic),
                      textAlign: TextAlign.center,
                    ),
                  ),
              ],
            ),
          ),
          actionsPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          actions: isReadOnly
              ? [
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () => Navigator.pop(Get.context!),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.grey[200],
                        foregroundColor: Colors.black,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8)),
                      ),
                      child: const Text('Tutup'),
                    ),
                  ),
                ]
              : [
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () {
                        box.write(
                            'agreement_accepted_${userEmail.value}', true);
                        Navigator.pop(Get.context!);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF4CAF50),
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8)),
                      ),
                      child: const Text('Saya Setuju'),
                    ),
                  ),
                ],
        ),
      ),
      barrierDismissible: isReadOnly,
    );
  }

  void loadSearchHistory() {
    final history = box.read('search_history');
    if (history != null && history is List) {
      searchHistory.assignAll(history.cast<String>());
    }
  }

  void addToHistory(String query) {
    if (query.trim().isEmpty) return;
    if (searchHistory.contains(query)) {
      searchHistory.remove(query);
    }
    searchHistory.insert(0, query);
    if (searchHistory.length > 10) {
      searchHistory.removeLast();
    }
    box.write('search_history', searchHistory.toList());
  }

  void removeFromHistory(String query) {
    searchHistory.remove(query);
    box.write('search_history', searchHistory.toList());
  }

  void clearHistory() {
    searchHistory.clear();
    box.remove('search_history');
  }

  void loadUserData() {
    final user = box.read('user');
    if (user != null && user is Map<String, dynamic>) {
      userName.value = user['nama'] ?? 'Guest';
      userEmail.value = user['email'] ?? 'No email';
      userRole.value = user['role'] ?? 'guest';
      userStatus.value = user['status'] ?? 'pending';
    }
  }

  void _setupUIBasedOnRole() {
    if (userRole.value == 'umkm') {
      pages = [
        const UmkmDashboardTabView(),
        const UmkmProductsTabView(),
        const UmkmOrdersView(),
        const UmkmProfileTabView(),
      ];
      navbarItems = const [
        BottomNavigationBarItem(
            icon: Icon(Icons.dashboard_outlined), label: 'Dashboard'),
        BottomNavigationBarItem(
            icon: Icon(Icons.inventory_2_outlined), label: 'Produk'),
        BottomNavigationBarItem(
            icon: Icon(Icons.receipt_long_outlined), label: 'Pesanan'),
        BottomNavigationBarItem(
            icon: Icon(Icons.account_circle_outlined), label: 'Profil'),
      ];
      fetchUmkmProfile();
      fetchUmkmProducts();
    } else {
      // Guest
      pages = [
        const HomeTabView(),
        const MapTabView(),
        const FavoritesView(),
        const TransactionsTabView(),
        const ProfileTabView(),
      ];
      navbarItems = const [
        BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined), label: 'Beranda'),
        BottomNavigationBarItem(icon: Icon(Icons.map_outlined), label: 'Peta'),
        BottomNavigationBarItem(
            icon: Icon(Icons.favorite_border), label: 'Favorit'),
        BottomNavigationBarItem(
            icon: Icon(Icons.receipt_long_outlined), label: 'Pesanan Saya'),
        BottomNavigationBarItem(
            icon: Icon(Icons.person_outline), label: 'Profil'),
      ];
      fetchProducts();
      fetchUmkmProfile();
    }
  }

  Future<void> fetchUmkmProfile() async {
    try {
      isUmkmProfileLoading.value = true;
      final response = await apiProvider.getUmkmProfile();
      if (response.isOk && response.body['success']) {
        if (response.body['data'] != null) {
          umkmProfile.value = UmkmProfile.fromJson(response.body['data']);
        } else {
          umkmProfile.value = null;
        }
      }
    } finally {
      isUmkmProfileLoading.value = false;
    }
  }

  Future<void> fetchProducts() async {
    try {
      final cachedData = box.read('cached_products');
      if (cachedData != null && cachedData is List) {
        products.assignAll(
            cachedData.map((data) => Product.fromJson(data)).toList());
        isProductLoading.value = false;
      } else {
        isProductLoading.value = true;
      }

      final response = await apiProvider.getGuestProducts();
      if (response.isOk && response.body['success']) {
        final List<dynamic> productData = response.body['data'];
        products.assignAll(
            productData.map((data) => Product.fromJson(data)).toList());
        box.write('cached_products', productData);
      } else {
        if (products.isEmpty) {
          AppSnackbar.error(
            response.body['message'] ?? 'Tidak bisa mengambil data produk.',
          );
        }
      }
    } catch (e) {
      if (products.isEmpty) {
        AppSnackbar.error('Gagal terhubung ke server: $e');
      }
    } finally {
      isProductLoading.value = false;
    }
  }

  Future<void> fetchUmkmProducts() async {
    try {
      isUmkmProductsLoading.value = true;
      final response = await apiProvider.getUmkmProducts();
      if (response.isOk && response.body['success']) {
        final List<dynamic> productData = response.body['data'];
        umkmProducts
            .assignAll(productData.map((data) => Product.fromJson(data)));
      }
    } finally {
      isUmkmProductsLoading.value = false;
    }
  }

  Future<void> toggleStoreStatus() async {
    if (umkmProfile.value == null) return;

    final response = await apiProvider.toggleStoreStatus();
    if (response.isOk && response.body['success']) {
      umkmProfile.value = UmkmProfile.fromJson(response.body['data']);
      AppSnackbar.success('Status toko berhasil diubah!');
    } else {
      AppSnackbar.error('Tidak dapat mengubah status toko.');
    }
  }

  void logout() {
    box.remove('token');
    box.remove('user');
    Get.offAllNamed(Routes.login);
  }

  void searchProducts(String query) {
    searchText.value = query;
    if (query.isEmpty) {
      searchedProducts.assignAll(products);
    } else {
      searchedProducts.assignAll(products.where((product) =>
          product.namaProduk.toLowerCase().contains(query.toLowerCase())));
    }
  }

  /// Refresh all UMKM data including user profile, UMKM profile, and products
  Future<void> refreshAllUmkmData() async {
    try {
      // Refresh user profile from server to get latest status
      final userResponse = await apiProvider.getUserProfile();
      if (userResponse.isOk && userResponse.body['success']) {
        final userData = userResponse.body['data'];
        if (userData != null) {
          // Update local storage with latest user data
          box.write('user', userData);
          // Update reactive variables
          userName.value = userData['nama'] ?? 'Guest';
          userEmail.value = userData['email'] ?? 'No email';
          userRole.value = userData['role'] ?? 'guest';
          userStatus.value = userData['status'] ?? 'pending';
        }
      }

      // Refresh UMKM profile and products in parallel
      await Future.wait([
        fetchUmkmProfile(),
        fetchUmkmProducts(),
      ]);
    } catch (e) {
      if (kDebugMode) {
        print('Error refreshing UMKM data: $e');
      }
    }
  }
}
