import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get_it/get_it.dart';
import 'package:sabor_politecnico/core/network/api_client.dart';
import 'package:sabor_politecnico/core/network/dio_factory.dart';
import 'package:sabor_politecnico/core/session/session_cubit.dart';
import 'package:sabor_politecnico/core/session/token_storage.dart';

/// Localizador de servicios de la app.
final GetIt sl = GetIt.instance;

/// Registra las dependencias. Cada feature agrega aquí su función
/// `_register<Feature>()` (datasource → repository → use cases → viewmodel).
///
/// [tokenStorage] permite inyectar un doble en los tests.
void configureDependencies({TokenStorage? tokenStorage}) {
  _registerCore(tokenStorage: tokenStorage);
}

void _registerCore({TokenStorage? tokenStorage}) {
  sl
    ..registerLazySingleton<TokenStorage>(
      () => tokenStorage ?? SecureTokenStorage(const FlutterSecureStorage()),
    )
    ..registerLazySingleton<SessionCubit>(() => SessionCubit(sl()))
    ..registerLazySingleton<Dio>(
      () => createDio(
        tokenStorage: sl(),
        onUnauthorized: () => sl<SessionCubit>().end(),
      ),
    )
    ..registerLazySingleton<ApiClient>(() => ApiClient(sl()));
}
