import 'package:bola_duwit/app/widgets/product_card.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:bola_duwit/app/modules/home/controllers/home_controller.dart';

class SearchView extends GetView<HomeController> {
  const SearchView({super.key});

  @override
  Widget build(BuildContext context) {
    final TextEditingController searchController = TextEditingController();
    // Sync text controller with observable if needed, but for now just init
    if (controller.searchText.isNotEmpty) {
      searchController.text = controller.searchText.value;
    }

    return Scaffold(
      appBar: AppBar(
        title: TextField(
          controller: searchController,
          autofocus: true,
          decoration: InputDecoration(
            hintText: 'Cari produk...',
            border: InputBorder.none,
            suffixIcon: IconButton(
              icon: const Icon(Icons.clear),
              onPressed: () {
                searchController.clear();
                controller.searchProducts('');
              },
            ),
          ),
          onChanged: (value) {
            controller.searchProducts(value);
          },
          onSubmitted: (value) {
            controller.addToHistory(value);
          },
        ),
      ),
      body: Obx(() {
        // 1. Show History if search text is empty
        if (controller.searchText.value.isEmpty) {
          if (controller.searchHistory.isEmpty) {
            return const Center(
              child: Text('Belum ada riwayat pencarian.',
                  style: TextStyle(color: Colors.grey)),
            );
          }
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Terakhir Dicari',
                      style:
                          TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    TextButton(
                      onPressed: controller.clearHistory,
                      child: const Text('Hapus Semua',
                          style: TextStyle(color: Colors.red)),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListView.builder(
                  itemCount: controller.searchHistory.length,
                  itemBuilder: (context, index) {
                    final historyItem = controller.searchHistory[index];
                    return ListTile(
                      leading: const Icon(Icons.history, color: Colors.grey),
                      title: Text(historyItem),
                      trailing: IconButton(
                        icon: const Icon(Icons.close,
                            size: 18, color: Colors.grey),
                        onPressed: () =>
                            controller.removeFromHistory(historyItem),
                      ),
                      onTap: () {
                        searchController.text = historyItem;
                        controller.searchProducts(historyItem);
                        controller.addToHistory(historyItem); // Move to top
                      },
                    );
                  },
                ),
              ),
            ],
          );
        }

        // 2. Show Loading
        if (controller.isProductLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }

        // 3. Show Empty State
        if (controller.searchedProducts.isEmpty) {
          return const Center(
            child: Text('Tidak ada produk yang cocok dengan pencarian Anda.'),
          );
        }

        // 4. Show Search Results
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
