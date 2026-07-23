import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:youtube_clone/core/error/app_exception.dart';

/// Điểm vào duy nhất cho HTTP.
///
/// Header, timeout, decode JSON và mapping lỗi được quản lý tại đây, thay vì
/// lặp lại trong từng repository.
class ApiClient {
  ApiClient(this._client, {this.timeout = const Duration(seconds: 15)});

  final http.Client _client;
  final Duration timeout;

  Future<Map<String, dynamic>> getJson(
    Uri uri, {
    Map<String, String> headers = const {},
  }) async {
    late http.Response response;
    try {
      response = await _client
          .get(uri, headers: {'accept': 'application/json', ...headers})
          .timeout(timeout);
    } on AppException {
      rethrow;
    } catch (error) {
      throw NetworkException('Không thể kết nối đến máy chủ: $error');
    }

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw NetworkException(
        'Máy chủ trả về lỗi ${response.statusCode}.',
        statusCode: response.statusCode,
      );
    }

    try {
      final decoded = jsonDecode(response.body);
      if (decoded is! Map<String, dynamic>) {
        throw const InvalidResponseException(
          'Dữ liệu API không đúng định dạng object JSON.',
        );
      }
      return decoded;
    } on AppException {
      rethrow;
    } on FormatException {
      throw const InvalidResponseException('Máy chủ trả về JSON không hợp lệ.');
    }
  }
}
