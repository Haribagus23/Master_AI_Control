/// Model representing a single chat message.
/// Used by ChatProvider to maintain the conversation history.
class ChatMessage {
  final String id;
  final String message;
  final MessageSender sender;
  final DateTime timestamp;
  final bool isError;

  ChatMessage({
    required this.id,
    required this.message,
    required this.sender,
    required this.timestamp,
    this.isError = false,
  });

  factory ChatMessage.user(String message, String id) {
    return ChatMessage(
      id: id,
      message: message,
      sender: MessageSender.user,
      timestamp: DateTime.now(),
    );
  }

  factory ChatMessage.ai(String message, String id) {
    return ChatMessage(
      id: id,
      message: message,
      sender: MessageSender.ai,
      timestamp: DateTime.now(),
    );
  }

  factory ChatMessage.error(String message, String id) {
    return ChatMessage(
      id: id,
      message: message,
      sender: MessageSender.ai, // Error usually comes from system/AI side
      timestamp: DateTime.now(),
      isError: true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'message': message,
      'sender': sender.index, // Store enum as index
      'timestamp': timestamp.toIso8601String(),
      'isError': isError,
    };
  }

  factory ChatMessage.fromJson(Map<String, dynamic> json) {
    return ChatMessage(
      id: json['id'],
      message: json['message'],
      sender: MessageSender.values[json['sender']],
      timestamp: DateTime.parse(json['timestamp']),
      isError: json['isError'] ?? false,
    );
  }

  Map<String, String> toApiJson() {
    return {
      "role": sender == MessageSender.user ? "user" : "assistant",
      "content": message,
    };
  }

  ChatMessage copyWith({
    String? id,
    String? message,
    MessageSender? sender,
    DateTime? timestamp,
    bool? isError,
  }) {
    return ChatMessage(
      id: id ?? this.id,
      message: message ?? this.message,
      sender: sender ?? this.sender,
      timestamp: timestamp ?? this.timestamp,
      isError: isError ?? this.isError,
    );
  }
}

enum MessageSender {
  user,
  ai;

  bool get isUser => this == MessageSender.user;
}
