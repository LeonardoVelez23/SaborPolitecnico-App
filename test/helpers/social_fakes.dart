import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:sabor_politecnico/core/auth/social_sign_in.dart';

/// Doble de [SocialSignIn]: nunca toca Firebase ni Google.
class FakeSocialSignIn implements SocialSignIn {
  FakeSocialSignIn({this.token = 'firebase-id-token', this.error});

  /// Token que devuelve [signIn]; `null` simula cerrar la ventana.
  String? token;
  SocialSignInError? error;

  /// Sesión vigente del proveedor (la deja [signIn], la quita [signOut]).
  String? current;
  int signIns = 0;
  int signOuts = 0;

  @override
  List<SocialProvider> get providers => const [SocialProvider.google];

  @override
  Future<String?> signIn(SocialProvider provider) async {
    signIns++;
    if (error case final e?) throw SocialSignInException(e);
    current = token;
    return token;
  }

  @override
  Future<String?> currentIdToken() async => current;

  @override
  Future<void> signOut() async {
    signOuts++;
    current = null;
  }
}

/// Adaptador HTTP que responde según "MÉTODO ruta" (p. ej.
/// `POST auth/social`) y guarda las peticiones hechas.
class RoutedAdapter implements HttpClientAdapter {
  RoutedAdapter(this.routes);

  final Map<String, (int, Object?)> routes;
  final List<RequestOptions> requests = [];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    final key = '${options.method} ${options.path}';
    final (status, body) = routes[key] ?? (404, {'message': 'sin ruta $key'});
    return ResponseBody.fromString(
      jsonEncode(body),
      status,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}
