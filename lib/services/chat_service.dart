import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../config/endpoint.dart';
import '../models/api_response.dart';

/// Service responsible for handling network requests to the AI backend.
/// Configured to send POST requests with JSON body.
class ChatService {
  Future<ApiResponse<String>> sendMessageToServer(
      List<Map<String, String>> messages) async {
    try {
      final response = await http.post(
        Uri.parse(EndpointConfig.chatEndpoint),
        headers: EndpointConfig.headers,
        body: jsonEncode({
          "messages": messages, // Sending full history
          "model": "llama-3.1-8b-instant", // Configurable
        }),
      );

      if (response.statusCode == 200) {
        final jsonResponse = jsonDecode(response.body);

        String? aiReply;

        // Flexible parsing to handle different backend response structures
        if (jsonResponse is Map<String, dynamic>) {
          // 1. Standard OpenAI/Groq format
          if (jsonResponse.containsKey('choices') &&
              (jsonResponse['choices'] as List).isNotEmpty) {
            final firstChoice = jsonResponse['choices'][0];
            if (firstChoice['message'] != null &&
                firstChoice['message']['content'] != null) {
              aiReply = firstChoice['message']['content'];
            }
          }
          // 2. Custom format (fallback)
          else if (jsonResponse.containsKey('response')) {
            aiReply = jsonResponse['response'];
          } else if (jsonResponse.containsKey('data')) {
            if (jsonResponse['data'] is String) {
              aiReply = jsonResponse['data'];
            }
          }
        }

        if (aiReply != null) {
          return ApiResponse.success(aiReply);
        } else {
          return ApiResponse.error("Invalid response format from server");
        }
      } else {
        // Include the response body to see validation errors (e.g. from Laravel)
        return ApiResponse.error(
            "Server error: ${response.statusCode} - ${response.body}");
      }
    } on SocketException {
      return ApiResponse.error("No internet connection or server unreachable");
    } on FormatException {
      return ApiResponse.error("Failed to parse server response");
    } catch (e) {
      return ApiResponse.error("An unexpected error occurred: $e");
    }
  }
}
