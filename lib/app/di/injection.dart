import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sabor_politecnico/app/coordinators/client_coordinator.dart';
import 'package:sabor_politecnico/app/coordinators/reorder_usecase.dart';
import 'package:sabor_politecnico/app/di/legal_version_adapter.dart';
import 'package:sabor_politecnico/app/di/staff_menu_adapter.dart';
import 'package:sabor_politecnico/app/router/app_router.dart';
import 'package:sabor_politecnico/app/router/routes/auth_routes.dart';
import 'package:sabor_politecnico/app/router/routes/client_routes.dart';
import 'package:sabor_politecnico/app/router/routes/staff_routes.dart';
import 'package:sabor_politecnico/core/constants/map_constants.dart';
import 'package:sabor_politecnico/features/platform/data/datasources/platform_remote_datasource.dart';
import 'package:sabor_politecnico/features/platform/data/repositories/platform_repository_impl.dart';
import 'package:sabor_politecnico/features/platform/domain/repositories/platform_repository.dart';
import 'package:sabor_politecnico/features/platform/domain/usecases/create_branch_usecase.dart';
import 'package:sabor_politecnico/features/platform/domain/usecases/create_restaurant_admin_usecase.dart';
import 'package:sabor_politecnico/features/platform/domain/usecases/create_restaurant_usecase.dart';
import 'package:sabor_politecnico/features/platform/domain/usecases/get_restaurant_admins_usecase.dart';
import 'package:sabor_politecnico/features/platform/domain/usecases/get_restaurant_branches_usecase.dart';
import 'package:sabor_politecnico/features/platform/domain/usecases/get_restaurant_usecase.dart';
import 'package:sabor_politecnico/features/platform/domain/usecases/get_restaurants_usecase.dart';
import 'package:sabor_politecnico/features/platform/domain/usecases/reactivate_restaurant_usecase.dart';
import 'package:sabor_politecnico/features/platform/domain/usecases/renew_membership_usecase.dart';
import 'package:sabor_politecnico/features/platform/domain/usecases/set_membership_expiry_usecase.dart';
import 'package:sabor_politecnico/features/platform/domain/usecases/suspend_restaurant_usecase.dart';
import 'package:sabor_politecnico/features/platform/domain/usecases/update_restaurant_usecase.dart';
import 'package:sabor_politecnico/features/platform/presentation/viewmodels/admin_form_viewmodel.dart';
import 'package:sabor_politecnico/features/platform/presentation/viewmodels/branch_form_viewmodel.dart';
import 'package:sabor_politecnico/features/platform/presentation/viewmodels/restaurant_form_viewmodel.dart';
import 'package:sabor_politecnico/features/platform/presentation/viewmodels/restaurant_detail_viewmodel.dart';
import 'package:sabor_politecnico/features/platform/presentation/viewmodels/restaurants_viewmodel.dart';
import 'package:sabor_politecnico/core/alerts/local_new_order_alert.dart';
import 'package:sabor_politecnico/core/alerts/new_order_alert.dart';
import 'package:sabor_politecnico/features/deliveries/data/datasources/deliveries_remote_datasource.dart';
import 'package:sabor_politecnico/features/deliveries/data/repositories/deliveries_repository_impl.dart';
import 'package:sabor_politecnico/features/deliveries/domain/repositories/deliveries_repository.dart';
import 'package:sabor_politecnico/features/deliveries/domain/usecases/complete_delivery_usecase.dart';
import 'package:sabor_politecnico/features/deliveries/domain/usecases/get_deliveries_usecase.dart';
import 'package:sabor_politecnico/features/deliveries/domain/usecases/mark_delivery_on_the_way_usecase.dart';
import 'package:sabor_politecnico/features/deliveries/domain/usecases/take_delivery_usecase.dart';
import 'package:sabor_politecnico/features/deliveries/presentation/viewmodels/deliveries_viewmodel.dart';
import 'package:sabor_politecnico/features/staff/data/datasources/branch_pause_remote_datasource.dart';
import 'package:sabor_politecnico/features/staff/data/datasources/staff_catalog_remote_datasource.dart';
import 'package:sabor_politecnico/features/staff/data/repositories/branch_pause_repository_impl.dart';
import 'package:sabor_politecnico/features/staff/data/repositories/staff_catalog_repository_impl.dart';
import 'package:sabor_politecnico/features/staff/data/repositories/store_new_order_sound_preferences.dart';
import 'package:sabor_politecnico/features/staff/domain/repositories/branch_pause_repository.dart';
import 'package:sabor_politecnico/features/staff/domain/repositories/new_order_sound_preferences.dart';
import 'package:sabor_politecnico/features/staff/domain/repositories/staff_catalog_repository.dart';
import 'package:sabor_politecnico/features/staff/domain/repositories/staff_catalog_source.dart';
import 'package:sabor_politecnico/features/staff/domain/usecases/branch_pause_usecases.dart';
import 'package:sabor_politecnico/features/staff/domain/usecases/new_order_alerts.dart';
import 'package:sabor_politecnico/features/staff/domain/usecases/staff_catalog_usecases.dart';
import 'package:sabor_politecnico/features/staff/presentation/viewmodels/branch_pause_viewmodel.dart';
import 'package:sabor_politecnico/features/staff/presentation/viewmodels/new_order_sound_viewmodel.dart';
import 'package:sabor_politecnico/features/staff/presentation/viewmodels/staff_products_viewmodel.dart';
import 'package:sabor_politecnico/features/staff/data/datasources/restaurant_status_remote_datasource.dart';
import 'package:sabor_politecnico/features/staff/data/datasources/staff_remote_datasource.dart';
import 'package:sabor_politecnico/features/staff/data/repositories/restaurant_status_repository_impl.dart';
import 'package:sabor_politecnico/features/staff/data/repositories/staff_repository_impl.dart';
import 'package:sabor_politecnico/features/staff/domain/entities/staff_role.dart';
import 'package:sabor_politecnico/features/staff/domain/repositories/restaurant_status_repository.dart';
import 'package:sabor_politecnico/features/staff/domain/repositories/staff_menu_source.dart';
import 'package:sabor_politecnico/features/staff/domain/repositories/staff_repository.dart';
import 'package:sabor_politecnico/features/staff/domain/usecases/change_order_status_usecase.dart';
import 'package:sabor_politecnico/features/staff/domain/usecases/charge_order_usecase.dart';
import 'package:sabor_politecnico/features/staff/domain/usecases/get_restaurant_status_usecase.dart';
import 'package:sabor_politecnico/features/staff/domain/usecases/get_staff_orders_usecase.dart';
import 'package:sabor_politecnico/features/staff/domain/usecases/get_tables_usecase.dart';
import 'package:sabor_politecnico/features/staff/domain/usecases/get_take_order_menu_usecase.dart';
import 'package:sabor_politecnico/features/staff/domain/usecases/place_table_order_usecase.dart';
import 'package:sabor_politecnico/features/staff/presentation/viewmodels/restaurant_status_viewmodel.dart';
import 'package:sabor_politecnico/features/staff/presentation/viewmodels/staff_orders_viewmodel.dart';
import 'package:sabor_politecnico/features/staff/presentation/viewmodels/tables_viewmodel.dart';
import 'package:sabor_politecnico/features/staff/presentation/viewmodels/take_order_viewmodel.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get_it/get_it.dart';
import 'package:sabor_politecnico/core/auth/firebase_social_sign_in.dart';
import 'package:sabor_politecnico/core/config/app_config.dart';
import 'package:sabor_politecnico/core/config/firebase_remote_values.dart';
import 'package:sabor_politecnico/core/config/key_value_store.dart';
import 'package:sabor_politecnico/core/config/remote_app_config.dart';
import 'package:sabor_politecnico/core/crash/crash_preferences.dart';
import 'package:sabor_politecnico/core/crash/crash_reporter.dart';
import 'package:sabor_politecnico/core/crash/firebase_crash_reporter.dart';
import 'package:sabor_politecnico/core/favorites/favorites_repository.dart';
import 'package:sabor_politecnico/core/favorites/favorites_repository_impl.dart';
import 'package:sabor_politecnico/core/favorites/favorites_viewmodel.dart';
import 'package:sabor_politecnico/core/images/cached_remote_image_provider.dart';
import 'package:sabor_politecnico/core/images/remote_image_provider.dart';
import 'package:sabor_politecnico/core/network/cache_policy.dart';
import 'package:sabor_politecnico/core/network/http_cache_store.dart';
import 'package:sabor_politecnico/core/platform/app_settings_opener.dart';
import 'package:sabor_politecnico/core/platform/url_launcher.dart';
import 'package:sabor_politecnico/core/push/catalog_sync.dart';
import 'package:sabor_politecnico/core/push/catalog_topic_preferences.dart';
import 'package:sabor_politecnico/core/push/firebase_push_messaging.dart';
import 'package:sabor_politecnico/core/push/push_messaging.dart';
import 'package:sabor_politecnico/features/notifications/data/datasources/devices_remote_datasource.dart';
import 'package:sabor_politecnico/features/notifications/data/repositories/devices_repository_impl.dart';
import 'package:sabor_politecnico/features/notifications/data/repositories/push_preferences_impl.dart';
import 'package:sabor_politecnico/features/notifications/domain/repositories/devices_repository.dart';
import 'package:sabor_politecnico/features/notifications/domain/repositories/push_preferences.dart';
import 'package:sabor_politecnico/features/notifications/domain/services/push_notifications.dart';
import 'package:sabor_politecnico/features/notifications/domain/services/push_registrar.dart';
import 'package:sabor_politecnico/features/notifications/presentation/viewmodels/notifications_settings_viewmodel.dart';
import 'package:sabor_politecnico/features/app_update/data/repositories/update_preferences_impl.dart';
import 'package:sabor_politecnico/features/app_update/domain/repositories/update_preferences.dart';
import 'package:sabor_politecnico/features/app_update/presentation/viewmodels/update_notice_viewmodel.dart';
import 'package:sabor_politecnico/features/profile/presentation/viewmodels/crash_reports_viewmodel.dart';
import 'package:sabor_politecnico/core/location/device_location_provider.dart';
import 'package:sabor_politecnico/core/location/location_provider.dart';
import 'package:sabor_politecnico/core/security/biometric_authenticator.dart';
import 'package:sabor_politecnico/core/security/local_biometric_authenticator.dart';
import 'package:sabor_politecnico/features/auth/data/datasources/biometric_credential_storage.dart';
import 'package:sabor_politecnico/features/auth/domain/usecases/biometric_usecases.dart';
import 'package:sabor_politecnico/features/auth/presentation/viewmodels/biometric_offer_viewmodel.dart';
import 'package:sabor_politecnico/features/auth/presentation/viewmodels/biometric_settings_viewmodel.dart';
import 'package:sabor_politecnico/core/network/api_client.dart';
import 'package:sabor_politecnico/core/network/dio_factory.dart';
import 'package:sabor_politecnico/core/session/expiry_scheduler.dart';
import 'package:sabor_politecnico/core/session/inactivity_watcher.dart';
import 'package:sabor_politecnico/core/session/session_controller.dart';
import 'package:sabor_politecnico/core/session/session_cubit.dart';
import 'package:sabor_politecnico/core/session/token_storage.dart';
import 'package:sabor_politecnico/features/auth/data/datasources/auth_remote_datasource.dart';
import 'package:sabor_politecnico/features/auth/data/datasources/biometric_remote_datasource.dart';
import 'package:sabor_politecnico/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:sabor_politecnico/features/auth/data/repositories/biometric_repository_impl.dart';
import 'package:sabor_politecnico/features/auth/domain/repositories/auth_repository.dart';
import 'package:sabor_politecnico/features/auth/domain/repositories/biometric_repository.dart';
import 'package:sabor_politecnico/features/auth/domain/repositories/legal_version_source.dart';
import 'package:sabor_politecnico/features/auth/domain/usecases/get_legal_version_usecase.dart';
import 'package:sabor_politecnico/features/auth/domain/usecases/login_usecase.dart';
import 'package:sabor_politecnico/features/auth/domain/usecases/register_usecase.dart';
import 'package:sabor_politecnico/features/auth/domain/usecases/request_password_reset_usecase.dart';
import 'package:sabor_politecnico/features/auth/domain/usecases/reset_password_usecase.dart';
import 'package:sabor_politecnico/features/auth/presentation/viewmodels/login_viewmodel.dart';
import 'package:sabor_politecnico/features/auth/presentation/viewmodels/recover_password_viewmodel.dart';
import 'package:sabor_politecnico/features/auth/presentation/viewmodels/register_viewmodel.dart';
import 'package:sabor_politecnico/features/branches/data/datasources/branch_local_datasource.dart';
import 'package:sabor_politecnico/features/branches/data/datasources/branches_remote_datasource.dart';
import 'package:sabor_politecnico/features/branches/data/repositories/branches_repository_impl.dart';
import 'package:sabor_politecnico/features/branches/domain/repositories/branches_repository.dart';
import 'package:sabor_politecnico/features/branches/domain/usecases/branch_usecases.dart';
import 'package:sabor_politecnico/features/branches/domain/usecases/nearest_branch.dart';
import 'package:sabor_politecnico/features/branches/domain/usecases/recommend_branches_usecase.dart';
import 'package:sabor_politecnico/features/branches/domain/usecases/switch_branch_usecase.dart';
import 'package:sabor_politecnico/features/branches/presentation/viewmodels/branch_viewmodel.dart';
import 'package:sabor_politecnico/features/branches/presentation/viewmodels/locations_viewmodel.dart';
import 'package:sabor_politecnico/features/addresses/data/datasources/addresses_remote_datasource.dart';
import 'package:sabor_politecnico/features/addresses/data/repositories/addresses_repository_impl.dart';
import 'package:sabor_politecnico/features/addresses/domain/repositories/addresses_repository.dart';
import 'package:sabor_politecnico/features/addresses/domain/usecases/create_address_usecase.dart';
import 'package:sabor_politecnico/features/addresses/domain/usecases/delete_address_usecase.dart';
import 'package:sabor_politecnico/features/addresses/domain/usecases/get_addresses_usecase.dart';
import 'package:sabor_politecnico/features/addresses/domain/usecases/update_address_usecase.dart';
import 'package:sabor_politecnico/features/addresses/presentation/viewmodels/address_form_viewmodel.dart';
import 'package:sabor_politecnico/features/addresses/presentation/viewmodels/addresses_viewmodel.dart';
import 'package:sabor_politecnico/features/cart/data/datasources/cart_remote_datasource.dart';
import 'package:sabor_politecnico/features/cart/data/repositories/cart_repository_impl.dart';
import 'package:sabor_politecnico/features/cart/domain/repositories/cart_repository.dart';
import 'package:sabor_politecnico/features/cart/domain/usecases/cart_sync_usecases.dart';
import 'package:sabor_politecnico/features/cart/domain/usecases/place_order_usecase.dart';
import 'package:sabor_politecnico/features/cart/domain/usecases/quote_delivery_usecase.dart';
import 'package:sabor_politecnico/features/cart/presentation/viewmodels/cart_viewmodel.dart';
import 'package:sabor_politecnico/features/cart/presentation/viewmodels/delivery_quote_viewmodel.dart';
import 'package:sabor_politecnico/features/legal/data/datasources/legal_remote_datasource.dart';
import 'package:sabor_politecnico/features/legal/data/repositories/legal_repository_impl.dart';
import 'package:sabor_politecnico/features/legal/domain/entities/legal_document.dart';
import 'package:sabor_politecnico/features/legal/domain/repositories/legal_repository.dart';
import 'package:sabor_politecnico/features/legal/domain/usecases/get_cached_legal_document_usecase.dart';
import 'package:sabor_politecnico/features/legal/domain/usecases/get_legal_document_usecase.dart';
import 'package:sabor_politecnico/features/legal/presentation/viewmodels/legal_viewmodel.dart';
import 'package:sabor_politecnico/features/menu/data/datasources/menu_remote_datasource.dart';
import 'package:sabor_politecnico/features/menu/data/repositories/menu_repository_impl.dart';
import 'package:sabor_politecnico/features/menu/domain/repositories/menu_repository.dart';
import 'package:sabor_politecnico/features/menu/domain/usecases/get_menu_usecase.dart';
import 'package:sabor_politecnico/features/menu/presentation/viewmodels/menu_viewmodel.dart';
import 'package:sabor_politecnico/features/orders/data/datasources/orders_remote_datasource.dart';
import 'package:sabor_politecnico/features/orders/data/repositories/orders_repository_impl.dart';
import 'package:sabor_politecnico/features/orders/domain/repositories/orders_repository.dart';
import 'package:sabor_politecnico/features/orders/domain/usecases/get_my_orders_usecase.dart';
import 'package:sabor_politecnico/features/orders/domain/usecases/get_my_payments_usecase.dart';
import 'package:sabor_politecnico/features/orders/presentation/viewmodels/payments_viewmodel.dart';
import 'package:sabor_politecnico/features/orders/domain/usecases/rate_order_usecase.dart';
import 'package:sabor_politecnico/features/orders/domain/usecases/start_card_payment_usecase.dart';
import 'package:sabor_politecnico/features/orders/presentation/viewmodels/order_rating_viewmodel.dart';
import 'package:sabor_politecnico/features/orders/presentation/viewmodels/orders_viewmodel.dart';
import 'package:sabor_politecnico/features/profile/data/datasources/profile_remote_datasource.dart';
import 'package:sabor_politecnico/features/profile/data/repositories/profile_repository_impl.dart';
import 'package:sabor_politecnico/features/profile/domain/repositories/profile_repository.dart';
import 'package:sabor_politecnico/features/profile/domain/usecases/change_password_usecases.dart';
import 'package:sabor_politecnico/features/profile/domain/usecases/get_profile_usecase.dart';
import 'package:sabor_politecnico/features/profile/domain/usecases/profile_photo_usecases.dart';
import 'package:sabor_politecnico/features/profile/domain/usecases/update_profile_usecase.dart';
import 'package:sabor_politecnico/features/profile/presentation/viewmodels/change_password_viewmodel.dart';
import 'package:sabor_politecnico/features/profile/presentation/viewmodels/profile_viewmodel.dart';
import 'package:sabor_politecnico/features/profile/data/datasources/privacy_remote_datasource.dart';
import 'package:sabor_politecnico/features/profile/data/repositories/privacy_repository_impl.dart';
import 'package:sabor_politecnico/features/profile/domain/repositories/privacy_repository.dart';
import 'package:sabor_politecnico/core/app_check/app_check_token_source.dart';
import 'package:sabor_politecnico/core/app_check/firebase_app_check_token_source.dart';
import 'package:sabor_politecnico/core/auth/social_sign_in.dart';
import 'package:sabor_politecnico/features/auth/data/datasources/social_auth_remote_datasource.dart';
import 'package:sabor_politecnico/features/auth/data/repositories/social_auth_repository_impl.dart';
import 'package:sabor_politecnico/features/auth/domain/repositories/social_auth_repository.dart';
import 'package:sabor_politecnico/features/auth/domain/usecases/social_auth_usecases.dart';
import 'package:sabor_politecnico/features/auth/presentation/viewmodels/linked_providers_viewmodel.dart';
import 'package:sabor_politecnico/features/auth/presentation/viewmodels/social_login_viewmodel.dart';
import 'package:sabor_politecnico/features/auth/presentation/viewmodels/social_signup_viewmodels.dart';
import 'package:sabor_politecnico/features/profile/domain/usecases/delete_account_usecase.dart';
import 'package:sabor_politecnico/features/profile/domain/usecases/get_my_data_usecase.dart';
import 'package:sabor_politecnico/features/profile/presentation/viewmodels/privacy_viewmodel.dart';

