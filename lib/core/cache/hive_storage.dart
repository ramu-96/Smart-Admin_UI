import 'package:hive_flutter/hive_flutter.dart';

class HiveStorage {
  static const String boxName = 'lifeos_cache';

  static Future<void> init() async {
    await Hive.initFlutter();
    await Hive.openBox(boxName);
  }

  static Box getBox() {
    return Hive.box(boxName);
  }

  static Future<void> put(String key, dynamic value) async {
    final box = getBox();
    await box.put(key, value);
  }

  static dynamic get(String key, {dynamic defaultValue}) {
    final box = getBox();
    return box.get(key, defaultValue: defaultValue);
  }

  static Future<void> remove(String key) async {
    final box = getBox();
    await box.delete(key);
  }

  static Future<void> clearAll() async {
    final box = getBox();
    await box.clear();
  }
}
