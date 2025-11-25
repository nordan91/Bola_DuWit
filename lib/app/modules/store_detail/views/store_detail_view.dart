import 'package:bola_duwit/app/theme/app_theme.dart';
import 'package:bola_duwit/app/widgets/product_card.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/store_detail_controller.dart';

class StoreDetailView extends GetView<StoreDetailController> {
  const StoreDetailView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Obx(
        () {
          if (controller.umkmProfile.value == null) {
            return const Center(child: CircularProgressIndicator());
          }
          return CustomScrollView(
            slivers: [
              _buildSliverAppBar(),
              if (controller.isLoading.value)
                const SliverFillRemaining(
                  child: Center(child: CircularProgressIndicator()),
                )
              else if (controller.filteredProducts.isEmpty)
                const SliverFillRemaining(
                  child: Center(
                    child: Text("Produk tidak ditemukan atau tidak tersedia."),
                  ),
                )
              else
                _buildProductGridSliver(),
            ],
          );
        },
      ),
    );
  }

  Widget _buildSliverAppBar() {
    final store = controller.umkmProfile.value!;
    return SliverAppBar(
      expandedHeight: 150.0,
      pinned: true,
      floating: true,
      elevation: 1,
      backgroundColor: AppTheme.primaryColor, // Seluruh AppBar berwarna merah
      iconTheme: const IconThemeData(color: Colors.white),
      title: TextField(
        controller: controller.searchController,
        decoration: InputDecoration(
          hintText: 'Cari di toko ${store.namaToko}...',
          prefixIcon:
              const Icon(Icons.search, size: 20, color: AppTheme.primaryColor),
          isDense: true,
          contentPadding: const EdgeInsets.symmetric(vertical: 12.0),
          fillColor: Colors.white,
          filled: true,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: BorderSide.none,
          ),
        ),
      ),
      actions: [
        IconButton(
            onPressed: () {},
            icon: const Icon(Icons.share_outlined, color: Colors.white)),
      ],
      flexibleSpace: FlexibleSpaceBar(
        background: Padding(
          padding: EdgeInsets.only(
            top: Get.mediaQuery.padding.top + kToolbarHeight,
            left: 16,
            right: 16,
            bottom: 16,
          ),
          child: Row(
            children: [
              const CircleAvatar(
                radius: 30,
                backgroundColor: AppTheme.accentColor,
                child: Icon(Icons.store, color: Colors.white, size: 30),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Mengubah warna teks menjadi putih agar kontras
                    Text(store.namaToko,
                        style: AppTheme.heading1
                            .copyWith(fontSize: 18, color: Colors.white)),
                    Text(store.alamat,
                        style:
                            AppTheme.bodyText.copyWith(color: Colors.white70)),
                  ],
                ),
              )
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProductGridSliver() {
    return SliverPadding(
      padding: const EdgeInsets.all(16.0),
      sliver: SliverGrid(
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
          childAspectRatio: 0.75,
        ),
        delegate: SliverChildBuilderDelegate(
          (context, index) {
            return ProductCard(product: controller.filteredProducts[index]);
          },
          childCount: controller.filteredProducts.length,
        ),
      ),
    );
  }
}
