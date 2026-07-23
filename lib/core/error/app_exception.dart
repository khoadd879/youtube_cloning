/// Lỗi có thông điệp an toàn để tầng presentation có thể hiển thị.
abstract class AppException implements Exception {
  const AppException(this.message);

  final String message;

  @override
  String toString() => message;
}

class NetworkException extends AppException {
  const NetworkException(super.message, {this.statusCode});

  final int? statusCode;
}

class InvalidResponseException extends AppException {
  const InvalidResponseException(super.message);
}

class EmptyDataException extends AppException {
  const EmptyDataException(super.message);
}
