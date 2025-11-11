import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:usercreation_app/domain/entity/address_entity.dart';
import 'package:usercreation_app/domain/entity/user_entity.dart';
import 'package:usercreation_app/domain/repository/user_repository.dart';
import 'package:usercreation_app/domain/uses_cases/get_users.dart';

import 'get_users_test.mocks.dart';

@GenerateMocks([UserRepository])
void main() {
  late GetUsers getUsers;
  late MockUserRepository mockRepository;

  final testUsers = [
    UserEntity(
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
    ),
    UserEntity(
      id: '2',
      firstName: 'Jane',
      lastName: 'Smith',
      dateOfBirth: DateTime(1992, 5, 15),
      addresses: [],
    ),
  ];

  setUp(() {
    mockRepository = MockUserRepository();
    getUsers = GetUsers(mockRepository);
  });

  test('returns users from repository', () async {
    when(mockRepository.getUsers())
        .thenAnswer((_) async => testUsers);

    final result = await getUsers.call();

    expect(result, testUsers);
    verify(mockRepository.getUsers()).called(1);
  });

  test('returns empty list when repository returns empty list', () async {
    when(mockRepository.getUsers()).thenAnswer((_) async => []);

    final result = await getUsers.call();

    expect(result, isEmpty);
  });

  test('throws exception when repository throws', () async {
    when(mockRepository.getUsers())
        .thenThrow(Exception('Repository error'));

    expect(
      () => getUsers.call(),
      throwsA(isA<Exception>()),
    );
  });
}
