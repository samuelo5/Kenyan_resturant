import 'package:hive_flutter/hive_flutter.dart';
import '../models/menu_item.dart';

class LocalStorageService {
  static const String _menuBoxName = 'menuItems';
  
  static Future<void> init() async {
    await Hive.initFlutter();
    Hive.registerAdapter(MenuItemAdapter());
    await Hive.openBox<MenuItem>(_menuBoxName);
  }

  static Box<MenuItem> get menuBox => Hive.box<MenuItem>(_menuBoxName);

  static Future<void> saveMenuItems(List<MenuItem> items) async {
    final box = menuBox;
    await box.clear();
    for (var item in items) {
      await box.put(item.id, item);
    }
  }

  static List<MenuItem> getCachedMenuItems() {
    return menuBox.values.toList();
  }
}
