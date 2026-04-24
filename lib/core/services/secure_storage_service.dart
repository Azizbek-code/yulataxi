import 'dart:developer';

import 'package:yula/core/all_file_path/all_file_path.dart';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'dart:convert';

class SecureStorageService {
  final FlutterSecureStorage _storage = const FlutterSecureStorage(
    aOptions: AndroidOptions(
      encryptedSharedPreferences: true, // Android uchun xavfsizroq saqlash
    ),
    iOptions: IOSOptions(
      accessibility: KeychainAccessibility.first_unlock, // iOS uchun
    ),
  );

  // 🔹 String yozish
  Future<void> write(String key, String? value) async {
    try {
      if (value == null) {
        // agar null bo‘lsa — o‘chiramiz yoki skip qilamiz
        await _storage.delete(key: key);
        log('⚠️ $key uchun qiymat null, o‘chirildi');
        return;
      }
      await _storage.write(key: key, value: value);
    } catch (e) {
      log('❌ SecureStorage write error: $e');
    }
  }

  // 🔹 String o‘qish
  Future<String?> read(String key) async {
    try {
      return await _storage.read(key: key);
    } catch (e) {
      print('SecureStorage read error: $e');
      return null;
    }
  }

  // 🔹 JSON yozish
  Future<void> writeJson(String key, Map<String, dynamic> json) async {
    try {
      final encoded = jsonEncode(json);
      await _storage.write(key: key, value: encoded);
    } catch (e) {
      print('SecureStorage writeJson error: $e');
    }
  }

  // 🔹 JSON o‘qish
  Future<Map<String, dynamic>?> readJson(String key) async {
    try {
      final data = await _storage.read(key: key);
      if (data == null) return null;
      return jsonDecode(data);
    } catch (e) {
      print('SecureStorage readJson error: $e');
      return null;
    }
  }

  // 🔹 Boolean saqlash
  Future<void> writeBool(String key, bool value) async {
    await write(key, value.toString());
  }

  Future<bool> readBool(String key, {bool defaultValue = false}) async {
    final value = await read(key);
    return value == 'true' ? true : defaultValue;
  }

  // 🔹 O‘chirish
  Future<void> delete(String key) async {
    try {
      await _storage.delete(key: key);
    } catch (e) {
      print('SecureStorage delete error: $e');
    }
  }

  // 🔹 Hammasini tozalash
  Future<void> clear() async {
    try {
      await _storage.deleteAll();
    } catch (e) {
      print('SecureStorage clear error: $e');
    }
  }

  // 🔹 Barcha kalitlarni olish
  Future<Map<String, String>> readAll() async {
    try {
      return await _storage.readAll();
    } catch (e) {
      print('SecureStorage readAll error: $e');
      return {};
    }
  }

  // 🔹 Kalit borligini tekshirish
  Future<bool> containsKey(String key) async {
    final all = await readAll();
    return all.containsKey(key);
  }
}
