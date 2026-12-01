import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:users_api/features/users/user.dart';

void main() {
  const validUserJsonString = '''
  {
    "id": 1,
    "name": "Leanne Graham",
    "username": "Bret",
    "email": "Sincere@april.biz",
    "address": {
      "street": "Kulas Light",
      "suite": "Apt. 556",
      "city": "Gwenborough",
      "zipcode": "92998-3874",
      "geo": {
        "lat": "-37.3159",
        "lng": "81.1496"
      }
    },
    "phone": "1-770-736-8031 x56442",
    "website": "hildegard.org",
    "company": {
      "name": "Romaguera-Crona",
      "catchPhrase": "Multi-layered client-server neural-net",
      "bs": "harness real-time e-markets"
    }
  }
  ''';

  group('User.fromJson', () {
    test('parses valid user 1 JSON into expected fields', () {
      final map = jsonDecode(validUserJsonString) as Map<String, dynamic>;

      final user = User.fromJson(map);

      expect(user.name, 'Leanne Graham');
      expect(user.address.city, 'Gwenborough');
      expect(user.address.geo.lat, -37.3159);
      expect(user.address.geo.lat, isA<double>());
    });

    test('throws TypeError when id is a String instead of int', () {
      final map = jsonDecode(validUserJsonString) as Map<String, dynamic>;
      map['id'] = '1';

      expect(() => User.fromJson(map), throwsA(isA<TypeError>()));
    });
  });

  group('Geo.fromJson', () {
    test('throws TypeError when lat is a double instead of String', () {
      final brokenGeo = <String, dynamic>{
        'lat': -37.3159,
        'lng': '81.1496',
      };

      expect(() => Geo.fromJson(brokenGeo), throwsA(isA<TypeError>()));
    });
  });
}