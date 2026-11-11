import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get_it/get_it.dart';
import 'package:sabor_politecnico/core/network/api_client.dart';
import 'package:sabor_politecnico/core/network/dio_factory.dart';
import 'package:sabor_politecnico/core/session/session_cubit.dart';
import 'package:sabor_politecnico/core/session/token_storage.dart';
import 'package:sabor_politecnico/features/auth/data/datasources/auth_remote_datasource.dart';
import 'package:sabor_politecnico/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:sabor_politecnico/features/auth/domain/repositories/auth_repository.dart';
import 'package:sabor_politecnico/features/auth/domain/usecases/login_usecase.dart';
import 'package:sabor_politecnico/features/auth/presentation/viewmodels/login_viewmodel.dart';

/// Localizador de servicios de la app.
final GetIt sl = GetIt.instance;

/// Registra las dependencias. Cada feature agrega aquí su función
/// `_register<Feature>()` (datasource → repository → use cases → viewmodel).
///
/// [tokenStorage] permite inyectar un doble en los tests.
void configureDependencies({TokenStorage? tokenStorage}) {
  _registerCore(tokenStorage: tokenStorage);
  _registerAuth();
}

void _registerAuth() {
  sl
    ..registerLazySingleton<AuthRemoteDataSource>(
      () => AuthRemoteDataSourceImpl(sl()),
    )
    ..registerLazySingleton<AuthRepository>(() => AuthRepositoryImpl(sl()))
    ..registerLazySingleton(() => LoginUseCase(sl()))
    // Factory: cada pantalla de login tiene su propio ViewModel.
    ..registerFactory(() => LoginViewModel(sl(), sl()));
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
