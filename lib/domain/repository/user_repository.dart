import '../entity/user_entity.dart';
import '../entity/address_entity.dart';

abstract class UserRepository {
  Future<List<UserEntity>> getUsers();
  Future<UserEntity?> getUserById(String id);
  Future<void> createUser(UserEntity user);
  Future<void> updateUser(UserEntity user);
  Future<void> deleteUser(String id);
  Future<String?> uploadProfilePhoto(String userId, String filePath);
  Future<String?> getProfilePhotoUrl(String userId);
  Future<void> addAddress(String userId, AddressEntity address);
  Future<void> updateAddress(String userId, AddressEntity address);
  Future<void> deleteAddress(String userId, String addressId);
}
