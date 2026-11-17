import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Última sucursal elegida en este teléfono (solo su id).
abstract interface class BranchLocalDataSource {
  Future<int?> read();
  Future<void> save(int id);
}

class SecureBranchLocalDataSource implements BranchLocalDataSource {
  SecureBranchLocalDataSource(this._storage);

  static const _key = 'sucursal_elegida';

  final FlutterSecureStorage _storage;

  @override
  Future<int?> read() async {
    try {
      return int.tryParse(await _storage.read(key: _key) ?? '');
    } on Exception {
      return null;
    }
  }

  @override
  Future<void> save(int id) async {
    try {
      await _storage.write(key: _key, value: '$id');
    } on Exception {
      // Si no se puede guardar, la próxima vez se vuelve a elegir.
    }
  }
}
