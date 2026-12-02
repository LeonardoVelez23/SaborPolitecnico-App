import 'package:dio/dio.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:sabor_politecnico/app/coordinators/client_coordinator.dart';
import 'package:sabor_politecnico/app/di/staff_menu_adapter.dart';
import 'package:sabor_politecnico/app/router/app_router.dart';
import 'package:sabor_politecnico/app/router/routes/auth_routes.dart';
import 'package:sabor_politecnico/app/router/routes/client_routes.dart';
import 'package:sabor_politecnico/app/router/routes/staff_routes.dart';
import 'package:sabor_politecnico/core/constants/map_constants.dart';
import 'package:sabor_politecnico/features/staff/data/datasources/staff_remote_datasource.dart';
import 'package:sabor_politecnico/features/staff/data/repositories/staff_repository_impl.dart';
import 'package:sabor_politecnico/features/staff/domain/entities/staff_role.dart';
import 'package:sabor_politecnico/features/staff/domain/repositories/staff_menu_source.dart';
import 'package:sabor_politecnico/features/staff/domain/repositories/staff_repository.dart';
import 'package:sabor_politecnico/features/staff/domain/usecases/change_order_status_usecase.dart';
import 'package:sabor_politecnico/features/staff/domain/usecases/charge_order_usecase.dart';
import 'package:sabor_politecnico/features/staff/domain/usecases/get_staff_orders_usecase.dart';
import 'package:sabor_politecnico/features/staff/domain/usecases/get_tables_usecase.dart';
import 'package:sabor_politecnico/features/staff/domain/usecases/get_take_order_menu_usecase.dart';
import 'package:sabor_politecnico/features/staff/domain/usecases/place_table_order_usecase.dart';
import 'package:sabor_politecnico/features/staff/presentation/viewmodels/staff_orders_viewmodel.dart';
import 'package:sabor_politecnico/features/staff/presentation/viewmodels/tables_viewmodel.dart';
import 'package:sabor_politecnico/features/staff/presentation/viewmodels/take_order_viewmodel.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get_it/get_it.dart';
import 'package:sabor_politecnico/core/config/app_config.dart';
import 'package:sabor_politecnico/core/config/app_preferences.dart';
import 'package:sabor_politecnico/core/crash/crash_reporter.dart';
import 'package:sabor_politecnico/core/network/http_cache_store.dart';
import 'package:sabor_politecnico/core/push/catalog_sync.dart';
import 'package:sabor_politecnico/core/push/push_messaging.dart';
import 'package:sabor_politecnico/features/notifications/data/datasources/devices_remote_datasource.dart';
import 'package:sabor_politecnico/features/notifications/data/repositories/devices_repository_impl.dart';
import 'package:sabor_politecnico/features/notifications/data/repositories/push_preferences_impl.dart';
import 'package:sabor_politecnico/features/notifications/domain/repositories/devices_repository.dart';
import 'package:sabor_politecnico/features/notifications/domain/repositories/push_preferences.dart';
import 'package:sabor_politecnico/features/notifications/domain/services/push_notifications.dart';
import 'package:sabor_politecnico/features/notifications/presentation/viewmodels/notifications_settings_viewmodel.dart';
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
import 'package:sabor_politecnico/core/session/session_cubit.dart';
import 'package:sabor_politecnico/core/session/token_storage.dart';
import 'package:sabor_politecnico/features/auth/data/datasources/auth_remote_datasource.dart';
import 'package:sabor_politecnico/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:sabor_politecnico/features/auth/domain/repositories/auth_repository.dart';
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
import 'package:sabor_politecnico/features/branches/domain/usecases/switch_branch_usecase.dart';
import 'package:sabor_politecnico/features/branches/presentation/viewmodels/branch_viewmodel.dart';
import 'package:sabor_politecnico/features/cart/data/datasources/cart_remote_datasource.dart';
import 'package:sabor_politecnico/features/cart/data/repositories/cart_repository_impl.dart';
import 'package:sabor_politecnico/features/cart/domain/repositories/cart_repository.dart';
import 'package:sabor_politecnico/features/cart/domain/usecases/cart_sync_usecases.dart';
import 'package:sabor_politecnico/features/cart/domain/usecases/place_order_usecase.dart';
import 'package:sabor_politecnico/features/cart/presentation/viewmodels/cart_viewmodel.dart';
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
import 'package:sabor_politecnico/features/orders/domain/usecases/start_card_payment_usecase.dart';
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

