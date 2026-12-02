
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../env.dart';
import '../storage/secure_store.dart';
import 'api_exception.dart';

class ApiClient {
  ApiClient(
      this._store, [
        http.Client? client,
        this.host = Env.host,
        this.hostOverride,
      ]) : _client = client ?? http.Client();

  final http.Client _client;
  final SecureStore _store;
  final String host;
  final String? Function()? hostOverride;

  String get _activeHost => hostOverride?.call() ?? host;

  Uri _uri(String path) {
    final currentHost = _activeHost;

    if (currentHost.startsWith('localhost') ||
        currentHost.startsWith('127.0.0.1') ||
        currentHost.startsWith('10.0.2.2')) {
      return Uri.http(currentHost, path);
    }

    return Uri.https(currentHost, path);
  }

  Future<Map<String, String>> _headers([
    Map<String, String>? extra,
  ]) async {
    final token = await _store.readToken();

    return {
      'Accept': 'application/json',
      if (token != null && token.isNotEmpty)
        'Authorization': 'Bearer $token',
      ...?extra,
    };
  }

  Future<dynamic> get(String path) async {
    try {
      final response = await _client
          .get(_uri(path), headers: await _headers())
          .timeout(const Duration(seconds: 10));

      return _decode(response);
    } on SocketException {
      throw const NoConnectionException();
    } on TimeoutException {
      throw const NoConnectionException();
    } on http.ClientException {
      throw const NoConnectionException();
    }
  }

  Future<dynamic> post(String path, {Object? body}) async {
    try {
      final response = await _client
          .post(
        _uri(path),
        headers: await _headers({
          'Content-Type': 'application/json',
        }),
        body: body == null ? null : jsonEncode(body),
      )
          .timeout(const Duration(seconds: 10));

      return _decode(response);
    } on SocketException {
      throw const NoConnectionException();
    } on TimeoutException {
      throw const NoConnectionException();
    } on http.ClientException {
      throw const NoConnectionException();
    }
  }

  dynamic _decode(http.Response response) {
    final code = response.statusCode;

    if (code >= 200 && code < 300) {
      if (response.body.isEmpty) return null;

      try {
        return jsonDecode(response.body);
      } on FormatException {
        throw const BadResponseException();
      }
    }

    if (code == 404) {
      throw const NotFoundException();
    }

    if (code >= 500) {
      throw ServerException(code);
    }

    throw const BadResponseException();
  }
}
