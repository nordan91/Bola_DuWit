import 'package:bola_duwit/app/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/home_controller.dart';

class HomeView extends GetView<HomeController> {
  const HomeView({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Obx(
      () {
        // Tentukan AppBar berdasarkan role
        AppBar? appBar;
        if (controller.userRole.value == 'umkm') {
          // Jangan tampilkan AppBar untuk UMKM users
          appBar = null;
        } else { // Guest
          // Jangan tampilkan AppBar di tab Profil Guest
          if (controller.selectedPageIndex.value != 3) {
            appBar = _buildGuestAppBar();
          }
        }

        return Scaffold(
          appBar: appBar,
          body: IndexedStack(
            index: controller.selectedPageIndex.value,
            children: controller.pages,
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
      elevation: 1,
      title: TextField(
        decoration: InputDecoration(
          hintText: 'Cari produk di Bola DuWit...',
          prefixIcon: const Icon(Icons.search, size: 20, color: AppTheme.primaryColor),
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
        IconButton(onPressed: () {}, icon: const Icon(Icons.notifications_none_outlined, color: Colors.white)),
        IconButton(onPressed: () {}, icon: const Icon(Icons.chat_bubble_outline, color: Colors.white)),
        const SizedBox(width: 8),
      ],
    );
  }

}
