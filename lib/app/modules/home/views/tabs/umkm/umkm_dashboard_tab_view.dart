import 'package:bola_duwit/app/modules/home/controllers/home_controller.dart';
import 'package:bola_duwit/app/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class UmkmDashboardTabView extends GetView<HomeController> {
  const UmkmDashboardTabView({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            AppTheme.primaryColor.withValues(alpha: 0.08),
            Colors.white,
          ],
        ),
      ),
      child: Obx(() {
        if (controller.isUmkmProfileLoading.value) {
          return _buildLoadingState();
        }

        if (controller.umkmProfile.value == null) {
          return _buildCreateStorePrompt();
        }

        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _buildWelcomeHeader(),
            const SizedBox(height: 20),
            _buildStoreInfoCard(),
            const SizedBox(height: 16),
            _buildVerificationStatusCard(),
            const SizedBox(height: 24),
            _buildMenuGrid(),
          ],
        );
      }),
    );
  }

  Widget _buildLoadingState() {
    return Center(
      child: Container(
        padding: const EdgeInsets.all(32),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.1),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: 40,
              height: 40,
              child: CircularProgressIndicator(
                valueColor:
                    AlwaysStoppedAnimation<Color>(AppTheme.primaryColor),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              "Memuat dashboard...",
              style: TextStyle(
                color: Colors.grey[600],
                fontSize: 16,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWelcomeHeader() {
    final profile = controller.umkmProfile.value!;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppTheme.primaryColor.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.store,
              size: 32,
              color: AppTheme.primaryColor,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Selamat datang,",
                  style: TextStyle(
                    color: Colors.grey[600],
                    fontSize: 14,
                  ),
                ),
                Text(
                  profile.namaToko,
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.primaryColor,
                  ),
                ),
                Text(
                  "Dashboard UMKM Anda",
                  style: TextStyle(
                    color: Colors.grey[600],
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCreateStorePrompt() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text("Anda belum memiliki toko.", style: AppTheme.heading1),
          const SizedBox(height: 8),
          const Text("Buat profil toko Anda untuk mulai berjualan."),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: () {
              controller.selectedPageIndex.value = 2;
            },
            child: const Text("Buat Toko Sekarang"),
          ),
        ],
      ),
    );
  }

  Widget _buildStoreInfoCard() {
    final profile = controller.umkmProfile.value!;
    final isStoreOpen = profile.statusToko == 'buka';
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          // Toggle button on the left
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: isStoreOpen
                  ? Colors.red.withValues(alpha: 0.1)
                  : AppTheme.accentColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isStoreOpen
                    ? Colors.red.withValues(alpha: 0.3)
                    : AppTheme.accentColor.withValues(alpha: 0.3),
                width: 1,
              ),
            ),
            child: InkWell(
              onTap: controller.toggleStoreStatus,
              borderRadius: BorderRadius.circular(8),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    isStoreOpen ? Icons.store : Icons.storefront,
                    color: isStoreOpen ? Colors.red : AppTheme.accentColor,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    isStoreOpen ? "Tutup Toko" : "Buka Toko",
                    style: TextStyle(
                      color: isStoreOpen ? Colors.red : AppTheme.accentColor,
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(width: 16),

          // Store info on the right
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  profile.namaToko,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                    color: AppTheme.primaryColor,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  isStoreOpen ? "Toko sedang buka" : "Toko sedang tutup",
                  style: TextStyle(
                    color: isStoreOpen ? Colors.green : Colors.red,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),

          // Store icon on the far right
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppTheme.primaryColor.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.store,
              color: AppTheme.primaryColor,
              size: 24,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVerificationStatusCard() {
    String statusText;
    Color color;
    IconData icon;

    switch (controller.userStatus.value) {
      case 'pending':
        statusText = "Profil toko Anda sedang ditinjau oleh admin.";
        color = Colors.orange;
        icon = Icons.hourglass_top;
        break;
      case 'rejected':
        statusText = "Pendaftaran toko Anda ditolak. Silakan perbarui profil.";
        color = AppTheme.primaryColor;
        icon = Icons.cancel_outlined;
        break;
      case 'active':
        if (controller.umkmProfile.value?.terverifikasi == true) {
          statusText = "Toko Anda sudah aktif dan terverifikasi.";
          color = AppTheme.accentColor;
          icon = Icons.verified_outlined;
        } else {
          statusText = "Akun aktif, namun toko belum terverifikasi.";
          color = Colors.blue;
          icon = Icons.info_outline;
        }
        break;
      default:
        statusText = "Status akun tidak diketahui.";
        color = Colors.grey;
        icon = Icons.help_outline;
    }

    return Card(
      color: color.withValues(alpha: 0.1),
      elevation: 0,
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Row(
          children: [
            Icon(icon, color: color),
            const SizedBox(width: 12),
            Expanded(
                child: Text(statusText,
                    style:
                        TextStyle(color: color, fontWeight: FontWeight.bold))),
          ],
        ),
      ),
    );
  }

  Widget _buildMenuGrid() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Menu Utama",
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppTheme.primaryColor,
            ),
          ),
          const SizedBox(height: 16),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 16,
            crossAxisSpacing: 16,
            children: [
              _buildMenuItem(
                icon: Icons.inventory_2_outlined,
                label: "Produk",
                description: "Kelola produk Anda",
                color: Colors.blue,
                onTap: () => controller.selectedPageIndex.value = 1,
              ),
              _buildMenuItem(
                icon: Icons.receipt_long_outlined,
                label: "Pesanan",
                description: "Lihat pesanan masuk",
                color: Colors.orange,
                onTap: () {},
              ),
              _buildMenuItem(
                icon: Icons.insights_outlined,
                label: "Performa",
                description: "Analisis penjualan",
                color: Colors.green,
                onTap: () {},
              ),
              _buildMenuItem(
                icon: Icons.account_balance_wallet_outlined,
                label: "Keuangan",
                description: "Laporan keuangan",
                color: Colors.purple,
                onTap: () {},
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMenuItem(
      {required IconData icon,
      required String label,
      required String description,
      required Color color,
      required VoidCallback onTap}) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: color.withValues(alpha: 0.2),
            width: 1,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 32),
            const SizedBox(height: 8),
            Text(
              label,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: color,
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              description,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: color.withValues(alpha: 0.7),
                fontSize: 10,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
