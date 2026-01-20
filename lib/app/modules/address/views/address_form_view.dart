import 'package:bola_duwit/app/theme/app_theme.dart';
import 'package:bola_duwit/app/widgets/app_snackbar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:get/get.dart';
import 'package:latlong2/latlong.dart';
import 'address_location_picker_view.dart';
import '../controllers/address_controller.dart';

class AddressFormView extends GetView<AddressController> {
  const AddressFormView({super.key});

  static const Color _primaryRed = Color(0xFFD93636);
  static const Color _accentOrange = Color(0xFFF97316);

  @override
  Widget build(BuildContext context) {
    final isEditing = controller.editingAddress != null;

    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: Text(isEditing ? 'Ubah Alamat' : 'Tambah Alamat'),
        backgroundColor: AppTheme.primaryColor,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Section: Alamat
            _buildSectionHeader('Alamat'),
            const SizedBox(height: 16),

            // Nama Lengkap
            _buildTextField(
              label: 'Nama Lengkap',
              controller: controller.namaController,
              hint: 'Nama penerima paket',
              icon: Icons.person_outline,
            ),
            const SizedBox(height: 16),

            // Nomor Telepon
            _buildTextField(
              label: 'Nomor Telepon',
              controller: controller.teleponController,
              hint: 'Contoh: 08123456789',
              icon: Icons.phone_outlined,
              keyboardType: TextInputType.phone,
            ),
            const SizedBox(height: 16),

            // Alamat Lengkap
            _buildTextField(
              label: 'Nama Jalan, Gedung, No. Rumah',
              controller: controller.alamatController,
              hint: 'Jl. Contoh No. 123, RT.01/RW.02',
              icon: Icons.location_on_outlined,
              maxLines: 2,
            ),
            const SizedBox(height: 16),

            // Detail Lainnya
            _buildTextField(
              label: 'Detail Lainnya (Cth: Blok / Unit No., Patokan)',
              controller: controller.detailController,
              hint: 'Blok A No. 5, dekat masjid',
              icon: Icons.edit_location_alt_outlined,
            ),

            const SizedBox(height: 24),

            // Section: Lokasi di Peta
            _buildSectionHeader('Lokasi di Peta'),
            const SizedBox(height: 12),

            // Mini Map Preview
            _buildMapPreview(),

            const SizedBox(height: 24),

            // Section: Pengaturan
            _buildSectionHeader('Pengaturan'),
            const SizedBox(height: 12),

            // Set as Primary
            Obx(() => Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.grey[200]!),
                  ),
                  child: SwitchListTile(
                    title: const Text('Atur sebagai Alamat Utama'),
                    subtitle: Text(
                      'Alamat ini akan dipilih otomatis saat checkout',
                      style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                    ),
                    value: controller.isPrimary.value,
                    onChanged: (value) => controller.isPrimary.value = value,
                    activeTrackColor: _primaryRed.withValues(alpha: 0.4),
                    activeThumbColor: _primaryRed,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                )),
            const SizedBox(height: 16),

            // Label
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey[200]!),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Tandai Sebagai:',
                    style: TextStyle(fontWeight: FontWeight.w500),
                  ),
                  const SizedBox(height: 12),
                  Obx(() => Row(
                        children: [
                          _buildLabelChip('Rumah', Icons.home_outlined),
                          const SizedBox(width: 12),
                          _buildLabelChip('Kantor', Icons.work_outline),
                        ],
                      )),
                ],
              ),
            ),

            const SizedBox(height: 100), // Bottom padding for buttons
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.05),
                blurRadius: 10,
                offset: const Offset(0, -5),
              ),
            ],
          ),
          child: Row(
            children: [
              // Delete button (only in edit mode)
              if (isEditing)
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => _showDeleteConfirmation(),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.red,
                      side: const BorderSide(color: Colors.red),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text('Hapus Alamat'),
                  ),
                ),
              if (isEditing) const SizedBox(width: 12),

              // Save button
              Expanded(
                flex: isEditing ? 2 : 1,
                child: Obx(() => Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        gradient: controller.isSaving.value
                            ? null
                            : const LinearGradient(
                                colors: [_primaryRed, _accentOrange],
                              ),
                        color:
                            controller.isSaving.value ? Colors.grey[300] : null,
                      ),
                      child: ElevatedButton(
                        onPressed: controller.isSaving.value
                            ? null
                            : () async {
                                final success = await controller.saveAddress();
                                if (success && context.mounted) {
                                  AppSnackbar.success(
                                    isEditing
                                        ? 'Alamat berhasil diubah'
                                        : 'Alamat berhasil ditambahkan',
                                  );
                                  // Use Navigator.pop for immediate navigation
                                  Navigator.of(context).pop(true);
                                }
                              },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.transparent,
                          shadowColor: Colors.transparent,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: controller.isSaving.value
                            ? const SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : const Text(
                                'Simpan',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                      ),
                    )),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.bold,
        color: Color(0xFF1F2937),
      ),
    );
  }

  Widget _buildTextField({
    required String label,
    required TextEditingController controller,
    String? hint,
    IconData? icon,
    int maxLines = 1,
    TextInputType? keyboardType,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: Colors.grey[600],
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 6),
        TextField(
          controller: controller,
          maxLines: maxLines,
          keyboardType: keyboardType,
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: TextStyle(color: Colors.grey[400], fontSize: 14),
            prefixIcon: icon != null
                ? Icon(icon, color: Colors.grey[500], size: 20)
                : null,
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.grey[300]!),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.grey[300]!),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: _primaryRed, width: 1.5),
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 14,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildMapPreview() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: Column(
        children: [
          // Map container - wrapped in Obx to react to location changes
          Obx(
            () {
              // This line makes the widget react to location updates
              controller.locationUpdateTrigger.value;

              final hasLocation =
                  controller.latitudeController.text.isNotEmpty &&
                      controller.longitudeController.text.isNotEmpty;

              if (!hasLocation) {
                return Container(
                  height: 150,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: Colors.grey[100],
                    borderRadius:
                        const BorderRadius.vertical(top: Radius.circular(12)),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.map_outlined,
                          size: 48, color: Colors.grey[400]),
                      const SizedBox(height: 8),
                      Text(
                        'Lokasi belum dipilih',
                        style: TextStyle(color: Colors.grey[600]),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Tap tombol di bawah untuk memilih lokasi',
                        style: TextStyle(color: Colors.grey[400], fontSize: 12),
                      ),
                    ],
                  ),
                );
              }

              final lat = double.parse(controller.latitudeController.text);
              final lng = double.parse(controller.longitudeController.text);

              return ClipRRect(
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(12)),
                child: SizedBox(
                  height: 150,
                  child: Stack(
                    children: [
                      IgnorePointer(
                        child: FlutterMap(
                          options: MapOptions(
                            initialCenter: LatLng(lat, lng),
                            initialZoom: 15,
                          ),
                          children: [
                            TileLayer(
                              urlTemplate:
                                  'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                              userAgentPackageName: 'com.example.bola_duwit',
                            ),
                            MarkerLayer(
                              markers: [
                                Marker(
                                  point: LatLng(lat, lng),
                                  width: 40,
                                  height: 40,
                                  child: const Icon(
                                    Icons.location_on,
                                    color: _primaryRed,
                                    size: 40,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      // Coordinate overlay
                      Positioned(
                        bottom: 8,
                        left: 8,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.7),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            '${lat.toStringAsFixed(4)}, ${lng.toStringAsFixed(4)}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                            ),
                          ),
                        ),
                      ),
                      // Success badge
                      Positioned(
                        top: 8,
                        right: 8,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.green,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.check, color: Colors.white, size: 12),
                              SizedBox(width: 4),
                              Text(
                                'Lokasi Terpilih',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),

          // Pick location button
          InkWell(
            onTap: () async {
              LatLng? initialLocation;
              if (controller.latitudeController.text.isNotEmpty &&
                  controller.longitudeController.text.isNotEmpty) {
                initialLocation = LatLng(
                  double.parse(controller.latitudeController.text),
                  double.parse(controller.longitudeController.text),
                );
              }

              final result = await Get.to<LatLng>(
                () =>
                    AddressLocationPickerView(initialLocation: initialLocation),
              );

              if (result != null) {
                controller.updateLocationFromMap(
                    result.latitude, result.longitude);
              }
            },
            borderRadius:
                const BorderRadius.vertical(bottom: Radius.circular(12)),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 14),
              decoration: BoxDecoration(
                border: Border(top: BorderSide(color: Colors.grey[200]!)),
              ),
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.map_rounded, color: _primaryRed, size: 20),
                  SizedBox(width: 8),
                  Text(
                    'Pilih Lokasi di Peta',
                    style: TextStyle(
                      color: _primaryRed,
                      fontWeight: FontWeight.w600,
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

  Widget _buildLabelChip(String label, IconData icon) {
    final isSelected = controller.selectedLabel.value == label;

    return GestureDetector(
      onTap: () {
        if (isSelected) {
          controller.selectedLabel.value = null;
        } else {
          controller.selectedLabel.value = label;
        }
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? _primaryRed.withValues(alpha: 0.1) : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? _primaryRed : Colors.grey[300]!,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 18,
              color: isSelected ? _primaryRed : Colors.grey[600],
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                color: isSelected ? _primaryRed : Colors.grey[700],
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showDeleteConfirmation() {
    final mainContext = Get.context;
    Get.dialog(
      AlertDialog(
        title: const Text('Hapus Alamat?'),
        content: const Text(
          'Alamat ini akan dihapus secara permanen. Lanjutkan?',
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(Get.overlayContext!).pop(),
            child: Text('Batal', style: TextStyle(color: Colors.grey[600])),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.of(Get.overlayContext!).pop(); // Close dialog
              final success =
                  await controller.deleteAddress(controller.editingAddress!.id);
              if (success) {
                AppSnackbar.success('Alamat berhasil dihapus');
                // Use Navigator.pop for immediate navigation
                if (mainContext != null && mainContext.mounted) {
                  Navigator.of(mainContext).pop(true);
                }
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
  }
}
