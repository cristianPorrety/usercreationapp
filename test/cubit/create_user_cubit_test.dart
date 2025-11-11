import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:usercreation_app/domain/entity/address_entity.dart';
import 'package:usercreation_app/domain/entity/user_entity.dart';
import 'package:usercreation_app/domain/uses_cases/create_user.dart';
import 'package:usercreation_app/domain/uses_cases/upload_profile_photo.dart';
import 'package:usercreation_app/presentation/cubit/create_user/create_user_cubit.dart';
import 'package:usercreation_app/presentation/cubit/create_user/create_user_state.dart';

import 'create_user_cubit_test.mocks.dart';

@GenerateMocks([CreateUser, UploadProfilePhoto])
void main() {
  late CreateUserCubit createUserCubit;
  late MockCreateUser mockCreateUser;
  late MockUploadProfilePhoto mockUploadProfilePhoto;

  final testUser = UserEntity(
    firstName: 'John',
    lastName: 'Doe',
    dateOfBirth: DateTime(1990, 1, 1),
    photoUrl: '/path/to/photo.jpg',
    addresses: [
      AddressEntity(
        country: 'Colombia',
        department: 'Cundinamarca',
        city: 'Bogotá',
        address: 'Street 123',
      ),
    ],
  );

  setUp(() {
    mockCreateUser = MockCreateUser();
    mockUploadProfilePhoto = MockUploadProfilePhoto();
    createUserCubit = CreateUserCubit(
      createUser: mockCreateUser,
      uploadProfilePhoto: mockUploadProfilePhoto,
    );
  });

  tearDown(() {
    createUserCubit.close();
  });

  test('initial state is CreateUserInitial', () {
    expect(createUserCubit.state, isA<CreateUserInitial>());
  });

  blocTest<CreateUserCubit, CreateUserState>(
    'emits [CreateUserSubmitting, CreateUserSuccess] when submit succeeds without photo',
    build: () {
      when(mockCreateUser.call(any)).thenAnswer((_) async => {});
      return createUserCubit;
    },
    act: (cubit) => cubit.submit(testUser.copyWith(photoUrl: '')),
    expect: () => [
      isA<CreateUserSubmitting>(),
      isA<CreateUserSuccess>(),
    ],
    verify: (cubit) {
      final state = cubit.state as CreateUserSuccess;
      expect(state.user.firstName, 'John');
      expect(state.user.lastName, 'Doe');
      expect(state.user.id, isNotNull);
      verify(mockCreateUser.call(any)).called(1);
      verifyNever(mockUploadProfilePhoto.call(any, any));
    },
  );

  blocTest<CreateUserCubit, CreateUserState>(
    'emits [CreateUserSubmitting, CreateUserSuccess] when submit succeeds with photo',
    build: () {
      when(mockUploadProfilePhoto.call(any, any))
          .thenAnswer((_) async => 'https://example.com/photo.jpg');
      when(mockCreateUser.call(any)).thenAnswer((_) async => {});
      return createUserCubit;
    },
    act: (cubit) => cubit.submit(testUser),
    expect: () => [
      isA<CreateUserSubmitting>(),
      isA<CreateUserSuccess>(),
    ],
    verify: (cubit) {
      final state = cubit.state as CreateUserSuccess;
      expect(state.user.photoUrl, 'https://example.com/photo.jpg');
      verify(mockUploadProfilePhoto.call(any, any)).called(1);
      verify(mockCreateUser.call(any)).called(1);
    },
  );

  blocTest<CreateUserCubit, CreateUserState>(
    'emits [CreateUserSubmitting, CreateUserSuccess] when photo upload returns null',
    build: () {
      when(mockUploadProfilePhoto.call(any, any))
          .thenAnswer((_) async => null);
      when(mockCreateUser.call(any)).thenAnswer((_) async => {});
      return createUserCubit;
    },
    act: (cubit) => cubit.submit(testUser),
    expect: () => [
      isA<CreateUserSubmitting>(),
      isA<CreateUserSuccess>(),
    ],
    verify: (cubit) {
      final state = cubit.state as CreateUserSuccess;
      expect(state.user.photoUrl, '/path/to/photo.jpg');
    },
  );

  blocTest<CreateUserCubit, CreateUserState>(
    'emits [CreateUserSubmitting, CreateUserFailure] when submit fails',
    build: () {
      when(mockCreateUser.call(any))
          .thenThrow(Exception('Failed to create user'));
      return createUserCubit;
    },
    act: (cubit) => cubit.submit(testUser.copyWith(photoUrl: '')),
    expect: () => [
      isA<CreateUserSubmitting>(),
      isA<CreateUserFailure>(),
    ],
    verify: (cubit) {
      final state = cubit.state as CreateUserFailure;
      expect(state.message, contains('Failed to create user'));
    },
  );

  blocTest<CreateUserCubit, CreateUserState>(
    'emits [CreateUserSubmitting, CreateUserFailure] when photo upload fails',
    build: () {
      when(mockUploadProfilePhoto.call(any, any))
          .thenThrow(Exception('Failed to upload photo'));
      return createUserCubit;
    },
    act: (cubit) => cubit.submit(testUser),
    expect: () => [
      isA<CreateUserSubmitting>(),
      isA<CreateUserFailure>(),
    ],
  );

  blocTest<CreateUserCubit, CreateUserState>(
    'reset emits CreateUserInitial',
    build: () => createUserCubit,
    seed: () => CreateUserSuccess(testUser),
    act: (cubit) => cubit.reset(),
    expect: () => [
      isA<CreateUserInitial>(),
    ],
  );

  blocTest<CreateUserCubit, CreateUserState>(
    'assigns UUIDs to user and addresses',
    build: () {
      when(mockCreateUser.call(any)).thenAnswer((_) async => {});
      return createUserCubit;
    },
    act: (cubit) => cubit.submit(testUser.copyWith(photoUrl: '')),
    verify: (cubit) {
      final state = cubit.state as CreateUserSuccess;
      expect(state.user.id, isNotNull);
      expect(state.user.addresses.first.id, isNotNull);
    },
  );
}
