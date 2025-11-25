import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ChatbotController extends GetxController {
  final messageController = TextEditingController();
  final messages = <Map<String, dynamic>>[
    {'text': 'Hi, I am a chatbot.', 'isUser': false},
  ].obs;

  void sendMessage() {
    if (messageController.text.trim().isEmpty) return;

    // Add user message
    messages.add({
      'text': messageController.text,
      'isUser': true,
    });

    // Simulate bot response
    Future.delayed(const Duration(seconds: 1), () {
      messages.add({
        'text': 'This is a simulated response to: "${messageController.text}"',
        'isUser': false,
      });
    });

    messageController.clear();
  }

  @override
  void onClose() {
    messageController.dispose();
    super.onClose();
  }
}
