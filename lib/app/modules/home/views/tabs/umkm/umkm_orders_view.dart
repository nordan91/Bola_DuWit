import 'package:bola_duwit/app/modules/home/controllers/umkm_orders_controller.dart';
import 'package:bola_duwit/app/routes/app_pages.dart';
import 'package:bola_duwit/app/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

class UmkmOrdersView extends StatelessWidget {
  const UmkmOrdersView({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(UmkmOrdersController());

    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        backgroundColor: AppTheme.primaryColor,
        elevation: 0,
        titleSpacing: 0,
        automaticallyImplyLeading: false,
        title: Padding(
          padding: const EdgeInsets.only(left: 16.0),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(25),
              border: Border.all(color: Colors.transparent),
            ),
            child: Row(
              children: [
                Icon(Icons.search, color: Colors.grey[600], size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    onChanged: (value) => controller.searchQuery.value = value,
                    decoration: InputDecoration(
                      hintText: 'Cari pesanan...',
                      hintStyle:
                          TextStyle(color: Colors.grey[600], fontSize: 14),
                      border: InputBorder.none,
                      isDense: true,
                      contentPadding: EdgeInsets.zero,
                    ),
                    style: const TextStyle(fontSize: 14),
                  ),
                ),
              ],
            ),
          ),
        ),
        actions: const [SizedBox(width: 16)],
      ),
      body: Column(
        children: [
          // Filter Section
          Container(
            color: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Obx(() {
                final statuses = [
                  'Semua Status',
                  'Menunggu',
                  'Diproses',
                  'Dikirim',
                  'Selesai',
                  'Dibatalkan'
                ];
                return Row(
                  children: statuses.map((status) {
                    final isSelected =
                        controller.selectedStatus.value == status;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: FilterChip(
                        label: Text(status),
                        selected: isSelected,
                        onSelected: (selected) {
                          controller.selectedStatus.value = status;
                        },
                        backgroundColor: Colors.grey[100],
                        selectedColor:
                            AppTheme.primaryColor.withValues(alpha: 0.1),
                        labelStyle: TextStyle(
                          color: isSelected
                              ? AppTheme.primaryColor
                              : Colors.grey[700],
                          fontSize: 12,
                          fontWeight:
                              isSelected ? FontWeight.bold : FontWeight.normal,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                          side: BorderSide(
                            color: isSelected
                                ? AppTheme.primaryColor
                                : Colors.transparent,
                          ),
                        ),
                        showCheckmark: false,
                      ),
                    );
                  }).toList(),
                );
              }),
            ),
          ),

          // Order List
          Expanded(
            child: Obx(() {
              if (controller.isLoading.value) {
                return const Center(child: CircularProgressIndicator());
              }

              if (controller.filteredOrders.isEmpty) {
                return RefreshIndicator(
                  onRefresh: controller.fetchOrders,
                  child: ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    children: [
                      SizedBox(height: Get.height * 0.2),
                      Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(24),
                              decoration: BoxDecoration(
                                color: Colors.grey[100],
                                shape: BoxShape.circle,
                              ),
                              child: Icon(Icons.search_off_outlined,
                                  size: 64, color: Colors.grey[400]),
                            ),
                            const SizedBox(height: 24),
                            Text('Tidak ada pesanan ditemukan',
                                style: TextStyle(
                                    color: Colors.grey[800],
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold)),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              }

              return RefreshIndicator(
                onRefresh: controller.fetchOrders,
                child: ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: controller.filteredOrders.length,
                  separatorBuilder: (context, index) =>
                      const SizedBox(height: 16),
                  itemBuilder: (context, index) {
                    final order = controller.filteredOrders[index];
                    return Card(
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                          side: BorderSide(color: Colors.grey.shade200)),
                      child: InkWell(
                        onTap: () async {
                          final result = await Get.toNamed(
                              Routes.umkmOrderDetail,
                              arguments: {
                                'order': order,
                                'umkmId': controller.currentUmkmId
                              });
                          // Refresh orders if changes were made in detail page
                          if (result == true) {
                            controller.fetchOrders();
                          }
                        },
                        borderRadius: BorderRadius.circular(16),
                        child: Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Header: Date & Status
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Row(
                                    children: [
                                      Icon(Icons.calendar_today_outlined,
                                          size: 14, color: Colors.grey[600]),
                                      const SizedBox(width: 6),
                                      Text(
                                        _formatDate(order.tanggalTransaksi),
                                        style: TextStyle(
                                            color: Colors.grey[600],
                                            fontSize: 12,
                                            fontWeight: FontWeight.w500),
                                      ),
                                    ],
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 10, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: controller
                                          .getStatusColor(
                                              order.statusTransaksi ?? '')
                                          .withValues(alpha: 0.1),
                                      borderRadius: BorderRadius.circular(20),
                                      border: Border.all(
                                          color: controller
                                              .getStatusColor(
                                                  order.statusTransaksi ?? '')
                                              .withValues(alpha: 0.2)),
                                    ),
                                    child: Text(
                                      order.statusTransaksi?.toUpperCase() ??
                                          'UNKNOWN',
                                      style: TextStyle(
                                        color: controller.getStatusColor(
                                            order.statusTransaksi ?? ''),
                                        fontWeight: FontWeight.bold,
                                        fontSize: 10,
                                        letterSpacing: 0.5,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const Divider(height: 24),

                              // Customer Info
                              if (order.user != null) ...[
                                Row(
                                  children: [
                                    CircleAvatar(
                                      radius: 12,
                                      backgroundColor: AppTheme.primaryColor
                                          .withValues(alpha: 0.1),
                                      child: Text(
                                        order.user?.nama?[0].toUpperCase() ??
                                            'U',
                                        style: const TextStyle(
                                            fontSize: 10,
                                            color: AppTheme.primaryColor,
                                            fontWeight: FontWeight.bold),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          order.user?.nama ?? 'Pelanggan',
                                          style: const TextStyle(
                                              fontWeight: FontWeight.bold,
                                              fontSize: 14),
                                        ),
                                        if (order.user?.nomorHp != null)
                                          Text(
                                            order.user!.nomorHp!,
                                            style: TextStyle(
                                                fontSize: 12,
                                                color: Colors.grey[500]),
                                          ),
                                      ],
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 16),
                              ],

                              // Product List
                              if (order.details != null)
                                ...order.details!
                                    .where((detail) =>
                                        detail.produk?.umkmId ==
                                        controller.currentUmkmId)
                                    .map((detail) => Padding(
                                          padding: const EdgeInsets.only(
                                              bottom: 12.0),
                                          child: Row(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              ClipRRect(
                                                borderRadius:
                                                    BorderRadius.circular(8),
                                                child: Image.network(
                                                  detail.produk?.urlFoto ?? '',
                                                  width: 60,
                                                  height: 60,
                                                  fit: BoxFit.cover,
                                                  errorBuilder: (context, error,
                                                          stackTrace) =>
                                                      Container(
                                                    width: 60,
                                                    height: 60,
                                                    color: Colors.grey[100],
                                                    child: Icon(
                                                        Icons
                                                            .image_not_supported,
                                                        size: 24,
                                                        color:
                                                            Colors.grey[400]),
                                                  ),
                                                ),
                                              ),
                                              const SizedBox(width: 12),
                                              Expanded(
                                                child: Column(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  children: [
                                                    Text(
                                                      detail.produk
                                                              ?.namaProduk ??
                                                          'Produk',
                                                      style: const TextStyle(
                                                          fontWeight:
                                                              FontWeight.w600,
                                                          fontSize: 14),
                                                      maxLines: 2,
                                                      overflow:
                                                          TextOverflow.ellipsis,
                                                    ),
                                                    const SizedBox(height: 4),
                                                    Text(
                                                      '${detail.jumlah} x ${NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0).format(double.tryParse(detail.hargaSatuan ?? '0') ?? 0)}',
                                                      style: TextStyle(
                                                          color:
                                                              Colors.grey[600],
                                                          fontSize: 12),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            ],
                                          ),
                                        )),

                              const Divider(height: 24),

                              // Total & Payment Method
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text('Total Belanja',
                                          style: TextStyle(
                                              fontSize: 12,
                                              color: Colors.grey[600])),
                                      const SizedBox(height: 4),
                                      Text(
                                        NumberFormat.currency(
                                                locale: 'id_ID',
                                                symbol: 'Rp ',
                                                decimalDigits: 0)
                                            .format(double.tryParse(
                                                    order.totalHarga ?? '0') ??
                                                0),
                                        style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                            color: AppTheme.primaryColor,
                                            fontSize: 16),
                                      ),
                                    ],
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 8, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: Colors.grey[100],
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    child: Text(
                                      order.metodePembayaran?.toUpperCase() ??
                                          'COD',
                                      style: TextStyle(
                                          fontSize: 10,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.grey[700]),
                                    ),
                                  )
                                ],
                              ),

                              const SizedBox(height: 20),

                              // Action Buttons based on status
                              // Action Buttons based on status
                              if (order.statusTransaksi == 'menunggu')
                                SizedBox(
                                  width: double.infinity,
                                  child: ElevatedButton(
                                    onPressed: () => controller.updateStatus(
                                        order.id!, 'Diproses'),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.blue,
                                      foregroundColor: Colors.white,
                                      shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(8)),
                                    ),
                                    child: const Text('Proses Pesanan'),
                                  ),
                                )
                              else if (order.statusTransaksi == 'diproses')
                                SizedBox(
                                  width: double.infinity,
                                  child: ElevatedButton(
                                    onPressed: () => controller.updateStatus(
                                        order.id!, 'Dikirim'),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.purple,
                                      foregroundColor: Colors.white,
                                      shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(8)),
                                    ),
                                    child: const Text('Kirim Pesanan'),
                                  ),
                                )
                              else if (order.statusTransaksi == 'dikirim')
                                Container(
                                  width: double.infinity,
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: Colors.orange.withValues(alpha: 0.1),
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(
                                        color: Colors.orange
                                            .withValues(alpha: 0.3)),
                                  ),
                                  child: const Text(
                                    'Menunggu konfirmasi selesai dari pembeli/admin',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                        color: Colors.orange, fontSize: 12),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              );
            }),
          ),
        ],
      ),
    );
  }

  String _formatDate(String? dateStr) {
    if (dateStr == null) return '-';
    try {
      final date = DateTime.parse(dateStr);
      return DateFormat('dd MMM yyyy, HH:mm').format(date);
    } catch (e) {
      return dateStr;
    }
  }
}
