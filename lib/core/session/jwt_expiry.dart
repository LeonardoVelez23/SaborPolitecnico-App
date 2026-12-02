import 'dart:convert';

/// Vencimiento (`exp`) de un JWT, sin verificar la firma (eso lo hace el
/// servidor). Null si el token no tiene el formato esperado.
DateTime? jwtExpiry(String token) {
  if (jwtClaims(token) case {'exp': final int exp}) {
    return DateTime.fromMillisecondsSinceEpoch(exp * 1000, isUtc: true);
  }
  return null;
}

/// Datos (payload) de un JWT, sin verificar la firma. Null si el token no
/// tiene el formato esperado.
Map<String, Object?>? jwtClaims(String token) {
  final parts = token.split('.');
  if (parts.length != 3) return null;
  try {
    final payload = json.decode(
      utf8.decode(base64Url.decode(base64Url.normalize(parts[1]))),
    );
    return payload is Map<String, Object?> ? payload : null;
  } on FormatException {
    return null;
  }
}
