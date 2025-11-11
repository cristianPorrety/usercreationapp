import '../../domain/entity/user_entity.dart';
import 'address_model.dart';

class UserModel extends UserEntity {
  const UserModel({
    required super.id,
    required super.firstName,
    required super.lastName,
    required super.dateOfBirth,
    super.photoUrl,
    super.addresses,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    final addressesJson = json['addresses'] as List<dynamic>?;
    final addresses = addressesJson
            ?.map((e) => AddressModel.fromJson(e as Map<String, dynamic>))
            .toList() ??
        [];

    return UserModel(
      id: json['id'] as String,
      firstName: json['firstName'] as String,
      lastName: json['lastName'] as String,
      dateOfBirth: DateTime.parse(json['dateOfBirth'] as String),
      photoUrl: json['photoUrl'] as String?,
      addresses: addresses,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'firstName': firstName,
      'lastName': lastName,
      'dateOfBirth': dateOfBirth.toIso8601String(),
      'photoUrl': photoUrl,
      'addresses': addresses.map((e) => AddressModel.fromEntity(e).toJson()).toList(),
    };
  }

  factory UserModel.fromEntity(UserEntity entity) {
    return UserModel(
      id: entity.id,
      firstName: entity.firstName,
      lastName: entity.lastName,
      dateOfBirth: entity.dateOfBirth,
      photoUrl: entity.photoUrl,
      addresses: entity.addresses,
    );
  }
}
