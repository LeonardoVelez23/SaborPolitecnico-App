import 'package:sabor_politecnico/core/utils/result.dart';

/// Dispositivos del cliente que reciben sus avisos (RF-47).
abstract interface class DevicesRepository {
  /// Registra o renueva el token FCM (`PUT /dispositivos`). Si el token era
  /// de otro cliente, pasa a este (RN-31).
  Future<Result<void>> register({
    required String token,
    required String platform,
  });

  /// Borra el token (`DELETE /dispositivos`).
  Future<Result<void>> unregister(String token);
}
