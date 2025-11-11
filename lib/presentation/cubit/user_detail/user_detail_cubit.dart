import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../domain/entity/user_entity.dart';
import '../../../domain/uses_cases/update_user.dart';
import '../../../domain/uses_cases/upload_profile_photo.dart';
import 'user_detail_state.dart';

class UserDetailCubit extends Cubit<UserDetailState> {
  final UpdateUser _updateUser;
  final UploadProfilePhoto _uploadProfilePhoto;

  UserDetailCubit({
    required UpdateUser updateUser,
    required UploadProfilePhoto uploadProfilePhoto,
  })  : _updateUser = updateUser,
        _uploadProfilePhoto = uploadProfilePhoto,
        super(UserDetailState.initial());

  Future<void> updateUser(UserEntity updatedUser, {String? newPhotoPath}) async {
    emit(state.copyWith(isSaving: true, errorMessage: null, saveSuccess: false));

    try {
      UserEntity userToPersist = updatedUser;

      if (newPhotoPath != null) {
        final uploadedPhotoUrl = await _uploadProfilePhoto(
          state.user.id!,
          newPhotoPath,
        );

        if (uploadedPhotoUrl == null) {
          throw Exception('no_image_selected_error');
        }

        userToPersist = userToPersist.copyWith(photoUrl: uploadedPhotoUrl);
      }

      await _updateUser(userToPersist);

      emit(
        state.copyWith(
          user: userToPersist,
          isSaving: false,
          saveSuccess: true,
        ),
      );
    } catch (error) {
      emit(
        state.copyWith(
          isSaving: false,
          errorMessage: error.toString(),
        ),
      );
    }
  }

  void setUser(UserEntity user) {
    emit(state.copyWith(user: user));
  }

  void updateLocalUser(UserEntity user) {
    emit(state.copyWith(user: user, errorMessage: null));
  }

  void resetStatus() {
    if (state.saveSuccess || state.errorMessage != null) {
      emit(state.copyWith(saveSuccess: false, errorMessage: null));
    }
  }
}

