import 'dart:async';
import 'package:bola_duwit/app/data/providers/api_provider.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import '../../../routes/app_pages.dart';

class LoginController extends GetxController {
  final ApiProvider apiProvider = Get.find<ApiProvider>();
  final box = GetStorage();

  final formKey = GlobalKey<FormState>();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  var isLoading = false.obs;
  var isPasswordHidden = true.obs;

  @override
  void onInit() {
    super.onInit();
    isLoading.value = false;
  }

  void _showErrorSnackbar(String message, {int? statusCode}) {
    // Always stop loading first
    isLoading.value = false;

    String title = 'Gagal Masuk';
    Color backgroundColor = Colors.red;
    IconData icon = Icons.error_outline;

    final lowerMessage = message.toLowerCase();

    // === AKUN STATUS ERRORS ===
    if (lowerMessage.contains('ditangguhkan') ||
        lowerMessage.contains('suspended') ||
        lowerMessage.contains('banned')) {
      title = '🚫 Akun Ditangguhkan';
      backgroundColor = const Color(0xFFE53935);
      icon = Icons.block;
    } else if (lowerMessage.contains('ditolak') ||
        lowerMessage.contains('rejected')) {
      title = '❌ Akun Ditolak';
      backgroundColor = const Color(0xFFFF5722);
      icon = Icons.cancel_outlined;
    } else if (lowerMessage.contains('belum disetujui') ||
        lowerMessage.contains('pending') ||
        lowerMessage.contains('menunggu')) {
      title = '⏳ Akun Belum Disetujui';
      backgroundColor = const Color(0xFFFF9800);
      icon = Icons.hourglass_top;
    } else if (lowerMessage.contains('tidak aktif') ||
        lowerMessage.contains('inactive') ||
        lowerMessage.contains('nonaktif')) {
      title = '🔒 Akun Tidak Aktif';
      backgroundColor = const Color(0xFF78909C);
      icon = Icons.person_off_outlined;
    }
    // === CREDENTIAL ERRORS ===
    else if (lowerMessage.contains('password salah') ||
        lowerMessage.contains('wrong password') ||
        lowerMessage.contains('kata sandi salah') ||
        lowerMessage.contains('incorrect password')) {
      title = '🔑 Password Salah';
      backgroundColor = const Color(0xFF7B1FA2);
      icon = Icons.lock_outline;
    } else if (lowerMessage.contains('email salah') ||
        lowerMessage.contains('wrong email') ||
        lowerMessage.contains('invalid email')) {
      title = '📧 Email Tidak Valid';
      backgroundColor = const Color(0xFF0288D1);
      icon = Icons.email_outlined;
    } else if ((lowerMessage.contains('email') ||
            lowerMessage.contains('password')) &&
        (lowerMessage.contains('salah') ||
            lowerMessage.contains('tidak cocok') ||
            lowerMessage.contains('wrong') ||
            lowerMessage.contains('incorrect'))) {
      title = '🔐 Email atau Password Salah';
      backgroundColor = const Color(0xFF5C6BC0);
      icon = Icons.vpn_key_off;
    } else if (lowerMessage.contains('kredensial') ||
        lowerMessage.contains('credentials') ||
        lowerMessage.contains('unauthorized')) {
      title = '⚠️ Kredensial Tidak Valid';
      backgroundColor = const Color(0xFF9575CD);
      icon = Icons.security;
    }
    // === ACCOUNT NOT FOUND ===
    else if (lowerMessage.contains('tidak ditemukan') ||
        lowerMessage.contains('not found') ||
        lowerMessage.contains('tidak terdaftar') ||
        lowerMessage.contains('not registered')) {
      title = '👤 Akun Tidak Ditemukan';
      backgroundColor = const Color(0xFF607D8B);
      icon = Icons.person_search;
    } else if (lowerMessage.contains('email') &&
        (lowerMessage.contains('sudah') || lowerMessage.contains('already'))) {
      title = '📩 Email Sudah Terdaftar';
      backgroundColor = const Color(0xFF26A69A);
      icon = Icons.mark_email_read;
    }
    // === VERIFICATION ERRORS ===
    else if (lowerMessage.contains('verifikasi') ||
        lowerMessage.contains('verify') ||
        lowerMessage.contains('verification')) {
      title = '✉️ Email Belum Diverifikasi';
      backgroundColor = const Color(0xFFFFA726);
      icon = Icons.mark_email_unread;
    }
    // === LIMIT/RATE ERRORS ===
    else if (lowerMessage.contains('terlalu banyak') ||
        lowerMessage.contains('too many') ||
        lowerMessage.contains('rate limit') ||
        lowerMessage.contains('percobaan')) {
      title = '⏱️ Terlalu Banyak Percobaan';
      backgroundColor = const Color(0xFFFF7043);
      icon = Icons.timer_off;
    }
    // === SERVER ERRORS ===
    else if (statusCode != null && statusCode >= 500) {
      title = '🔧 Server Error';
      backgroundColor = const Color(0xFF455A64);
      icon = Icons.cloud_off;
    } else if (lowerMessage.contains('server') ||
        lowerMessage.contains('maintenance') ||
        lowerMessage.contains('unavailable')) {
      title = '🔧 Server Tidak Tersedia';
      backgroundColor = const Color(0xFF546E7A);
      icon = Icons.dns_outlined;
    }
    // === NETWORK ERRORS ===
    else if (lowerMessage.contains('koneksi') ||
        lowerMessage.contains('connection') ||
        lowerMessage.contains('network') ||
        lowerMessage.contains('internet')) {
      title = '📶 Koneksi Bermasalah';
      backgroundColor = const Color(0xFF42A5F5);
      icon = Icons.wifi_off;
    } else if (lowerMessage.contains('timeout') ||
        lowerMessage.contains('waktu habis')) {
      title = '⌛ Waktu Habis';
      backgroundColor = const Color(0xFFAB47BC);
      icon = Icons.access_time;
    }
    // === DEFAULT ERROR ===
    else {
      title = '❗ Gagal Masuk';
      backgroundColor = const Color(0xFFE53935);
      icon = Icons.error_outline;
    }

    // Use ScaffoldMessenger for reliable display
    if (Get.context != null) {
      ScaffoldMessenger.of(Get.context!).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, color: Colors.white, size: 24),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      message,
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.9),
                        fontSize: 12,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
          backgroundColor: backgroundColor,
          duration: const Duration(seconds: 4),
          behavior: SnackBarBehavior.floating,
          margin: const EdgeInsets.all(16),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          elevation: 8,
        ),
      );
    }
  }

  void login() async {
    if (formKey.currentState!.validate()) {
      isLoading.value = true;

      try {
        final response = await apiProvider
            .login(
          emailController.text.trim(),
          passwordController.text,
        )
            .timeout(
          const Duration(seconds: 15),
          onTimeout: () {
            throw TimeoutException('Connection timeout');
          },
        );

        if (response.isOk && response.body['success']) {
          final data = response.body['data'];
          box.write('token', data['token']);
          box.write('user', data['user']);
          isLoading.value = false;
          Get.offAllNamed(Routes.home);
        } else {
          _showErrorSnackbar(
            response.body['message'] ?? 'Email atau password salah.',
            statusCode: response.statusCode,
          );
        }
      } on TimeoutException {
        _showErrorSnackbar(
            'Koneksi ke server terlalu lama. Silakan coba lagi.');
      } catch (e) {
        _showErrorSnackbar(
          'Tidak dapat terhubung ke server. Periksa koneksi internet Anda.',
        );
      }
    }
  }
}
