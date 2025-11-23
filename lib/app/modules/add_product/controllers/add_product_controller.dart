import 'package:bola_duwit/app/data/providers/api_provider.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

class AddProductController extends GetxController {
  final ApiProvider apiProvider = Get.find<ApiProvider>();
  final formKey = GlobalKey<FormState>();

  final nameC = TextEditingController();
  final descC = TextEditingController();
  final priceC = TextEditingController();
  final stockC = TextEditingController();
  final categoryC = TextEditingController();

  final isLoading = false.obs;
  final imageFile = Rx<XFile?>(null);
  var _isClosed = false;

  @override
  void onClose() {
    _isClosed = true;
    nameC.dispose();
    descC.dispose();
    priceC.dispose();
    stockC.dispose();
    categoryC.dispose();
    super.onClose();
  }

  Future<void> pickImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      imageFile.value = pickedFile;
    }
  }

  Future<void> createProduct() async {
    if (formKey.currentState!.validate()) {
      isLoading.value = true;
      final body = {
        "nama_produk": nameC.text,
        "deskripsi": descC.text,
        "harga": priceC.text,
        "stok": stockC.text,
        "kategori": categoryC.text,
      };

      final response = await apiProvider.createProduct(body, imageFile: imageFile.value);

      if (_isClosed) return; // Prevent UI updates if controller is disposed

      isLoading.value = false;

      // --- DEBUGGING LINES ---
      if (kDebugMode) {
        print("===== RESPONSE FROM CREATE PRODUCT API =====");
        print("Status Code: ${response.statusCode}");
        print("Body: ${response.body}");
        print("==========================================");
      }
      // --- END DEBUGGING ---

      if (response.isOk && response.body['success'] == true) {
        Get.back(result: true);
        Get.snackbar("Sukses", "Produk berhasil ditambahkan.");
      } else {
        // Tampilkan pesan error dari server jika ada
        String errorMessage = "Gagal menambahkan produk.";
        if (response.body != null && response.body['message'] != null) {
          errorMessage = response.body['message'];
        }
        Get.snackbar("Gagal", errorMessage);
      }
    }
  }
}
