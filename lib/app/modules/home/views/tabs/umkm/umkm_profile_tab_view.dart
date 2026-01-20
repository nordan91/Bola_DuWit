import 'package:bola_duwit/app/modules/home/controllers/home_controller.dart';
import 'package:bola_duwit/app/routes/app_pages.dart';
import 'package:bola_duwit/app/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class UmkmProfileTabView extends GetView<HomeController> {
  const UmkmProfileTabView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: const Text('Profil Toko'),
        backgroundColor: AppTheme.primaryColor,
        foregroundColor: Colors.white,
        centerTitle: true,
      ),
      body: Obx(() {
        final hasStore = controller.umkmProfile.value != null;
        return RefreshIndicator(
          onRefresh: () async {
            await controller.fetchUmkmProfile();
            // The navbar will automatically update because umkmProfile is reactive
          },
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // --- Store Info Card (Optional, can be just user info) ---
              Card(
                elevation: 2,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Row(
                    children: [
                      const CircleAvatar(
                        radius: 35,
                        backgroundColor: AppTheme.primaryColor,
                        child: Icon(Icons.store, size: 40, color: Colors.white),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              hasStore
                                  ? controller.umkmProfile.value!.namaToko
                                  : "Belum Ada Toko",
                              style: AppTheme.heading1.copyWith(fontSize: 18),
                              overflow: TextOverflow.ellipsis,
                            ),
                            Text(
                              hasStore
                                  ? (controller.umkmProfile.value!.alamat)
                                  : "Silakan buka toko untuk mulai berjualan",
                              style: AppTheme.bodyText
                                  .copyWith(color: Colors.grey[600]),
                              overflow: TextOverflow.ellipsis,
                              maxLines: 2,
                            ),
                          ],
                        ),
                      )
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // --- Menu Section ---
              _buildMenuSection(
                title: 'Menu Toko',
                children: [
                  _buildMenuItem(
                    icon: Icons.storefront_outlined,
                    title: hasStore ? 'Edit Profil Toko' : 'Buka Toko',
                    onTap: () => Get.toNamed(Routes.storeProfile),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // --- Info & Bantuan Section ---
              _buildMenuSection(
                title: 'Info & Bantuan',
                children: [
                  _buildMenuItem(
                    icon: Icons.help_outline,
                    title: 'Pusat Bantuan Penjual',
                    onTap: () => Get.toNamed(Routes.helpCenter,
                        arguments: {'isSeller': true}),
                  ),
                  _buildMenuItem(
                    icon: Icons.info_outline,
                    title: 'Tentang Aplikasi',
                    onTap: () => Get.toNamed(Routes.about),
                  ),
                  _buildMenuItem(
                    icon: Icons.article_outlined,
                    title: 'Syarat & Ketentuan',
                    onTap: () => controller.showAgreementDialog(true),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // --- Logout Button ---
              ListTile(
                leading: const Icon(Icons.logout, color: Colors.red),
                title: const Text('Keluar',
                    style: TextStyle(
                        color: Colors.red, fontWeight: FontWeight.bold)),
                onTap: controller.logout,
              ),
            ],
          ),
        );
      }),
    );
  }

  Widget _buildMenuSection(
      {required String title, required List<Widget> children}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 16.0, bottom: 8),
          child: Text(title,
              style: TextStyle(
                  color: Colors.grey[600], fontWeight: FontWeight.bold)),
        ),
        Card(
          elevation: 2,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: Column(children: children),
        ),
      ],
    );
  }

  Widget _buildMenuItem({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: Icon(icon, color: Colors.grey[700]),
      title: Text(title),
      trailing: const Icon(Icons.chevron_right),
      onTap: onTap,
    );
  }
}
