import 'dart:convert';
import 'dart:io';

/// Entrada guardada por la caché HTTP: cuerpo decodificado y su `ETag`.
///
/// Solo guarda respuestas públicas del catálogo y textos legales (nunca datos
/// personales).
class HttpCacheEntry {
  const HttpCacheEntry({required this.body, this.etag});

  final Object? body;
  final String? etag;
}

/// Almacenamiento simple para la caché HTTP con ETag.
abstract interface class HttpCacheStore {
  Future<HttpCacheEntry?> read(String key);
  Future<void> write(String key, HttpCacheEntry entry);
  Future<void> delete(String key);
}

/// Caché en memoria (tests y fallback sin disco).
class MemoryHttpCacheStore implements HttpCacheStore {
  final Map<String, HttpCacheEntry> _entries = {};

  @override
  Future<HttpCacheEntry?> read(String key) async => _entries[key];

  @override
  Future<void> write(String key, HttpCacheEntry entry) async {
    _entries[key] = entry;
  }

  @override
  Future<void> delete(String key) async {
    _entries.remove(key);
  }
}

/// Caché persistente en disco (archivos JSON en el directorio de caché del
/// sistema). Cualquier fallo de lectura o escritura se ignora para que la
/// caché nunca bloquee una petición real.
class FileHttpCacheStore implements HttpCacheStore {
  FileHttpCacheStore(this._directoryProvider);

  final Future<Directory> Function() _directoryProvider;
  final Map<String, HttpCacheEntry> _memory = {};
  Future<Directory>? _dirFuture;

  Future<Directory> _cacheDir() {
    return _dirFuture ??= _directoryProvider().then(
      (base) => Directory('${base.path}${Platform.pathSeparator}http_cache'),
    );
  }

  Future<File> _fileFor(String key) async {
    final dir = await _cacheDir();
    return File('${dir.path}${Platform.pathSeparator}${_fileName(key)}');
  }

  @override
  Future<HttpCacheEntry?> read(String key) async {
    final cached = _memory[key];
    if (cached != null) return cached;
    try {
      final file = await _fileFor(key);
      if (!await file.exists()) return null;
      final decoded = jsonDecode(await file.readAsString());
      if (decoded is! Map<String, dynamic>) return null;
      if (decoded['key'] != key) return null;
      final entry = HttpCacheEntry(
        body: decoded['body'],
        etag: decoded['etag'] is String ? decoded['etag'] as String : null,
      );
      _memory[key] = entry;
      return entry;
    } on Object {
      return null;
    }
  }

  @override
  Future<void> write(String key, HttpCacheEntry entry) async {
    _memory[key] = entry;
    try {
      final dir = await _cacheDir();
      if (!await dir.exists()) {
        await dir.create(recursive: true);
      }
      final file = File(
        '${dir.path}${Platform.pathSeparator}${_fileName(key)}',
      );
      final payload = jsonEncode({
        'key': key,
        'etag': entry.etag,
        'body': entry.body,
      });
      final tmp = File(
        '${file.path}.${DateTime.now().microsecondsSinceEpoch}.tmp',
      );
      await tmp.writeAsString(payload, flush: true);
      try {
        await tmp.rename(file.path);
      } on FileSystemException {
        await file.writeAsString(payload, flush: true);
        if (await tmp.exists()) await tmp.delete();
      }
    } on Object {
      // Caché mejor esfuerzo: un fallo en disco nunca rompe la petición.
    }
  }

  @override
  Future<void> delete(String key) async {
    _memory.remove(key);
    try {
      final file = await _fileFor(key);
      if (await file.exists()) await file.delete();
    } on Object {
      // Ignorar errores al limpiar.
    }
  }

  /// Nombre de archivo corto y determinista (doble FNV-1a de 32 bits + largo).
  static String _fileName(String key) {
    final bytes = utf8.encode(key);
    var h1 = 0x811c9dc5;
    var h2 = 0x9e3779b9;
    for (final b in bytes) {
      h1 ^= b;
      h1 = (h1 * 0x01000193) & 0xffffffff;
      h2 ^= b;
      h2 = (h2 * 0x85ebca6b) & 0xffffffff;
    }
    final hex1 = h1.toRadixString(16).padLeft(8, '0');
    final hex2 = h2.toRadixString(16).padLeft(8, '0');
    return 'c_$hex1${hex2}_${bytes.length}.json';
  }
}
