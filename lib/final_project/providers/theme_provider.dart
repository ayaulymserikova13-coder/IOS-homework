import 'package:flutter/foundation.dart';

import '../services/storage_service.dart';

class ThemeProvider extends ChangeNotifier {
  final StorageService storage;
  bool _dark;
  String _name;
  ThemeProvider(this.storage)
    : _dark = storage.dark,
      _name = storage.read('name');
  bool get isDarkMode => _dark;
  String get name => _name.isEmpty ? 'Guest' : _name;
  void setDarkMode(bool value) {
    _dark = value;
    storage.save('dark', value);
    notifyListeners();
  }

  void rename(String value) {
    _name = value.trim();
    storage.save('name', _name);
    notifyListeners();
  }
}
