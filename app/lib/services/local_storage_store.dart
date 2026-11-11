import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'kv_stub.dart' if (dart.library.html) 'kv_web.dart' as kv;

abstract class LocalStorageStore {
  Future<String?> readString(String key);
  Future<void> writeString(String key, String value);
  Future<void> remove(String key);

  Future<Map<String, dynamic>?> readJsonMap(String key) async {
    final raw = await readString(key);
    if (raw == null || raw.isEmpty) return null;
    final decoded = jsonDecode(raw);
    return decoded is Map<String, dynamic>
        ? decoded
        : Map<String, dynamic>.from(decoded as Map);
  }

  Future<List<Map<String, dynamic>>?> readJsonList(String key) async {
    final raw = await readString(key);
    if (raw == null || raw.isEmpty) return null;
    final decoded = jsonDecode(raw) as List<dynamic>;
    return decoded
        .map((item) => item is Map<String, dynamic>
            ? item
            : Map<String, dynamic>.from(item as Map))
        .toList();
  }

  Future<void> writeJson(String key, Object value) =>
      writeString(key, jsonEncode(value));
}

class MemoryLocalStore extends LocalStorageStore {
  final Map<String, String> _data = {};

  @override
  Future<String?> readString(String key) async => _data[key];

  @override
  Future<void> writeString(String key, String value) async {
    _data[key] = value;
  }

  @override
  Future<void> remove(String key) async {
    _data.remove(key);
  }
}

/// Chrome dùng localStorage; Windows/mobile dùng secure storage.
class DurableLocalStore extends LocalStorageStore {
  DurableLocalStore({LocalStorageStore? fallback})
      : _fallback = fallback ?? SecureStorageLocalStore();

  final LocalStorageStore _fallback;

  @override
  Future<String?> readString(String key) async {
    if (kIsWeb) {
      final web = kv.kvRead(key);
      if (web != null) return web;
    }
    return _fallback.readString(key);
  }

  @override
  Future<void> writeString(String key, String value) async {
    if (kIsWeb) {
      kv.kvWrite(key, value);
      return;
    }
    await _fallback.writeString(key, value);
  }

  @override
  Future<void> remove(String key) async {
    if (kIsWeb) {
      kv.kvRemove(key);
      return;
    }
    await _fallback.remove(key);
  }
}

/// Lưu snapshot trên thiết bị bằng secure storage của hệ điều hành.
class SecureStorageLocalStore extends LocalStorageStore {
  SecureStorageLocalStore({FlutterSecureStorage? storage})
      : _storage = storage ?? const FlutterSecureStorage();

  final FlutterSecureStorage _storage;

  @override
  Future<String?> readString(String key) => _storage.read(key: key);

  @override
  Future<void> writeString(String key, String value) =>
      _storage.write(key: key, value: value);

  @override
  Future<void> remove(String key) => _storage.delete(key: key);
}

class JsonFileLocalStore extends LocalStorageStore {
  JsonFileLocalStore({required this.filePath});

  final String filePath;
  Map<String, String>? _cache;

  Future<Map<String, String>> _load() async {
    if (_cache != null) return _cache!;
    final file = File(filePath);
    if (!await file.exists()) {
      _cache = <String, String>{};
      return _cache!;
    }
    final content = await file.readAsString();
    if (content.trim().isEmpty) {
      _cache = <String, String>{};
      return _cache!;
    }
    final decoded = jsonDecode(content) as Map<String, dynamic>;
    _cache = decoded.map((key, value) => MapEntry(key, value.toString()));
    return _cache!;
  }

  Future<void> _flush() async {
    final file = File(filePath);
    await file.parent.create(recursive: true);
    await file.writeAsString(jsonEncode(_cache ?? const <String, String>{}));
  }

  @override
  Future<String?> readString(String key) async {
    final map = await _load();
    return map[key];
  }

  @override
  Future<void> writeString(String key, String value) async {
    final map = await _load();
    map[key] = value;
    await _flush();
  }

  @override
  Future<void> remove(String key) async {
    final map = await _load();
    map.remove(key);
    await _flush();
  }
}
