import 'dart:async';
import 'dart:convert';
import 'dart:developer' as developer;
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../storage/secure_store.dart';
import 'api_exception.dart';

class ApiClient {
  final http.Client client;
  final String host;
  final SecureStore store;
  final bool authenticated;
  final Duration timeout;
  ApiClient(
    this.client, {
    required this.host,
    required this.store,
    this.authenticated = false,
    this.timeout = const Duration(seconds: 10),
  });
  factory ApiClient.live({
    required String host,
    required SecureStore store,
    bool authenticated = false,
  }) => ApiClient(
    http.Client(),
    host: host,
    store: store,
    authenticated: authenticated,
  );
  Future<dynamic> get(String path, {Map<String, String>? query}) =>
      _send('GET', path, query: query);
  Future<dynamic> post(String path, Map<String, dynamic> body) =>
      _send('POST', path, body: body);
  Future<dynamic> put(String path, Map<String, dynamic> body) =>
      _send('PUT', path, body: body);
  Future<dynamic> delete(String path) => _send('DELETE', path);
  Future<dynamic> _send(
    String method,
    String path, {
    Map<String, String>? query,
    Map<String, dynamic>? body,
  }) async {
    final timer = Stopwatch()..start();
    int? status;
    try {
      final token = authenticated ? await store.readToken() : null;
      final request = http.Request(method, Uri.https(host, path, query));
      request.headers.addAll({
        'Accept': 'application/json',
        if (token != null) 'Authorization': 'Bearer $token',
        if (body != null) 'Content-Type': 'application/json',
      });
      if (body != null) request.body = jsonEncode(body);
      final response = await (() async => http.Response.fromStream(
        await client.send(request),
      ))().timeout(timeout);
      status = response.statusCode;
      _check(method, status);
      return response.body.trim().isEmpty ? null : jsonDecode(response.body);
    } on SocketException {
      throw const NoConnectionException();
    } on TimeoutException {
      throw const NoConnectionException();
    } on http.ClientException {
      throw const NoConnectionException();
    } on FormatException {
      throw const BadResponseException('Invalid JSON');
    } finally {
      if (kDebugMode) {
        developer.log(
          '$method $path ${status ?? 'no response'} ${timer.elapsedMilliseconds}ms',
          name: 'api',
        );
      }
    }
  }

  void _check(String method, int status) {
    if (status == 401) throw const UnauthorizedException();
    if (status == 404) throw const NotFoundException();
    if (status >= 500) throw ServerException(status);
    if (status < 200 || status >= 300) throw RequestException(status);
    if (method == 'POST' && status != 201) {
      throw BadResponseException('Expected 201, got $status');
    }
    if (method == 'DELETE' && status != 200 && status != 204) {
      throw BadResponseException('Expected 200/204, got $status');
    }
  }

  void close() => client.close();
}
