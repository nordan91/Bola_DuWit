import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../data/models/saved_address_model.dart';
import '../../../data/providers/api_provider.dart';
import '../../../widgets/app_snackbar.dart';

class AddressController extends GetxController {
  final ApiProvider _apiProvider = Get.find<ApiProvider>();

  final addresses = <SavedAddress>[].obs;
  final isLoading = true.obs;
  final isSaving = false.obs;
  final selectedAddress = Rx<SavedAddress?>(null);

  // Observable trigger for location updates - used to force UI refresh
  final locationUpdateTrigger = 0.obs;

  // Form controllers
  final namaController = TextEditingController();
  final teleponController = TextEditingController();
  final alamatController = TextEditingController();
  final detailController = TextEditingController();
  final latitudeController = TextEditingController();
  final longitudeController = TextEditingController();
  final selectedLabel = Rx<String?>(null);
  final isPrimary = false.obs;

  // Edit mode
  SavedAddress? editingAddress;

  @override
  void onInit() {
    super.onInit();
    loadAddresses();
  }

  @override
  void onClose() {
    namaController.dispose();
    teleponController.dispose();
    alamatController.dispose();
    detailController.dispose();
    latitudeController.dispose();
    longitudeController.dispose();
    super.onClose();
  }

  Future<void> loadAddresses() async {
    isLoading.value = true;
    try {
      final response = await _apiProvider.getAddresses();

      if (response.isOk && response.body != null) {
        final data = response.body['data'];
        if (data is List) {
          addresses.value =
              data.map((json) => SavedAddress.fromJson(json)).toList();

          // Auto-select primary or first address
          if (selectedAddress.value == null && addresses.isNotEmpty) {
            selectedAddress.value = addresses.firstWhere(
              (a) => a.isPrimary,
              orElse: () => addresses.first,
            );
          }
        }
      } else {
        AppSnackbar.error(response.body?['message'] ?? 'Gagal memuat alamat');
      }
    } catch (e) {
      AppSnackbar.error('Terjadi kesalahan: $e');
    } finally {
      isLoading.value = false;
    }
  }

  void selectAddress(SavedAddress address) {
    selectedAddress.value = address;
  }

  void prepareForNewAddress() {
    editingAddress = null;
    namaController.clear();
    teleponController.clear();
    alamatController.clear();
    detailController.clear();
    latitudeController.clear();
    longitudeController.clear();
    selectedLabel.value = null;
    isPrimary.value = addresses.isEmpty; // First address is always primary
  }

  void prepareForEdit(SavedAddress address) {
    editingAddress = address;
    namaController.text = address.nama;
    teleponController.text = address.telepon;
    alamatController.text = address.alamatLengkap;
    detailController.text = address.detailLainnya ?? '';
    latitudeController.text = address.latitude?.toString() ?? '';
    longitudeController.text = address.longitude?.toString() ?? '';
    selectedLabel.value = address.label;
    isPrimary.value = address.isPrimary;
  }

  void updateLocationFromMap(double lat, double lng) {
    latitudeController.text = lat.toString();
    longitudeController.text = lng.toString();
    // Trigger observable for Obx rebuild
    locationUpdateTrigger.value++;
    // Force GetBuilder refresh
    update();
    AppSnackbar.success('Lokasi berhasil dipilih!');
  }

  Future<bool> saveAddress() async {
    // Validation
    if (namaController.text.trim().isEmpty) {
      AppSnackbar.error('Nama penerima harus diisi');
      return false;
    }
    if (teleponController.text.trim().isEmpty) {
      AppSnackbar.error('Nomor telepon harus diisi');
      return false;
    }
    if (alamatController.text.trim().isEmpty) {
      AppSnackbar.error('Alamat harus diisi');
      return false;
    }

    isSaving.value = true;

    final body = {
      'nama': namaController.text.trim(),
      'telepon': teleponController.text.trim(),
      'alamat_lengkap': alamatController.text.trim(),
      'detail_lainnya': detailController.text.trim().isNotEmpty
          ? detailController.text.trim()
          : null,
      'latitude': latitudeController.text.isNotEmpty
          ? double.tryParse(latitudeController.text)
          : null,
      'longitude': longitudeController.text.isNotEmpty
          ? double.tryParse(longitudeController.text)
          : null,
      'label': selectedLabel.value,
      'is_primary': isPrimary.value,
    };

    try {
      final response = editingAddress != null
          ? await _apiProvider.updateAddress(editingAddress!.id, body)
          : await _apiProvider.addAddress(body);

      if (response.isOk) {
        await loadAddresses();

        // Select the newly saved/updated address
        if (response.body?['data'] != null) {
          final savedData = response.body['data'];
          final savedId = savedData['id']?.toString();
          if (savedId != null) {
            selectedAddress.value = addresses.firstWhere(
              (a) => a.id == savedId,
              orElse: () => addresses.isNotEmpty
                  ? addresses.first
                  : selectedAddress.value!,
            );
          }
        }

        return true;
      } else {
        AppSnackbar.error(
            response.body?['message'] ?? 'Gagal menyimpan alamat');
        return false;
      }
    } catch (e) {
      AppSnackbar.error('Terjadi kesalahan: $e');
      return false;
    } finally {
      isSaving.value = false;
    }
  }

  Future<bool> deleteAddress(String id) async {
    try {
      final response = await _apiProvider.deleteAddress(id);

      if (response.isOk) {
        await loadAddresses();

        // Reset selection if deleted address was selected
        if (selectedAddress.value?.id == id) {
          selectedAddress.value = addresses.isNotEmpty ? addresses.first : null;
        }

        return true;
      } else {
        AppSnackbar.error(
            response.body?['message'] ?? 'Gagal menghapus alamat');
        return false;
      }
    } catch (e) {
      AppSnackbar.error('Terjadi kesalahan: $e');
      return false;
    }
  }

  Future<void> setPrimaryAddressById(String id) async {
    try {
      final response = await _apiProvider.setPrimaryAddress(id);

      if (response.isOk) {
        await loadAddresses();
        AppSnackbar.success('Alamat utama berhasil diubah');
      } else {
        AppSnackbar.error(
            response.body?['message'] ?? 'Gagal mengubah alamat utama');
      }
    } catch (e) {
      AppSnackbar.error('Terjadi kesalahan: $e');
    }
  }
}
