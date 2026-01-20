import 'dart:io';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/edit_product_controller.dart';

class EditProductView extends GetView<EditProductController> {
  const EditProductView({super.key});

  // Vibrant color palette
  static const Color _primaryRed = Color(0xFFD93636);
  static const Color _accentOrange = Color(0xFFF97316);
  static const Color _successGreen = Color(0xFF10B981);
  static const Color _infoBlue = Color(0xFF3B82F6);
  static const Color _darkText = Color(0xFF1F2937);
  static const Color _subtleGray = Color(0xFF6B7280);
  static const Color _lightBg = Color(0xFFF8FAFC);
  static const Color _dangerRed = Color(0xFFEF4444);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _lightBg,
      appBar: AppBar(
        title: const Text(
          "Edit Produk",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        backgroundColor: _primaryRed,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 8),
            child: IconButton(
              icon: const Icon(Icons.delete_outline_rounded),
              onPressed: controller.confirmDelete,
              style: IconButton.styleFrom(
                backgroundColor: Colors.white.withValues(alpha: 0.2),
              ),
            ),
          ),
        ],
      ),
      body: Form(
        key: controller.formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            // Image Picker Card
            _buildImagePicker(),
            const SizedBox(height: 24),

            // Form Section Header
            _buildSectionHeader("Informasi Produk", Icons.info_outline_rounded),
            const SizedBox(height: 16),

            // Form Card
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.06),
                    blurRadius: 16,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                children: [
                  _buildTextField(
                    controller: controller.nameC,
                    label: 'Nama Produk',
                    icon: Icons.shopping_bag_outlined,
                    validator: (v) => v!.isEmpty ? 'Tidak boleh kosong' : null,
                  ),
                  const SizedBox(height: 18),
                  Row(
                    children: [
                      Expanded(
                        child: _buildTextField(
                          controller: controller.priceC,
                          label: 'Harga (Rp)',
                          icon: Icons.attach_money_rounded,
                          keyboardType: TextInputType.number,
                          validator: (v) {
                            if (v == null || v.isEmpty) return 'Wajib diisi';
                            if (int.tryParse(v) == null) return 'Angka saja';
                            return null;
                          },
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: _buildTextField(
                          controller: controller.stockC,
                          label: 'Stok',
                          icon: Icons.inventory_outlined,
                          keyboardType: TextInputType.number,
                          validator: (v) {
                            if (v == null || v.isEmpty) return 'Wajib diisi';
                            if (int.tryParse(v) == null) return 'Angka saja';
                            return null;
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  const SizedBox(height: 18),
                  _buildCategoryDropdown(),
                  const SizedBox(height: 18),
                  _buildTextField(
                    controller: controller.descC,
                    label: 'Deskripsi Produk',
                    icon: Icons.description_outlined,
                    maxLines: 4,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 32),

            // Action Buttons
            _buildSubmitButton(),

            const SizedBox(height: 16),

            // Delete Button
            _buildDeleteButton(),

            const SizedBox(height: 24),
          ],
        ),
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
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
    int maxLines = 1,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      validator: validator,
      maxLines: maxLines,
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(color: _subtleGray),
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
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Colors.red, width: 1),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Colors.red, width: 2),
        ),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      ),
    );
  }

  Widget _buildCategoryDropdown() {
    final categories = [
      'Makanan',
      'Minuman',
      'Fashion',
      'Elektronik',
      'Kecantikan',
      'Lainnya',
    ];

    return Obx(() {
      final selected = controller.selectedCategory.value;
      // If selected category is not in the list, default to null (so user must pick one)
      final dropdownValue = categories.contains(selected) ? selected : null;

      return DropdownButtonFormField<String>(
        initialValue: dropdownValue,
        decoration: InputDecoration(
          labelText: 'Kategori',
          labelStyle: const TextStyle(color: _subtleGray),
          prefixIcon: Container(
            margin: const EdgeInsets.only(left: 12, right: 8),
            child: const Icon(Icons.category_outlined,
                color: _primaryRed, size: 22),
          ),
          prefixIconConstraints:
              const BoxConstraints(minWidth: 0, minHeight: 0),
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
        hint: const Text('Pilih Kategori'),
        items: categories
            .map((category) => DropdownMenuItem(
                  value: category,
                  child: Text(category),
                ))
            .toList(),
        onChanged: (value) {
          if (value != null) {
            controller.selectedCategory.value = value;
            controller.categoryC.text = value;
          }
        },
        validator: (value) =>
            value == null || value.isEmpty ? 'Pilih kategori' : null,
      );
    });
  }

  Widget _buildImagePicker() {
    return GestureDetector(
      onTap: controller.pickImage,
      child: Obx(() {
        final hasNewImage = controller.imageFile.value != null;
        final hasExistingImage = controller.product.urlFoto != null;
        final hasImage = hasNewImage || hasExistingImage;

        return Container(
          height: 200,
          width: double.infinity,
          decoration: BoxDecoration(
            gradient: hasImage
                ? null
                : LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      _infoBlue.withValues(alpha: 0.1),
                      _primaryRed.withValues(alpha: 0.08),
                    ],
                  ),
            color: hasImage ? Colors.grey[100] : null,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color:
                  hasImage ? _successGreen : _infoBlue.withValues(alpha: 0.3),
              width: 2,
              strokeAlign: BorderSide.strokeAlignOutside,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.06),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: hasNewImage
              ? _buildNewImagePreview()
              : (hasExistingImage
                  ? _buildExistingImagePreview()
                  : _buildImagePlaceholder()),
        );
      }),
    );
  }

  Widget _buildNewImagePreview() {
    return Stack(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(18),
          child: kIsWeb
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: _successGreen.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: const Icon(Icons.image_rounded,
                            size: 40, color: _successGreen),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        controller.imageFile.value!.name,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: _successGreen,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                )
              : Image.file(
                  File(controller.imageFile.value!.path),
                  fit: BoxFit.cover,
                  width: double.infinity,
                  height: double.infinity,
                ),
        ),
        // Change image badge
        _buildChangeImageBadge(),
      ],
    );
  }

  Widget _buildExistingImagePreview() {
    return Stack(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(18),
          child: Image.network(
            controller.product.urlFoto!,
            fit: BoxFit.cover,
            width: double.infinity,
            height: double.infinity,
            errorBuilder: (context, error, stackTrace) => Container(
              color: Colors.grey[200],
              child: const Center(
                child: Icon(Icons.broken_image_rounded,
                    size: 48, color: Colors.grey),
              ),
            ),
          ),
        ),
        // Change image badge
        _buildChangeImageBadge(),
      ],
    );
  }

  Widget _buildChangeImageBadge() {
    return Positioned(
      bottom: 12,
      right: 12,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [_primaryRed, _accentOrange],
          ),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: _primaryRed.withValues(alpha: 0.4),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.edit_rounded, color: Colors.white, size: 16),
            SizedBox(width: 6),
            Text(
              "Ganti",
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildImagePlaceholder() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  _infoBlue.withValues(alpha: 0.15),
                  _primaryRed.withValues(alpha: 0.1),
                ],
              ),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Icon(
              Icons.add_a_photo_rounded,
              size: 40,
              color: _infoBlue,
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            "Tambah Foto Produk",
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: _darkText,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            "Ketuk untuk memilih gambar",
            style: TextStyle(
              color: _subtleGray,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSubmitButton() {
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
                controller.isLoading.value ? null : controller.updateProduct,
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
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                      strokeWidth: 3,
                    ),
                  )
                : const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.save_rounded, size: 22),
                      SizedBox(width: 10),
                      Text(
                        "Simpan Perubahan",
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
          ),
        ));
  }

  Widget _buildDeleteButton() {
    return OutlinedButton(
      onPressed: controller.confirmDelete,
      style: OutlinedButton.styleFrom(
        foregroundColor: _dangerRed,
        side: const BorderSide(color: _dangerRed, width: 1.5),
        padding: const EdgeInsets.symmetric(vertical: 16),
        minimumSize: const Size(double.infinity, 56),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
      ),
      child: const Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.delete_outline_rounded, size: 22),
          SizedBox(width: 10),
          Text(
            "Hapus Produk",
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
