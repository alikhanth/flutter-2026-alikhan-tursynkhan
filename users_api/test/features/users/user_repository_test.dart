import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:users_api/core/api/api_client.dart';
import 'package:users_api/core/api/api_exception.dart';
import 'package:users_api/features/users/user_repository.dart';

import '../../fakes/fake_user_repository.dart';

void main() {
  group('HttpUserRepository', () {
    test('maps HTTP 404 on getById to NotFoundException', () async {
      final mockClient = MockClient(
            (_) async => http.Response('{"error":"gone"}', 404),
      );
      final repo = HttpUserRepository(
        ApiClient(FakeSecureStore(), mockClient),
        FakeUsersCache(),
      );

      expect(
            () => repo.getById(99),
        throwsA(isA<NotFoundException>()),
      );
    });

    test('maps HTTP 500 to ServerException', () async {
      final mockClient = MockClient(
            (_) async => http.Response('Internal error', 500),
      );
      final repo = HttpUserRepository(
        ApiClient(FakeSecureStore(), mockClient),
        FakeUsersCache(),
      );

      expect(
        repo.getAll,
        throwsA(isA<ServerException>()),
      );
    });

    test('maps SocketException to NoConnectionException', () async {
      final mockClient = MockClient(
            (_) async => throw const SocketException('down'),
      );
      final repo = HttpUserRepository(
        ApiClient(FakeSecureStore(), mockClient),
        FakeUsersCache(),
      );

      expect(
        repo.getAll,
        throwsA(isA<NoConnectionException>()),
      );
    });

    test('maps broken lat type in JSON to BadResponseException', () async {
      final payload = jsonEncode([
        {
          'id': 1,
          'name': 'Leanne Graham',
          'username': 'Bret',
          'email': 'Sincere@april.biz',
          'address': {
            'street': 'Kulas Light',
            'suite': 'Apt. 556',
            'city': 'Gwenborough',
            'zipcode': '92998-3874',
            'geo': {'lat': -37.3159, 'lng': '81.1496'},
          },
          'phone': '1-770-736-8031 x56442',
          'website': 'hildegard.org',
          'company': {
            'name': 'Romaguera-Crona',
            'catchPhrase': 'Multi-layered client-server neural-net',
          },
        },
      ]);
      final mockClient = MockClient((_) async => http.Response(payload, 200));
      final repo = HttpUserRepository(
        ApiClient(FakeSecureStore(),mockClient),
        FakeUsersCache(),
      );

      expect(
        repo.getAll,
        throwsA(isA<BadResponseException>()),
      );
    });
  });
}