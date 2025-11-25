import 'package:bola_duwit/app/data/models/product_model.dart';
import 'package:bola_duwit/app/modules/home/controllers/home_controller.dart';
import 'package:bola_duwit/app/routes/app_pages.dart';
import 'package:bola_duwit/app/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

class ProductCard extends StatelessWidget {
  final Product product;
  const ProductCard({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    // Dapatkan HomeController untuk memeriksa role
    final HomeController homeController = Get.find<HomeController>();

    final currencyFormatter =
        NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);
    final price = double.tryParse(product.harga) ?? 0.0;

    return Card(
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      elevation: 2,
      child: InkWell(
        onTap: () async {
          // Jika role adalah umkm, pergi ke halaman edit
          if (homeController.userRole.value == 'umkm') {
            final result =
                await Get.toNamed(Routes.editProduct, arguments: product);
            // Jika kembali dengan result 'true', refresh daftar produk
            if (result == true) {
              homeController.fetchUmkmProducts();
            }
          } else {
            // Jika role adalah guest, pergi ke halaman detail publik
            Get.toNamed(Routes.productDetail, arguments: product.id);
          }
        },
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Container(
                color: Colors.grey[200],
                child: product.urlFoto != null
                    ? Builder(
                        builder: (context) {
                          // Debug: print the image URL
                          debugPrint('Loading image: ${product.urlFoto}');
                          return Image.network(
                            product.urlFoto!,
                            fit: BoxFit.cover,
                            width: double.infinity,
                            headers: const {
                              'Accept': '*/*',
                            },
                            loadingBuilder: (context, child, loadingProgress) {
                              if (loadingProgress == null) return child;
                              return Container(
                                color: Colors.grey[100],
                                child: const Center(
                                  child: SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(
                                        strokeWidth: 2),
                                  ),
                                ),
                              );
                            },
                            errorBuilder: (context, error, stackTrace) {
                              debugPrint(
                                  'Image load error for ${product.urlFoto}: $error');
                              return Container(
                                color: Colors.grey[200],
                                child: const Center(
                                  child: Icon(Icons.image_not_supported,
                                      color: Colors.grey, size: 40),
                                ),
                              );
                            },
                          );
                        },
                      )
                    : const Center(
                        child: Icon(Icons.image_not_supported,
                            color: Colors.grey)),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.namaProduk,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    currencyFormatter.format(price),
                    style: const TextStyle(
                        color: AppTheme.primaryColor,
                        fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            )
          ],
        ),
      ),
    );
  }
}
