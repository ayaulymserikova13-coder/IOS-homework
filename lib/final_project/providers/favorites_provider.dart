import 'package:flutter/foundation.dart';

import '../services/storage_service.dart';
import '../models/product.dart';

class FavoritesProvider extends ChangeNotifier {
  final StorageService storage;
  List<Product> _favorites = [];
  String _owner = '';
  FavoritesProvider(this.storage, {String owner = 'guest'}) {
    selectOwner(owner);
  }
  void selectOwner(String owner) {
    _owner = owner;
    _favorites = storage.items('favorites.$owner', Product.fromJson);
    notifyListeners();
  }

  List<Product> get favorites => List.unmodifiable(_favorites);
  bool isFavorite(int id) => _favorites.any((p) => p.id == id);
  void toggleFavorite(Product product) {
    _favorites = isFavorite(product.id)
        ? _favorites.where((p) => p.id != product.id).toList()
        : [product, ..._favorites];
    storage.save('favorites.$_owner', _favorites);
    notifyListeners();
  }
}
