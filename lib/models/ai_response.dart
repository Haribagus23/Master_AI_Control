class AIResponse {
  final String? content;
  final String role;
  // Metadata can store UI actions, tokens used, or other backend info
  final Map<String, dynamic>? meta;

  AIResponse({
    this.content,
    this.role = 'assistant',
    this.meta,
  });

  factory AIResponse.fromJson(Map<String, dynamic> json) {
    // Check if the response matches standard OpenAI format or custom Laravel format
    // This is a flexible parser.

    String? contentStr;
    String roleStr = 'assistant';
    Map<String, dynamic>? metaData;

    // Case 1: Direct flat JSON (Custom Laravel simple response)
    if (json.containsKey('message')) {
      contentStr = json['message'];
    }
    // Case 2: OpenAI-like structure { "choices": [ { "message": { "content": "..." } } ] }
    else if (json.containsKey('choices') &&
        (json['choices'] as List).isNotEmpty) {
      final choice = json['choices'][0];
      if (choice['message'] != null) {
        contentStr = choice['message']['content'];
        roleStr = choice['message']['role'] ?? 'assistant';
      }
    }
    // Case 3: Custom "content" key
    else if (json.containsKey('content')) {
      contentStr = json['content'];
    }

    // Capture metadata if present
    if (json.containsKey('meta')) {
      metaData = json['meta'];
    } else if (json.containsKey('usage')) {
      metaData = {'usage': json['usage']};
    }

    return AIResponse(
      content: contentStr,
      role: roleStr,
      meta: metaData,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'content': content,
      'role': role,
      if (meta != null) 'meta': meta,
    };
  }
}
