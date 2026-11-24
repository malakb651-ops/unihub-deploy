import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../config/app_config.dart';
import '../errors/api_exception.dart';

class ApiClient {
  ApiClient({
    http.Client? client,
    Uri? baseUri,
    this.timeout = const Duration(seconds: 15),
  }) : _client = client ?? http.Client(),
       _baseUri = baseUri ?? AppConfig.apiBaseUri;

  final http.Client _client;
  final Uri? _baseUri;
  final Duration timeout;

  Future<Object?> get(
    String path, {
    Map<String, String>? queryParameters,
    Map<String, String>? headers,
  }) {
    return request(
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
    return request('POST', path, body: body, headers: headers);
  }

  Future<Object?> request(
    String method,
    String path, {
    Object? body,
    Map<String, String>? queryParameters,
    Map<String, String>? headers,
  }) async {
    final baseUri = _baseUri;

    if (baseUri == null) {
      throw StateError(
        'API_BASE_URL is missing or invalid. '
        'Configure it using --dart-define.',
      );
    }

    final normalizedPath = path.replaceFirst(RegExp(r'^/+'), '');
    final basePath = baseUri.path.endsWith('/')
        ? baseUri.path
        : '${baseUri.path}/';

    final uri = baseUri.replace(
      path: '$basePath$normalizedPath',
      queryParameters: queryParameters,
    );

    final httpRequest = http.Request(method.toUpperCase(), uri);

    httpRequest.headers.addAll({
      'Accept': 'application/json',
      if (body != null) 'Content-Type': 'application/json',
      ...?headers,
    });

    if (body != null) {
      httpRequest.body = jsonEncode(body);
    }

    try {
      final streamedResponse = await _client.send(httpRequest).timeout(timeout);

      final response = await http.Response.fromStream(streamedResponse);

      final responseBody = _decodeResponse(response.body);

      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw ApiException(
          message: _extractErrorMessage(responseBody, response.statusCode),
          statusCode: response.statusCode,
          responseBody: responseBody,
        );
      }

      return responseBody;
    } on TimeoutException {
      throw const ApiException(message: 'The request timed out.');
    } on SocketException {
      throw const ApiException(message: 'Could not connect to the server.');
    } on http.ClientException catch (error) {
      throw ApiException(message: error.message);
    }
  }

  Object? _decodeResponse(String body) {
    if (body.trim().isEmpty) {
      return null;
    }

    try {
      return jsonDecode(body);
    } on FormatException {
      return body;
    }
  }

  String _extractErrorMessage(Object? body, int statusCode) {
    if (body is Map) {
      final message = body['message'] ?? body['error'];

      if (message is String && message.isNotEmpty) {
        return message;
      }
    }

    return 'Request failed with status code $statusCode.';
  }

  void close() {
    _client.close();
  }
}
