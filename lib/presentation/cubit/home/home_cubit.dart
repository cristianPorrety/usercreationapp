import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../domain/uses_cases/delete_user.dart';
import '../../../domain/uses_cases/get_users.dart';
import 'home_state.dart';

class HomeCubit extends Cubit<HomeState> {
  final GetUsers _getUsers;
  final DeleteUser _deleteUser;

  HomeCubit({
    required GetUsers getUsers,
    required DeleteUser deleteUser,
  })  : _getUsers = getUsers,
        _deleteUser = deleteUser,
        super(HomeInitial());

  Future<void> loadUsers() async {
    try {
      final users = await _getUsers();
      emit(HomeLoaded(users));
    } catch (error) {
      emit(HomeError(error.toString()));
    }
  }

  Future<void> refreshUsers() async {
    try {
      final users = await _getUsers();
      emit(HomeLoaded(users));
    } catch (error) {
      emit(HomeError(error.toString()));
    }
  }

  Future<void> deleteUser(String userId) async {
    if (state is! HomeLoaded) {
      return;
    }

    final currentUsers = (state as HomeLoaded).users;
    emit(HomeLoaded(
      currentUsers.where((user) => user.id != userId).toList(),
    ));

    try {
      await _deleteUser(userId);
      await refreshUsers();
    } catch (error) {
      emit(HomeError(error.toString()));
      await loadUsers();
    }
  }
}

