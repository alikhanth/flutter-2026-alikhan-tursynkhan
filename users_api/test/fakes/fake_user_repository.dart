
import 'package:users_api/core/api/api_exception.dart';
import 'package:users_api/core/storage/secure_store.dart';
import 'package:users_api/features/users/user.dart';
import 'package:users_api/features/users/user_repository.dart';
import 'package:users_api/features/users/users_cache.dart';

typedef JsonMap = Map<String, dynamic>;

class FakeUserRepository implements UserRepository {
  FakeUserRepository({
    this.fail = false,
    this.delay = Duration.zero,
    this.brokenLat = false,
  });

  final bool fail;
  final Duration delay;
  final bool brokenLat;

  static final List<JsonMap> _seedJson = [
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
      },
    },
  ];

  List<User> _buildUsers() {
    return _seedJson.map((raw) {
      if (!brokenLat || raw['id'] != 1) {
        return User.fromJson(raw);
      }

      final broken = Map<String, dynamic>.from(raw);

      final addr = Map<String, dynamic>.from(
        raw['address'] as Map,
      );

      addr['geo'] = <String, dynamic>{
        'lat': -37.3159,
        'lng': '81.1496',
      };

      broken['address'] = addr;

      return User.fromJson(broken);
    }).toList();
  }

  @override
  Future<UsersResult> getAll() async {
    await Future<void>.delayed(delay);

    if (fail) {
      throw const NoConnectionException();
    }

    return (items: _buildUsers(), fromCache: false);
  }

  @override
  Future<User> getById(int id) async {
    await Future<void>.delayed(delay);

    if (fail) {
      throw const NoConnectionException();
    }

    final users = _buildUsers();

    return users.firstWhere(
          (user) => user.id == id,
      orElse: () => throw const NotFoundException(),
    );
  }

  @override
  Future<User> create(User draft) async {
    await Future<void>.delayed(delay);

    if (fail) {
      throw const NoConnectionException();
    }

    return User(
      id: 99,
      name: draft.name,
      username: draft.username,
      email: draft.email,
      phone: draft.phone,
      website: draft.website,
      address: draft.address,
      company: draft.company,
    );
  }
}

class FakeUsersCache implements UsersCache {
  List<User>? _stored;

  @override
  Future<void> save(List<User> list) async {
    _stored = List<User>.of(list);
  }

  @override
  Future<List<User>?> load() async {
    return _stored == null ? null : List<User>.of(_stored!);
  }
}

class FakeSecureStore implements SecureStore {
  FakeSecureStore([this._token]);

  String? _token;

  @override
  Future<void> saveToken(String token) async {
    _token = token;
  }

  @override
  Future<String?> readToken() async {
    return _token;
  }

  @override
  Future<void> clear() async {
    _token = null;
  }
}
