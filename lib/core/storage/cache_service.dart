import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../constants/app_constants.dart';
import '../errors/app_exception.dart';

final cacheServiceProvider = Provider<CacheService>((ref) {
  throw StateError('CacheService must be overridden during bootstrap.');
});

class CacheService {
  Box<dynamic>? _box;

  Future<void> init() async {
    _box = await Hive.openBox<dynamic>(AppConstants.cacheBoxName);
  }

  Future<void> writeJson(String key, Map<String, dynamic> value) async {
    await _requireBox().put(key, value);
  }

  Map<String, dynamic>? readJson(String key) {
    final value = _requireBox().get(key);
    if (value == null) return null;
    return Map<String, dynamic>.from(value as Map);
  }

  Future<void> writeList(String key, List<Map<String, dynamic>> value) async {
    await _requireBox().put(key, value);
  }

  List<Map<String, dynamic>> readList(String key) {
    final value = _requireBox().get(key);
    if (value == null) return const [];
    return (value as List)
        .map((item) => Map<String, dynamic>.from(item as Map))
        .toList(growable: false);
  }

  Future<void> remove(String key) async {
    await _requireBox().delete(key);
  }

  Box<dynamic> _requireBox() {
    final box = _box;
    if (box == null || !box.isOpen) {
      throw const CacheException('Cache has not been initialized.');
    }
    return box;
  }
}