/// Localizador de servicios de la app.
final GetIt sl = GetIt.instance;

/// Registra las dependencias de producción con los servicios de Firebase
/// (Crashlytics, Remote Config, FCM y Google Sign-In) y caché en disco.
///
/// Debe llamarse después de `Firebase.initializeApp`.
void configureProductionDependencies() {
  // Reportes de fallos (RNF-23): la recolección empieza apagada (manifiesto)
  // y se enciende según la preferencia del cliente, nunca en depuración.
  final crashReporter = FirebaseCrashReporter();
  installCrashHandlers(crashReporter);

  final appConfig = RemoteAppConfig(
    FirebaseRemoteValues(),
    installedBuild: installedBuildNumber,
  );
  // App Check (RNF-24): primero, lo usan los demás servicios de Firebase.
  final appCheck = FirebaseAppCheckTokenSource();
  unawaited(appCheck.token());
  // Notificaciones push (RF-46): canal "pedidos" y avisos tocados.
  final pushMessaging = FirebasePushMessaging();
  unawaited(pushMessaging.init());
  // Aviso con sonido de pedidos nuevos para cocina y caja (RF-101).
  final newOrderAlert = LocalNewOrderAlert();
  unawaited(newOrderAlert.init());

  configureDependencies(
    httpCacheStore: FileHttpCacheStore(getApplicationCacheDirectory),
    appConfig: appConfig,
    crashReporter: crashReporter,
    pushMessaging: pushMessaging,
    newOrderAlert: newOrderAlert,
    // Ingreso con Google (RF-49) por Firebase Authentication.
    socialSignIn: FirebaseSocialSignIn(),
    appCheck: appCheck,
  );
}

