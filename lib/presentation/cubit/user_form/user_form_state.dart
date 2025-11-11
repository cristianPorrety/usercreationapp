import 'package:equatable/equatable.dart';

class UserFormState extends Equatable {
  final String firstName;
  final String lastName;
  final DateTime? dateOfBirth;
  final String? photoPath;
  final String country;
  final String department;
  final String city;
  final String address;

  const UserFormState({
    this.firstName = '',
    this.lastName = '',
    this.dateOfBirth,
    this.photoPath,
    this.country = '',
    this.department = '',
    this.city = '',
    this.address = '',
  });

  bool get isPage1Valid =>
      firstName.isNotEmpty &&
      lastName.isNotEmpty &&
      dateOfBirth != null;

  bool get isPage2Valid =>
      country.isNotEmpty &&
      department.isNotEmpty &&
      city.isNotEmpty &&
      address.isNotEmpty;

  UserFormState copyWith({
    String? firstName,
    String? lastName,
    DateTime? dateOfBirth,
    String? photoPath,
    String? country,
    String? department,
    String? city,
    String? address,
  }) {
    return UserFormState(
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      dateOfBirth: dateOfBirth ?? this.dateOfBirth,
      photoPath: photoPath ?? this.photoPath,
      country: country ?? this.country,
      department: department ?? this.department,
      city: city ?? this.city,
      address: address ?? this.address,
    );
  }

  @override
  List<Object?> get props => [
        firstName,
        lastName,
        dateOfBirth,
        photoPath,
        country,
        department,
        city,
        address,
      ];
}
