import 'package:bola_duwit/app/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/home_controller.dart';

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
          body: Padding(
            padding:
                EdgeInsets.only(bottom: MediaQuery.of(context).padding.bottom),
            child: IndexedStack(
              index: controller.selectedPageIndex.value,
              children: controller.pages,
            ),
          ),
          bottomNavigationBar: BottomNavigationBar(
            currentIndex: controller.selectedPageIndex.value,
            onTap: (index) {
              controller.selectedPageIndex.value = index;
            },
            items: controller.navbarItems,
            type: BottomNavigationBarType.fixed,
            selectedItemColor: AppTheme.primaryColor,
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
        IconButton(
          onPressed: () {},
          icon: const Icon(Icons.notifications_none_outlined,
              color: Colors.white),
        ),
        IconButton(
          onPressed: () {
            Get.toNamed('/chatbot');
          },
          icon: const Icon(Icons.chat_bubble_outline, color: Colors.white),
        ),
        const SizedBox(width: 8),
      ],
    );
  }
}
