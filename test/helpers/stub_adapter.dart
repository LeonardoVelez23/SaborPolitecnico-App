import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';

/// Adaptador HTTP falso: responde con [statusCode] y [body], o lanza [error].
/// Guarda la última petición en [lastRequest].
class StubAdapter implements HttpClientAdapter {
  StubAdapter({this.statusCode = 200, this.body, this.error});

  final int statusCode;
  final Object? body;
  final Object? error;
  RequestOptions? lastRequest;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    lastRequest = options;
    if (error != null) throw error!;
    return ResponseBody.fromString(
      jsonEncode(body),
      statusCode,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}
