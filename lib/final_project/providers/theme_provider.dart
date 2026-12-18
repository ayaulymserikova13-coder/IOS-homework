import 'package:flutter/foundation.dart';

import '../services/storage_service.dart';

class ThemeProvider extends ChangeNotifier {
  final StorageService storage;
  bool _dark;
  ThemeProvider(this.storage) : _dark = storage.dark;
  bool get isDarkMode => _dark;
  void setDarkMode(bool value) {
    _dark = value;
    storage.save('dark', value);
    notifyListeners();
  }
}
