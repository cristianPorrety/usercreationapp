import '../entity/user_entity.dart';
import '../repository/user_repository.dart';

class CreateUser {
  final UserRepository repository;

  CreateUser(this.repository);

  Future<void> call(UserEntity user) async {
    await repository.createUser(user);
  }
}
