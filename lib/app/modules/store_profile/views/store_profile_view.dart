import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:latlong2/latlong.dart';

import '../controllers/store_profile_controller.dart';
import 'location_picker_view.dart';

class StoreProfileView extends GetView<StoreProfileController> {
  const StoreProfileView({super.key});

  // Vibrant color palette
  static const Color _primaryRed = Color(0xFFD93636);
  static const Color _accentOrange = Color(0xFFF97316);
  static const Color _successGreen = Color(0xFF10B981);
  static const Color _infoBlue = Color(0xFF3B82F6);
  static const Color _darkText = Color(0xFF1F2937);
  static const Color _subtleGray = Color(0xFF6B7280);
  static const Color _lightBg = Color(0xFFF8FAFC);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _lightBg,
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            stops: [0.0, 0.3],
            colors: [
              Color(0xFFD93636),
              Color(0xFFF8FAFC),
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Custom AppBar
              _buildAppBar(),

              // Content
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                  child: Obx(() {
                    final hasStore =
                        controller.homeController.umkmProfile.value != null;
                    return Column(
                      children: [
                        // Header Card
                        _buildHeaderCard(hasStore),
                        const SizedBox(height: 20),

                        // Form Card
                        _buildFormCard(hasStore),
                      ],
                    );
                  }),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAppBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      child: Row(
        children: [
          Container(
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: IconButton(
              icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
              onPressed: () => Get.back(),
            ),
          ),
          const SizedBox(width: 12),
          const Text(
            "Profil Toko",
            style: TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeaderCard(bool hasStore) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(28),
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
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [_primaryRed, _accentOrange],
              ),
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: _primaryRed.withValues(alpha: 0.4),
                  blurRadius: 16,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: const Icon(
              Icons.storefront_rounded,
              size: 44,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 20),
          Text(
            hasStore ? 'Edit Profil Toko' : 'Buka Toko Baru',
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: _darkText,
            ),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: hasStore
                  ? _infoBlue.withValues(alpha: 0.1)
                  : _successGreen.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              hasStore
                  ? '✏️ Perbarui informasi toko Anda'
                  : '🚀 Mulai perjalanan bisnis Anda',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13,
                color: hasStore ? _infoBlue : _successGreen,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFormCard(bool hasStore) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Section: Informasi Toko
          _buildSectionHeader("Informasi Toko", Icons.info_outline_rounded),
          const SizedBox(height: 20),

          _buildTextField(
            label: 'Nama Toko',
            controller: controller.nameController,
            icon: Icons.store_rounded,
            hint: 'Masukkan nama toko',
          ),
          const SizedBox(height: 16),
          _buildTextField(
            label: 'Alamat Lengkap',
            controller: controller.addressController,
            icon: Icons.location_on_rounded,
            maxLines: 2,
            hint: 'Masukkan alamat lengkap',
          ),
          const SizedBox(height: 16),
          // RT and RW fields in a row
          Row(
            children: [
              Expanded(
                child: _buildTextField(
                  label: 'RT',
                  controller: controller.rtController,
                  icon: Icons.home_rounded,
                  hint: 'RT',
                  keyboardType: TextInputType.number,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildTextField(
                  label: 'RW',
                  controller: controller.rwController,
                  icon: Icons.home_work_rounded,
                  hint: 'RW',
                  keyboardType: TextInputType.number,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _buildTextField(
            label: 'Kontak WhatsApp',
            controller: controller.whatsappController,
            icon: Icons.phone_rounded,
            keyboardType: TextInputType.phone,
            hint: 'Contoh: 08123456789',
          ),
          const SizedBox(height: 16),
          _buildTextField(
            label: 'Nomor Rekening',
            controller: controller.bankAccountController,
            icon: Icons.account_balance_wallet_rounded,
            keyboardType: TextInputType.number,
            hint: 'Masukkan nomor rekening',
          ),
          const SizedBox(height: 16),
          _buildTextField(
            label: 'Nama Bank',
            controller: controller.bankNameController,
            icon: Icons.account_balance_rounded,
            hint: 'Contoh: BCA, BRI, Mandiri',
          ),
          const SizedBox(height: 16),
          _buildTextField(
            label: 'Deskripsi Toko',
            controller: controller.descriptionController,
            icon: Icons.description_rounded,
            maxLines: 3,
            hint: 'Jelaskan tentang toko Anda',
          ),

          const SizedBox(height: 28),

          // Section: Foto KTP
          _buildSectionHeader("Foto KTP", Icons.badge_outlined),
          const SizedBox(height: 16),
          _buildKtpPicker(),

          const SizedBox(height: 28),

          // Section: Lokasi Toko
          _buildSectionHeader("Lokasi Toko", Icons.map_outlined),
          const SizedBox(height: 16),

          Row(
            children: [
              Expanded(
                child: _buildTextField(
                  label: 'Latitude',
                  controller: controller.latitudeController,
                  icon: Icons.explore_rounded,
                  readOnly: true,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildTextField(
                  label: 'Longitude',
                  controller: controller.longitudeController,
                  icon: Icons.explore_rounded,
                  readOnly: true,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Get Location Button
          SizedBox(
            width: double.infinity,
            child: Obx(() => OutlinedButton.icon(
                  onPressed: controller.isLocationLoading.value
                      ? null
                      : controller.getCurrentLocation,
                  icon: controller.isLocationLoading.value
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                              strokeWidth: 2, color: _primaryRed),
                        )
                      : const Icon(Icons.my_location_rounded),
                  label: Text(controller.isLocationLoading.value
                      ? 'Mengambil Lokasi...'
                      : 'Ambil Lokasi Saat Ini'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: _primaryRed,
                    side: const BorderSide(color: _primaryRed, width: 1.5),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                )),
          ),
          const SizedBox(height: 12),

          // Pick on Map Button
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () async {
                // Parse existing coordinates if available
                LatLng? initialLocation;
                if (controller.latitudeController.text.isNotEmpty &&
                    controller.longitudeController.text.isNotEmpty) {
                  try {
                    final lat =
                        double.parse(controller.latitudeController.text);
                    final lng =
                        double.parse(controller.longitudeController.text);
                    initialLocation = LatLng(lat, lng);
                  } catch (_) {}
                }

                final result = await Get.to<LatLng>(
                  () => LocationPickerView(initialLocation: initialLocation),
                );

                if (result != null) {
                  controller.latitudeController.text =
                      result.latitude.toString();
                  controller.longitudeController.text =
                      result.longitude.toString();
                }
              },
              icon: const Icon(Icons.map_rounded),
              label: const Text('📍 Pilih Lokasi di Peta'),
              style: OutlinedButton.styleFrom(
                foregroundColor: _infoBlue,
                side: const BorderSide(color: _infoBlue, width: 1.5),
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
          ),

          const SizedBox(height: 32),

          // Submit Button
          _buildSubmitButton(hasStore),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title, IconData icon) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [_primaryRed, _accentOrange],
            ),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: Colors.white, size: 18),
        ),
        const SizedBox(width: 12),
        Text(
          title,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: _darkText,
          ),
        ),
      ],
    );
  }

  Widget _buildTextField({
    required String label,
    required TextEditingController controller,
    required IconData icon,
    String? hint,
    int maxLines = 1,
    TextInputType keyboardType = TextInputType.text,
    bool readOnly = false,
  }) {
    return TextField(
      controller: controller,
      maxLines: maxLines,
      keyboardType: keyboardType,
      readOnly: readOnly,
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(color: _subtleGray),
        hintText: hint,
        hintStyle: TextStyle(color: Colors.grey[400]),
        prefixIcon: Container(
          margin: const EdgeInsets.only(left: 12, right: 8),
          child: Icon(icon, color: _primaryRed, size: 22),
        ),
        prefixIconConstraints: const BoxConstraints(minWidth: 0, minHeight: 0),
        filled: true,
        fillColor: _lightBg,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: Colors.grey.shade200),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: _primaryRed, width: 2),
        ),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      ),
    );
  }