/// Registra las dependencias. Cada feature agrega aquí su función
/// `_register<Feature>()` (datasource → repository → use cases → viewmodel).
///
/// [tokenStorage] permite inyectar un doble en los tests. [appConfig],
/// [crashReporter] y [pushMessaging] los pasa [configureProductionDependencies]
/// con Firebase; sin ellos (tests) se usan los valores por defecto, no se
/// envía ningún reporte y no hay notificaciones.
void configureDependencies({
  TokenStorage? tokenStorage,
  HttpCacheStore? httpCacheStore,
  CachePolicy? cachePolicy,
  AppConfig? appConfig,
  CrashReporter? crashReporter,
  KeyValueStore? keyValueStore,
  FavoritesRepository? favoritesRepository,
  PushMessaging? pushMessaging,
  AppSettingsOpener? appSettingsOpener,
  UrlLauncher? urlLauncher,
  BiometricAuthenticator? biometricAuthenticator,
  BiometricCredentialStorage? biometricStorage,
  LocationProvider? locationProvider,
  TileProvider Function()? mapTileProvider,
  RemoteImageProvider? remoteImageProvider,
  SocialSignIn? socialSignIn,
  NewOrderAlert? newOrderAlert,
  AppCheckTokenSource? appCheck,
}) {
  _registerCore(
    appCheck: appCheck,
    tokenStorage: tokenStorage,
    httpCacheStore: httpCacheStore,
    cachePolicy: cachePolicy,
    urlLauncher: urlLauncher,
    remoteImageProvider: remoteImageProvider,
  );
  _registerAppConfig(
    appConfig: appConfig,
    crashReporter: crashReporter,
    keyValueStore: keyValueStore,
  );
  _registerFavorites(favoritesRepository: favoritesRepository);
  _registerAuth(
    biometricAuthenticator: biometricAuthenticator,
    biometricStorage: biometricStorage,
  );
  _registerSocialAuth(socialSignIn: socialSignIn);
  _registerNotifications(
    pushMessaging: pushMessaging,
    appSettingsOpener: appSettingsOpener,
  );
  _registerLegal();
  _registerBranches(
    locationProvider: locationProvider,
    mapTileProvider: mapTileProvider,
  );
  _registerMenu();
  _registerProfile();
  _registerAddresses();
  _registerCart();
  _registerOrders();
  _registerStaff(newOrderAlert: newOrderAlert);
  _registerDeliveries();
  _registerPlatform();
  _registerRouter();
}

