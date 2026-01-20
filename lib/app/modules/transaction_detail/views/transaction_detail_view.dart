import 'package:bola_duwit/app/modules/transaction_detail/controllers/transaction_detail_controller.dart';
import 'package:bola_duwit/app/theme/app_theme.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:latlong2/latlong.dart';
import 'package:url_launcher/url_launcher.dart';

class TransactionDetailView extends GetView<TransactionDetailController> {
  const TransactionDetailView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Rincian Pesanan'),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }

        final transaction = controller.transaction.value;
        if (transaction == null) {
          return const Center(child: Text('Data transaksi tidak ditemukan'));
        }

        return SingleChildScrollView(
          child: Column(
            children: [
              _buildStatusHeader(transaction.statusTransaksi),
              _buildAddressSection(transaction),
              _buildProductList(transaction.details),
              _buildPaymentInfo(transaction),
              const SizedBox(height: 100), // Space for bottom bar
            ],
          ),
        );
      }),
      bottomNavigationBar: Obx(() {
        final transaction = controller.transaction.value;
        if (transaction == null || controller.isLoading.value) {
          return const SizedBox.shrink();
        }
        return _buildBottomBar(transaction);
      }),
    );
  }

  Widget _buildStatusHeader(String? status) {
    Color color;
    String text = status?.toUpperCase() ?? '';
    IconData icon;

    switch (status) {
      case 'menunggu':
        color = Colors.orange;
        icon = Icons.access_time;
        break;
      case 'diproses':
        color = Colors.blue;
        icon = Icons.inventory_2_outlined;
        break;
      case 'dikirim':
        color = Colors.blue;
        icon = Icons.local_shipping_outlined;
        break;
      case 'selesai':
        color = Colors.green;
        icon = Icons.check_circle_outline;
        break;
      case 'dibatalkan':
        color = Colors.red;
        icon = Icons.cancel_outlined;
        break;
      default:
        color = Colors.grey;
        icon = Icons.help_outline;
    }

    return Container(
      color: color,
      padding: const EdgeInsets.all(16),
      width: double.infinity,
      child: Row(
        children: [
          Icon(icon, color: Colors.white),
          const SizedBox(width: 12),
          Text(
            'Pesanan $text',
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAddressSection(dynamic transaction) {
    final address = transaction.alamatPengiriman;
    final hasLocation = transaction.hasLocation;
    final lat = transaction.latitude;
    final lng = transaction.longitude;

    return Container(
      color: Colors.white,
      margin: const EdgeInsets.only(bottom: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(Icons.location_on_outlined,
                        size: 18, color: AppTheme.primaryColor),
                    SizedBox(width: 8),
                    Text('Alamat Pengiriman',
                        style: TextStyle(fontWeight: FontWeight.bold)),
                  ],
                ),
                const SizedBox(height: 8),
                Text(address ?? '-', style: TextStyle(color: Colors.grey[800])),
              ],
            ),
          ),
          // Map preview if location available
          if (hasLocation) ...[
            Container(
              height: 150,
              margin: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey[300]!),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Stack(
                  children: [
                    IgnorePointer(
                      child: FlutterMap(
                        options: MapOptions(
                          initialCenter: LatLng(lat!, lng!),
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
                                  color: AppTheme.primaryColor,
                                  size: 40,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    // Overlay for coordinates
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
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            // Open in Google Maps button
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () => _openGoogleMaps(lat, lng),
                  icon: const Icon(Icons.map_outlined, size: 18),
                  label: const Text('Buka di Google Maps'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.blue,
                    side: const BorderSide(color: Colors.blue),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
          ],
        ],
      ),
    );
  }

  void _openGoogleMaps(double lat, double lng) async {
    final url =
        Uri.parse('https://www.google.com/maps/search/?api=1&query=$lat,$lng');
    if (await canLaunchUrl(url)) {
      await launchUrl(url, mode: LaunchMode.externalApplication);
    }
  }

  Widget _buildProductList(List<dynamic>? details) {
    if (details == null || details.isEmpty) return const SizedBox.shrink();

    return Container(
      color: Colors.white,
      margin: const EdgeInsets.only(bottom: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.all(16),
            child: Row(
              children: [
                Icon(Icons.storefront_outlined, size: 18),
                SizedBox(width: 8),
                Text('Rincian Produk',
                    style: TextStyle(fontWeight: FontWeight.bold)),
              ],
            ),
          ),
          const Divider(height: 1),
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: details.length,
            separatorBuilder: (context, index) => const Divider(height: 1),
            itemBuilder: (context, index) {
              final item = details[index];
              return _buildProductItem(item);
            },
          ),
        ],
      ),
    );
  }

  Widget _buildProductItem(dynamic item) {
    final currencyFormatter =
        NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: CachedNetworkImage(
              imageUrl: item.produk?.urlFoto ?? '',
              width: 70,
              height: 70,
              fit: BoxFit.cover,
              errorWidget: (context, url, error) => Container(
                width: 70,
                height: 70,
                color: Colors.grey[200],
                child: const Icon(Icons.image_not_supported),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.produk?.namaProduk ?? 'Produk',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text('x${item.jumlah}',
                    style: TextStyle(color: Colors.grey[600])),
                const SizedBox(height: 4),
                Text(
                  currencyFormatter
                      .format(double.tryParse(item.hargaSatuan ?? '0') ?? 0),
                  style: const TextStyle(fontSize: 12),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentInfo(dynamic transaction) {
    final currencyFormatter =
        NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.all(16),
      margin: const EdgeInsets.only(bottom: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Rincian Pembayaran',
              style: TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Metode Pembayaran',
                  style: TextStyle(color: Colors.grey)),
              Text(transaction.metodePembayaran ?? '-'),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Total Belanja', style: TextStyle(color: Colors.grey)),
              Text(
                currencyFormatter.format(
                    double.tryParse(transaction.totalHarga ?? '0') ?? 0),
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBottomBar(dynamic transaction) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (controller.whatsappLinks.isNotEmpty)
              ...controller.whatsappLinks.map((link) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: () =>
                            controller.contactSeller(link['whatsapp_url']),
                        icon: const Icon(Icons.chat, color: Colors.green),
                        label: Text('Hubungi ${link['nama_toko']}'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.green,
                          side: const BorderSide(color: Colors.green),
                        ),
                      ),
                    ),
                  )),
            if (transaction.statusTransaksi == 'menunggu')
              Row(
                children: [
                  if (transaction.metodePembayaran == 'Midtrans' &&
                      transaction.snapToken != null) ...[
                    Expanded(
                      child: ElevatedButton(
                        onPressed: controller.resumePayment,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.primaryColor,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8)),
                        ),
                        child: const Text('Bayar Sekarang'),
                      ),
                    ),
                    const SizedBox(width: 12),
                  ],
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {
                        Get.dialog(
                          AlertDialog(
                            title: const Text('Batalkan Pesanan'),
                            content: const Text(
                                'Apakah Anda yakin ingin membatalkan pesanan ini?'),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(Get.context!),
                                child: const Text('Tidak',
                                    style: TextStyle(
                                        color: AppTheme.primaryColor)),
                              ),
                              ElevatedButton(
                                onPressed: () async {
                                  Navigator.pop(Get.context!);
                                  await Future.delayed(
                                      const Duration(milliseconds: 300));
                                  controller.updateStatus('dibatalkan');
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.red,
                                  foregroundColor: Colors.white,
                                ),
                                child: const Text('Ya, Batalkan'),
                              ),
                            ],
                          ),
                        );
                      },
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.red,
                        side: const BorderSide(color: Colors.red),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8)),
                      ),
                      child: const Text('Batalkan Pesanan'),
                    ),
                  ),
                ],
              )
            else if (transaction.statusTransaksi == 'dikirim')
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    Get.defaultDialog(
                      title: 'Pesanan Selesai',
                      middleText:
                          'Pastikan barang sudah diterima dengan baik. Lanjutkan?',
                      textConfirm: 'Ya, Selesai',
                      textCancel: 'Batal',
                      confirmTextColor: Colors.white,
                      onConfirm: () {
                        Get.back();
                        controller.updateStatus('selesai');
                      },
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8)),
                  ),
                  child: const Text('Pesanan Selesai'),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
