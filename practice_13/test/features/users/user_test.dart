import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:users_api/features/users/user.dart';

// The real JSON of /users/1, pasted from Postman.
const _user1 = '''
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
    "geo": { "lat": "-37.3159", "lng": "81.1496" }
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

Map<String, dynamic> _json() => jsonDecode(_user1) as Map<String, dynamic>;

void main() {
  group('User.fromJson', () {
    test('the real JSON of user 1 parses', () {
      final user = User.fromJson(_json());

      expect(user.name, 'Leanne Graham');
      expect(user.address.city, 'Gwenborough');
      expect(user.address.geo.lat, -37.3159);
    });

    test('a string id throws at the cast', () {
      final json = _json()..['id'] = '1';

      expect(() => User.fromJson(json), throwsA(isA<TypeError>()));
    });
  });

  group('Geo.fromJson — the planted bug (Level 5)', () {
    test('lat as a number, not a String, throws a TypeError', () {
      final json = <String, dynamic>{'lat': -37.3159, 'lng': '81.1496'};

      expect(() => Geo.fromJson(json), throwsA(isA<TypeError>()));
    });
  });
}
