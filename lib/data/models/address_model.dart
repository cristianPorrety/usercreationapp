import '../../domain/entity/address_entity.dart';

class AddressModel extends AddressEntity {
  const AddressModel({
    required super.id,
    required super.country,
    required super.department,
    required super.city,
    required super.address,
  });

  factory AddressModel.fromJson(Map<String, dynamic> json) {
    return AddressModel(
      id: json['id'] as String,
      country: json['country'] as String,
      department: json['department'] as String,
      city: json['city'] as String,
      address: json['address'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'country': country,
      'department': department,
      'city': city,
      'address': address,
    };
  }

  factory AddressModel.fromEntity(AddressEntity entity) {
    return AddressModel(
      id: entity.id,
      country: entity.country,
      department: entity.department,
      city: entity.city,
      address: entity.address,
    );
  }
}
