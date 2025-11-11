import 'package:equatable/equatable.dart';
import 'address_entity.dart';

class UserEntity extends Equatable {
  final String? id;
  final String firstName;
  final String lastName;
  final DateTime dateOfBirth;
  final String? photoUrl;
  final List<AddressEntity> addresses;

  const UserEntity({
    this.id,
    required this.firstName,
    required this.lastName,
    required this.dateOfBirth,
    this.photoUrl,
    this.addresses = const [],
  });

  UserEntity copyWith({
    String? id,
    String? firstName,
    String? lastName,
    DateTime? dateOfBirth,
    String? photoUrl,
    List<AddressEntity>? addresses,
  }) {
    return UserEntity(
      id: id ?? this.id,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      dateOfBirth: dateOfBirth ?? this.dateOfBirth,
      photoUrl: photoUrl ?? this.photoUrl,
      addresses: addresses ?? this.addresses,
    );
  }

  @override
  List<Object?> get props => [id, firstName, lastName, dateOfBirth, photoUrl, addresses];
}
