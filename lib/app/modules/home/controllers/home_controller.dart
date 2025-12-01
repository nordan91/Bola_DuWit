import 'package:bola_duwit/app/data/models/product_model.dart';
import 'package:bola_duwit/app/data/models/umkm_profile_model.dart';
import 'package:bola_duwit/app/data/providers/api_provider.dart';
import 'package:bola_duwit/app/modules/home/views/tabs/home_tab_view.dart';
import 'package:bola_duwit/app/modules/home/views/tabs/profile_tab_view.dart';
import 'package:bola_duwit/app/modules/home/views/tabs/transactions_tab_view.dart';
import 'package:bola_duwit/app/modules/home/views/tabs/umkm/umkm_dashboard_tab_view.dart';
import 'package:bola_duwit/app/modules/home/views/tabs/umkm/umkm_products_tab_view.dart';
import 'package:bola_duwit/app/modules/home/views/tabs/umkm/umkm_profile_tab_view.dart';
import 'package:bola_duwit/app/modules/favorites/views/favorites_view.dart';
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

  @override
  void onInit() {
    super.onInit();
    loadUserData();
    _setupUIBasedOnRole();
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
        const UmkmProfileTabView(),
      ];
      navbarItems = const [
        BottomNavigationBarItem(
            icon: Icon(Icons.storefront_outlined), label: 'Toko Saya'),
        BottomNavigationBarItem(
            icon: Icon(Icons.inventory_2_outlined), label: 'Produk'),
        BottomNavigationBarItem(
            icon: Icon(Icons.account_circle_outlined), label: 'Profil'),
      ];
      fetchUmkmProfile();
      fetchUmkmProducts();
    } else {
      // Guest
      pages = [
        const HomeTabView(),
        const FavoritesView(),
        const TransactionsTabView(),
        const ProfileTabView(),
      ];
      navbarItems = const [
        BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined), label: 'Beranda'),
        BottomNavigationBarItem(
            icon: Icon(Icons.favorite_border), label: 'Favorit'),
        BottomNavigationBarItem(
            icon: Icon(Icons.receipt_long_outlined), label: 'Transaksi'),
        BottomNavigationBarItem(
            icon: Icon(Icons.person_outline), label: 'Profil'),
      ];
      fetchProducts();
      fetchUmkmProfile(); // Cek apakah user punya toko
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
      isProductLoading.value = true;
      final response = await apiProvider.getGuestProducts();
      if (response.isOk && response.body['success']) {
        final List<dynamic> productData = response.body['data'];
        products.assignAll(
            productData.map((data) => Product.fromJson(data)).toList());
      } else {
        Get.snackbar('Gagal Memuat',
            response.body['message'] ?? 'Tidak bisa mengambil data produk.');
      }
    } catch (e) {
      Get.snackbar('Error', 'Gagal terhubung ke server: $e');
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
      Get.snackbar("Sukses", "Status toko berhasil diubah!");
    } else {
      Get.snackbar("Gagal", "Tidak dapat mengubah status toko.");
    }
  }

  void logout() {
    box.remove('token');
    box.remove('user');
    Get.offAllNamed(Routes.login);
  }

  void searchProducts(String query) {
    if (query.isEmpty) {
      searchedProducts.assignAll(products);
    } else {
      searchedProducts.assignAll(products.where((product) =>
          product.namaProduk.toLowerCase().contains(query.toLowerCase())));
    }
  }
}
