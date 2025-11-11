import 'package:equatable/equatable.dart';

import '../../../domain/entity/user_entity.dart';

abstract class CreateUserState extends Equatable {
  const CreateUserState();

  @override
  List<Object?> get props => [];
}

class CreateUserInitial extends CreateUserState {}

class CreateUserSubmitting extends CreateUserState {}

class CreateUserSuccess extends CreateUserState {
  final UserEntity user;

  const CreateUserSuccess(this.user);

  @override
  List<Object?> get props => [user];
}

class CreateUserFailure extends CreateUserState {
  final String message;

  const CreateUserFailure(this.message);

  @override
  List<Object?> get props => [message];
}

