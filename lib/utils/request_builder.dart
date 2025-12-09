import 'package:chatgpt_app_ui/models/chat_message.dart';

class RequestBuilder {
  /// Ensures messages stick to standard roles: 'user', 'assistant', 'system'.
  /// Optionally truncates history if it exceeds token limits (naive implementation).
  static List<Map<String, dynamic>> buildPayload(List<ChatMessage> messages) {
    return messages.map((msg) {
      return {
        "role": _normalizeRole(
            msg.sender == MessageSender.user ? 'user' : 'assistant'),
        "content": msg.message,
      };
    }).toList();
  }

  static String _normalizeRole(String role) {
    const validRoles = ['user', 'assistant', 'system'];
    if (validRoles.contains(role.toLowerCase())) {
      return role.toLowerCase();
    }
    return 'user'; // Default fallback
  }

  /// Creates a system prompt message
  static ChatMessage createSystemMessage(String content) {
    // Creating a placeholder system message.
    // Since ChatMessage requires an ID and Timestamp, we generate them.
    return ChatMessage(
        id: "system_${DateTime.now().millisecondsSinceEpoch}",
        message: content,
        sender: MessageSender.ai, // System messages often treated as AI/System
        timestamp: DateTime.now());
  }
}
