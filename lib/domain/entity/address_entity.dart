import 'package:equatable/equatable.dart';

class AddressEntity extends Equatable {
  final String? id;
  final String country;
  final String department;
  final String city;
  final String address;

  const AddressEntity({
    this.id,
    required this.country,
    required this.department,
    required this.city,
    required this.address,
  });

  AddressEntity copyWith({
    String? id,
    String? country,
    String? department,
    String? city,
    String? address,
  }) {
    return AddressEntity(
      id: id ?? this.id,
      country: country ?? this.country,
      department: department ?? this.department,
      city: city ?? this.city,
      address: address ?? this.address,
    );
  }

  @override
  List<Object?> get props => [id, country, department, city, address];
}
