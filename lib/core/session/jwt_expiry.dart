import 'dart:convert';

/// Vencimiento (`exp`) de un JWT, sin verificar la firma (eso lo hace el
/// servidor). Null si el token no tiene el formato esperado.
DateTime? jwtExpiry(String token) {
  final parts = token.split('.');
  if (parts.length != 3) return null;
  try {
    final payload = json.decode(
      utf8.decode(base64Url.decode(base64Url.normalize(parts[1]))),
    );
    if (payload case {'exp': final int exp}) {
      return DateTime.fromMillisecondsSinceEpoch(exp * 1000, isUtc: true);
    }
  } on FormatException {
    return null;
  }
  return null;
}
