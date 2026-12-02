import 'package:sabor_politecnico/core/utils/result.dart';
import 'package:sabor_politecnico/features/profile/domain/entities/user_profile.dart';
import 'package:sabor_politecnico/features/profile/domain/repositories/profile_repository.dart';

/// Sube o reemplaza la foto de perfil.
class UploadProfilePhotoUseCase {
  const UploadProfilePhotoUseCase(this._repository);

  final ProfileRepository _repository;

  Future<Result<DateTime>> call(PhotoBytes bytes) =>
      _repository.uploadPhoto(bytes);
}

/// Quita la foto de perfil.
class DeleteProfilePhotoUseCase {
  const DeleteProfilePhotoUseCase(this._repository);

  final ProfileRepository _repository;

  Future<Result<void>> call() => _repository.deletePhoto();
}
