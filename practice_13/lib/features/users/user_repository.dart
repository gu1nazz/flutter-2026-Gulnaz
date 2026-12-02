import 'user.dart';

/// The result says where the list came from.
typedef UsersResult = ({List<User> items, bool fromCache});

/// The contract. UsersModel depends on this — never on a concrete class.
/// Real: HttpUserRepository. Tests and demo mode: FakeUserRepository.
abstract interface class UserRepository {
  Future<UsersResult> getAll();
  Future<User> getById(int id);
  Future<User> create(User draft);
}
