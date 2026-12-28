import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../../core/network/endpoint_policy.dart';

/// Machine-readable sync failures mapped to localized copy in the UI.
enum SyncErrorKind {
  notConfigured,
  insecureUrl,
  unauthorized,
  network,
  server,
  invalidResponse,
  format,
  unsupportedVersion,
  local,
}

class SyncException implements Exception {
  const SyncException(this.kind, {this.details});

  final SyncErrorKind kind;
  final String? details;

  @override
  String toString() =>
      'SyncException($kind${details == null ? '' : ': $details'})';
}

/// Minimal remote contract: fetch the current snapshot (or `null` when the
/// server has none yet) and replace it with [push].
abstract interface class SyncRemote {
  Future<Map<String, dynamic>?> fetch();

  Future<void> push(Map<String, dynamic> snapshot);

  /// Returns `true` when the server already has a snapshot.
  Future<bool> ping();
}

/// Talks to a self-hosted StudyBoard sync endpoint over HTTPS (plain HTTP is
/// only accepted on loopback hosts so tokens never travel unencrypted).
///
/// Protocol:
/// - `GET <baseUrl>` returns the stored snapshot JSON, or `404` if none exists.
/// - `PUT <baseUrl>` replaces the stored snapshot with the request body.
/// - Optional bearer token via `Authorization: Bearer <token>`.
class HttpSyncRemote implements SyncRemote {
  HttpSyncRemote({
    required String baseUrl,
    String? token,
    http.Client? client,
    this.timeout = const Duration(seconds: 20),
  }) : _baseUrl = baseUrl.trim(),
       _token = token?.trim() ?? '',
       _client = client ?? http.Client();

  final String _baseUrl;
  final String _token;
  final http.Client _client;
  final Duration timeout;

  Uri _endpoint() {
    final uri = Uri.tryParse(_baseUrl.trim());
    switch (checkEndpoint(uri)) {
      case EndpointStatus.invalid:
        throw const SyncException(SyncErrorKind.notConfigured);
      case EndpointStatus.insecure:
        throw const SyncException(SyncErrorKind.insecureUrl, details: 'http');
      case EndpointStatus.allowed:
        return uri!;
    }
  }

  Map<String, String> _headers({bool json = false}) {
    return {
      'Accept': 'application/json',
      if (json) 'Content-Type': 'application/json; charset=utf-8',
      if (_token.isNotEmpty) 'Authorization': 'Bearer $_token',
    };
  }

  @override
  Future<Map<String, dynamic>?> fetch() async {
    final uri = _endpoint();
    http.Response response;
    try {
      response = await _client.get(uri, headers: _headers()).timeout(timeout);
    } on SyncException {
      rethrow;
    } on TimeoutException {
      throw const SyncException(SyncErrorKind.network, details: 'timeout');
    } catch (error) {
      throw SyncException(SyncErrorKind.network, details: '$error');
    }
    if (response.statusCode == 404) return null;
    _throwForStatus(response.statusCode);
    try {
      final decoded = jsonDecode(utf8.decode(response.bodyBytes));
      if (decoded is! Map<String, dynamic>) {
        throw const SyncException(SyncErrorKind.invalidResponse);
      }
      return decoded;
    } on SyncException {
      rethrow;
    } catch (error) {
      throw SyncException(SyncErrorKind.invalidResponse, details: '$error');
    }
  }

  @override
  Future<void> push(Map<String, dynamic> snapshot) async {
    final uri = _endpoint();
    http.Response response;
    try {
      response = await _client
          .put(uri, headers: _headers(json: true), body: jsonEncode(snapshot))
          .timeout(timeout);
    } on SyncException {
      rethrow;
    } on TimeoutException {
      throw const SyncException(SyncErrorKind.network, details: 'timeout');
    } catch (error) {
      throw SyncException(SyncErrorKind.network, details: '$error');
    }
    if (response.statusCode < 200 || response.statusCode >= 300) {
      _throwForStatus(response.statusCode);
    }
  }

  @override
  Future<bool> ping() async {
    final snapshot = await fetch();
    return snapshot != null;
  }

  void _throwForStatus(int status) {
    if (status == 401 || status == 403) {
      throw SyncException(SyncErrorKind.unauthorized, details: '$status');
    }
    if (status >= 500) {
      throw SyncException(SyncErrorKind.server, details: '$status');
    }
    if (status < 200 || status >= 300) {
      throw SyncException(SyncErrorKind.server, details: '$status');
    }
  }
}
