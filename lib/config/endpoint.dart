import 'package:flutter_dotenv/flutter_dotenv.dart';

class EndpointConfig {
  // Load from .env file
  static String get baseUrl =>
      dotenv.env['BASE_URL'] ?? "http://10.0.2.2:8000/api";

  static String get chatEndpoint => "$baseUrl/chat";

  static const Map<String, String> headers = {
    "Content-Type": "application/json",
    "Accept": "application/json",
  };
}
