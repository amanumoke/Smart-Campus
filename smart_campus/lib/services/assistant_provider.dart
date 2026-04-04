import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../models/chat_message_model.dart';
import '../core/utils/helpers.dart';
import 'storage_service.dart';

class AssistantProvider extends ChangeNotifier {
  List<ChatMessage> _messages = [];
  bool _isTyping = false;

  List<ChatMessage> get messages => _messages;
  bool get isTyping => _isTyping;

  AssistantProvider() {
    _load();
  }

  void _load() {
    _messages = StorageService.getChatHistory();
    if (_messages.isEmpty) {
      // Welcome message
      _messages.add(ChatMessage(
        id: const Uuid().v4(),
        text: 'Hi! 👋 I\'m your Smart Campus Assistant. I can help you with schedules, notes, reminders, and more. What do you need today?',
        isUser: false,
        timestamp: DateTime.now(),
      ));
    }
    notifyListeners();
  }

  Future<void> sendMessage(String text) async {
    if (text.trim().isEmpty) return;

    // Add user message
    final userMsg = ChatMessage(
      id: const Uuid().v4(),
      text: text.trim(),
      isUser: true,
      timestamp: DateTime.now(),
    );
    _messages.add(userMsg);
    _isTyping = true;
    notifyListeners();

    // Simulate AI thinking delay
    await Future.delayed(Duration(milliseconds: 800 + (text.length * 10).clamp(0, 1200)));

    // Generate response
    final response = Helpers.getAIResponse(text);
    final aiMsg = ChatMessage(
      id: const Uuid().v4(),
      text: response,
      isUser: false,
      timestamp: DateTime.now(),
    );
    _messages.add(aiMsg);
    _isTyping = false;

    // Persist (keep last 50 messages)
    if (_messages.length > 50) {
      _messages = _messages.sublist(_messages.length - 50);
    }
    await StorageService.saveChatHistory(_messages);
    notifyListeners();
  }

  Future<void> clearHistory() async {
    _messages = [];
    await StorageService.saveChatHistory(_messages);
    notifyListeners();
  }
}
