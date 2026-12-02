import 'dart:typed_data';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sabor_politecnico/core/utils/result.dart';
import 'package:sabor_politecnico/features/profile/domain/entities/user_profile.dart';
import 'package:sabor_politecnico/features/profile/domain/usecases/get_profile_usecase.dart';
import 'package:sabor_politecnico/features/profile/domain/usecases/profile_photo_usecases.dart';
import 'package:sabor_politecnico/features/profile/domain/usecases/update_profile_usecase.dart';
import 'package:sabor_politecnico/features/profile/presentation/viewmodels/profile_state.dart';

/// Perfil del cliente (RF-06): datos y foto. Vive mientras dura la sesión.
class ProfileViewModel extends Cubit<ProfileState> {
  ProfileViewModel(
    this._getProfile,
    this._getPhoto,
    this._updateProfile,
    this._uploadPhoto,
    this._deletePhoto,
  ) : super(const ProfileState());

  final GetProfileUseCase _getProfile;
  final GetProfilePhotoUseCase _getPhoto;
  final UpdateProfileUseCase _updateProfile;
  final UploadProfilePhotoUseCase _uploadPhoto;
  final DeleteProfilePhotoUseCase _deletePhoto;

  Future<void> load() async {
    if (state.status == ProfileStatus.failure) {
      emit(state.copyWith(status: ProfileStatus.loading, error: () => null));
    }
    final result = await _getProfile();
    if (isClosed) return;
    switch (result) {
      case Success(:final value):
        emit(
          state.copyWith(
            status: ProfileStatus.ready,
            profile: value,
            error: () => null,
            photo: value.hasPhoto ? null : () => null,
          ),
        );
        // La foto solo se descarga si cambió desde la última vez.
        if (value.hasPhoto && state.photo == null) await _loadPhoto();
      case Failed(:final failure):
        emit(
          state.copyWith(
            status: state.profile == null
                ? ProfileStatus.failure
                : ProfileStatus.ready,
            error: () => failure,
          ),
        );
    }
  }

  Future<void> _loadPhoto() async {
    final result = await _getPhoto();
    if (isClosed) return;
    // Si no se puede descargar se muestran las iniciales.
    if (result case Success(:final value)) {
      emit(state.copyWith(photo: () => value));
    }
  }

  Future<bool> save(ProfileChanges changes) async {
    emit(state.copyWith(action: ProfileAction.saving, actionError: () => null));
    final result = await _updateProfile(changes);
    if (isClosed) return false;
    switch (result) {
      case Success(:final value):
        emit(
          state.copyWith(
            profile: value.withPhotoDate(state.profile?.fotoActualizadaEn),
            action: ProfileAction.saved,
          ),
        );
        return true;
      case Failed(:final failure):
        emit(
          state.copyWith(
            action: ProfileAction.none,
            actionError: () => failure,
          ),
        );
        return false;
    }
  }

  Future<void> setPhoto(Uint8List bytes) async {
    emit(
      state.copyWith(
        action: ProfileAction.uploadingPhoto,
        actionError: () => null,
      ),
    );
    final result = await _uploadPhoto(bytes);
    if (isClosed) return;
    emit(switch (result) {
      Success(:final value) => state.copyWith(
        profile: state.profile?.withPhotoDate(value),
        photo: () => bytes,
        action: ProfileAction.photoUpdated,
      ),
      Failed(:final failure) => state.copyWith(
        action: ProfileAction.none,
        actionError: () => failure,
      ),
    });
  }

  Future<void> removePhoto() async {
    emit(
      state.copyWith(
        action: ProfileAction.uploadingPhoto,
        actionError: () => null,
      ),
    );
    final result = await _deletePhoto();
    if (isClosed) return;
    emit(switch (result) {
      Success() => state.copyWith(
        profile: state.profile?.withPhotoDate(null),
        photo: () => null,
        action: ProfileAction.photoRemoved,
      ),
      Failed(:final failure) => state.copyWith(
        action: ProfileAction.none,
        actionError: () => failure,
      ),
    });
  }

  /// Después de mostrar el aviso de la acción.
  void clearAction() =>
      emit(state.copyWith(action: ProfileAction.none, actionError: () => null));
}