/// Registra las dependencias. Cada feature agrega aquí su función
/// `_register<Feature>()` (datasource → repository → use cases → viewmodel).
///
/// [tokenStorage] permite inyectar un doble en los tests. [appConfig],
/// [crashReporter] y [pushMessaging] los pasa `main` con Firebase; sin ellos
/// (tests) se usan los valores por defecto, no se envía ningún reporte y no
/// hay notificaciones.
void configureDependencies({
  TokenStorage? tokenStorage,
  HttpCacheStore? httpCacheStore,
  AppConfig? appConfig,
  CrashReporter? crashReporter,
  AppPreferences? preferences,
  PushMessaging? pushMessaging,
  BiometricAuthenticator? biometricAuthenticator,
  BiometricCredentialStorage? biometricStorage,
  LocationProvider? locationProvider,
  TileProvider Function()? mapTileProvider,
  SocialSignIn? socialSignIn,
}) {
  _registerCore(tokenStorage: tokenStorage, httpCacheStore: httpCacheStore);
  _registerAppConfig(
    appConfig: appConfig,
    crashReporter: crashReporter,
    preferences: preferences,
  );
  _registerAuth(
    biometricAuthenticator: biometricAuthenticator,
    biometricStorage: biometricStorage,
  );
  _registerSocialAuth(socialSignIn: socialSignIn);
  _registerNotifications(pushMessaging: pushMessaging);
  _registerLegal();
  _registerBranches(
    locationProvider: locationProvider,
    mapTileProvider: mapTileProvider,
  );
  _registerMenu();
  _registerProfile();
  _registerCart();
  _registerOrders();
  _registerStaff();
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
    ..registerLazySingleton<BiometricAuthenticator>(
      () => biometricAuthenticator ?? LocalBiometricAuthenticator(),
    )
    ..registerLazySingleton<BiometricCredentialStorage>(
      () =>
          biometricStorage ??
          SecureBiometricCredentialStorage(const FlutterSecureStorage()),
    )
    ..registerLazySingleton<AuthRepository>(
      () => AuthRepositoryImpl(sl(), sl()),
    )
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
    ..registerFactory(() => BranchViewModel(sl(), sl(), sl()));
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
}) {
  sl
    ..registerLazySingleton<TokenStorage>(
      () => tokenStorage ?? SecureTokenStorage(const FlutterSecureStorage()),
    )
    ..registerLazySingleton<HttpCacheStore>(
      () => httpCacheStore ?? MemoryHttpCacheStore(),
    )
    ..registerLazySingleton<SessionCubit>(() => SessionCubit(sl()))
    ..registerLazySingleton<Dio>(
      () => createDio(
        tokenStorage: sl(),
        onUnauthorized: () => sl<SessionCubit>().end(),
        cacheStore: sl(),
      ),
    )
    ..registerLazySingleton<ApiClient>(() => ApiClient(sl(), cacheStore: sl()));
}

/// Remote Config, preferencias locales y reportes de fallos (M8).
void _registerAppConfig({
  AppConfig? appConfig,
  CrashReporter? crashReporter,
  AppPreferences? preferences,
}) {
  sl
    ..registerLazySingleton<AppConfig>(() => appConfig ?? StaticAppConfig())
    ..registerLazySingleton<CrashReporter>(
      () => crashReporter ?? const NoopCrashReporter(),
    )
    ..registerLazySingleton<AppPreferences>(
      () => preferences ?? SecureAppPreferences(const FlutterSecureStorage()),
    )
    ..registerLazySingleton(
      () => CrashReportingSettings(
        sl(),
        sl<AppPreferences>().readCrashReportsEnabled,
        sl<AppPreferences>().saveCrashReportsEnabled,
      ),
    )
    ..registerFactory(() => CrashReportsViewModel(sl()))
    ..registerFactory(() => UpdateNoticeViewModel(sl(), sl()));
}

