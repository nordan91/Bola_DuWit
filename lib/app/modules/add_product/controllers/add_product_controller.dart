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
    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.all(16),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(16),
            topRight: Radius.circular(16),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              "Pilih Sumber Foto",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            ListTile(
              leading: const Icon(Icons.camera_alt),
              title: const Text("Kamera"),
              onTap: () {
                Get.back();
                _getImage(ImageSource.camera);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text("Galeri"),
              onTap: () {
                Get.back();
                _getImage(ImageSource.gallery);
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _getImage(ImageSource source) async {
    try {
      final picker = ImagePicker();
      final pickedFile = await picker.pickImage(source: source);
      if (pickedFile != null) {
        imageFile.value = pickedFile;
        print("Image picked: ${pickedFile.path}");
      } else {
        print("No image selected");
      }
    } catch (e) {
      print("Error picking image: $e");
      Get.snackbar("Error", "Gagal mengambil gambar: $e");
    }
  }

  Future<void> createProduct() async {
    print("Create Product called");
    if (formKey.currentState!.validate()) {
      print("Form valid");
      isLoading.value = true;
      final body = {
        "nama_produk": nameC.text,
        "deskripsi": descC.text,
        "harga": priceC.text,
        "stok": stockC.text,
        "kategori": categoryC.text,
      };

      try {
        final response =
            await apiProvider.createProduct(body, imageFile: imageFile.value);

        if (_isClosed) return;

        isLoading.value = false;

        if (kDebugMode) {
          print("===== RESPONSE FROM CREATE PRODUCT API =====");
          print("Status Code: ${response.statusCode}");
          print("Body: ${response.body}");
          print("==========================================");
        }

        if (response.isOk && response.body['success'] == true) {
          Get.back(result: true);
          Get.snackbar("Sukses", "Produk berhasil ditambahkan.");
        } else {
          String errorMessage = "Gagal menambahkan produk.";
          if (response.body != null && response.body['message'] != null) {
            errorMessage = response.body['message'];
          }
          Get.snackbar("Gagal", errorMessage);
        }
      } catch (e) {
        isLoading.value = false;
        print("Error creating product: $e");
        Get.snackbar("Error", "Terjadi kesalahan: $e");
      }
    } else {
      print("Form invalid");
      Get.snackbar("Peringatan", "Mohon lengkapi semua data yang wajib diisi");
    }
  }
}
