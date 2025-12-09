import 'package:chatgpt_app_ui/models/ai_response.dart';
import 'package:chatgpt_app_ui/models/chat_message.dart';

class ResponseParser {
  /// Converts AIResponse structure directly into a UI-ready ChatMessage
  static ChatMessage toChatMessage(AIResponse response) {
    return ChatMessage(
      id: DateTime.now()
          .millisecondsSinceEpoch
          .toString(), // Generate temporary ID
      message: response.content ?? "",
      sender: response.role == 'user' ? MessageSender.user : MessageSender.ai,
      timestamp: DateTime.now(),
    );
  }

  /// Helper to check if the response contains a specific UI action
  static bool hasUiAction(AIResponse response) {
    return response.meta != null && response.meta!.containsKey('action');
  }

  /// Extracts action data if present
  static Map<String, dynamic>? getActionData(AIResponse response) {
    if (hasUiAction(response)) {
      return response.meta;
    }
    return null;
  }
}
