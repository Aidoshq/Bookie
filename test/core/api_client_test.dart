import 'dart:io';

import 'package:bookie/core/api/api_client.dart';
import 'package:bookie/core/api/api_exception.dart';
import 'package:bookie/core/storage/secure_store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  ApiClient api(MockClient client) =>
      ApiClient(client, host: 'example.com', store: const SecureStore());
  test('404 maps to NotFound', () async {
    final a = api(MockClient((_) async => http.Response('', 404)));
    await expectLater(a.get('/books'), throwsA(isA<NotFoundException>()));
    a.close();
  });
  test('503 maps to ServerException', () async {
    final a = api(MockClient((_) async => http.Response('', 503)));
    await expectLater(a.get('/books'), throwsA(isA<ServerException>()));
    a.close();
  });
  test('socket maps to NoConnection', () async {
    final a = api(
      MockClient((_) async => throw const SocketException('offline')),
    );
    await expectLater(a.get('/books'), throwsA(isA<NoConnectionException>()));
    a.close();
  });
  test('invalid JSON maps to BadResponse', () async {
    final a = api(MockClient((_) async => http.Response('bad', 200)));
    await expectLater(a.get('/books'), throwsA(isA<BadResponseException>()));
    a.close();
  });
  test('post and delete use correct methods', () async {
    final a = api(
      MockClient((r) async {
        if (r.method == 'POST') {
          expect(r.headers['content-type'], 'application/json');
          return http.Response('{"id":"1"}', 201);
        }
        expect(r.method, 'DELETE');
        return http.Response('', 204);
      }),
    );
    expect(await a.post('/books', {'title': 'Book'}), {'id': '1'});
    expect(await a.delete('/books/1'), isNull);
    a.close();
  });
}
