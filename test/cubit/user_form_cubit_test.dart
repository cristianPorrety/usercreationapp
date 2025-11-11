import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:usercreation_app/presentation/cubit/user_form/user_form_cubit.dart';
import 'package:usercreation_app/presentation/cubit/user_form/user_form_state.dart';

void main() {
  group('UserFormCubit', () {
    late UserFormCubit userFormCubit;

    setUp(() {
      userFormCubit = UserFormCubit();
    });

    tearDown(() {
      userFormCubit.close();
    });

    test('initial state has empty values', () {
      expect(userFormCubit.state, const UserFormState());
      expect(userFormCubit.state.firstName, '');
      expect(userFormCubit.state.lastName, '');
      expect(userFormCubit.state.dateOfBirth, isNull);
      expect(userFormCubit.state.photoPath, isNull);
      expect(userFormCubit.state.country, '');
      expect(userFormCubit.state.department, '');
      expect(userFormCubit.state.city, '');
      expect(userFormCubit.state.address, '');
    });

    blocTest<UserFormCubit, UserFormState>(
      'updateFirstName updates firstName',
      build: () => userFormCubit,
      act: (cubit) => cubit.updateFirstName('John'),
      expect: () => [
        const UserFormState(firstName: 'John'),
      ],
    );

    blocTest<UserFormCubit, UserFormState>(
      'updateLastName updates lastName',
      build: () => userFormCubit,
      act: (cubit) => cubit.updateLastName('Doe'),
      expect: () => [
        const UserFormState(lastName: 'Doe'),
      ],
    );

    blocTest<UserFormCubit, UserFormState>(
      'updateDateOfBirth updates dateOfBirth',
      build: () => userFormCubit,
      act: (cubit) => cubit.updateDateOfBirth(DateTime(1990, 1, 1)),
      expect: () => [
        UserFormState(dateOfBirth: DateTime(1990, 1, 1)),
      ],
    );

    blocTest<UserFormCubit, UserFormState>(
      'updateProfilePhoto updates photoPath',
      build: () => userFormCubit,
      act: (cubit) => cubit.updateProfilePhoto('/path/to/photo.jpg'),
      expect: () => [
        const UserFormState(photoPath: '/path/to/photo.jpg'),
      ],
    );

    blocTest<UserFormCubit, UserFormState>(
      'updateCountry updates country and resets department and city',
      build: () => userFormCubit,
      seed: () => const UserFormState(
        country: 'Colombia',
        department: 'Cundinamarca',
        city: 'Bogotá',
      ),
      act: (cubit) => cubit.updateCountry('USA'),
      expect: () => [
        const UserFormState(
          country: 'USA',
          department: '',
          city: '',
        ),
      ],
    );

    blocTest<UserFormCubit, UserFormState>(
      'updateDepartment updates department and resets city',
      build: () => userFormCubit,
      seed: () => const UserFormState(
        country: 'Colombia',
        department: 'Cundinamarca',
        city: 'Bogotá',
      ),
      act: (cubit) => cubit.updateDepartment('Antioquia'),
      expect: () => [
        const UserFormState(
          country: 'Colombia',
          department: 'Antioquia',
          city: '',
        ),
      ],
    );

    blocTest<UserFormCubit, UserFormState>(
      'updateCity updates city',
      build: () => userFormCubit,
      act: (cubit) => cubit.updateCity('Medellín'),
      expect: () => [
        const UserFormState(city: 'Medellín'),
      ],
    );

    blocTest<UserFormCubit, UserFormState>(
      'updateAddress updates address',
      build: () => userFormCubit,
      act: (cubit) => cubit.updateAddress('Street 123'),
      expect: () => [
        const UserFormState(address: 'Street 123'),
      ],
    );

    blocTest<UserFormCubit, UserFormState>(
      'resetForm resets all fields to initial state',
      build: () => userFormCubit,
      seed: () => const UserFormState(
        firstName: 'John',
        lastName: 'Doe',
        country: 'Colombia',
      ),
      act: (cubit) => cubit.resetForm(),
      expect: () => [
        const UserFormState(),
      ],
    );

    test('isPage1Valid returns true when all page 1 fields are filled', () {
      final state = const UserFormState(
        firstName: 'John',
        lastName: 'Doe',
        dateOfBirth: null,
      );
      expect(state.isPage1Valid, false);

      final validState = UserFormState(
        firstName: 'John',
        lastName: 'Doe',
        dateOfBirth: DateTime(1990, 1, 1),
      );
      expect(validState.isPage1Valid, true);
    });

    test('isPage2Valid returns true when all page 2 fields are filled', () {
      final state = const UserFormState(
        country: 'Colombia',
        department: 'Cundinamarca',
        city: 'Bogotá',
        address: '',
      );
      expect(state.isPage2Valid, false);

      const validState = UserFormState(
        country: 'Colombia',
        department: 'Cundinamarca',
        city: 'Bogotá',
        address: 'Street 123',
      );
      expect(validState.isPage2Valid, true);
    });
  });
}

