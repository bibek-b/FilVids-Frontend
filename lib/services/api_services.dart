import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';
import '../models/topic.dart';
import '../models/usage.dart';
import '../models/video.dart';

/// Thrown for any failure. [code] is either a backend error code
/// (e.g. DAILY_LIMIT_REACHED) or one of the local codes
/// TIMEOUT / NETWORK_ERROR / SERVER_ERROR.
class ApiException implements Exception {
  final String code;

  ApiException(this.code);

  @override
  String toString() => 'ApiException($code)';
}

/// Result of a successful search: one video plus updated usage.
class SearchResult {
  final Video video;
  final Usage usage;

  SearchResult({required this.video, required this.usage});
}

class ApiService {
  Future<List<Topic>> getTopics() async {
    final body = await _send(() => http.get(_uri('/api/topics')));
    return _parse(() {
      final list = body['topics'] as List;
      return list
          .map((json) => Topic.fromJson(json as Map<String, dynamic>))
          .toList();
    });
  }

  Future<Topic> updateTopic(String topicId, bool enabled) async {
    final body = await _send(
      () => http.put(
        _uri('/api/topics/$topicId'),
        headers: _jsonHeaders,
        body: jsonEncode({'enabled': enabled}),
      ),
    );
    return _parse(
      () => Topic.fromJson(body['topic'] as Map<String, dynamic>),
    );
  }

  Future<Usage> getUsage(String topicId) async {
    final body = await _send(
      () => http.get(_uri('/api/usage', {'topicId': topicId})),
    );
    return _parse(
      () => Usage.fromJson(body['usage'] as Map<String, dynamic>),
    );
  }

  Future<SearchResult> search(String topicId, String query) async {
    final body = await _send(
      () => http.post(
        _uri('/api/search'),
        headers: _jsonHeaders,
        body: jsonEncode({'topicId': topicId, 'query': query}),
      ),
    );
    return _parse(
      () => SearchResult(
        video: Video.fromJson(body['video'] as Map<String, dynamic>),
        usage: Usage.fromJson(body['usage'] as Map<String, dynamic>),
      ),
    );
  }

  // ---------- helpers ----------

  static const Map<String, String> _jsonHeaders = {
    'Content-Type': 'application/json',
  };

  Uri _uri(String path, [Map<String, String>? queryParameters]) {
    return Uri.parse('${ApiConfig.baseUrl}$path')
        .replace(queryParameters: queryParameters);
  }

  /// Sends the request, applies the timeout, and returns the decoded JSON.
  /// Any problem becomes an ApiException with a code the UI understands.
  Future<Map<String, dynamic>> _send(
    Future<http.Response> Function() request,
  ) async {
    final http.Response response;
    try {
      response = await request().timeout(ApiConfig.timeout);
    } on TimeoutException {
      throw ApiException('TIMEOUT');
    } catch (_) {
      // No connection, backend not running, wrong IP, and so on.
      throw ApiException('NETWORK_ERROR');
    }

    Map<String, dynamic> body;
    try {
      body = jsonDecode(response.body) as Map<String, dynamic>;
    } catch (_) {
      throw ApiException('SERVER_ERROR'); // reply was not valid JSON
    }

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return body;
    }

    final error = body['error'];
    final code = error is Map ? error['code'] : null;
    throw ApiException(code is String ? code : 'SERVER_ERROR');
  }

  /// Wraps JSON-to-model conversion so a malformed reply never crashes the UI.
  T _parse<T>(T Function() convert) {
    try {
      return convert();
    } catch (_) {
      throw ApiException('SERVER_ERROR');
    }
  }
}