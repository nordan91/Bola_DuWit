import 'package:bola_duwit/app/data/models/saved_address_model.dart';
import 'package:bola_duwit/app/modules/address/controllers/address_controller.dart';
import 'package:bola_duwit/app/modules/address/views/address_list_view.dart';
import 'package:bola_duwit/app/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../controllers/checkout_controller.dart';

class CheckoutView extends GetView<CheckoutController> {
  const CheckoutView({super.key});

  static const Color _primaryRed = Color(0xFFD93636);

  @override
  Widget build(BuildContext context) {
    final currencyFormatter =
        NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Checkout'),
        centerTitle: true,
        backgroundColor: AppTheme.primaryColor,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Address Section
            _buildAddressSection(),
            const SizedBox(height: 24),

            // Payment Method
            const Text(
              'Metode Pembayaran',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Obx(() => Column(
                  children: [
                    _buildPaymentOption('COD', 'Cash on Delivery'),
                    _buildPaymentOption('Midtrans', 'Transfer Bank / E-Wallet'),
                  ],
                )),
            const SizedBox(height: 24),

            // Order Summary
            const Text(
              'Ringkasan Pesanan',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey[200]!),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Total Pembayaran'),
                  Obx(() => Text(
                        currencyFormatter
                            .format(controller.cartController.totalPrice.value),
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.primaryColor,
                        ),
                      )),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: Container(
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
        child: SafeArea(
          child: Obx(() => ElevatedButton(
                onPressed: controller.isLoading.value
                    ? null
                    : () => controller.createTransaction(),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primaryColor,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: controller.isLoading.value
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                    : const Text(
                        'Buat Pesanan',
                        style: TextStyle(
                            fontSize: 16, fontWeight: FontWeight.bold),
                      ),
              )),
        ),
      ),
    );
  }

  Widget _buildAddressSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Alamat Pengiriman',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            Obx(() => controller.selectedAddress.value != null
                ? TextButton(
                    onPressed: _openAddressList,
                    style: TextButton.styleFrom(
                      foregroundColor: _primaryRed,
                      padding: EdgeInsets.zero,
                      minimumSize: const Size(50, 30),
                    ),
                    child: const Text('Ubah'),
                  )
                : const SizedBox.shrink()),
          ],
        ),
        const SizedBox(height: 8),
        Obx(() {
          final address = controller.selectedAddress.value;

          if (address != null) {
            return _buildAddressCard(address);
          } else {
            return _buildAddAddressCard();
          }
        }),
      ],
    );
  }

  Widget _buildAddressCard(SavedAddress address) {
    return InkWell(
      onTap: _openAddressList,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: _primaryRed.withValues(alpha: 0.3)),
          boxShadow: [
            BoxShadow(
              color: _primaryRed.withValues(alpha: 0.05),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Location icon
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: _primaryRed.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(
                Icons.location_on,
                color: _primaryRed,
                size: 20,
              ),
            ),
            const SizedBox(width: 12),

            // Address details
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Name and phone
                  Row(
                    children: [
                      Text(
                        address.nama,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                      Text(
                        ' (${address.telepon})',
                        style: TextStyle(
                          fontSize: 13,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),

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

                  // Badges
                  if (address.isPrimary || address.label != null) ...[
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      children: [
                        if (address.isPrimary) _buildBadge('Utama'),
                        if (address.label != null) _buildBadge(address.label!),
                      ],
                    ),
                  ],
                ],
              ),
            ),

            // Arrow icon
            Icon(
              Icons.chevron_right,
              color: Colors.grey[400],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAddAddressCard() {
    return InkWell(
      onTap: _openAddressList,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: Colors.grey[300]!,
            style: BorderStyle.solid,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.add_location_alt_outlined, color: _primaryRed, size: 24),
            const SizedBox(width: 8),
            const Text(
              'Tambah Alamat Pengiriman',
              style: TextStyle(
                color: _primaryRed,
                fontWeight: FontWeight.w600,
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBadge(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: _primaryRed.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: _primaryRed.withValues(alpha: 0.3)),
      ),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 10,
          color: _primaryRed,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  void _openAddressList() async {
    // Ensure AddressController is available
    if (!Get.isRegistered<AddressController>()) {
      Get.put(AddressController());
    }

    final addressController = Get.find<AddressController>();

    // Reload addresses before showing list
    await addressController.loadAddresses();

    // Sync selection: set AddressController's selected to match Checkout's current
    if (controller.selectedAddress.value != null) {
      addressController.selectAddress(controller.selectedAddress.value!);
    }

    final result = await Get.to<SavedAddress>(() => const AddressListView());

    if (result != null) {
      // User selected an address - update checkout
      controller.updateSelectedAddress(result);
    }
    // If result is null, user cancelled - don't change anything
  }

  Widget _buildPaymentOption(String value, String label) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: GestureDetector(
        onTap: () => controller.selectedPaymentMethod.value = value,
        child: Container(
          width: 24,
          height: 24,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color: controller.selectedPaymentMethod.value == value
                  ? AppTheme.primaryColor
                  : Colors.grey[400]!,
              width: 2,
            ),
          ),
          child: controller.selectedPaymentMethod.value == value
              ? Center(
                  child: Container(
                    width: 12,
                    height: 12,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppTheme.primaryColor,
                    ),
                  ),
                )
              : null,
        ),
      ),
      title: Text(label),
      onTap: () => controller.selectedPaymentMethod.value = value,
    );
  }
}
