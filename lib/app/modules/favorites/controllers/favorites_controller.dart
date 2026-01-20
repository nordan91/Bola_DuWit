import 'package:bola_duwit/app/data/providers/api_provider.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:bola_duwit/app/data/models/product_model.dart';
import 'package:bola_duwit/app/widgets/app_snackbar.dart';

class FavoritesController extends GetxController {
  final box = GetStorage();
  final favorites = <Product>[].obs;
  final isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    // Load from local cache first for instant display
    _loadFromLocalCache();
    // Then sync from backend to get latest data
    syncFromBackend();
  }

  /// Load favorites from local cache for instant display
  void _loadFromLocalCache() {
    final List<dynamic>? storedFavorites = box.read<List<dynamic>>('favorites');
    if (storedFavorites != null) {
      favorites
          .assignAll(storedFavorites.map((e) => Product.fromJson(e)).toList());
    }
  }

  /// Save favorites to local cache
  void _saveToLocalCache() {
    box.write('favorites', favorites.map((e) => e.toJson()).toList());
  }

  /// Sync favorites from backend server
  Future<void> syncFromBackend() async {
    try {
      if (!Get.isRegistered<ApiProvider>()) return;

      isLoading.value = true;
      final api = Get.find<ApiProvider>();
      final response = await api.getUserFavorites();

      if (response.isOk && response.body['success'] == true) {
        final List<dynamic>? data = response.body['data'];
        if (data != null) {
          favorites.assignAll(data.map((e) => Product.fromJson(e)).toList());
          _saveToLocalCache();
          if (kDebugMode) {
            debugPrint(
                '[Favorites] Synced ${favorites.length} favorites from server');
          }
        }
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint('[Favorites] Failed to sync from backend: $e');
      }
      // Keep using local cache if sync fails
    } finally {
      isLoading.value = false;
    }
  }

  /// Check if a product is in favorites
  bool isFavorite(String productId) {
    return favorites.any((p) => p.id == productId);
  }

  /// Add product to favorites
  Future<void> addFavorite(Product product) async {
    if (isFavorite(product.id)) return;

    // Optimistic update: add to local list immediately
    favorites.add(product);
    _saveToLocalCache();
    AppSnackbar.success('Ditambahkan ke favorit');

    // Sync to backend
    await _syncToggleToBackend(product.id);
  }

  /// Remove product from favorites
  Future<void> removeFavorite(Product product) async {
    // Optimistic update: remove from local list immediately
    favorites.removeWhere((p) => p.id == product.id);
    _saveToLocalCache();
    AppSnackbar.success('Dihapus dari favorit');

    // Sync to backend
    await _syncToggleToBackend(product.id);
  }

  /// Toggle favorite status
  Future<void> toggleFavorite(Product product) async {
    if (isFavorite(product.id)) {
      await removeFavorite(product);
    } else {
      await addFavorite(product);
    }
  }

  /// Sync favorite toggle to backend
  Future<void> _syncToggleToBackend(String productId) async {
    try {
      if (!Get.isRegistered<ApiProvider>()) return;
      final api = Get.find<ApiProvider>();
      final response = await api.toggleProductFavorite(productId);
      if (kDebugMode) {
        debugPrint(
            '[Favorites] Synced toggle for $productId: ${response.body}');
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint('[Favorites] Failed to sync toggle: $e');
      }
      // Don't show error to user - the local state is already updated
    }
  }
}
