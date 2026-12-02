import 'package:users_api/core/storage/secure_store.dart';
import 'package:users_api/features/users/user.dart';
import 'package:users_api/features/users/users_cache.dart';

export 'package:users_api/features/users/fake_user_repository.dart';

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
  Future<String?> readToken() async => _token;

  @override
  Future<void> clear() async {
    _token = null;
  }
}