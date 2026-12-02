import 'dart:typed_data';

import 'package:sabor_politecnico/core/errors/exception_mapper.dart';
import 'package:sabor_politecnico/core/errors/exceptions.dart';
import 'package:sabor_politecnico/core/utils/result.dart';
import 'package:sabor_politecnico/features/profile/data/datasources/profile_remote_datasource.dart';
import 'package:sabor_politecnico/features/profile/domain/entities/user_profile.dart';
import 'package:sabor_politecnico/features/profile/domain/repositories/profile_repository.dart';

class ProfileRepositoryImpl implements ProfileRepository {
  const ProfileRepositoryImpl(this._remote);

  final ProfileRemoteDataSource _remote;

  @override
  Future<Result<UserProfile>> getProfile() => _guard(_remote.getProfile);

  @override
  Future<Result<Uint8List?>> getPhoto() => _guard(_remote.getPhoto);

  @override
  Future<Result<UserProfile>> updateProfile(ProfileChanges changes) =>
      _guard(() => _remote.updateProfile(changes));

  @override
  Future<Result<DateTime>> uploadPhoto(Uint8List bytes) =>
      _guard(() => _remote.uploadPhoto(bytes));

  @override
  Future<Result<void>> deletePhoto() => _guard(_remote.deletePhoto);

  @override
  Future<Result<void>> requestPasswordCode(String correo) =>
      _guard(() => _remote.requestPasswordCode(correo));

  @override
  Future<Result<void>> changePassword({
    required String otp,
    required String newPassword,
  }) =>
      _guard(() => _remote.changePassword(otp: otp, newPassword: newPassword));

  Future<Result<T>> _guard<T>(Future<T> Function() call) async {
    try {
      return Success(await call());
    } on AppException catch (e) {
      return Failed(e.toFailure());
    }
  }
}
