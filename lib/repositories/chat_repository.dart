import 'package:chatgpt_app_ui/networking/api_client.dart';
import 'package:chatgpt_app_ui/models/chat_message.dart';
import 'package:chatgpt_app_ui/models/ai_response.dart';
import 'package:dio/dio.dart';
import 'package:chatgpt_app_ui/core/exceptions/app_exception.dart';

class ChatRepository {
  final ApiClient _apiClient = ApiClient();

  // Endpoint for chat completions
  static const String _completionEndpoint = "/api/chat/completions";

  Future<AIResponse> sendMessage({
    required List<ChatMessage> history,
    String model = "gpt-4",
  }) async {
    try {
      // Build payload
      final payload = {
        "model": model,
        "messages": history.map((msg) => msg.toJson()).toList(),
      };

      final response =
          await _apiClient.post(_completionEndpoint, data: payload);

      // Validate success
      if (response.statusCode == 200) {
        return AIResponse.fromJson(response.data);
      } else {
        throw ServerException("Failed to get response: ${response.statusCode}");
      }
    } on DioException catch (e) {
      throw _handleDioError(e);
    } catch (e) {
      throw AppException("Unexpected error: $e");
    }
  }

  AppException _handleDioError(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return TimeoutException(
            "Connection timed out. Please check your internet.");
      case DioExceptionType.badResponse:
        final code = error.response?.statusCode;
        final msg = error.response?.data?.toString() ?? "Unknown error";
        if (code == 400) return BadRequestException(msg, code);
        if (code == 401 || code == 403) return UnauthorisedException(msg, code);
        if (code == 500) return ServerException(msg, code);
        return FetchDataException("Received invalid status code: $code", code);
      case DioExceptionType.unknown:
        if (error.message?.contains("SocketException") ?? false) {
          return FetchDataException("No Internet Connection");
        }
        return AppException("Unexpected network error");
      default:
        return AppException("Something went wrong");
    }
  }
}
