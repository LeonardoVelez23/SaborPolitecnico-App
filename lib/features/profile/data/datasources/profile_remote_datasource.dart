import 'dart:convert';
import 'dart:typed_data';

import 'package:sabor_politecnico/core/errors/exceptions.dart';
import 'package:sabor_politecnico/core/errors/message_code.dart';
import 'package:sabor_politecnico/core/network/api_client.dart';
import 'package:sabor_politecnico/features/profile/data/models/user_profile_model.dart';
import 'package:sabor_politecnico/features/profile/domain/entities/user_profile.dart';

abstract interface class ProfileRemoteDataSource {
  Future<UserProfile> getProfile();
  Future<Uint8List?> getPhoto();
  Future<UserProfile> updateProfile(ProfileChanges changes);
  Future<DateTime> uploadPhoto(Uint8List bytes);
  Future<void> deletePhoto();
  Future<void> requestPasswordCode(String correo);
  Future<void> changePassword({
    required String otp,
    required String newPassword,
  });
}

/// Endpoints `/perfil` del cliente de la sesión.
class ProfileRemoteDataSourceImpl implements ProfileRemoteDataSource {
  const ProfileRemoteDataSourceImpl(this._client);

  final ApiClient _client;

  @override
  Future<UserProfile> getProfile() async =>
      UserProfileModel.fromJson(await _client.get('perfil'));

  @override
  Future<Uint8List?> getPhoto() async {
    try {
      final data = await _client.get('perfil/foto');
      if (data case {'imagen': final String imagen}) {
        return base64Decode(imagen);
      }
      throw const ServerException.of(MessageCode.unexpectedResponse);
    } on ServerException catch (e) {
      // 404: el cliente no tiene foto.
      if (e.statusCode == 404) return null;
      rethrow;
    } on FormatException {
      throw const ServerException.of(MessageCode.unexpectedResponse);
    }
  }

  @override
  Future<UserProfile> updateProfile(ProfileChanges changes) async =>
      UserProfileModel.fromJson(
        await _client.put(
          'perfil',
          data: UserProfileModel.changesToJson(changes),
        ),
      );

  @override
  Future<DateTime> uploadPhoto(Uint8List bytes) async {
    final data = await _client.put(
      'perfil/foto',
      data: {'imagen': base64Encode(bytes)},
    );
    if (data case {'foto_actualizada_en': final String fecha}) {
      return DateTime.tryParse(fecha) ?? DateTime.now();
    }
    return DateTime.now();
  }

  @override
  Future<void> deletePhoto() => _client.delete('perfil/foto');

  @override
  Future<void> requestPasswordCode(String correo) => _client.post(
    'auth/forgot-password',
    data: {'email': correo},
    requiresAuth: false,
  );

  @override
  Future<void> changePassword({
    required String otp,
    required String newPassword,
  }) => _client.put('perfil', data: {'contrasenia': newPassword, 'otp': otp});
}