void _registerAuth({
  BiometricAuthenticator? biometricAuthenticator,
  BiometricCredentialStorage? biometricStorage,
}) {
  sl
    ..registerLazySingleton<AuthRemoteDataSource>(
      () => AuthRemoteDataSourceImpl(sl()),
    )
    ..registerLazySingleton<BiometricRemoteDataSource>(
      () => BiometricRemoteDataSourceImpl(sl()),
    )
    ..registerLazySingleton<BiometricAuthenticator>(
      () => biometricAuthenticator ?? LocalBiometricAuthenticator(),
    )
    ..registerLazySingleton<BiometricCredentialStorage>(
      () =>
          biometricStorage ??
          SecureBiometricCredentialStorage(const FlutterSecureStorage()),
    )
    ..registerLazySingleton<AuthRepository>(() => AuthRepositoryImpl(sl()))
    ..registerLazySingleton<BiometricRepository>(
      () => BiometricRepositoryImpl(sl(), sl()),
    )
    ..registerLazySingleton<LegalVersionSource>(() => LegalVersionForAuth(sl()))
    ..registerLazySingleton(() => GetBiometricStatusUseCase(sl(), sl()))
    ..registerLazySingleton(() => LoginWithBiometricUseCase(sl(), sl()))
    ..registerLazySingleton(() => EnableBiometricLoginUseCase(sl(), sl()))
    ..registerLazySingleton(() => ShouldOfferBiometricUseCase(sl(), sl()))
    ..registerLazySingleton(() => DeclineBiometricOfferUseCase(sl()))
    ..registerLazySingleton(() => ResetBiometricUseCase(sl()))
    ..registerFactory(() => BiometricSettingsViewModel(sl(), sl()))
    ..registerFactory(() => BiometricOfferViewModel(sl(), sl(), sl()))
    ..registerLazySingleton(() => LoginUseCase(sl()))
    ..registerLazySingleton(() => RegisterUseCase(sl()))
    ..registerLazySingleton(() => GetLegalVersionUseCase(sl()))
    ..registerLazySingleton(() => RequestPasswordResetUseCase(sl()))
    ..registerLazySingleton(() => ResetPasswordUseCase(sl()))
    // Factory: cada pantalla tiene su propio ViewModel.
    ..registerFactory(() => LoginViewModel(sl(), sl(), sl(), sl()))
    ..registerFactory(() => RegisterViewModel(sl(), sl(), sl(), sl()))
    ..registerFactory(() => RecoverPasswordViewModel(sl(), sl()));
}

