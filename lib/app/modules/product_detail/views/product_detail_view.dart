import 'package:bola_duwit/app/routes/app_pages.dart';
import 'package:bola_duwit/app/theme/app_theme.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../controllers/product_detail_controller.dart';
import '../../cart/controllers/cart_controller.dart';

class ProductDetailView extends GetView<ProductDetailController> {
  const ProductDetailView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }
        if (controller.product.value == null) {
          return const Center(child: Text("Gagal memuat produk."));
        }
        return CustomScrollView(
          slivers: [
            _buildSliverAppBar(),
            SliverPadding(
              padding: const EdgeInsets.all(16.0),
              sliver: _buildProductInfoSlivers(),
            ),
          ],
        );
      }),
      bottomNavigationBar: _buildBottomAppBar(),
    );
  }

  Widget _buildSliverAppBar() {
    final product = controller.product.value!;
    return SliverAppBar(
      expandedHeight: Get.width,
      pinned: true,
      stretch: true,
      backgroundColor: AppTheme.backgroundColor,
      elevation: 1,
      leading: IconButton(
        icon: const _AppBarIcon(icon: Icons.arrow_back),
        onPressed: () => Get.back(),
      ),
      actions: [
        IconButton(
            onPressed: () {},
            icon: const _AppBarIcon(icon: Icons.share_outlined)),
        Obx(() {
          final cartController = Get.find<CartController>();
          return Stack(
            children: [
              IconButton(
                  onPressed: () => Get.toNamed(Routes.cart),
                  icon: const _AppBarIcon(icon: Icons.shopping_cart_outlined)),
              if (cartController.cartItems.isNotEmpty)
                Positioned(
                  right: 8,
                  top: 8,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: const BoxDecoration(
                      color: Colors.red,
                      shape: BoxShape.circle,
                    ),
                    constraints: const BoxConstraints(
                      minWidth: 16,
                      minHeight: 16,
                    ),
                    child: Text(
                      '${cartController.cartItems.length}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
            ],
          );
        }),
        IconButton(
            onPressed: () {}, icon: const _AppBarIcon(icon: Icons.more_vert)),
      ],
      flexibleSpace: FlexibleSpaceBar(
        background: product.urlFoto != null
            ? Builder(
                builder: (context) {
                  debugPrint(
                      'Loading product detail image: ${product.urlFoto}');
                  return Image.network(
                    product.urlFoto!,
                    fit: BoxFit.cover,
                    headers: const {
                      'Accept': '*/*',
                    },
                    loadingBuilder: (context, child, loadingProgress) {
                      if (loadingProgress == null) return child;
                      return Container(
                        color: Colors.grey[100],
                        child: const Center(
                          child: SizedBox(
                            width: 40,
                            height: 40,
                            child: CircularProgressIndicator(),
                          ),
                        ),
                      );
                    },
                    errorBuilder: (context, error, stackTrace) {
                      debugPrint(
                          'Product detail image load error for ${product.urlFoto}: $error');
                      return Container(
                        color: Colors.grey[200],
                        child: const Center(
                          child: Icon(Icons.image_not_supported,
                              size: 80, color: Colors.grey),
                        ),
                      );
                    },
                  );
                },
              )
            : Container(
                color: Colors.grey[200],
                child: const Center(
                  child: Icon(Icons.image_not_supported,
                      size: 80, color: Colors.grey),
                ),
              ),
      ),
    );
  }

  Widget _buildProductInfoSlivers() {
    final product = controller.product.value!;
    final store = product.umkmProfile;
    final price = double.tryParse(product.harga) ?? 0.0;
    final currencyFormatter =
        NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);

    return SliverList(
      delegate: SliverChildListDelegate([
        Text(currencyFormatter.format(price), style: AppTheme.heading1),
        const SizedBox(height: 8),
        Text(product.namaProduk,
            style: AppTheme.heading1.copyWith(fontSize: 20)),
        const SizedBox(height: 16),
        Row(
          children: [
            Text("Stok: ${product.stok}", style: AppTheme.bodyText),
            const Spacer(),
            Obx(() => IconButton(
                  icon: Icon(
                    controller.isFavorite.value
                        ? Icons.favorite
                        : Icons.favorite_border,
                    color: controller.isFavorite.value
                        ? Colors.red
                        : AppTheme.primaryColor,
                  ),
                  onPressed: () => controller.toggleWishlist(),
                )),
            const SizedBox(width: 8),
            Text("Wishlist", style: AppTheme.bodyText)
          ],
        ),
        if (store != null) ...[
          const SizedBox(height: 16),
          const Divider(),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const CircleAvatar(
              backgroundColor: AppTheme.accentColor,
              child: Icon(Icons.store, color: Colors.white),
            ),
            title: Text(store.namaToko,
                style: const TextStyle(fontWeight: FontWeight.bold)),
            subtitle: Text(store.alamat),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              if (kDebugMode) {
                print("== Navigasi ke Store Detail ==");
                print("Mengirim argumen tipe: ${store.runtimeType}");
                print("ID Toko: ${store.id}");
              }
              Get.toNamed(Routes.storeDetail, arguments: store);
            },
          ),
        ],
        const Divider(),
        const SizedBox(height: 16),
        const Text('Deskripsi Produk',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
        const SizedBox(height: 8),
        Text(
          product.deskripsi ?? 'Tidak ada deskripsi untuk produk ini.',
          style: AppTheme.bodyText.copyWith(height: 1.5, color: Colors.black54),
        ),
      ]),
    );
  }

  Widget _buildBottomAppBar() {
    return BottomAppBar(
      elevation: 10,
      child: SizedBox(
        height: 60,
        child: Row(
          children: [
            _buildBottomBarButton(
                flex: 2,
                icon: Icons.chat_bubble_outline,
                text: "Chat",
                onTap: () => controller.openWhatsApp()),
            const VerticalDivider(width: 1),
            _buildBottomBarButton(
                flex: 3,
                icon: Icons.add_shopping_cart,
                text: "Tambah Keranjang",
                onTap: () => controller.addToCart()),
            Expanded(
              flex: 4,
              child: Padding(
                padding: const EdgeInsets.all(6.0),
                child: ElevatedButton(
                  onPressed: () {},
                  style: ElevatedButton.styleFrom(
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8)),
                    padding: EdgeInsets.zero,
                  ),
                  child: const Text('Beli Sekarang'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomBarButton(
      {required int flex,
      required IconData icon,
      required String text,
      VoidCallback? onTap}) {
    return Expanded(
      flex: flex,
      child: InkWell(
        onTap: onTap ?? () {},
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: AppTheme.accentColor, size: 22),
            const SizedBox(height: 2),
            Text(
              text,
              style: const TextStyle(color: AppTheme.accentColor, fontSize: 12),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}

class _AppBarIcon extends StatelessWidget {
  final IconData icon;
  const _AppBarIcon({required this.icon});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.3),
            blurRadius: 5,
            spreadRadius: 1,
          ),
        ],
      ),
      child: Icon(icon, color: Colors.white),
    );
  }
}