/// Notificaciones push del pedido (RF-46, RF-47).
void _registerNotifications({PushMessaging? pushMessaging}) {
  sl
    ..registerLazySingleton<PushMessaging>(
      () => pushMessaging ?? const NoopPushMessaging(),
    )
    ..registerLazySingleton<DevicesRemoteDataSource>(
      () => DevicesRemoteDataSourceImpl(sl()),
    )
    ..registerLazySingleton<DevicesRepository>(
      () => DevicesRepositoryImpl(sl()),
    )
    ..registerLazySingleton<PushPreferences>(() => PushPreferencesImpl(sl()))
    ..registerLazySingleton(() => PushNotifications(sl(), sl(), sl()))
    ..registerLazySingleton(() => CatalogSync(sl(), sl()))
    ..registerFactory(() => NotificationsSettingsViewModel(sl()));
}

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

void _registerCart() {
  sl
    ..registerLazySingleton<CartRemoteDataSource>(
      () => CartRemoteDataSourceImpl(sl()),
    )
    ..registerLazySingleton<CartRepository>(() => CartRepositoryImpl(sl()))
    ..registerLazySingleton(() => PlaceOrderUseCase(sl()))
    ..registerLazySingleton(() => LoadCartUseCase(sl()))
    ..registerLazySingleton(() => SaveCartUseCase(sl()))
    ..registerFactory(() => CartViewModel(sl(), sl(), sl()));
}

void _registerOrders() {
  sl
    ..registerLazySingleton<OrdersRemoteDataSource>(
      () => OrdersRemoteDataSourceImpl(sl()),
    )
    ..registerLazySingleton<OrdersRepository>(() => OrdersRepositoryImpl(sl()))
    ..registerLazySingleton(() => GetMyOrdersUseCase(sl()))
    ..registerLazySingleton(() => StartCardPaymentUseCase(sl()))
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

/// Personal en la app (M9): pedidos, cocina, mesas y cobro.
void _registerStaff() {
  sl
    ..registerLazySingleton<StaffRemoteDataSource>(
      () => StaffRemoteDataSourceImpl(sl()),
    )
    ..registerLazySingleton<StaffRepository>(() => StaffRepositoryImpl(sl()))
    ..registerLazySingleton<StaffMenuSource>(() => MenuForStaff(sl()))
    ..registerLazySingleton(() => GetStaffOrdersUseCase(sl()))
    ..registerLazySingleton(() => ChangeOrderStatusUseCase(sl()))
    ..registerLazySingleton(() => ChargeOrderUseCase(sl()))
    ..registerLazySingleton(() => GetTablesUseCase(sl()))
    ..registerLazySingleton(() => GetTakeOrderMenuUseCase(sl()))
    ..registerLazySingleton(() => PlaceTableOrderUseCase(sl()))
    ..registerFactoryParam<StaffOrdersViewModel, StaffActor, void>(
      (actor, _) => StaffOrdersViewModel(sl(), sl(), sl(), actor),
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
      ),
    )
    ..registerFactory(
      () => ClientRouteFactories(
        createBranch: () => sl<BranchViewModel>(),
        createMenu: () => sl<MenuViewModel>(),
        createCart: () => sl<CartViewModel>(),
        createOrders: () => sl<OrdersViewModel>(),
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
      ),
    )
    ..registerFactory(
      () => StaffRouteFactories(
        createOrders: (actor) => sl<StaffOrdersViewModel>(param1: actor),
        createTables: (branchId) => sl<TablesViewModel>(param1: branchId),
        createTakeOrder: (branchId, tableId) =>
            sl<TakeOrderViewModel>(param1: branchId, param2: tableId),
      ),
    )
    ..registerFactory(
      () => AppRouterDependencies(auth: sl(), client: sl(), staff: sl()),
    );
}
