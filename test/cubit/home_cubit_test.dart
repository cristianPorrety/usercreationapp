import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:usercreation_app/domain/entity/address_entity.dart';
import 'package:usercreation_app/domain/entity/user_entity.dart';
import 'package:usercreation_app/domain/uses_cases/delete_user.dart';
import 'package:usercreation_app/domain/uses_cases/get_users.dart';
import 'package:usercreation_app/presentation/cubit/home/home_cubit.dart';
import 'package:usercreation_app/presentation/cubit/home/home_state.dart';

import 'home_cubit_test.mocks.dart';

@GenerateMocks([GetUsers, DeleteUser])
void main() {
  late HomeCubit homeCubit;
  late MockGetUsers mockGetUsers;
  late MockDeleteUser mockDeleteUser;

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
    mockGetUsers = MockGetUsers();
    mockDeleteUser = MockDeleteUser();
    homeCubit = HomeCubit(
      getUsers: mockGetUsers,
      deleteUser: mockDeleteUser,
    );
  });

  tearDown(() {
    homeCubit.close();
  });

  test('initial state is HomeInitial', () {
    expect(homeCubit.state, isA<HomeInitial>());
  });


  blocTest<HomeCubit, HomeState>(
    'emits [HomeError] when refreshUsers fails',
    build: () {
      when(mockGetUsers()).thenThrow(Exception('Error refreshing'));
      return homeCubit;
    },
    act: (cubit) => cubit.refreshUsers(),
    expect: () => [
      isA<HomeError>(),
    ],
  );

  blocTest<HomeCubit, HomeState>(
    'does nothing when deleteUser is called and state is not HomeLoaded',
    build: () => homeCubit,
    act: (cubit) => cubit.deleteUser('1'),
    expect: () => [],
    verify: (_) {
      verifyNever(mockDeleteUser(any));
    },
  );

  blocTest<HomeCubit, HomeState>(
    'deletes user optimistically and refreshes when deleteUser succeeds',
    build: () {
      when(mockGetUsers()).thenAnswer((_) async => testUsers);
      when(mockDeleteUser(any)).thenAnswer((_) async {
            testUsers.removeWhere((user) => user.id == '1');
      });
      return homeCubit;
    },
    seed: () => HomeLoaded(testUsers),
    act: (cubit) => cubit.deleteUser('1'),
    expect: () => [
      isA<HomeLoaded>(),
    ],
    verify: (cubit) {
      verify(mockDeleteUser('1')).called(1);
      verify(mockGetUsers()).called(1);
      final finalState = cubit.state as HomeLoaded;
      expect(finalState.users.length, 1);
      expect(finalState.users.first.id, '2');
    },
  );

}
