import '../entity/user_entity.dart';
import '../repository/user_repository.dart';

class UpdateUser {
  final UserRepository repository;

  UpdateUser(this.repository);

  Future<void> call(UserEntity user) async {
    await repository.updateUser(user);
  }
}
