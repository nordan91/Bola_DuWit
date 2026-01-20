import 'package:bola_duwit/app/theme/app_theme.dart';
import 'package:bola_duwit/app/widgets/app_snackbar.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/address_controller.dart';
import 'address_form_view.dart';

class AddressListView extends GetView<AddressController> {
  const AddressListView({super.key});

  static const Color _primaryRed = Color(0xFFD93636);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: const Text('Pilih Alamat'),
        backgroundColor: AppTheme.primaryColor,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }

        if (controller.addresses.isEmpty) {
          return _buildEmptyState();
        }

        return RefreshIndicator(
          onRefresh: () => controller.loadAddresses(),
          child: Column(
            children: [
              // Header
              Container(
                width: double.infinity,
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                color: Colors.grey[100],
                child: Text(
                  'Alamat (${controller.addresses.length})',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[600],
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),

              // Address List
              Expanded(
                child: ListView.separated(
                  padding: const EdgeInsets.only(bottom: 100),
                  itemCount: controller.addresses.length,
                  separatorBuilder: (_, __) => Divider(
                    height: 1,
                    color: Colors.grey[200],
                  ),
                  itemBuilder: (context, index) {
                    final address = controller.addresses[index];
                    return Obx(() => _buildAddressItem(address));
                  },
                ),
              ),
            ],
          ),
        );
      }),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Confirm selection button
              Obx(() => controller.selectedAddress.value != null
                  ? Container(
                      width: double.infinity,
                      margin: const EdgeInsets.only(bottom: 12),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        gradient: const LinearGradient(
                          colors: [_primaryRed, Color(0xFFF97316)],
                        ),
                      ),
                      child: ElevatedButton.icon(
                        onPressed: () {
                          final selected = controller.selectedAddress.value;
                          if (selected != null) {
                            AppSnackbar.success(
                                'Alamat "${selected.nama}" dipilih');
                            Navigator.of(context).pop(selected);
                          }
                        },
                        icon: const Icon(Icons.check_circle_rounded),
                        label: Text(
                          'Pilih: ${controller.selectedAddress.value?.nama ?? "Alamat"}',
                          overflow: TextOverflow.ellipsis,
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.transparent,
                          shadowColor: Colors.transparent,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    )
                  : const SizedBox.shrink()),

              // Add new address button
              OutlinedButton.icon(
                onPressed: () async {
                  controller.prepareForNewAddress();
                  final result = await Get.to(() => const AddressFormView());
                  // Reload addresses if form was saved
                  if (result == true) {
                    controller.loadAddresses();
                  }
                },
                icon: const Icon(Icons.add),
                label: const Text('Tambah Alamat Baru'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: _primaryRed,
                  side: const BorderSide(color: _primaryRed, width: 1.5),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  minimumSize: const Size(double.infinity, 48),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.grey[100],
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.location_off_outlined,
                size: 64,
                color: Colors.grey[400],
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'Belum ada alamat tersimpan',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.grey[800],
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Tambahkan alamat pengiriman untuk mempermudah checkout',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey[600],
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () {
                controller.prepareForNewAddress();
                Get.to(() => const AddressFormView());
              },
              icon: const Icon(Icons.add),
              label: const Text('Tambah Alamat'),
              style: ElevatedButton.styleFrom(
                backgroundColor: _primaryRed,
                foregroundColor: Colors.white,
                padding:
                    const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAddressItem(address) {
    final isSelected = controller.selectedAddress.value?.id == address.id;

    return InkWell(
      onTap: () {
        // Just select, don't auto-back - user will use confirm button
        controller.selectAddress(address);
      },
      child: Container(
        color: isSelected ? _primaryRed.withValues(alpha: 0.05) : Colors.white,
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Radio button visual
            Container(
              width: 24,
              height: 24,
              margin: const EdgeInsets.only(right: 12),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: controller.selectedAddress.value?.id == address.id
                      ? _primaryRed
                      : Colors.grey[400]!,
                  width: 2,
                ),
              ),
              child: controller.selectedAddress.value?.id == address.id
                  ? Center(
                      child: Container(
                        width: 12,
                        height: 12,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: _primaryRed,
                        ),
                      ),
                    )
                  : null,
            ),

            // Address info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Name and phone
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          address.nama,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Text(
                        ' | ${address.telepon}',
                        style: TextStyle(
                          fontSize: 13,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),

                  // Full address
                  Text(
                    address.fullAddress,
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.grey[700],
                      height: 1.4,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 8),

                  // Badges
                  Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    children: [
                      if (address.isPrimary) _buildBadge('Utama', _primaryRed),
                      if (address.label != null)
                        _buildBadge(address.label!, Colors.grey[600]!),
                      if (address.hasLocation)
                        _buildBadge('📍 Lokasi', Colors.blue),
                    ],
                  ),
                ],
              ),
            ),

            // Edit button
            TextButton(
              onPressed: () async {
                controller.prepareForEdit(address);
                final result = await Get.to(() => const AddressFormView());
                // Reload addresses if form was saved
                if (result == true) {
                  controller.loadAddresses();
                }
              },
              style: TextButton.styleFrom(
                foregroundColor: Colors.grey[600],
                padding: EdgeInsets.zero,
                minimumSize: const Size(40, 30),
              ),
              child: const Text('Ubah'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBadge(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        border: Border.all(color: color.withValues(alpha: 0.3)),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 10,
          color: color,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}
