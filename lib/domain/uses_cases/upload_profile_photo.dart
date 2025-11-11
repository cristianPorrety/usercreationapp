import '../repository/user_repository.dart';

class UploadProfilePhoto {
  final UserRepository repository;

  UploadProfilePhoto(this.repository);

  Future<String?> call(String userId, String filePath) async {
    return await repository.uploadProfilePhoto(userId, filePath);
  }
}
