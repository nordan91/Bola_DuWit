import 'package:bola_duwit/app/modules/home/controllers/home_controller.dart';
import 'package:bola_duwit/app/routes/app_pages.dart';
import 'package:bola_duwit/app/widgets/product_card.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class UmkmProductsTabView extends GetView<HomeController> {
  const UmkmProductsTabView({super.key});

  // Vibrant color palette
  static const Color _primaryRed = Color(0xFFD93636);
  static const Color _accentOrange = Color(0xFFF97316);
  static const Color _successGreen = Color(0xFF10B981);
  static const Color _infoBlue = Color(0xFF3B82F6);
  static const Color _darkText = Color(0xFF1F2937);
  static const Color _subtleGray = Color(0xFF6B7280);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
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
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header Section
              _buildHeader(),

              // Content Section
              Expanded(
                child: Container(
                  decoration: const BoxDecoration(
                    color: Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(28),
                      topRight: Radius.circular(28),
                    ),
                  ),
                  child: Obx(() {
                    if (controller.userStatus.value != 'active') {
                      return _buildInactiveState();
                    }
                    if (controller.isUmkmProductsLoading.value &&
                        controller.umkmProducts.isEmpty) {
                      return _buildLoadingState();
                    }
                    if (controller.umkmProducts.isEmpty) {
                      return _buildEmptyState(controller);
                    }
                    return _buildProductsGrid(controller);
                  }),
                ),
              ),
            ],
          ),
        ),
      ),

      // Floating Action Button
      floatingActionButton: Obx(() => controller.userStatus.value == 'active'
          ? Container(
              margin: const EdgeInsets.only(bottom: 16),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                gradient: const LinearGradient(
                  colors: [_primaryRed, _accentOrange],
                ),
                boxShadow: [
                  BoxShadow(
                    color: _primaryRed.withValues(alpha: 0.4),
                    blurRadius: 12,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: FloatingActionButton.extended(
                onPressed: () async {
                  final result = await Get.toNamed(Routes.addProduct);
                  if (result == true) {
                    controller.fetchUmkmProducts();
                  }
                },
                backgroundColor: Colors.transparent,
                elevation: 0,
                label: const Text(
                  "Tambah Produk",
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
                icon: const Icon(Icons.add_rounded, color: Colors.white),
              ),
            )
          : const SizedBox.shrink()),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Icon(
              Icons.inventory_2_rounded,
              color: Colors.white,
              size: 28,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "Produk Saya",
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 4),
                Obx(() => Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        "${controller.umkmProducts.length} produk tersedia",
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    )),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInactiveState() {
    return Center(
      child: Container(
        padding: const EdgeInsets.all(28),
        margin: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.08),
              blurRadius: 20,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    _accentOrange.withValues(alpha: 0.2),
                    _accentOrange.withValues(alpha: 0.1),
                  ],
                ),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Icon(
                Icons.lock_outline_rounded,
                size: 48,
                color: _accentOrange,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              "Akun Belum Aktif",
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: _darkText,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              "Akun Anda harus diaktifkan admin terlebih dahulu untuk mengelola produk.",
              textAlign: TextAlign.center,
              style: TextStyle(
                color: _subtleGray,
                fontSize: 14,
                height: 1.5,
              ),
            ),
          ],
        ),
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
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.08),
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
                  colors: [_primaryRed, _accentOrange],
                ),
                borderRadius: BorderRadius.circular(16),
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
            Text(
              "Memuat Produk",
              style: TextStyle(
                color: _darkText,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              "Mohon tunggu sebentar...",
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

  Widget _buildEmptyState(HomeController controller) {
    return RefreshIndicator(
      onRefresh: controller.fetchUmkmProducts,
      color: _primaryRed,
      child: ListView(
        children: [
          SizedBox(height: MediaQuery.of(Get.context!).size.height * 0.1),
          Center(
            child: Container(
              padding: const EdgeInsets.all(32),
              margin: const EdgeInsets.symmetric(horizontal: 24),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.08),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          _infoBlue.withValues(alpha: 0.15),
                          _infoBlue.withValues(alpha: 0.08),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: Icon(
                      Icons.inventory_2_outlined,
                      size: 56,
                      color: _infoBlue,
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    "Belum Ada Produk",
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: _darkText,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    "Mulai tambahkan produk pertama Anda untuk memulai berjualan!",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: _subtleGray,
                      fontSize: 14,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 24),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: _successGreen.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.arrow_downward_rounded,
                            color: _successGreen, size: 18),
                        const SizedBox(width: 8),
                        Text(
                          "Tekan tombol di bawah",
                          style: TextStyle(
                            color: _successGreen,
                            fontWeight: FontWeight.w600,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProductsGrid(HomeController controller) {
    return RefreshIndicator(
      onRefresh: controller.fetchUmkmProducts,
      color: _primaryRed,
      child: GridView.builder(
        padding: const EdgeInsets.fromLTRB(16, 20, 16, 100),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 14,
          mainAxisSpacing: 14,
          childAspectRatio: 0.72,
        ),
        itemCount: controller.umkmProducts.length,
        itemBuilder: (context, index) {
          return Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.06),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: ProductCard(product: controller.umkmProducts[index]),
          );
        },
      ),
    );
  }
}
