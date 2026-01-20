import 'dart:convert';
import 'package:bola_duwit/app/data/models/transaction_model.dart';
import 'package:bola_duwit/app/data/providers/api_provider.dart';
import 'package:bola_duwit/app/modules/home/controllers/home_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;

class UmkmChatbotController extends GetxController {
  final messageController = TextEditingController();
  final scrollController = ScrollController();
  final messages = <Map<String, dynamic>>[
    {
      'text':
          'Halo! Saya asisten bisnis UMKM Anda. Saya bisa membantu:\n• Analisis penjualan\n• Info pesanan\n• Tips bisnis\n\nAda yang bisa dibantu?',
      'isUser': false,
      'type': 'text',
    },
  ].obs;

  final ApiProvider _apiProvider = Get.find<ApiProvider>();
  late final HomeController _homeController;

  // Cached data for AI context
  final products = <dynamic>[].obs;
  final orders = <TransactionModel>[].obs;

  // API Key for OpenRouter (same as buyer chatbot)
  final String apiKey =
      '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';
  final isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    if (Get.isRegistered<HomeController>()) {
      _homeController = Get.find<HomeController>();
    }
    _loadUmkmData();
  }

  Future<void> _loadUmkmData() async {
    try {
      // Load products
      final productResponse = await _apiProvider.getUmkmProducts();
      if (productResponse.isOk && productResponse.body['success'] == true) {
        products.value = productResponse.body['data'] ?? [];
      }

      // Load orders
      final orderResponse = await _apiProvider.getUmkmOrders();
      if (orderResponse.isOk && orderResponse.body['success'] == true) {
        final List<dynamic>? data = orderResponse.body['data'];
        if (data != null) {
          orders.value = data.map((e) => TransactionModel.fromJson(e)).toList();
        }
      }
    } catch (e) {
      debugPrint('Error loading UMKM data: $e');
    }
  }

  void sendMessage() {
    final text = messageController.text.trim();
    if (text.isEmpty) return;

    // Add user message
    messages.add({
      'text': text,
      'isUser': true,
      'type': 'text',
    });

    messageController.clear();
    isLoading.value = true;

    // Scroll to bottom
    _scrollToBottom();

    // Send to AI
    _sendMessageToAI(text);
  }

  void _scrollToBottom() {
    Future.delayed(const Duration(milliseconds: 100), () {
      if (scrollController.hasClients) {
        scrollController.animateTo(
          scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> _sendMessageToAI(String userMessage) async {
    try {
      // Build context from real-time data
      final umkmProfile = _homeController.umkmProfile.value;
      final storeName = umkmProfile?.namaToko ?? 'Toko Anda';

      // Product summary
      final productSummary = products
          .map((p) => {
                'id': p['id'],
                'name': p['nama_produk'],
                'price': p['harga'],
                'stock': p['stok'] ?? 0,
                'category': p['kategori'] ?? 'Umum',
              })
          .toList();

      // Order summary
      final pendingOrders =
          orders.where((o) => o.statusTransaksi == 'menunggu').length;
      final processingOrders =
          orders.where((o) => o.statusTransaksi == 'diproses').length;
      final shippingOrders =
          orders.where((o) => o.statusTransaksi == 'dikirim').length;
      final completedOrders =
          orders.where((o) => o.statusTransaksi == 'selesai').length;

      // Calculate total revenue from completed orders
      double totalRevenue = 0;
      for (var order in orders.where((o) => o.statusTransaksi == 'selesai')) {
        totalRevenue += double.tryParse(order.totalHarga ?? '0') ?? 0;
      }

      // Recent orders for context
      final recentOrders = orders
          .take(5)
          .map((o) => {
                'id': o.id,
                'status': o.statusTransaksi,
                'total': o.totalHarga,
                'buyer': o.user?.nama ?? 'Unknown',
                'products':
                    o.details?.map((d) => d.produk?.namaProduk).toList(),
              })
          .toList();

      final systemPrompt = '''
You are a helpful business assistant for "$storeName", an UMKM (small business) on Bola DuWit platform.
Your role is to help the shop owner manage their business, provide insights, and give advice.

REAL-TIME STORE DATA:
- Total Products: ${products.length}
- Products: ${jsonEncode(productSummary)}

ORDER STATISTICS:
- Pending Orders (menunggu): $pendingOrders
- Processing Orders (diproses): $processingOrders
- Shipping Orders (dikirim): $shippingOrders
- Completed Orders (selesai): $completedOrders
- Total Revenue (completed): Rp ${totalRevenue.toStringAsFixed(0)}

RECENT ORDERS:
${jsonEncode(recentOrders)}

RULES:
1. Answer in Indonesian (Bahasa Indonesia) in a friendly, professional tone.
2. Provide actionable insights and advice based on the store data.
3. For order-related questions, use the real data above.
4. For business tips, be specific and practical for small businesses.
5. Keep responses concise and easy to read on mobile screens.
6. If asked to create message templates, make them professional but friendly.
7. When suggesting actions, be specific (e.g., "proses 3 pesanan yang menunggu").
''';

      final response = await http.post(
        Uri.parse('https://openrouter.ai/api/v1/chat/completions'),
        headers: {
          'Authorization': 'Bearer $apiKey',
          'Content-Type': 'application/json',
          'HTTP-Referer': 'https://bola-duwit.my.id',
          'X-Title': 'Bola DuWit UMKM',
        },
        body: jsonEncode({
          'model': 'google/gemini-2.0-flash-001',
          'messages': [
            {'role': 'system', 'content': systemPrompt},
            {'role': 'user', 'content': userMessage}
          ]
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final content = data['choices'][0]['message']['content'];
        _addBotMessage(content);
      } else {
        debugPrint('AI Error ${response.statusCode}: ${response.body}');
        _handleLocalResponse(userMessage);
      }
    } catch (e) {
      debugPrint('Connection Error: $e');
      _handleLocalResponse(userMessage);
    } finally {
      isLoading.value = false;
      _scrollToBottom();
    }
  }

  void _handleLocalResponse(String query) {
    final lowerQuery = query.toLowerCase();

    if (lowerQuery.contains('pesanan') || lowerQuery.contains('order')) {
      final pending =
          orders.where((o) => o.statusTransaksi == 'menunggu').length;
      final processing =
          orders.where((o) => o.statusTransaksi == 'diproses').length;

      _addBotMessage(
          'Ringkasan Pesanan (Mode Offline):\n• $pending pesanan menunggu\n• $processing pesanan diproses\n\nTotal: ${orders.length} pesanan');
    } else if (lowerQuery.contains('produk') || lowerQuery.contains('stok')) {
      _addBotMessage(
          'Anda memiliki ${products.length} produk terdaftar (Mode Offline).');
    } else if (lowerQuery.contains('pendapatan') ||
        lowerQuery.contains('revenue')) {
      double total = 0;
      for (var order in orders.where((o) => o.statusTransaksi == 'selesai')) {
        total += double.tryParse(order.totalHarga ?? '0') ?? 0;
      }
      _addBotMessage(
          'Total pendapatan dari pesanan selesai: Rp ${total.toStringAsFixed(0)} (Mode Offline)');
    } else {
      _addBotMessage(
          'Maaf, server AI sedang sibuk. Coba tanyakan tentang "pesanan", "produk", atau "pendapatan".');
    }
  }

  void _addBotMessage(String text) {
    messages.add({
      'text': text,
      'isUser': false,
      'type': 'text',
    });
  }

  @override
  void onClose() {
    messageController.dispose();
    scrollController.dispose();
    super.onClose();
  }
}