/// Ingreso con Google (RF-49 a RF-51). Sin [socialSignIn] (tests) no hay
/// proveedores y los botones no aparecen.
void _registerSocialAuth({SocialSignIn? socialSignIn}) {
  sl
    ..registerLazySingleton<SocialSignIn>(
      () => socialSignIn ?? const NoopSocialSignIn(),
    )
    ..registerLazySingleton<SocialAuthRemoteDataSource>(
      () => SocialAuthRemoteDataSourceImpl(sl()),
    )
    ..registerLazySingleton<SocialAuthRepository>(
      () => SocialAuthRepositoryImpl(sl(), sl()),
    )
    ..registerLazySingleton(() => SocialLoginUseCase(sl()))
    ..registerLazySingleton(() => CompleteSocialRegistrationUseCase(sl()))
    ..registerLazySingleton(() => LinkSocialAccountUseCase(sl()))
    ..registerLazySingleton(() => ManageLinkedProvidersUseCase(sl()))
    ..registerFactory(() => SocialLoginViewModel(sl(), sl()))
    ..registerFactory(
      () => CompleteSocialRegistrationViewModel(sl(), sl(), sl(), sl()),
    )
    ..registerFactory(() => LinkSocialAccountViewModel(sl(), sl(), sl()))
    ..registerFactory(() => LinkedProvidersViewModel(sl()));
}

void _registerLegal() {
  sl
    ..registerLazySingleton<LegalRemoteDataSource>(
      () => LegalRemoteDataSourceImpl(sl()),
    )
    ..registerLazySingleton<LegalRepository>(() => LegalRepositoryImpl(sl()))
    ..registerLazySingleton(() => GetLegalDocumentUseCase(sl()))
    ..registerLazySingleton(() => GetCachedLegalDocumentUseCase(sl()))
    ..registerFactoryParam<LegalViewModel, LegalDocumentType, void>(
      (type, _) => LegalViewModel(sl(), type, sl()),
    );
}

void _registerBranches({
  LocationProvider? locationProvider,
  TileProvider Function()? mapTileProvider,
}) {
  sl
    ..registerLazySingleton<LocationProvider>(
      () => locationProvider ?? DeviceLocationProvider(),
    )
    ..registerFactory<TileProvider>(
      () =>
          mapTileProvider?.call() ??
          NetworkTileProvider(
            cachingProvider: BuiltInMapCachingProvider.getOrCreateInstance(
              maxCacheSize: MapConstants.tileCacheMaxBytes,
            ),
          ),
    )
    ..registerLazySingleton<BranchesRemoteDataSource>(
      () => BranchesRemoteDataSourceImpl(sl()),
    )
    ..registerLazySingleton<BranchLocalDataSource>(
      () => SecureBranchLocalDataSource(const FlutterSecureStorage()),
    )
    ..registerLazySingleton<BranchesRepository>(
      () => BranchesRepositoryImpl(sl(), sl()),
    )
    ..registerLazySingleton(() => LoadBranchesUseCase(sl()))
    ..registerLazySingleton(() => SaveBranchUseCase(sl()))
    ..registerLazySingleton(() => LocateBranchesUseCase(sl()))
    ..registerLazySingleton(SwitchBranchUseCase.new)
    ..registerFactory(() => BranchViewModel(sl(), sl(), sl()))
    ..registerLazySingleton(() => RecommendBranchesUseCase(sl()))
    ..registerFactory(() => LocationsViewModel(recommend: sl()));
}

void _registerMenu() {
  sl
    ..registerLazySingleton<MenuRemoteDataSource>(
      () => MenuRemoteDataSourceImpl(sl()),
    )
    ..registerLazySingleton<MenuRepository>(() => MenuRepositoryImpl(sl()))
    ..registerLazySingleton(() => GetMenuUseCase(sl()))
    ..registerFactory(() => MenuViewModel(sl()));
}

void _registerCore({
  TokenStorage? tokenStorage,
  HttpCacheStore? httpCacheStore,
  CachePolicy? cachePolicy,
  UrlLauncher? urlLauncher,
  RemoteImageProvider? remoteImageProvider,
  AppCheckTokenSource? appCheck,
}) {
  sl
    ..registerLazySingleton<TokenStorage>(
      () => tokenStorage ?? SecureTokenStorage(const FlutterSecureStorage()),
    )
    ..registerLazySingleton<HttpCacheStore>(
      () => httpCacheStore ?? MemoryHttpCacheStore(),
    )
    ..registerLazySingleton<CachePolicy>(
      () => cachePolicy ?? publicCatalogCachePolicy(),
    )
    ..registerLazySingleton<UrlLauncher>(
      () => urlLauncher ?? const DeviceUrlLauncher(),
    )
    ..registerLazySingleton<RemoteImageProvider>(
      () => remoteImageProvider ?? const CachedRemoteImageProvider(),
    )
    ..registerLazySingleton<ExpiryScheduler>(ExpiryScheduler.new)
    ..registerLazySingleton<InactivityWatcher>(InactivityWatcher.new)
    ..registerLazySingleton<SessionCubit>(
      () => SessionCubit(sl(), expiryScheduler: sl(), inactivityWatcher: sl()),
    )
    ..registerLazySingleton<SessionController>(() => sl<SessionCubit>())
    ..registerLazySingleton<Dio>(
      () => createDio(
        tokenStorage: sl(),
        onUnauthorized: () => sl<SessionController>().end(),
        cacheStore: sl(),
        cachePolicy: sl(),
        appCheck: appCheck ?? const NoopAppCheckTokenSource(),
      ),
    )
    ..registerLazySingleton<ApiClient>(() => ApiClient(sl(), cacheStore: sl()));
}

