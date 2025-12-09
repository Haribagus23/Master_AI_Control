import 'package:chatgpt_app_ui/models/chat_message.dart';
import 'package:chatgpt_app_ui/repositories/chat_repository.dart';
import 'package:chatgpt_app_ui/models/ai_response.dart';

class AIService {
  final ChatRepository _repository = ChatRepository();

  // Core function to handle chat flow
  // Returns a stream or a future based on implementation. Use Future for simple request-response.
  Future<AIResponse> getResponse(List<ChatMessage> messages) async {
    try {
      // 1. Guard check (optional: filter empty messages, etc.)
      if (messages.isEmpty) {
        throw Exception("Message history cannot be empty");
      }

      // 2. Call repository
      final response = await _repository.sendMessage(history: messages);

      // 3. Log response (for debugging)
      print("AI Service Received: ${response.content}");

      return response;
    } catch (e) {
      // 4. Fallback or logging logic
      print("AI Service Error: $e");
      rethrow;
    }
  }

  // Future expansion: Streaming support
  // Stream<AIResponse> streamResponse(List<ChatMessage> messages) async* { ... }
}
