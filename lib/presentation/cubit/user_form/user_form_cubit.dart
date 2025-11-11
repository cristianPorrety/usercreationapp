import 'package:flutter_bloc/flutter_bloc.dart';
import 'user_form_state.dart';

class UserFormCubit extends Cubit<UserFormState> {
  UserFormCubit() : super(const UserFormState());

  void updateFirstName(String firstName) {
    emit(state.copyWith(firstName: firstName));
  }

  void updateLastName(String lastName) {
    emit(state.copyWith(lastName: lastName));
  }

  void updateDateOfBirth(DateTime dateOfBirth) {
    emit(state.copyWith(dateOfBirth: dateOfBirth));
  }

  void updateProfilePhoto(String? photoPath) {
    emit(state.copyWith(photoPath: photoPath));
  }

  void updateCountry(String country) {
    emit(state.copyWith(
      country: country,
      department: '',
      city: '',
    ));
  }

  void updateDepartment(String department) {
    emit(state.copyWith(
      department: department,
      city: '',
    ));
  }

  void updateCity(String city) {
    emit(state.copyWith(city: city));
  }

  void updateAddress(String address) {
    emit(state.copyWith(address: address));
  }

  void resetForm() {
    emit(const UserFormState());
  }
}
