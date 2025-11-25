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
}
