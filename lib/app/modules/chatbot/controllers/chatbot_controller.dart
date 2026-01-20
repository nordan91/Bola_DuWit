import 'dart:convert';
import 'package:bola_duwit/app/modules/home/controllers/home_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;

class ChatbotController extends GetxController {
  final messageController = TextEditingController();
  final messages = <Map<String, dynamic>>[
    {
      'text':
          'Halo! Saya asisten pintar Bola DuWit. Ada yang bisa saya bantu? Coba ketik "Cari sepatu" atau "Rekomendasi baju".',
      'isUser': false,
      'type': 'text',
    },
  ].obs;

  // Inject HomeController to access products
  late final HomeController homeController;

  @override
  void onInit() {
    super.onInit();
    // Safely find HomeController, assuming it's already alive from HomeView
    if (Get.isRegistered<HomeController>()) {
      homeController = Get.find<HomeController>();
    }
  }

  // API Key for OpenRouter
  final String apiKey =
      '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';
  final isLoading = false.obs;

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

    // Send to AI
    _sendMessageToAI(text);
  }

  Future<void> _sendMessageToAI(String userMessage) async {
    try {
      if (!Get.isRegistered<HomeController>()) {
        _addBotMessage('Maaf, saya sedang tidak bisa mengakses data produk.');
        return;
      }

      final products = homeController.products;
      final productContext = products
          .map((p) => {
                'id': p.id,
                'name': p.namaProduk,
                'price': p.harga,
                'description': p.deskripsi,
                'category': p.kategori ?? 'Umum'
              })
          .toList();

      final systemPrompt = '''
You are a helpful and friendly shopping assistant for "Bola DuWit", a sports equipment store.
Your goal is to help users find products, answer questions, and provide recommendations.
You have access to the following product catalog:
${jsonEncode(productContext)}

RULES:
1. Answer in Indonesian (Bahasa Indonesia) in a friendly, helpful tone.
2. If the user asks for a product, check the catalog.
3. If you find relevant products, you MUST include a JSON block at the END of your response with the following format:
   ```json
   {"recommended_product_ids": ["id1", "id2"]}
   ```
   Only include this JSON block if you are recommending specific products from the catalog.
4. If the user asks about something not in the catalog, politely say you don't have it but offer alternatives if possible.
5. Keep responses concise and easy to read on a mobile screen.
''';

      final response = await http.post(
        Uri.parse('https://openrouter.ai/api/v1/chat/completions'),
        headers: {
          'Authorization': 'Bearer $apiKey',
          'Content-Type': 'application/json',
          'HTTP-Referer': 'https://bola-duwit.my.id', // Required by OpenRouter
          'X-Title': 'Bola DuWit', // Required by OpenRouter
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
        _processAIResponse(content);
      } else {
        // Fallback to local logic on error (e.g. 429 Rate Limit)
        debugPrint(
            'AI Error ${response.statusCode}, switching to local logic.');
        _processLocalLogic(userMessage);
      }
    } catch (e) {
      // Fallback to local logic on connection error
      debugPrint('Connection Error: $e, switching to local logic.');
      _processLocalLogic(userMessage);
    } finally {
      isLoading.value = false;
    }
  }

  void _processLocalLogic(String text) {
    final lowerText = text.toLowerCase();

    // 1. Check for product search intent
    if (lowerText.contains('cari') ||
        lowerText.contains('beli') ||
        lowerText.contains('rekomendasi') ||
        lowerText.contains('lihat') ||
        lowerText.contains('ada') ||
        lowerText.contains('mau')) {
      _handleLocalProductSearch(lowerText);
      return;
    }

    // Assume implicit search if text is short (<= 3 words)
    if (text.split(' ').length <= 3) {
      _handleLocalProductSearch(lowerText);
      return;
    }

    // 2. Default fallback
    _addBotMessage(
        'Maaf, server AI sedang sibuk. Coba ketik "Cari [nama barang]" secara manual ya.');
  }

  void _handleLocalProductSearch(String query) {
    // Extract keywords
    final stopWords = [
      'cari',
      'beli',
      'rekomendasi',
      'lihat',
      'ada',
      'dong',
      'yang',
      'di',
      'murah',
      'saya',
      'mau',
      'ingin',
      'tolong',
      'carikan',
      'gak',
      'nggak',
      'tidak',
      'bisa',
      'nih',
      'tuh',
      'sih',
      'a',
      'apa',
      'kah'
    ];

    String keyword = query;
    for (var word in stopWords) {
      keyword =
          keyword.replaceAll(RegExp(r'\b' + RegExp.escape(word) + r'\b'), '');
    }
    keyword = keyword.replaceAll(RegExp(r'[^\w\s]'), '').trim();
    keyword = keyword.replaceAll(RegExp(r'\s+'), ' ');

    if (keyword.isEmpty) {
      _addBotMessage('Mau cari barang apa? Ketik nama barangnya ya.');
      return;
    }

    // Search in products
    final allProducts = homeController.products;
    final results = allProducts
        .where((p) =>
            p.namaProduk.toLowerCase().contains(keyword) ||
            (p.deskripsi?.toLowerCase().contains(keyword) ?? false))
        .toList();

    if (results.isNotEmpty) {
      messages.add({
        'text':
            'Saya menemukan ${results.length} produk untuk "$keyword" (Mode Offline):',
        'isUser': false,
        'type': 'product_list',
        'data': results.take(5).toList(),
      });
    } else {
      _addBotMessage('Wah, saya tidak menemukan produk "$keyword".');
    }
  }

  void _processAIResponse(String content) {
    // 1. Extract JSON block if present
    final jsonBlockRegex = RegExp(r'```json\s*(\{.*?\})\s*```', dotAll: true);
    final match = jsonBlockRegex.firstMatch(content);

    String textResponse = content;
    List<String> recommendedIds = [];

    if (match != null) {
      try {
        final jsonStr = match.group(1)!;
        final jsonData = jsonDecode(jsonStr);
        if (jsonData['recommended_product_ids'] != null) {
          recommendedIds =
              List<String>.from(jsonData['recommended_product_ids']);
        }
        // Remove the JSON block from the text shown to user
        textResponse = content.replaceAll(jsonBlockRegex, '').trim();
      } catch (e) {
        debugPrint('Failed to parse AI JSON: $e');
      }
    }

    // 2. Add text response
    _addBotMessage(textResponse);

    // 3. Add product carousel if recommendations exist
    if (recommendedIds.isNotEmpty) {
      final recommendedProducts = homeController.products
          .where((p) => recommendedIds.contains(p.id.toString()))
          .toList();

      if (recommendedProducts.isNotEmpty) {
        messages.add({
          'text': 'Berikut produk yang saya rekomendasikan:',
          'isUser': false,
          'type': 'product_list',
          'data': recommendedProducts,
        });
      }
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
    super.onClose();
  }
}
