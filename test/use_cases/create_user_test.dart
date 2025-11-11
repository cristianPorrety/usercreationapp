import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:usercreation_app/domain/entity/address_entity.dart';
import 'package:usercreation_app/domain/entity/user_entity.dart';
import 'package:usercreation_app/domain/repository/user_repository.dart';
import 'package:usercreation_app/domain/uses_cases/create_user.dart';

import 'create_user_test.mocks.dart';

@GenerateMocks([UserRepository])
void main() {
  late CreateUser createUser;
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
    createUser = CreateUser(mockRepository);
  });

  test('calls repository.createUser with correct user', () async {
    when(mockRepository.createUser(any))
        .thenAnswer((_) async => {});

    await createUser.call(testUser);

    verify(mockRepository.createUser(testUser)).called(1);
  });

  test('throws exception when repository throws', () async {
    when(mockRepository.createUser(any))
        .thenThrow(Exception('Repository error'));

    expect(
      () => createUser.call(testUser),
      throwsA(isA<Exception>()),
    );
  });
}
