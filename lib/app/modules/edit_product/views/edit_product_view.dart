import 'dart:io';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/edit_product_controller.dart';

class EditProductView extends GetView<EditProductController> {
  const EditProductView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Edit Produk"),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_outline, color: Colors.red),
            onPressed: controller.confirmDelete,
          ),
        ],
      ),
      body: Form(
        key: controller.formKey,
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            _buildImagePicker(),
            const SizedBox(height: 24),
            TextFormField(
                controller: controller.nameC,
                decoration: const InputDecoration(labelText: 'Nama Produk'),
                validator: (v) => v!.isEmpty ? 'Tidak boleh kosong' : null),
            const SizedBox(height: 16),

            // --- VALIDATOR DIPERKUAT ---
            TextFormField(
              controller: controller.priceC,
              decoration: const InputDecoration(labelText: 'Harga'),
              keyboardType: TextInputType.number,
              validator: (v) {
                if (v == null || v.isEmpty) return 'Harga tidak boleh kosong';
                if (int.tryParse(v) == null) return 'Harga harus berupa angka';
                return null;
              },
            ),
            const SizedBox(height: 16),

            // --- VALIDATOR DIPERKUAT ---
            TextFormField(
              controller: controller.stockC,
              decoration: const InputDecoration(labelText: 'Stok'),
              keyboardType: TextInputType.number,
              validator: (v) {
                if (v == null || v.isEmpty) return 'Stok tidak boleh kosong';
                if (int.tryParse(v) == null) return 'Stok harus berupa angka';
                return null;
              },
            ),
            const SizedBox(height: 16),

            TextFormField(
                controller: controller.categoryC,
                decoration: const InputDecoration(labelText: 'Kategori')),
            const SizedBox(height: 16),
            TextFormField(
                controller: controller.descC,
                decoration: const InputDecoration(labelText: 'Deskripsi'),
                maxLines: 4),
            const SizedBox(height: 32),
            Obx(() => controller.isLoading.value
                ? const Center(child: CircularProgressIndicator())
                : ElevatedButton(
                    onPressed: controller.updateProduct,
                    child: const Text("Update Produk")))
          ],
        ),
      ),
    );
  }

  Widget _buildImagePicker() {
    return GestureDetector(
      onTap: controller.pickImage,
      child: Obx(() {
        return Container(
          height: 200,
          width: double.infinity,
          decoration: BoxDecoration(
            color: Colors.grey[200],
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.grey[400]!),
          ),
          child: controller.imageFile.value != null
              ? ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: kIsWeb
                      ? Image.network(
                          controller.imageFile.value!.path,
                          fit: BoxFit.cover,
                        )
                      : Image.file(
                          File(controller.imageFile.value!.path),
                          fit: BoxFit.cover,
                        ),
                )
              : (controller.product.urlFoto != null
                  ? ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.network(
                        controller.product.urlFoto!,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) =>
                            const Center(
                                child: Icon(Icons.broken_image,
                                    size: 50, color: Colors.grey)),
                      ),
                    )
                  : const Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.add_a_photo_outlined,
                              size: 50, color: Colors.grey),
                          SizedBox(height: 8),
                          Text("Ganti Foto Produk"),
                        ],
                      ),
                    )),
        );
      }),
    );
  }
}
