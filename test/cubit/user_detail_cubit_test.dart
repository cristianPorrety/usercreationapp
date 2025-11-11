import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:matcher/matcher.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:usercreation_app/domain/entity/address_entity.dart';
import 'package:usercreation_app/domain/entity/user_entity.dart';
import 'package:usercreation_app/domain/uses_cases/update_user.dart';
import 'package:usercreation_app/domain/uses_cases/upload_profile_photo.dart';
import 'package:usercreation_app/presentation/cubit/user_detail/user_detail_cubit.dart';
import 'package:usercreation_app/presentation/cubit/user_detail/user_detail_state.dart';

import 'user_detail_cubit_test.mocks.dart';

@GenerateMocks([UpdateUser, UploadProfilePhoto])
void main() {
  late UserDetailCubit userDetailCubit;
  late MockUpdateUser mockUpdateUser;
  late MockUploadProfilePhoto mockUploadProfilePhoto;

  final testUser = UserEntity(
    id: '1',
    firstName: 'John',
    lastName: 'Doe',
    dateOfBirth: DateTime(1990, 1, 1),
    photoUrl: 'https://example.com/photo.jpg',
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
    mockUpdateUser = MockUpdateUser();
    mockUploadProfilePhoto = MockUploadProfilePhoto();
    userDetailCubit = UserDetailCubit(
      updateUser: mockUpdateUser,
      uploadProfilePhoto: mockUploadProfilePhoto,
    );
  });

  tearDown(() {
    userDetailCubit.close();
  });

  test('initial state has default user', () {
    expect(userDetailCubit.state.user.firstName, '');
    expect(userDetailCubit.state.user.lastName, '');
    expect(userDetailCubit.state.isSaving, false);
    expect(userDetailCubit.state.errorMessage, isNull);
    expect(userDetailCubit.state.saveSuccess, false);
  });

  blocTest<UserDetailCubit, UserDetailState>(
    'setUser updates user in state',
    build: () => userDetailCubit,
    act: (cubit) => cubit.setUser(testUser),
    expect: () => [
      UserDetailState(user: testUser),
    ],
  );

  blocTest<UserDetailCubit, UserDetailState>(
    'updateLocalUser updates user and clears error',
    build: () => userDetailCubit,
    seed: () => UserDetailState(
      user: testUser,
      errorMessage: 'Some error',
    ),
    act: (cubit) => cubit.updateLocalUser(
      testUser.copyWith(firstName: 'Jane'),
    ),
    expect: () => [
      UserDetailState(
        user: testUser.copyWith(firstName: 'Jane'),
        errorMessage: null,
      ),
    ],
  );

  blocTest<UserDetailCubit, UserDetailState>(
    'updateUser succeeds without photo upload',
    build: () {
      when(mockUpdateUser.call(any)).thenAnswer((_) async => {});
      return userDetailCubit;
    },
    seed: () => UserDetailState(user: testUser),
    act: (cubit) => cubit.updateUser(
      testUser.copyWith(firstName: 'Jane'),
    ),
    expect: () => [
      UserDetailState(
        user: testUser,
        isSaving: true,
        errorMessage: null,
        saveSuccess: false,
      ),
      UserDetailState(
        user: testUser.copyWith(firstName: 'Jane'),
        isSaving: false,
        saveSuccess: true,
      ),
    ],
    verify: (cubit) {
      verify(mockUpdateUser.call(any)).called(1);
      verifyNever(mockUploadProfilePhoto.call(any, any));
    },
  );

  blocTest<UserDetailCubit, UserDetailState>(
    'updateUser succeeds with photo upload',
    build: () {
      when(mockUploadProfilePhoto.call(any, any))
          .thenAnswer((_) async => 'https://example.com/new-photo.jpg');
      when(mockUpdateUser.call(any)).thenAnswer((_) async => {});
      return userDetailCubit;
    },
    seed: () => UserDetailState(user: testUser),
    act: (cubit) => cubit.updateUser(
      testUser,
      newPhotoPath: '/path/to/new-photo.jpg',
    ),
    expect: () => [
      UserDetailState(
        user: testUser,
        isSaving: true,
        errorMessage: null,
        saveSuccess: false,
      ),
      UserDetailState(
        user: testUser.copyWith(photoUrl: 'https://example.com/new-photo.jpg'),
        isSaving: false,
        saveSuccess: true,
      ),
    ],
    verify: (cubit) {
      verify(mockUploadProfilePhoto.call('1', '/path/to/new-photo.jpg'))
          .called(1);
      verify(mockUpdateUser.call(any)).called(1);
    },
  );

  blocTest<UserDetailCubit, UserDetailState>(
    'updateUser fails when photo upload returns null',
    build: () {
      when(mockUploadProfilePhoto.call(any, any))
          .thenAnswer((_) async => null);
      return userDetailCubit;
    },
    seed: () => UserDetailState(user: testUser),
    act: (cubit) => cubit.updateUser(
      testUser,
      newPhotoPath: '/path/to/new-photo.jpg',
    ),
    expect: () => [
      UserDetailState(
        user: testUser,
        isSaving: true,
        errorMessage: null,
        saveSuccess: false,
      ),
      predicate<UserDetailState>(
        (state) => state.errorMessage != null &&
            state.errorMessage!.contains('no_image_selected_error'),
      ),
    ],
  );

  blocTest<UserDetailCubit, UserDetailState>(
    'updateUser fails when update throws exception',
    build: () {
      when(mockUpdateUser.call(any))
          .thenThrow(Exception('Update failed'));
      return userDetailCubit;
    },
    seed: () => UserDetailState(user: testUser),
    act: (cubit) => cubit.updateUser(
      testUser.copyWith(firstName: 'Jane'),
    ),
    expect: () => [
      UserDetailState(
        user: testUser,
        isSaving: true,
        errorMessage: null,
        saveSuccess: false,
      ),
      predicate<UserDetailState>(
        (state) => state.errorMessage != null &&
            state.errorMessage!.contains('Update failed'),
      ),
    ],
  );

  blocTest<UserDetailCubit, UserDetailState>(
    'resetStatus clears success and error flags',
    build: () => userDetailCubit,
    seed: () => UserDetailState(
      user: testUser,
      saveSuccess: true,
      errorMessage: 'Some error',
    ),
    act: (cubit) => cubit.resetStatus(),
    expect: () => [
      UserDetailState(
        user: testUser,
        saveSuccess: false,
        errorMessage: null,
      ),
    ],
  );

  blocTest<UserDetailCubit, UserDetailState>(
    'resetStatus does nothing when no success or error',
    build: () => userDetailCubit,
    seed: () => UserDetailState(user: testUser),
    act: (cubit) => cubit.resetStatus(),
    expect: () => [],
  );
}
