import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:sabor_politecnico/core/auth/social_sign_in.dart';

/// [SocialSignIn] con Google Sign-In y Firebase Authentication (RF-49).
///
/// Única clase que toca Firebase Auth y Google: el resto de la app usa la
/// interfaz. En Android los identificadores de OAuth salen de
/// `google-services.json` (incluye el cliente web); en iOS, de `GIDClientID`
/// en `Info.plist`.
class FirebaseSocialSignIn implements SocialSignIn {
  FirebaseSocialSignIn({FirebaseAuth? auth, GoogleSignIn? google})
    : _auth = auth ?? FirebaseAuth.instance,
      _google = google ?? GoogleSignIn.instance;

  final FirebaseAuth _auth;
  final GoogleSignIn _google;
  Future<void>? _initialized;

  // Por ahora solo se publica en Android: Google en las dos plataformas.
  // Con el lanzamiento en iOS se agrega Apple (norma 4.8 de la App Store).
  @override
  List<SocialProvider> get providers => const [SocialProvider.google];

  Future<void> _ensureInitialized() => _initialized ??= _google.initialize();

  @override
  Future<String?> signIn(SocialProvider provider) async {
    switch (provider) {
      case SocialProvider.google:
        return _signInWithGoogle();
    }
  }

  Future<String?> _signInWithGoogle() async {
    try {
      await _ensureInitialized();
      if (!_google.supportsAuthenticate()) {
        throw const SocialSignInException(SocialSignInError.unavailable);
      }
      final account = await _google.authenticate();
      final googleToken = account.authentication.idToken;
      if (googleToken == null) {
        throw const SocialSignInException(SocialSignInError.failed);
      }
      final result = await _auth.signInWithCredential(
        GoogleAuthProvider.credential(idToken: googleToken),
      );
      return await result.user?.getIdToken();
    } on GoogleSignInException catch (e) {
      if (e.code == GoogleSignInExceptionCode.canceled) return null;
      debugPrint('Google Sign-In: ${e.code} ${e.description ?? ''}');
      throw SocialSignInException(switch (e.code) {
        GoogleSignInExceptionCode.clientConfigurationError ||
        GoogleSignInExceptionCode.providerConfigurationError ||
        GoogleSignInExceptionCode.uiUnavailable =>
          SocialSignInError.unavailable,
        _ => SocialSignInError.failed,
      });
    } on FirebaseAuthException catch (e) {
      debugPrint('Firebase Auth: ${e.code}');
      throw SocialSignInException(
        e.code == 'network-request-failed'
            ? SocialSignInError.network
            : SocialSignInError.failed,
      );
    }
  }

  @override
  Future<String?> currentIdToken() async {
    try {
      return await _auth.currentUser?.getIdToken();
    } on FirebaseAuthException {
      return null;
    }
  }

  @override
  Future<void> signOut() async {
    try {
      await _auth.signOut();
      await _ensureInitialized();
      await _google.signOut();
    } on Object catch (e) {
      debugPrint('Cierre de sesión de Google: $e');
    }
  }
}
