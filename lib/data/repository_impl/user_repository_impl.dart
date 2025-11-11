import 'dart:convert';
import 'package:drift/drift.dart' as drift;
import '../../domain/entity/user_entity.dart';
import '../../domain/entity/address_entity.dart';
import '../../domain/repository/user_repository.dart';
import '../data_sources/local/database.dart';
import '../data_sources/remote/firebase_storage_service.dart';
import '../models/user_model.dart';
import '../models/address_model.dart';

class UserRepositoryImpl implements UserRepository {
  final AppDatabase database;
  final FirebaseStorageService storageService;

  UserRepositoryImpl({
    required this.database,
    required this.storageService,
  });

  @override
  Future<List<UserEntity>> getUsers() async {
    final users = await database.getAllUsers();
    return users.map((user) => _userFromDb(user)).toList();
  }

  @override
  Future<UserEntity?> getUserById(String id) async {
    final user = await database.getUserById(id);
    return user != null ? _userFromDb(user) : null;
  }

  @override
  Future<void> createUser(UserEntity user) async {
    await database.insertUser(
      UsersCompanion(
        id: drift.Value(user.id!),
        firstName: drift.Value(user.firstName),
        lastName: drift.Value(user.lastName),
        dateOfBirth: drift.Value(user.dateOfBirth),
        photoUrl: drift.Value(user.photoUrl),
        addresses: drift.Value(jsonEncode(
          user.addresses.map((e) => AddressModel.fromEntity(e).toJson()).toList(),
        )),
      ),
    );
  }

  @override
  Future<void> updateUser(UserEntity user) async {
    await database.updateUser(
      User(
        id: user.id!,
        firstName: user.firstName,
        lastName: user.lastName,
        dateOfBirth: user.dateOfBirth,
        photoUrl: user.photoUrl,
        addresses: jsonEncode(
          user.addresses.map((e) => AddressModel.fromEntity(e).toJson()).toList(),
        ),
      ),
    );
  }

  @override
  Future<void> deleteUser(String id) async {
    await database.deleteUser(id);
  }

  @override
  Future<String?> uploadProfilePhoto(String userId, String filePath) async {
    return await storageService.uploadProfilePhoto(userId, filePath);
  }

  @override
  Future<String?> getProfilePhotoUrl(String userId) async {
    return await storageService.getProfilePhotoUrl(userId);
  }

  @override
  Future<void> addAddress(String userId, AddressEntity address) async {
    final user = await getUserById(userId);
    if (user != null) {
      final updatedUser = user.copyWith(
        addresses: [...user.addresses, address],
      );
      await updateUser(updatedUser);
    }
  }

  @override
  Future<void> updateAddress(String userId, AddressEntity address) async {
    final user = await getUserById(userId);
    if (user != null) {
      final addresses = user.addresses.map((a) {
        return a.id == address.id ? address : a;
      }).toList();
      final updatedUser = user.copyWith(addresses: addresses);
      await updateUser(updatedUser);
    }
  }

  @override
  Future<void> deleteAddress(String userId, String addressId) async {
    final user = await getUserById(userId);
    if (user != null) {
      final addresses = user.addresses.where((a) => a.id != addressId).toList();
      final updatedUser = user.copyWith(addresses: addresses);
      await updateUser(updatedUser);
    }
  }

  UserEntity _userFromDb(User user) {
    final addressesJson = jsonDecode(user.addresses) as List<dynamic>;
    final addresses = addressesJson
        .map((e) => AddressModel.fromJson(e as Map<String, dynamic>))
        .toList();

    return UserModel(
      id: user.id,
      firstName: user.firstName,
      lastName: user.lastName,
      dateOfBirth: user.dateOfBirth,
      photoUrl: user.photoUrl,
      addresses: addresses,
    );
  }
}
