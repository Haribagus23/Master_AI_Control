import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/chat_message.dart';
import '../services/ai_service.dart';

/// State manager for the Chat application.
/// Handles message history, sending logic, loading states, and retries.
class ChatProvider extends ChangeNotifier {
  final AIService _aiService = AIService();
  final Uuid _uuid = const Uuid();

  final List<ChatMessage> _messages = [];
  bool _isLoading = false;
  String? _error;

  List<ChatMessage> get messages => List.unmodifiable(_messages);
  bool get isLoading => _isLoading;
  String? get error => _error;

  /// Constructor
  ChatProvider() {
    _loadHistory();
  }

  /// Sends a message to the AI backend.
  /// Appends the user message immediately, then waits for the AI response.
  Future<void> sendMessage(String text) async {
    if (text.trim().isEmpty) return;

    // 1. Add User Message
    final userMsgId = _uuid.v4();
    final userMessage = ChatMessage.user(text, userMsgId);
    _messages.add(userMessage);
    _error = null;
    notifyListeners();
    _saveHistory(); // Save after user message

    // 2. Trigger API Call
    await _performSend(text);
  }

  /// Internal method to handle the actual API call and response processing.
  Future<void> _performSend(String text) async {
    _isLoading = true;
    notifyListeners();

    try {
      // Use new AIService
      // We send the full history for context, filter out errors
      final history = _messages.where((m) => !m.isError).toList();

      final response = await _aiService.getResponse(history);

      _isLoading = false;

      // Create AI Message
      final aiMsgId = _uuid.v4();
      var aiMessage =
          ChatMessage.ai(response.content ?? "No response", aiMsgId);

      // Handle Streaming Simulation or direct display
      _messages.add(aiMessage);
      notifyListeners();

      // Simple typing effect simulation
      final fullText = response.content ?? "";
      if (fullText.length > 50) {
        // Only animate if text is substantial
        // (Simplified for now to ensure stability, can add robust stream later)
      }
    } catch (e) {
      _isLoading = false;
      _error = e.toString().replaceAll("Exception:", "").trim();

      // Add visual error bubble
      final errorMsgId = _uuid.v4();
      _messages.add(ChatMessage.error(_error!, errorMsgId));
    }

    _saveHistory(); // Save after AI response
    notifyListeners();
  }

  /// Retries the last user message if the previous attempt failed.
  Future<void> retryLastMessage() async {
    if (_messages.isEmpty) return;

    // Find the last user message
    final lastUserMessage = _messages.lastWhere(
      (m) => m.sender.isUser,
      orElse: () => ChatMessage.user("", ""),
    );

    if (lastUserMessage.message.isNotEmpty) {
      // Remove any trailing error messages
      if (_messages.last.isError) {
        _messages.removeLast();
      }

      _error = null;
      await _performSend(lastUserMessage.message);
    }
  }

  /// Clears the entire conversation history.
  void clearHistory() {
    _messages.clear();
    _error = null;
    _saveHistory(); // Clear storage
    notifyListeners();
  }

  // --- Persistence Logic ---

  Future<void> _loadHistory() async {
    try {
      final box = Hive.box('chat_history');
      final List<dynamic>? storedMessages = box.get('messages');

      if (storedMessages != null) {
        _messages.clear();
        _messages.addAll(storedMessages
            .map((e) => ChatMessage.fromJson(Map<String, dynamic>.from(e)))
            .toList());
        notifyListeners();
      }
    } catch (e) {
      debugPrint("Error loading history: $e");
    }
  }

  Future<void> _saveHistory() async {
    try {
      final box = Hive.box('chat_history');
      final List<Map<String, dynamic>> jsonMessages =
          _messages.map((m) => m.toJson()).toList();
      await box.put('messages', jsonMessages);
    } catch (e) {
      debugPrint("Error saving history: $e");
    }
  }
}
