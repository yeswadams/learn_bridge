
import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config/api_config.dart';
import 'api_exception.dart';

class ApiClient {
  ApiClient({
    required ApiConfig config,
    http.Client? httpClient,
    Duration timeout = const Duration(seconds: 30),
  })  : _config = config,
        _httpClient = httpClient ?? http.Client(),
        _ownsClient = httpClient == null,
        _timeout = timeout;

  final ApiConfig _config;
  final http.Client _httpClient;
  final bool _ownsClient;
  final Duration _timeout;

  Future<Object?> get(
      String path, {
        Map<String, String>? queryParameters,
        Map<String, String>? headers,
      }) {
    return _request(
      'GET',
      path,
      queryParameters: queryParameters,
      headers: headers,
    );
  }

  Future<Object?> post(
      String path, {
        Object? body,
        Map<String, String>? headers,
      }) {
    return _request(
      'POST',
      path,
      body: body,
      headers: headers,
    );
  }

  Future<Object?> put(
      String path, {
        Object? body,
        Map<String, String>? headers,
      }) {
    return _request(
      'PUT',
      path,
      body: body,
      headers: headers,
    );
  }

  Future<Object?> patch(
      String path, {
        Object? body,
        Map<String, String>? headers,
      }) {
    return _request(
      'PATCH',
      path,
      body: body,
      headers: headers,
    );
  }

  Future<Object?> delete(
      String path, {
        Map<String, String>? headers,
      }) {
    return _request(
      'DELETE',
      path,
      headers: headers,
    );
  }

  Future<Object?> _request(
      String method,
      String path, {
        Object? body,
        Map<String, String>? queryParameters,
        Map<String, String>? headers,
      }) async {
    final uri = _buildUri(path, queryParameters);

    final request = http.Request(method, uri);

    request.headers.addAll({
      'Accept': 'application/json',
      if (body != null) 'Content-Type': 'application/json',
      ...?headers,
    });

    if (body != null) {
      request.body = jsonEncode(body);
    }

    try {
      final streamedResponse = await _httpClient
          .send(request)
          .timeout(_timeout);

      final response = await http.Response.fromStream(streamedResponse);

      return _handleResponse(response);
    } on TimeoutException {
      throw const ApiException(
        message: 'The request timed out.',
        type: ApiExceptionType.timeout,
      );
    } on http.ClientException catch (error) {
      throw ApiException(
        message: 'Network request failed: ${error.message}',
        type: ApiExceptionType.network,
      );
    }
  }

  Uri _buildUri(
      String path,
      Map<String, String>? queryParameters,
      ) {
    final normalizedPath = path.startsWith('/')
        ? path.substring(1)
        : path;

    final basePath = _config.baseUrl.path;

    final combinedPath = [
      if (basePath.isNotEmpty) basePath,
      normalizedPath,
    ].join('/');

    return _config.baseUrl.replace(
      path: combinedPath,
      queryParameters: queryParameters,
    );
  }

  Object? _handleResponse(http.Response response) {
    final responseBody = response.body;

    Object? decodedBody;

    if (responseBody.isNotEmpty) {
      try {
        decodedBody = jsonDecode(responseBody);
      } on FormatException {
        if (response.statusCode >= 200 &&
            response.statusCode < 300) {
          throw const ApiException(
            message: 'The server returned invalid JSON.',
            type: ApiExceptionType.parsing,
          );
        }

        decodedBody = responseBody;
      }
    }

    if (response.statusCode >= 200 &&
        response.statusCode < 300) {
      return decodedBody;
    }

    String? message;
    Object? details;

    if (decodedBody is Map<String, dynamic>) {
      final responseMessage = decodedBody['message'];

      if (responseMessage is String) {
        message = responseMessage;
      }

      details = decodedBody['errors'] ?? decodedBody;
    } else {
      details = decodedBody;
    }

    throw ApiException.fromStatusCode(
      statusCode: response.statusCode,
      message: message,
      details: details,
    );
  }

  void close() {
    if (_ownsClient) {
      _httpClient.close();
    }
  }
}
