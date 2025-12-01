import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:bola_duwit/app/data/models/product_model.dart';

class FavoritesController extends GetxController {
  final box = GetStorage();
  final favorites = <Product>[].obs;

  @override
  void onInit() {
    super.onInit();
    loadFavorites();
    // Listen for changes in storage to update the list in real-time
    box.listenKey('favorites', (value) {
      loadFavorites();
    });
  }

  void loadFavorites() {
    final List<dynamic>? storedFavorites = box.read<List<dynamic>>('favorites');
    if (storedFavorites != null) {
      favorites
          .assignAll(storedFavorites.map((e) => Product.fromJson(e)).toList());
    } else {
      favorites.clear();
    }
  }

  void removeFavorite(Product product) {
    favorites.removeWhere((p) => p.id == product.id);
    box.write('favorites', favorites.map((e) => e.toJson()).toList());
    Get.snackbar('Sukses', 'Produk dihapus dari favorit');
  }
}