/// Remote Config, preferencias locales y reportes de fallos (M8).
void _registerAppConfig({
  AppConfig? appConfig,
  CrashReporter? crashReporter,
  KeyValueStore? keyValueStore,
}) {
  sl
    ..registerLazySingleton<AppConfig>(() => appConfig ?? StaticAppConfig())
    ..registerLazySingleton<CrashReporter>(
      () => crashReporter ?? const NoopCrashReporter(),
    )
    ..registerLazySingleton<KeyValueStore>(
      () => keyValueStore ?? SecureKeyValueStore(const FlutterSecureStorage()),
    )
    ..registerLazySingleton<CrashPreferences>(() => StoreCrashPreferences(sl()))
    ..registerLazySingleton<UpdatePreferences>(
      () => UpdatePreferencesImpl(sl()),
    )
    ..registerLazySingleton(() => CrashReportingSettings(sl(), sl()))
    ..registerFactory(() => CrashReportsViewModel(sl()))
    ..registerFactory(() => UpdateNoticeViewModel(sl(), sl()));
}

/// Favoritos locales del dispositivo (productos y sucursales).
void _registerFavorites({FavoritesRepository? favoritesRepository}) {
  sl
    ..registerLazySingleton<FavoritesRepository>(
      () => favoritesRepository ?? FavoritesRepositoryImpl(sl()),
    )
    ..registerFactory(() => FavoritesViewModel(sl()));
}

/// Notificaciones push del pedido (RF-46, RF-47).
void _registerNotifications({
  PushMessaging? pushMessaging,
  AppSettingsOpener? appSettingsOpener,
}) {
  sl
    ..registerLazySingleton<PushMessaging>(
      () => pushMessaging ?? const NoopPushMessaging(),
    )
    ..registerLazySingleton<AppSettingsOpener>(
      () => appSettingsOpener ?? const GeolocatorAppSettingsOpener(),
    )
    ..registerLazySingleton<DevicesRemoteDataSource>(
      () => DevicesRemoteDataSourceImpl(sl()),
    )
    ..registerLazySingleton<DevicesRepository>(
      () => DevicesRepositoryImpl(sl()),
    )
    ..registerLazySingleton<PushPreferences>(() => PushPreferencesImpl(sl()))
    ..registerLazySingleton<CatalogTopicPreferences>(
      () => StoreCatalogTopicPreferences(sl()),
    )
    ..registerLazySingleton(() => PushNotifications(sl(), sl(), sl()))
    // Avisos de pedidos demorados del personal (RF-102): su propio registro
    // del token y su propia preferencia, independientes de los del cliente.
    ..registerLazySingleton<PushRegistrar>(
      () => PushRegistrar(sl(), sl(), PushPreferencesImpl.staff(sl())),
      instanceName: _staffPushName,
    )
    ..registerLazySingleton(() => CatalogSync(sl(), sl()))
    ..registerFactory(
      () => NotificationsSettingsViewModel(sl<PushNotifications>(), sl()),
    );
}

/// Nombre del registro de avisos del personal en `get_it`.
const _staffPushName = 'staff_push';

void _registerProfile() {
  sl
    ..registerLazySingleton<PrivacyRemoteDataSource>(
      () => PrivacyRemoteDataSourceImpl(sl()),
    )
    ..registerLazySingleton<PrivacyRepository>(
      () => PrivacyRepositoryImpl(sl(), sl()),
    )
    ..registerLazySingleton(() => GetMyDataUseCase(sl()))
    ..registerLazySingleton(() => DeleteAccountUseCase(sl()))
    // Sin cuenta, el teléfono deja de recibir sus avisos.
    ..registerFactory(
      () => PrivacyViewModel(
        sl(),
        sl(),
        sl(),
        onAccountDeleted: sl<PushNotifications>().accountDeleted,
      ),
    )
    ..registerLazySingleton<ProfileRemoteDataSource>(
      () => ProfileRemoteDataSourceImpl(sl()),
    )
    ..registerLazySingleton<ProfileRepository>(
      () => ProfileRepositoryImpl(sl()),
    )
    ..registerLazySingleton(() => GetProfileUseCase(sl()))
    ..registerLazySingleton(() => GetProfilePhotoUseCase(sl()))
    ..registerLazySingleton(() => UpdateProfileUseCase(sl()))
    ..registerLazySingleton(() => UploadProfilePhotoUseCase(sl()))
    ..registerLazySingleton(() => DeleteProfilePhotoUseCase(sl()))
    ..registerLazySingleton(() => RequestPasswordCodeUseCase(sl()))
    ..registerLazySingleton(() => ChangePasswordUseCase(sl()))
    ..registerFactory(() => ProfileViewModel(sl(), sl(), sl(), sl(), sl()))
    ..registerFactory(() => ChangePasswordViewModel(sl(), sl()));
}

void _registerAddresses() {
  sl
    ..registerLazySingleton<AddressesRemoteDataSource>(
      () => AddressesRemoteDataSourceImpl(sl()),
    )
    ..registerLazySingleton<AddressesRepository>(
      () => AddressesRepositoryImpl(sl()),
    )
    ..registerLazySingleton(() => GetAddressesUseCase(sl()))
    ..registerLazySingleton(() => CreateAddressUseCase(sl()))
    ..registerLazySingleton(() => UpdateAddressUseCase(sl()))
    ..registerLazySingleton(() => DeleteAddressUseCase(sl()))
    ..registerFactory(() => AddressesViewModel(sl(), sl()))
    ..registerFactoryParam<AddressFormViewModel, int?, void>(
      (editingId, _) => AddressFormViewModel(sl(), sl(), editingId: editingId),
    );
}

