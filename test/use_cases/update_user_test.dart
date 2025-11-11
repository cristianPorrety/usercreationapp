import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:usercreation_app/domain/entity/address_entity.dart';
import 'package:usercreation_app/domain/entity/user_entity.dart';
import 'package:usercreation_app/domain/repository/user_repository.dart';
import 'package:usercreation_app/domain/uses_cases/update_user.dart';

import 'update_user_test.mocks.dart';

@GenerateMocks([UserRepository])
void main() {
  late UpdateUser updateUser;
  late MockUserRepository mockRepository;

  final testUser = UserEntity(
    id: '1',
    firstName: 'John',
    lastName: 'Doe',
    dateOfBirth: DateTime(1990, 1, 1),
    addresses: [
      AddressEntity(
        id: 'addr1',
        country: 'Colombia',
        department: 'Cundinamarca',
        city: 'Bogotá',
        address: 'Street 123',
      ),
    ],
  );

  setUp(() {
    mockRepository = MockUserRepository();
    updateUser = UpdateUser(mockRepository);
  });

  test('calls repository.updateUser with correct user', () async {
    when(mockRepository.updateUser(any))
        .thenAnswer((_) async => {});

    await updateUser.call(testUser);

    verify(mockRepository.updateUser(testUser)).called(1);
  });

  test('throws exception when repository throws', () async {
    when(mockRepository.updateUser(any))
        .thenThrow(Exception('Repository error'));

    expect(
      () => updateUser.call(testUser),
      throwsA(isA<Exception>()),
    );
  });
}
