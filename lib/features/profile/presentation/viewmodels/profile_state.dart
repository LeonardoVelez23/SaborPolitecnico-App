import 'dart:typed_data';

import 'package:equatable/equatable.dart';
import 'package:sabor_politecnico/core/errors/failures.dart';
import 'package:sabor_politecnico/features/profile/domain/entities/user_profile.dart';

enum ProfileStatus { loading, ready, failure }

/// Acción en curso o terminada (para avisos y botones ocupados).
enum ProfileAction {
  none,
  saving,
  saved,
  uploadingPhoto,
  photoUpdated,
  photoRemoved,
}

class ProfileState extends Equatable {
  const ProfileState({
    this.status = ProfileStatus.loading,
    this.profile,
    this.photo,
    this.error,
    this.action = ProfileAction.none,
    this.actionError,
  });

  final ProfileStatus status;
  final UserProfile? profile;

  /// Bytes de la foto de perfil (null si no tiene o aún no se descargó).
  final Uint8List? photo;
  final Failure? error;
  final ProfileAction action;

  /// Error de la última acción (guardar, subir o quitar la foto).
  final Failure? actionError;

  bool get isSaving => action == ProfileAction.saving;
  bool get isUploadingPhoto => action == ProfileAction.uploadingPhoto;

  ProfileState copyWith({
    ProfileStatus? status,
    UserProfile? profile,
    Uint8List? Function()? photo,
    Failure? Function()? error,
    ProfileAction? action,
    Failure? Function()? actionError,
  }) => ProfileState(
    status: status ?? this.status,
    profile: profile ?? this.profile,
    photo: photo != null ? photo() : this.photo,
    error: error != null ? error() : this.error,
    action: action ?? this.action,
    actionError: actionError != null ? actionError() : this.actionError,
  );

  @override
  List<Object?> get props => [
    status,
    profile,
    photo,
    error,
    action,
    actionError,
  ];
}