void _registerCart() {
  sl
    ..registerLazySingleton<CartRemoteDataSource>(
      () => CartRemoteDataSourceImpl(sl()),
    )
    ..registerLazySingleton<CartRepository>(() => CartRepositoryImpl(sl()))
    ..registerLazySingleton(() => PlaceOrderUseCase(sl()))
    ..registerLazySingleton(() => QuoteDeliveryUseCase(sl()))
    ..registerLazySingleton(() => LoadCartUseCase(sl()))
    ..registerLazySingleton(() => SaveCartUseCase(sl()))
    ..registerFactory(() => CartViewModel(sl(), sl(), sl()))
    ..registerFactory(() => DeliveryQuoteViewModel(sl()));
}

void _registerOrders() {
  sl
    ..registerLazySingleton<OrdersRemoteDataSource>(
      () => OrdersRemoteDataSourceImpl(sl()),
    )
    ..registerLazySingleton<OrdersRepository>(() => OrdersRepositoryImpl(sl()))
    ..registerLazySingleton(() => GetMyOrdersUseCase(sl()))
    ..registerLazySingleton(() => StartCardPaymentUseCase(sl()))
    ..registerLazySingleton(() => RateOrderUseCase(sl()))
    ..registerFactoryParam<OrderRatingViewModel, int, void>(
      (orderId, _) => OrderRatingViewModel(sl(), orderId: orderId),
    )
    // El intervalo de Mis pedidos viene de Remote Config (RF-53).
    ..registerFactory(
      () => OrdersViewModel(
        sl(),
        sl(),
        interval: sl<AppConfig>().settings.ordersRefreshInterval,
      ),
    )
    ..registerLazySingleton(() => GetMyPaymentsUseCase(sl()))
    ..registerFactory(() => PaymentsViewModel(sl()));
}

/// Restaurantes y membresías para el superadmin.
void _registerPlatform() {
  sl
    ..registerLazySingleton<PlatformRemoteDataSource>(
      () => PlatformRemoteDataSourceImpl(sl()),
    )
    ..registerLazySingleton<PlatformRepository>(
      () => PlatformRepositoryImpl(sl()),
    )
    ..registerLazySingleton(() => GetRestaurantsUseCase(sl()))
    ..registerLazySingleton(() => GetRestaurantUseCase(sl()))
    ..registerLazySingleton(() => GetRestaurantBranchesUseCase(sl()))
    ..registerLazySingleton(() => RenewMembershipUseCase(sl()))
    ..registerLazySingleton(() => SetMembershipExpiryUseCase(sl()))
    ..registerLazySingleton(() => SuspendRestaurantUseCase(sl()))
    ..registerLazySingleton(() => ReactivateRestaurantUseCase(sl()))
    ..registerLazySingleton(() => CreateRestaurantUseCase(sl()))
    ..registerLazySingleton(() => UpdateRestaurantUseCase(sl()))
    ..registerLazySingleton(() => CreateBranchUseCase(sl()))
    ..registerLazySingleton(() => CreateRestaurantAdminUseCase(sl()))
    ..registerLazySingleton(() => GetRestaurantAdminsUseCase(sl()))
    ..registerFactory(() => RestaurantsViewModel(sl()));
}

/// Entregas a domicilio del repartidor (M14, fase 1).
void _registerDeliveries() {
  sl
    ..registerLazySingleton<DeliveriesRemoteDataSource>(
      () => DeliveriesRemoteDataSourceImpl(sl()),
    )
    ..registerLazySingleton<DeliveriesRepository>(
      () => DeliveriesRepositoryImpl(sl()),
    )
    ..registerLazySingleton(() => GetDeliveriesUseCase(sl()))
    ..registerLazySingleton(() => TakeDeliveryUseCase(sl()))
    ..registerLazySingleton(() => MarkDeliveryOnTheWayUseCase(sl()))
    ..registerLazySingleton(() => CompleteDeliveryUseCase(sl()))
    ..registerFactory(() => DeliveriesViewModel(sl(), sl(), sl(), sl()));
}

/// Personal en la app (M9): pedidos, cocina, mesas y cobro.
void _registerStaff({NewOrderAlert? newOrderAlert}) {
  sl
    ..registerLazySingleton<NewOrderAlert>(
      () => newOrderAlert ?? const NoopNewOrderAlert(),
    )
    ..registerLazySingleton<NewOrderSoundPreferences>(
      () => StoreNewOrderSoundPreferences(sl()),
    )
    ..registerLazySingleton<StaffCatalogSource>(() => CatalogForStaff(sl()))
    ..registerLazySingleton<StaffCatalogRemoteDataSource>(
      () => StaffCatalogRemoteDataSourceImpl(sl()),
    )
    ..registerLazySingleton<StaffCatalogRepository>(
      () => StaffCatalogRepositoryImpl(sl()),
    )
    ..registerLazySingleton(() => GetStaffProductsUseCase(sl()))
    ..registerLazySingleton(() => SetProductAvailabilityUseCase(sl()))
    ..registerLazySingleton<BranchPauseRemoteDataSource>(
      () => BranchPauseRemoteDataSourceImpl(sl()),
    )
    ..registerLazySingleton<BranchPauseRepository>(
      () => BranchPauseRepositoryImpl(sl()),
    )
    ..registerLazySingleton(() => GetBranchPauseUseCase(sl()))
    ..registerLazySingleton(() => PauseBranchUseCase(sl()))
    ..registerLazySingleton(() => ResumeBranchUseCase(sl()))
    ..registerFactoryParam<StaffProductsViewModel, int, void>(
      (sucursalId, _) =>
          StaffProductsViewModel(sl(), sl(), sucursalId: sucursalId),
    )
    ..registerFactoryParam<BranchPauseViewModel, int, void>(
      (sucursalId, _) =>
          BranchPauseViewModel(sl(), sl(), sl(), sucursalId: sucursalId),
    )
    ..registerFactory(() => NewOrderSoundViewModel(sl()))
    ..registerLazySingleton<StaffRemoteDataSource>(
      () => StaffRemoteDataSourceImpl(sl()),
    )
    ..registerLazySingleton<StaffRepository>(() => StaffRepositoryImpl(sl()))
    ..registerLazySingleton<StaffMenuSource>(() => MenuForStaff(sl()))
    ..registerLazySingleton<RestaurantStatusRemoteDataSource>(
      () => RestaurantStatusRemoteDataSourceImpl(sl()),
    )
    ..registerLazySingleton<RestaurantStatusRepository>(
      () => RestaurantStatusRepositoryImpl(sl()),
    )
    ..registerLazySingleton(() => GetRestaurantStatusUseCase(sl()))
    ..registerFactory(() => RestaurantStatusViewModel(sl()))
    ..registerLazySingleton(() => GetStaffOrdersUseCase(sl()))
    ..registerLazySingleton(() => ChangeOrderStatusUseCase(sl()))
    ..registerLazySingleton(() => ChargeOrderUseCase(sl()))
    ..registerLazySingleton(() => GetTablesUseCase(sl()))
    ..registerLazySingleton(() => GetTakeOrderMenuUseCase(sl()))
    ..registerLazySingleton(() => PlaceTableOrderUseCase(sl()))
    ..registerFactoryParam<StaffOrdersViewModel, StaffActor, void>(
      (actor, _) => StaffOrdersViewModel(
        sl(),
        sl(),
        sl(),
        actor,
        alerts: NewOrderAlerts(sl(), sl()),
      ),
    )
    ..registerFactoryParam<TablesViewModel, int, void>(
      (sucursalId, _) => TablesViewModel(sl(), sucursalId),
    )
    ..registerFactoryParam<TakeOrderViewModel, int, int>(
      (sucursalId, tableId) => TakeOrderViewModel(
        sl(),
        sl(),
        sucursalId: sucursalId,
        tableId: tableId,
      ),
    );
}

