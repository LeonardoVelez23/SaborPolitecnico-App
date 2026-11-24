import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sabor_politecnico/core/errors/message_code.dart';
import 'package:sabor_politecnico/core/utils/result.dart';
import 'package:sabor_politecnico/features/auth/domain/usecases/biometric_usecases.dart';
import 'package:sabor_politecnico/features/auth/presentation/viewmodels/biometric_offer_state.dart';

/// Ofrece activar el ingreso con huella tras entrar con contraseña. Vive
/// en las pantallas del cliente, que se crean en cada inicio de sesión.
/// Si hay una credencial en el teléfono (se entró con la huella o ya hay
/// otra cuenta predeterminada) no se ofrece.
class BiometricOfferViewModel extends Cubit<BiometricOfferState> {
  BiometricOfferViewModel(this._shouldOffer, this._enable, this._decline)
    : super(const BiometricOfferState());

  final ShouldOfferBiometricUseCase _shouldOffer;
  final EnableBiometricLoginUseCase _enable;
  final DeclineBiometricOfferUseCase _decline;

  Future<void> check() async {
    final offer = await _shouldOffer();
    if (isClosed) return;
    emit(
      BiometricOfferState(
        status: offer ? BiometricOfferStatus.offer : BiometricOfferStatus.none,
      ),
    );
  }

  /// "Activar". [reason] es el texto del diálogo de la huella. Si se
  /// cancela la huella no se guarda nada: se volverá a ofrecer.
  Future<void> accept({required String reason}) async {
    if (state.status != BiometricOfferStatus.offer) return;
    emit(const BiometricOfferState(status: BiometricOfferStatus.enabling));
    final result = await _enable(reason: reason);
    if (isClosed) return;
    emit(switch (result) {
      Success() => const BiometricOfferState(
        status: BiometricOfferStatus.enabled,
      ),
      Failed(:final failure) => BiometricOfferState(
        status: BiometricOfferStatus.none,
        error: failure.code == MessageCode.biometricCancelled ? null : failure,
      ),
    });
  }

  /// "Ahora no": no se vuelve a preguntar en este teléfono.
  Future<void> decline() async {
    if (state.status != BiometricOfferStatus.offer) return;
    emit(const BiometricOfferState(status: BiometricOfferStatus.none));
    await _decline();
  }

  /// Se cerró el diálogo sin responder: se volverá a ofrecer otra vez.
  void dismiss() {
    if (state.status != BiometricOfferStatus.offer) return;
    emit(const BiometricOfferState(status: BiometricOfferStatus.none));
  }
}
