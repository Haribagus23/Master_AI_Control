class AppException implements Exception {
  final String message;
  final String? prefix;
  final int? statusCode;

  AppException(
      [this.message = "Something went wrong", this.prefix, this.statusCode]);

  @override
  String toString() {
    return "$prefix$message";
  }
}

class FetchDataException extends AppException {
  FetchDataException([String? message, int? code])
      : super(message ?? "Error During Communication", "Error: ", code);
}

class BadRequestException extends AppException {
  BadRequestException([String? message, int? code])
      : super(message ?? "Invalid Request", "Bad Request: ", code);
}

class UnauthorisedException extends AppException {
  UnauthorisedException([String? message, int? code])
      : super(message ?? "Unauthorised", "Unauthorised: ", code);
}

class ServerException extends AppException {
  ServerException([String? message, int? code])
      : super(message ?? "Internal Server Error", "Server Error: ", code);
}

class TimeoutException extends AppException {
  TimeoutException([String? message])
      : super(message ?? "Connection Timeout", "Timeout: ", 408);
}
