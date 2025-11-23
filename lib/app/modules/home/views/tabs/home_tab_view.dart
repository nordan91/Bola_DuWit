import 'package:bola_duwit/app/modules/home/controllers/home_controller.dart';
import 'package:bola_duwit/app/widgets/product_card.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class HomeTabView extends GetView<HomeController> {
  const HomeTabView({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Obx(() {
        if (controller.isProductLoading.value && controller.products.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }
        if (controller.products.isEmpty) {
          return RefreshIndicator(
            onRefresh: controller.fetchProducts,
            child: const Center(child: Text('Tidak ada produk tersedia.')),
          );
        }
        // Bungkus dengan RefreshIndicator
        return RefreshIndicator(
          onRefresh: controller.fetchProducts,
          child: GridView.builder(
            padding: const EdgeInsets.all(16),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
              childAspectRatio: 0.75,
            ),
            itemCount: controller.products.length,
            itemBuilder: (context, index) {
              return ProductCard(product: controller.products[index]);
            },
          ),
        );
      }),
    );
  }
}
