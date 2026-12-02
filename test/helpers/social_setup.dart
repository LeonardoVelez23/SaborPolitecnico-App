import 'package:dio/dio.dart';
import 'package:sabor_politecnico/core/network/api_client.dart';
import 'package:sabor_politecnico/features/auth/data/datasources/social_auth_remote_datasource.dart';
import 'package:sabor_politecnico/features/auth/data/repositories/social_auth_repository_impl.dart';

import 'social_fakes.dart';

/// Repositorio real de ingreso con Google sobre [FakeSocialSignIn] y un
/// servidor simulado con [RoutedAdapter].
SocialAuthRepositoryImpl socialRepository(
  FakeSocialSignIn provider,
  RoutedAdapter adapter,
) => SocialAuthRepositoryImpl(
  SocialAuthRemoteDataSourceImpl(
    ApiClient(
      Dio(BaseOptions(baseUrl: 'https://api.test/api/v1/'))
        ..httpClientAdapter = adapter,
    ),
  ),
  provider,
);

Map<String, dynamic> conflictBody(String codigo, Map<String, dynamic> datos) =>
    {
      'success': false,
      'message': 'Falta un paso',
      'codigo': codigo,
      'data': datos,
    };
