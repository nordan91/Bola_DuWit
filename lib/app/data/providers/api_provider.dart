import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:get_storage/get_storage.dart';
import 'package:http/http.dart' as http;
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

// Helper function untuk decode JSON dengan aman
dynamic _safeJsonDecode(String body) {
  try {
    return json.decode(body);
  } catch (e) {
    if (kDebugMode) {
      print("Failed to decode JSON: $e");
    }
    // Mengembalikan map error yang konsisten
    return {'success': false, 'message': 'Respons server tidak valid.'};
  }
}

class ApiProvider extends GetxService {
  final String _baseUrl = "https://bola-duwit.my.id/api/";
  final box = GetStorage();

  Map<String, String> _getHeaders() {
    String? token = box.read('token');
    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  Map<String, String> _getMultipartHeaders() {
    String? token = box.read('token');
    return {
      'Accept': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  Future<Response> postData(String endpoint, Map<String, dynamic> body) async {
    try {
      final response = await http
          .post(Uri.parse(_baseUrl + endpoint),
              headers: _getHeaders(), body: json.encode(body))
          .timeout(const Duration(seconds: 10));
      return Response(
          body: _safeJsonDecode(response.body),
          statusCode: response.statusCode);
    } on TimeoutException {
      return Response(
          statusCode: 408,
          statusText: 'Server tidak merespons (timeout).',
          body: {});
    } on SocketException {
      return Response(
          statusCode: 503, statusText: 'Tidak ada koneksi internet.', body: {});
    } catch (e) {
      return Response(
          statusCode: 500, statusText: 'Terjadi kesalahan: $e', body: {});
    }
  }

  Future<Response> getData(String endpoint) async {
    try {
      final response = await http
          .get(Uri.parse(_baseUrl + endpoint), headers: _getHeaders())
          .timeout(const Duration(seconds: 10));
      return Response(
          body: _safeJsonDecode(response.body),
          statusCode: response.statusCode);
    } on TimeoutException {
      return Response(
          statusCode: 408,
          statusText: 'Server tidak merespons (timeout).',
          body: {});
    } on SocketException {
      return Response(
          statusCode: 503, statusText: 'Tidak ada koneksi internet.', body: {});
    } catch (e) {
      return Response(
          statusCode: 500, statusText: 'Terjadi kesalahan: $e', body: {});
    }
  }

  Future<Response> putData(String endpoint, Map<String, dynamic> body) async {
    try {
      final response = await http
          .put(Uri.parse(_baseUrl + endpoint),
              headers: _getHeaders(), body: json.encode(body))
          .timeout(const Duration(seconds: 10));
      return Response(
          body: _safeJsonDecode(response.body),
          statusCode: response.statusCode);
    } on TimeoutException {
      return Response(
          statusCode: 408,
          statusText: 'Server tidak merespons (timeout).',
          body: {});
    } on SocketException {
      return Response(
          statusCode: 503, statusText: 'Tidak ada koneksi internet.', body: {});
    } catch (e) {
      return Response(
          statusCode: 500, statusText: 'Terjadi kesalahan: $e', body: {});
    }
  }

  Future<Response> deleteData(String endpoint) async {
    try {
      final response = await http
          .delete(Uri.parse(_baseUrl + endpoint), headers: _getHeaders())
          .timeout(const Duration(seconds: 10));
      return Response(
          body: _safeJsonDecode(response.body),
          statusCode: response.statusCode);
    } on TimeoutException {
      return Response(
          statusCode: 408,
          statusText: 'Server tidak merespons (timeout).',
          body: {});
    } on SocketException {
      return Response(
          statusCode: 503, statusText: 'Tidak ada koneksi internet.', body: {});
    } catch (e) {
      return Response(
          statusCode: 500, statusText: 'Terjadi kesalahan: $e', body: {});
    }
  }

  Future<Response> _multipartRequest(
      String method, String endpoint, Map<String, String> fields,
      {XFile? imageFile}) async {
    try {
      var request =
          http.MultipartRequest(method, Uri.parse(_baseUrl + endpoint));
      request.headers.addAll(_getMultipartHeaders());
      request.fields.addAll(fields);

      if (imageFile != null) {
        try {
          if (!kIsWeb) {
            // Mobile: use File path
            request.files.add(await http.MultipartFile.fromPath(
              'url_foto',
              imageFile.path,
              filename: imageFile.name,
            ));
          } else {
            // Web: convert to bytes
            var bytes = await imageFile.readAsBytes();
            request.files.add(http.MultipartFile.fromBytes(
              'url_foto',
              bytes,
              filename: imageFile.name,
            ));
          }
        } catch (fileError) {
          return Response(
              statusCode: 400,
              statusText: 'Failed to process image file: $fileError',
              body: {});
        }
      }

      var streamedResponse =
          await request.send().timeout(const Duration(seconds: 10));
      var response = await http.Response.fromStream(streamedResponse);

      return Response(
          body: _safeJsonDecode(response.body),
          statusCode: response.statusCode);
    } on TimeoutException {
      return Response(
          statusCode: 408,
          statusText: 'Server tidak merespons (timeout).',
          body: {});
    } on SocketException {
      return Response(
          statusCode: 503, statusText: 'Tidak ada koneksi internet.', body: {});
    } catch (e) {
      return Response(
          statusCode: 500, statusText: 'Terjadi kesalahan: $e', body: {});
    }
  }

  // --- AUTH & USER ACCOUNT ---
  Future<Response> login(String email, String password) =>
      postData('users/login', {'email': email, 'kata_sandi': password});
  Future<Response> register(
          String name, String email, String password, String role,
          {String? phone}) =>
      postData('users', {
        'nama': name,
        'email': email,
        'kata_sandi': password,
        'role': role,
        'nomor_hp': phone
      });
  Future<Response> forgotPassword(String email) =>
      postData('users/forgot-password', {'email': email});
  Future<Response> changePassword(String oldPassword, String newPassword) =>
      postData('users/change-password',
          {'old_password': oldPassword, 'new_password': newPassword});
  Future<Response> resetPassword(
          String email, String token, String newPassword) =>
      postData('users/reset-password',
          {'email': email, 'token': token, 'new_password': newPassword});
  Future<Response> getUserProfile() => getData('user/profile');
  Future<Response> updateUserProfile(Map<String, dynamic> body) =>
      putData('user/profile', body);

  // --- PRODUCTS ---
  Future<Response> getGuestProducts() => getData('produk');
  Future<Response> getUmkmProducts() => getData('produk');
  Future<Response> getProductDetail(String productId) =>
      getData('produk/$productId');
  Future<Response> getProductsByStore(String umkmId) =>
      getData('produk?umkm_id=$umkmId');
  Future<Response> createProduct(Map<String, String> fields,
          {XFile? imageFile}) =>
      _multipartRequest('POST', 'produk', fields, imageFile: imageFile);
  Future<Response> updateProduct(String productId, Map<String, String> fields,
      {XFile? imageFile}) {
    fields['_method'] = 'PUT';
    return _multipartRequest('POST', 'produk/$productId', fields,
        imageFile: imageFile);
  }

  Future<Response> deleteProduct(String productId) =>
      deleteData('produk/$productId');

  // --- UMKM ---
  Future<Response> getUmkmProfile() => getData('umkm/profile');
  Future<Response> createUmkmProfile(Map<String, dynamic> body) =>
      postData('umkm/profile', body);
  Future<Response> updateUmkmProfile(Map<String, dynamic> body) =>
      putData('umkm/profile', body);
  Future<Response> toggleStoreStatus() => postData('umkm/toggle-store', {});

  // --- CART ---
  Future<Response> getCartItems() => getData('cart');
  Future<Response> addToCart(String productId, int quantity) =>
      postData('cart', {'produk_id': productId, 'quantity': quantity});
  Future<Response> updateCartItem(String cartId, int quantity) =>
      _patchData('cart/$cartId', {'quantity': quantity});
  Future<Response> removeCartItem(String cartId) => deleteData('cart/$cartId');

  Future<Response> createTransaction(
      String address, String paymentMethod) async {
    return postData('transaksi', {
      'alamat_pengiriman': address,
      'metode_pembayaran': paymentMethod,
    });
  }

  Future<Response> getUserTransactions() => getData('transaksi');
  Future<Response> getTransactionDetail(String id) => getData('transaksi/$id');
  Future<Response> getTransactionWhatsapp(String id) =>
      getData('transaksi/$id/whatsapp');

  Future<Response> _patchData(
      String endpoint, Map<String, dynamic> body) async {
    try {
      final response = await http
          .patch(Uri.parse(_baseUrl + endpoint),
              headers: _getHeaders(), body: json.encode(body))
          .timeout(const Duration(seconds: 10));
      return Response(
          body: _safeJsonDecode(response.body),
          statusCode: response.statusCode);
    } on TimeoutException {
      return Response(
          statusCode: 408,
          statusText: 'Server tidak merespons (timeout).',
          body: {});
    } on SocketException {
      return Response(
          statusCode: 503, statusText: 'Tidak ada koneksi internet.', body: {});
    } catch (e) {
      return Response(
          statusCode: 500, statusText: 'Terjadi kesalahan: $e', body: {});
    }
  }
}

class Response {
  final dynamic body;
  final int statusCode;
  final String? statusText;

  Response({this.body, required this.statusCode, this.statusText});
  bool get isOk => statusCode >= 200 && statusCode < 300;
}
