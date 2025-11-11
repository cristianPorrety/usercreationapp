import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';

import '../../../domain/entity/address_entity.dart';
import '../../../domain/entity/user_entity.dart';
import '../../../domain/uses_cases/create_user.dart';
import '../../../domain/uses_cases/upload_profile_photo.dart';
import 'create_user_state.dart';

class CreateUserCubit extends Cubit<CreateUserState> {
  final CreateUser _createUser;
  final UploadProfilePhoto _uploadProfilePhoto;

  CreateUserCubit({
    required CreateUser createUser,
    required UploadProfilePhoto uploadProfilePhoto,
  })  : _createUser = createUser,
        _uploadProfilePhoto = uploadProfilePhoto,
        super(CreateUserInitial());

  Future<void> submit(UserEntity user) async {
    emit(CreateUserSubmitting());

    try {
      final String userId = const Uuid().v4();
      final List<AddressEntity> addresses = user.addresses
          .map((address) => address.copyWith(id: const Uuid().v4()))
          .toList();

      UserEntity preparedUser = user.copyWith(
        id: userId,
        addresses: addresses,
      );

      if (preparedUser.photoUrl != null && preparedUser.photoUrl!.isNotEmpty) {
        final uploadedPhotoUrl = await _uploadProfilePhoto(
          preparedUser.id!,
          preparedUser.photoUrl!,
        );

        if (uploadedPhotoUrl != null) {
          preparedUser = preparedUser.copyWith(photoUrl: uploadedPhotoUrl);
        }
      }

      await _createUser(preparedUser);

      emit(CreateUserSuccess(preparedUser));
    } catch (error) {
      emit(CreateUserFailure(error.toString()));
    }
  }

  void reset() {
    emit(CreateUserInitial());
  }
}

