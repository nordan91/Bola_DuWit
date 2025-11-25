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
          // Jangan tampilkan AppBar di tab Profil Guest
          if (controller.selectedPageIndex.value != 3) {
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
      backgroundColor: Colors.white,
      elevation: 1,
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
              color: Colors.grey[100],
              borderRadius: BorderRadius.circular(25),
              border: Border.all(color: Colors.grey[300]!),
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
          icon:
              Icon(Icons.notifications_none_outlined, color: Colors.grey[700]),
        ),
        IconButton(
          onPressed: () {
            Get.toNamed('/chatbot');
          },
          icon: Icon(Icons.chat_bubble_outline, color: Colors.grey[700]),
        ),
        const SizedBox(width: 8),
      ],
    );
  }
}
