import '../../core/api/api_exception.dart';
import 'user.dart';
import 'user_repository.dart';

/// Two users built in Dart: no network, no disk.
/// Used by the tests and by demo mode (see main.dart).
class FakeUserRepository implements UserRepository {
  FakeUserRepository({this.fail = false, this.delay = Duration.zero});

  /// true → every call throws NoConnectionException.
  bool fail;

  /// Duration.zero → answers at once, no timer at all.
  Duration delay;

  // Level 5: to plant the bug, change one "lat" below to a number,
  // e.g. 'lat': -37.3159 (no quotes), and run the app in demo mode.
  static const List<Map<String, dynamic>> _seed = [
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
        'geo': {'lat': '-37.3159', 'lng': '81.1496'},
      },
      'phone': '1-770-736-8031 x56442',
      'website': 'hildegard.org',
      'company': {
        'name': 'Romaguera-Crona',
        'catchPhrase': 'Multi-layered client-server neural-net',
        'bs': 'harness real-time e-markets',
      },
    },
    {
      'id': 2,
      'name': 'Ervin Howell',
      'username': 'Antonette',
      'email': 'Shanna@melissa.tv',
      'address': {
        'street': 'Victor Plains',
        'suite': 'Suite 879',
        'city': 'Wisokyburgh',
        'zipcode': '90566-7771',
        'geo': {'lat': '-43.9509', 'lng': '-34.4618'},
      },
      'phone': '010-692-6593 x09125',
      'website': 'anastasia.net',
      'company': {
        'name': 'Deckow-Crist',
        'catchPhrase': 'Proactive didactic contingency',
        'bs': 'synergize scalable supply-chains',
      },
    },
  ];

  Future<void> _wait() async {
    if (delay > Duration.zero) await Future<void>.delayed(delay);
  }

  List<User> _users() => [for (final json in _seed) User.fromJson(json)];

  @override
  Future<UsersResult> getAll() async {
    await _wait();
    if (fail) throw const NoConnectionException();
    return (items: _users(), fromCache: false);
  }

  @override
  Future<User> getById(int id) async {
    await _wait();
    if (fail) throw const NoConnectionException();
    for (final u in _users()) {
      if (u.id == id) return u;
    }
    throw const NotFoundException();
  }

  @override
  Future<User> create(User draft) async {
    await _wait();
    if (fail) throw const NoConnectionException();
    return User.fromJson({...draft.toJson(), 'id': 11});
  }
}
