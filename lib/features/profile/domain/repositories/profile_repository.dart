import 'dart:typed_data';

import 'package:sabor_politecnico/core/utils/result.dart';
import 'package:sabor_politecnico/features/profile/domain/entities/user_profile.dart';

abstract interface class ProfileRepository {
  Future<Result<UserProfile>> getProfile();

  /// Bytes de la foto, o null si no tiene.
  Future<Result<Uint8List?>> getPhoto();

  Future<Result<UserProfile>> updateProfile(ProfileChanges changes);

  /// Sube la foto y devuelve la fecha con la que quedó guardada.
  Future<Result<DateTime>> uploadPhoto(Uint8List bytes);

  Future<Result<void>> deletePhoto();

  /// Envía el código OTP al correo de la cuenta.
  Future<Result<void>> requestPasswordCode(String correo);

  Future<Result<void>> changePassword({
    required String otp,
    required String newPassword,
  });
}
