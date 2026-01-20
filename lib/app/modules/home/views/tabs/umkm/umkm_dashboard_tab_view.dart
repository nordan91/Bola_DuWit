import 'package:bola_duwit/app/modules/home/controllers/home_controller.dart';
import 'package:bola_duwit/app/modules/home/views/tabs/umkm/product_statistics_view.dart';
import 'package:bola_duwit/app/routes/app_pages.dart';
import 'package:bola_duwit/app/widgets/app_snackbar.dart';
import 'package:bola_duwit/app/widgets/verified_badge.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class UmkmDashboardTabView extends GetView<HomeController> {
  const UmkmDashboardTabView({super.key});

  // Red theme color palette (matching app primary color)
  static const Color _primaryRed = Color(0xFFD93636);
  static const Color _lightRed = Color(0xFFEF4444);
  static const Color _accentOrange = Color(0xFFF97316);
  static const Color _successGreen = Color(0xFF10B981);
  static const Color _infoBlue = Color(0xFF3B82F6);
  static const Color _royalPurple = Color(0xFF8B5CF6);
  static const Color _alertRed = Color(0xFFEF4444);
  static const Color _darkText = Color(0xFF1F2937);
  static const Color _subtleGray = Color(0xFF6B7280);

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFFD93636), // Primary red
            Color(0xFFEF6B6B), // Lighter red
          ],
        ),
      ),
      child: SafeArea(
        child: Obx(() {
          if (controller.isUmkmProfileLoading.value) {
            return _buildLoadingState();
          }

          if (controller.umkmProfile.value == null) {
            return _buildCreateStorePrompt();
          }

          return RefreshIndicator(
            onRefresh: () async => await controller.refreshAllUmkmData(),
            color: _primaryRed,
            backgroundColor: Colors.white,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _buildWelcomeHeader(),
                const SizedBox(height: 16),
                _buildStoreStatusCard(),
                const SizedBox(height: 20),
                _buildQuickStatsRow(),
                const SizedBox(height: 20),
                _buildMenuGrid(),
                const SizedBox(height: 16),
              ],
            ),
          );
        }),
      ),
    );
  }

  Widget _buildLoadingState() {
    return Center(
      child: Container(
        padding: const EdgeInsets.all(32),
        margin: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.15),
              blurRadius: 20,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [_primaryRed, _lightRed],
                ),
                borderRadius: BorderRadius.circular(14),
              ),
              child: const SizedBox(
                width: 36,
                height: 36,
                child: CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                  strokeWidth: 3,
                ),
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              "Memuat Dashboard",
              style: TextStyle(
                color: _darkText,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              "Mohon tunggu...",
              style: TextStyle(
                color: _subtleGray,
                fontSize: 13,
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
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [_primaryRed, _accentOrange],
              ),
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: _primaryRed.withValues(alpha: 0.4),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: const Icon(
              Icons.store_rounded,
              size: 28,
              color: Colors.white,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "👋 Selamat datang",
                  style: TextStyle(
                    color: _subtleGray,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        profile.namaToko,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: _darkText,
                        ),
                        overflow: TextOverflow.ellipsis,
                        maxLines: 1,
                      ),
                    ),
                    if (profile.terverifikasi) ...[
                      const SizedBox(width: 6),
                      const VerifiedIcon(size: 18),
                    ],
                  ],
                ),
                const SizedBox(height: 6),
                // Verified badge or Dashboard text
                if (profile.terverifikasi)
                  const VerifiedBadge(size: 'small')
                else
                  Text(
                    "Dashboard UMKM",
                    style: TextStyle(
                      color: _subtleGray,
                      fontSize: 12,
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
      child: Container(
        margin: const EdgeInsets.all(20),
        padding: const EdgeInsets.all(28),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.1),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [_primaryRed, _accentOrange],
                ),
                borderRadius: BorderRadius.circular(18),
              ),
              child: const Icon(
                Icons.storefront_rounded,
                size: 40,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              "Belum Ada Toko",
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: _darkText,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              "Mulai perjalanan bisnis Anda dengan membuat profil toko sekarang!",
              textAlign: TextAlign.center,
              style: TextStyle(
                color: _subtleGray,
                fontSize: 13,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  controller.selectedPageIndex.value = 3;
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: _primaryRed,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  elevation: 3,
                ),
                child: const Text(
                  "Buat Toko Sekarang",
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStoreStatusCard() {
    final profile = controller.umkmProfile.value!;
    final isStoreOpen = profile.statusToko == 'buka';

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          // Toggle button
          GestureDetector(
            onTap: controller.toggleStoreStatus,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: isStoreOpen
                      ? [_alertRed, const Color(0xFFF87171)]
                      : [_successGreen, const Color(0xFF34D399)],
                ),
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: (isStoreOpen ? _alertRed : _successGreen)
                        .withValues(alpha: 0.35),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    isStoreOpen
                        ? Icons.storefront_rounded
                        : Icons.store_rounded,
                    color: Colors.white,
                    size: 18,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    isStoreOpen ? "Tutup Toko" : "Buka Toko",
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(width: 12),

          // Status info (without store name - already shown in welcome header)
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isStoreOpen ? "Status: Buka" : "Status: Tutup",
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                    color: isStoreOpen ? _successGreen : _alertRed,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: isStoreOpen ? _successGreen : _alertRed,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        isStoreOpen
                            ? "Pelanggan dapat melihat toko Anda"
                            : "Toko tidak terlihat oleh pelanggan",
                        style: TextStyle(
                          color: _subtleGray,
                          fontSize: 10,
                        ),
                        maxLines: 2,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Store icon
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: isStoreOpen
                  ? _successGreen.withValues(alpha: 0.1)
                  : _alertRed.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              isStoreOpen ? Icons.visibility : Icons.visibility_off,
              color: isStoreOpen ? _successGreen : _alertRed,
              size: 22,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickStatsRow() {
    return Row(
      children: [
        Expanded(
          child: _buildStatCard(
            icon: Icons.inventory_2_rounded,
            label: "Produk",
            value: "${controller.umkmProducts.length}",
            gradient: [_infoBlue, const Color(0xFF60A5FA)],
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _buildStatCard(
            icon: Icons.shopping_bag_rounded,
            label: "Pesanan",
            value: "—",
            gradient: [_accentOrange, const Color(0xFFFBBF24)],
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _buildStatCard(
            icon: Icons.star_rounded,
            label: "Rating",
            value: "—",
            gradient: [_royalPurple, const Color(0xFFA78BFA)],
          ),
        ),
      ],
    );
  }

  Widget _buildStatCard({
    required IconData icon,
    required String label,
    required String value,
    required List<Color> gradient,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: gradient,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: gradient[0].withValues(alpha: 0.35),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: Colors.white, size: 22),
          const SizedBox(height: 6),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 18,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.9),
              fontSize: 10,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMenuGrid() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [_primaryRed, _accentOrange],
                  ),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.apps_rounded,
                    color: Colors.white, size: 16),
              ),
              const SizedBox(width: 10),
              const Text(
                "Menu Utama",
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: _darkText,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 1.2,
            children: [
              _buildMenuItem(
                icon: Icons.inventory_2_rounded,
                label: "Produk",
                description: "Kelola produk",
                gradient: [_infoBlue, const Color(0xFF60A5FA)],
                onTap: () => controller.selectedPageIndex.value = 1,
              ),
              _buildMenuItem(
                icon: Icons.receipt_long_rounded,
                label: "Pesanan",
                description: "Lihat pesanan",
                gradient: [_accentOrange, const Color(0xFFFBBF24)],
                onTap: () => controller.selectedPageIndex.value = 2,
              ),
              _buildMenuItem(
                icon: Icons.insights_rounded,
                label: "Performa",
                description: "Statistik produk",
                gradient: [_successGreen, const Color(0xFF34D399)],
                onTap: () => Get.to(() => const ProductStatisticsView()),
              ),
              _buildMenuItem(
                icon: Icons.account_balance_wallet_rounded,
                label: "Keuangan",
                description: "Laporan",
                gradient: [_royalPurple, const Color(0xFFC084FC)],
                onTap: () => AppSnackbar.info('Fitur segera hadir!'),
              ),
              _buildMenuItem(
                icon: Icons.smart_toy_rounded,
                label: "AI Asisten",
                description: "Bantuan bisnis",
                gradient: [_primaryRed, _lightRed],
                onTap: () => Get.toNamed(Routes.umkmChatbot),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMenuItem({
    required IconData icon,
    required String label,
    required String description,
    required List<Color> gradient,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                gradient[0].withValues(alpha: 0.12),
                gradient[1].withValues(alpha: 0.06),
              ],
            ),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: gradient[0].withValues(alpha: 0.2),
              width: 1,
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  gradient: LinearGradient(colors: gradient),
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: gradient[0].withValues(alpha: 0.35),
                      blurRadius: 6,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: Icon(icon, color: Colors.white, size: 22),
              ),
              const SizedBox(height: 8),
              Text(
                label,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: gradient[0],
                  fontSize: 13,
                ),
              ),
              Text(
                description,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: gradient[0].withValues(alpha: 0.7),
                  fontSize: 10,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
