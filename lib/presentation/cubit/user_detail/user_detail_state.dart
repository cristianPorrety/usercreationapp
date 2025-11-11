import 'package:equatable/equatable.dart';

import '../../../domain/entity/user_entity.dart';

class UserDetailState extends Equatable {
  final UserEntity user;
  final bool isSaving;
  final String? errorMessage;
  final bool saveSuccess;

  const UserDetailState({
    required this.user,
    this.isSaving = false,
    this.errorMessage,
    this.saveSuccess = false,
  });

  factory UserDetailState.initial() {
    return UserDetailState(user: UserEntity(
      firstName: '',
      lastName: '',
      dateOfBirth: DateTime.now(),
    ));
  }

  UserDetailState copyWith({
    UserEntity? user,
    bool? isSaving,
    String? errorMessage,
    bool? saveSuccess,
  }) {
    return UserDetailState(
      user: user ?? this.user,
      isSaving: isSaving ?? this.isSaving,
      errorMessage: errorMessage,
      saveSuccess: saveSuccess ?? false,
    );
  }

  @override
  List<Object?> get props => [
        user,
        isSaving,
        errorMessage,
        saveSuccess,
      ];
}