/// Coordinadores entre features y fábricas de rutas (punto único de composición).
void _registerRouter() {
  sl
    ..registerLazySingleton(
      () => ClientCoordinator(
        switchBranch: sl(),
        reorder: ReorderUseCase(sl()),
        catalogSync: sl(),
        crashReporter: sl(),
        pushNotifications: sl(),
      ),
    )
    ..registerFactory(
      () => AuthRouteFactories(
        createLogin: () => sl<LoginViewModel>(),
        createRegister: () => sl<RegisterViewModel>(),
        createCompleteSocialRegistration: () =>
            sl<CompleteSocialRegistrationViewModel>(),
        createLinkSocialAccount: () => sl<LinkSocialAccountViewModel>(),
        createRecoverPassword: () => sl<RecoverPasswordViewModel>(),
        createLegal: (type) => sl<LegalViewModel>(param1: type),
        createSocialLogin: () => sl<SocialLoginViewModel>(),
        hasSocialProviders: () => sl<SocialSignIn>().providers.isNotEmpty,
        urlLauncher: sl(),
      ),
    )
    ..registerFactory(
      () => ClientRouteFactories(
        createBranch: () => sl<BranchViewModel>(),
        createLocations: () => sl<LocationsViewModel>(),
        createMenu: () => sl<MenuViewModel>(),
        createCart: () => sl<CartViewModel>(),
        createDeliveryQuote: () => sl<DeliveryQuoteViewModel>(),
        createAddresses: () => sl<AddressesViewModel>(),
        createAddressForm: (editingId) =>
            sl<AddressFormViewModel>(param1: editingId),
        locationProvider: () => sl<LocationProvider>(),
        createFavorites: () => sl<FavoritesViewModel>(),
        createOrders: () => sl<OrdersViewModel>(),
        createOrderRating: (orderId) =>
            sl<OrderRatingViewModel>(param1: orderId),
        createProfile: () => sl<ProfileViewModel>(),
        createBiometricOffer: () => sl<BiometricOfferViewModel>(),
        createTileProvider: () => sl<TileProvider>(),
        createLinkedProviders: () => sl<LinkedProvidersViewModel>(),
        createBiometricSettings: () => sl<BiometricSettingsViewModel>(),
        createNotificationsSettings: () => sl<NotificationsSettingsViewModel>(),
        createChangePassword: () => sl<ChangePasswordViewModel>(),
        createPayments: () => sl<PaymentsViewModel>(),
        createPrivacy: () => sl<PrivacyViewModel>(),
        createCrashReports: () => sl<CrashReportsViewModel>(),
        createUpdateNotice: () => sl<UpdateNoticeViewModel>(),
        settings: () => sl<AppConfig>().settings,
        coordinator: sl(),
        urlLauncher: sl(),
      ),
    )
    ..registerFactory(
      () => StaffRouteFactories(
        createOrders: (actor) => sl<StaffOrdersViewModel>(param1: actor),
        createDeliveries: () => sl<DeliveriesViewModel>(),
        createTables: (branchId) => sl<TablesViewModel>(param1: branchId),
        createRestaurantStatus: () => sl<RestaurantStatusViewModel>(),
        createBranchPause: (branchId) =>
            sl<BranchPauseViewModel>(param1: branchId),
        createProducts: (branchId) =>
            sl<StaffProductsViewModel>(param1: branchId),
        createNewOrderSound: () => sl<NewOrderSoundViewModel>(),
        push: sl<PushNotifications>(),
        delayAlertsRegistrar: sl<PushRegistrar>(instanceName: _staffPushName),
        createDelayAlertsSettings: () => NotificationsSettingsViewModel(
          sl<PushRegistrar>(instanceName: _staffPushName),
          sl(),
        ),
        createRestaurants: () => sl<RestaurantsViewModel>(),
        createRestaurantDetail: (id, onChanged) => RestaurantDetailViewModel(
          sl(),
          sl(),
          sl(),
          sl(),
          sl(),
          sl(),
          sl(),
          restaurantId: id,
          onChanged: onChanged,
        ),
        createRestaurantForm: (editingId) =>
            RestaurantFormViewModel(sl(), sl(), editingId: editingId),
        createBranchForm: (restaurantId) =>
            BranchFormViewModel(sl(), restaurantId: restaurantId),
        createAdminForm: (restaurantId) =>
            AdminFormViewModel(sl(), restaurantId: restaurantId),
        createTileProvider: () => sl<TileProvider>(),
        locationProvider: () => sl<LocationProvider>(),
        openUrl: (url) => sl<UrlLauncher>().openExternal(url),
        createTakeOrder: (branchId, tableId) =>
            sl<TakeOrderViewModel>(param1: branchId, param2: tableId),
      ),
    )
    ..registerFactory(
      () => AppRouterDependencies(auth: sl(), client: sl(), staff: sl()),
    );
}
