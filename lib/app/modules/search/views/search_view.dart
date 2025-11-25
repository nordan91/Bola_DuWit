import 'package:bola_duwit/app/widgets/product_card.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:bola_duwit/app/modules/home/controllers/home_controller.dart';

class SearchView extends GetView<HomeController> {
  const SearchView({super.key});

  @override
  Widget build(BuildContext context) {
    final TextEditingController searchController = TextEditingController();

    return Scaffold(
      appBar: AppBar(
        title: TextField(
          controller: searchController,
          autofocus: true,
          decoration: InputDecoration(
            hintText: 'Cari produk...',
            border: InputBorder.none,
          ),
          onChanged: (value) {
            controller.searchProducts(value);
          },
        ),
      ),
      body: Obx(() {
        if (controller.isProductLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }

        if (controller.searchedProducts.isEmpty) {
          return const Center(
            child: Text('Tidak ada produk yang cocok dengan pencarian Anda.'),
          );
        }

        return GridView.builder(
          padding: const EdgeInsets.all(16),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
            childAspectRatio: 0.75,
          ),
          itemCount: controller.searchedProducts.length,
          itemBuilder: (context, index) {
            return ProductCard(product: controller.searchedProducts[index]);
          },
        );
      }),
    );
  }
}
