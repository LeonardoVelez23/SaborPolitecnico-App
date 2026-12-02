import 'package:sabor_politecnico/core/utils/result.dart';
import 'package:sabor_politecnico/features/profile/domain/entities/user_profile.dart';
import 'package:sabor_politecnico/features/profile/domain/repositories/profile_repository.dart';

class GetProfileUseCase {
  const GetProfileUseCase(this._repository);

  final ProfileRepository _repository;

  Future<Result<UserProfile>> call() => _repository.getProfile();
}

/// Foto de perfil (null si no tiene).
class GetProfilePhotoUseCase {
  const GetProfilePhotoUseCase(this._repository);

  final ProfileRepository _repository;

  Future<Result<PhotoBytes?>> call() => _repository.getPhoto();
}
