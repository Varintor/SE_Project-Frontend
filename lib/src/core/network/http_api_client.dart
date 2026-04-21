import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:se_project_frontend/src/core/network/api_client.dart';
import 'package:se_project_frontend/src/core/network/api_exception.dart';

class HttpApiClient implements ApiClient {
  HttpApiClient({required Uri baseUri, http.Client? client})
    : _baseUri = baseUri,
      _client = client ?? http.Client();

  final Uri _baseUri;
  final http.Client _client;

  @override
  Future<Map<String, dynamic>> getJson(
    String path, {
    Map<String, String>? queryParameters,
    Map<String, String>? headers,
  }) async {
    final response = await _client.get(
      _buildUri(path, queryParameters: queryParameters),
      headers: _jsonHeaders(headers),
    );

    return _parseResponse(response);
  }

  @override
  Future<Map<String, dynamic>> postJson(
    String path, {
    Map<String, dynamic>? body,
    Map<String, String>? headers,
  }) async {
    final response = await _client.post(
      _buildUri(path),
      headers: _jsonHeaders(headers),
      body: jsonEncode(body ?? <String, dynamic>{}),
    );

    return _parseResponse(response);
  }

  Uri _buildUri(String path, {Map<String, String>? queryParameters}) {
    final sanitizedPath = path.startsWith('/') ? path.substring(1) : path;
    final combinedSegments = <String>[
      ..._baseUri.pathSegments.where((segment) => segment.isNotEmpty),
      ...sanitizedPath.split('/').where((segment) => segment.isNotEmpty),
    ];

    return _baseUri.replace(
      pathSegments: combinedSegments,
      queryParameters: queryParameters == null || queryParameters.isEmpty
          ? null
          : queryParameters,
    );
  }

  Map<String, String> _jsonHeaders(Map<String, String>? headers) {
    return <String, String>{
      'Accept': 'application/json',
      'Content-Type': 'application/json',
      ...?headers,
    };
  }

  Map<String, dynamic> _parseResponse(http.Response response) {
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw ApiException(
        message: response.body.isEmpty ? 'Request failed.' : response.body,
        statusCode: response.statusCode,
      );
    }

    if (response.body.isEmpty) {
      return <String, dynamic>{};
    }

    final decoded = jsonDecode(response.body);

    if (decoded is Map<String, dynamic>) {
      return decoded;
    }

    throw ApiException(
      message: 'Expected a JSON object but received a different payload.',
      statusCode: response.statusCode,
    );
  }
}