  Widget _buildKtpPicker() {
    return GestureDetector(
      onTap: controller.pickKtpImage,
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          color: _lightBg,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.grey.shade200),
        ),
        child: Column(
          children: [
            Obx(() {
              if (controller.ktpImage.value != null) {
                return Stack(
                  children: [
                    ClipRRect(
                      borderRadius:
                          const BorderRadius.vertical(top: Radius.circular(16)),
                      child: Image.file(
                        File(controller.ktpImage.value!.path),
                        height: 180,
                        width: double.infinity,
                        fit: BoxFit.cover,
                      ),
                    ),
                    Positioned(
                      top: 12,
                      right: 12,
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: _successGreen,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(Icons.check_rounded,
                            color: Colors.white, size: 18),
                      ),
                    ),
                  ],
                );
              } else if (controller
                      .homeController.umkmProfile.value?.urlFotoKtp !=
                  null) {
                return Stack(
                  children: [
                    ClipRRect(
                      borderRadius:
                          const BorderRadius.vertical(top: Radius.circular(16)),
                      child: Image.network(
                        controller
                            .homeController.umkmProfile.value!.urlFotoKtp!,
                        height: 180,
                        width: double.infinity,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return Container(
                            height: 180,
                            color: Colors.grey[200],
                            child: const Center(
                              child: Icon(Icons.broken_image_rounded,
                                  size: 48, color: Colors.grey),
                            ),
                          );
                        },
                      ),
                    ),
                    Positioned(
                      top: 12,
                      right: 12,
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: _infoBlue,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(Icons.cloud_done_rounded,
                            color: Colors.white, size: 18),
                      ),
                    ),
                  ],
                );
              } else {
                return SizedBox(
                  height: 160,
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: _infoBlue.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: const Icon(Icons.add_a_photo_rounded,
                              size: 36, color: _infoBlue),
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          'Belum ada foto KTP',
                          style: TextStyle(
                            color: _subtleGray,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }
            }),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius:
                    const BorderRadius.vertical(bottom: Radius.circular(16)),
                border: Border(
                  top: BorderSide(color: Colors.grey.shade200),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.upload_rounded, color: _primaryRed, size: 20),
                  const SizedBox(width: 8),
                  Text(
                    'Pilih Foto KTP',
                    style: TextStyle(
                      color: _primaryRed,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSubmitButton(bool hasStore) {
    return Obx(() => Container(
          width: double.infinity,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            gradient: controller.isLoading.value
                ? null
                : const LinearGradient(
                    colors: [_primaryRed, _accentOrange],
                  ),
            color: controller.isLoading.value ? Colors.grey[300] : null,
            boxShadow: controller.isLoading.value
                ? null
                : [
                    BoxShadow(
                      color: _primaryRed.withValues(alpha: 0.4),
                      blurRadius: 16,
                      offset: const Offset(0, 6),
                    ),
                  ],
          ),
          child: ElevatedButton(
            onPressed:
                controller.isLoading.value ? null : controller.saveProfile,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.transparent,
              shadowColor: Colors.transparent,
              foregroundColor: Colors.white,
              disabledBackgroundColor: Colors.transparent,
              disabledForegroundColor: Colors.grey,
              padding: const EdgeInsets.symmetric(vertical: 18),
              minimumSize: const Size(double.infinity, 60),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            child: controller.isLoading.value
                ? const SizedBox(
                    width: 26,
                    height: 26,
                    child: CircularProgressIndicator(
                      color: Colors.white,
                      strokeWidth: 3,
                    ),
                  )
                : Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        hasStore
                            ? Icons.save_rounded
                            : Icons.rocket_launch_rounded,
                        size: 22,
                      ),
                      const SizedBox(width: 10),
                      Text(
                        hasStore ? 'Simpan Perubahan' : 'Buka Toko',
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
          ),
        ));
  }
}
