import 'package:bola_duwit/app/routes/app_pages.dart';
import 'package:bola_duwit/app/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/home_controller.dart';

class ProfileTabView extends GetView<HomeController> {
  const ProfileTabView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: const Text('Profil Saya'),
        backgroundColor: AppTheme.primaryColor,
        foregroundColor: Colors.white,
        centerTitle: true,
      ),
      body: Obx(
        () => ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // --- User Info Card ---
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
                      backgroundColor: AppTheme.secondaryColor,
                      child: Icon(Icons.person, size: 40, color: Colors.white),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            controller.userName.value,
                            style: AppTheme.heading1.copyWith(fontSize: 18),
                            overflow: TextOverflow.ellipsis,
                          ),
                          Text(
                            controller.userEmail.value,
                            style: AppTheme.bodyText
                                .copyWith(color: Colors.grey[600]),
                            overflow: TextOverflow.ellipsis,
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
              title: 'Akun Saya',
              children: [
                _buildMenuItem(
                  icon: Icons.person_outline,
                  title: 'Pengaturan Akun',
                  onTap: () => Get.toNamed(Routes.editProfile),
                ),
                _buildMenuItem(
                  icon: Icons.history,
                  title: 'Riwayat Transaksi',
                  onTap: () {},
                ),
              ],
            ),
            const SizedBox(height: 16),
            _buildMenuSection(
              title: 'Info & Bantuan',
              children: [
                _buildMenuItem(
                  icon: Icons.help_outline,
                  title: 'Pusat Bantuan',
                  onTap: () => Get.toNamed(Routes.helpCenter),
                ),
                _buildMenuItem(
                  icon: Icons.info_outline,
                  title: 'Tentang Aplikasi',
                  onTap: () => Get.toNamed(Routes.about),
                ),
                _buildMenuItem(
                  icon: Icons.article_outlined,
                  title: 'Syarat & Ketentuan',
                  onTap: () =>
                      controller.showAgreementDialog(true), // true = read only
                ),
              ],
            ),
            const SizedBox(height: 24),

            // --- Logout Button ---
            ListTile(
              leading: const Icon(Icons.logout, color: AppTheme.primaryColor),
              title: const Text('Keluar',
                  style: TextStyle(
                      color: AppTheme.primaryColor,
                      fontWeight: FontWeight.bold)),
              onTap: controller.logout,
            ),
          ],
        ),
      ),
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
