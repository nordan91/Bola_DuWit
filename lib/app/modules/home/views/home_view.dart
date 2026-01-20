import 'package:bola_duwit/app/modules/cart/controllers/cart_controller.dart';
import 'package:bola_duwit/app/routes/app_pages.dart';
import 'package:bola_duwit/app/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:bola_duwit/app/modules/home/controllers/home_controller.dart';

class HomeView extends GetView<HomeController> {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(
      () {
        // Tentukan AppBar berdasarkan role
        AppBar? appBar;
        if (controller.userRole.value == 'umkm') {
          // Jangan tampilkan AppBar untuk UMKM users
          appBar = null;
        } else {
          // Guest
          // Hanya tampilkan AppBar di tab Beranda (index 0)
          if (controller.selectedPageIndex.value == 0) {
            appBar = _buildGuestAppBar();
          }
        }

        return Scaffold(
          appBar: appBar,
          body: IndexedStack(
            index: controller.selectedPageIndex.value,
            children: controller.pages,
          ),
          floatingActionButton: controller.selectedPageIndex.value == 0 &&
                  controller.userRole.value != 'umkm'
              ? FloatingActionButton(
                  heroTag: 'chatbot_fab',
                  onPressed: () => Get.toNamed('/chatbot'),
                  backgroundColor: AppTheme.primaryColor,
                  shape: const CircleBorder(),
                  child: const Icon(Icons.smart_toy_outlined,
                      color: Colors.white, size: 28),
                )
              : null,
          bottomNavigationBar: BottomNavigationBar(
            currentIndex: controller.selectedPageIndex.value,
            onTap: (index) {
              controller.selectedPageIndex.value = index;
            },
            items: controller.navbarItems,
            type: BottomNavigationBarType.fixed,
            selectedItemColor: AppTheme.primaryColor,
            selectedFontSize: 12,
            unselectedFontSize: 12,
            iconSize: 24,
            elevation: 10,
          ),
        );
      },
    );
  }

  AppBar _buildGuestAppBar() {
    return AppBar(
      backgroundColor: AppTheme.primaryColor,
      elevation: 0,
      titleSpacing: 0,
      title: Padding(
        padding: const EdgeInsets.only(left: 16.0),
        child: GestureDetector(
          onTap: () {
            Get.toNamed('/search');
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(25),
              border: Border.all(color: Colors.transparent),
            ),
            child: Row(
              children: [
                Icon(Icons.search, color: Colors.grey[600], size: 20),
                const SizedBox(width: 8),
                Text(
                  'Cari produk di Bola DuWit...',
                  style: TextStyle(color: Colors.grey[600], fontSize: 14),
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        Obx(() {
          final cartController = Get.find<CartController>();
          return Stack(
            children: [
              IconButton(
                onPressed: () => Get.toNamed(Routes.cart),
                icon: const Icon(Icons.shopping_cart_outlined,
                    color: Colors.white),
              ),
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
        const SizedBox(width: 8),
      ],
    );
  }
}
