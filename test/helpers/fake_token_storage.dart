import 'package:sabor_politecnico/core/session/token_storage.dart';

/// Almacenamiento en memoria para los tests.
class FakeTokenStorage implements TokenStorage {
  FakeTokenStorage([this.token]);

  String? token;
  DateTime? lastActive;

  @override
  Future<String?> read() async => token;

  @override
  Future<void> save(String token) async => this.token = token;

  @override
  Future<void> clear() async {
    token = null;
    lastActive = null;
  }

  @override
  Future<DateTime?> readLastActive() async => lastActive;

  @override
  Future<void> saveLastActive(DateTime time) async => lastActive = time;
}
