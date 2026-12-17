import 'package:flutter/foundation.dart';

import '../services/storage_service.dart';
import '../models/product.dart';

class FavoritesProvider extends ChangeNotifier {
  final StorageService storage;
  List<Product> _favorites;
  FavoritesProvider(this.storage)
    : _favorites = storage.items('favorites', Product.fromJson);
  List<Product> get favorites => List.unmodifiable(_favorites);
  bool isFavorite(int id) => _favorites.any((p) => p.id == id);
  void toggleFavorite(Product product) {
    _favorites = isFavorite(product.id)
        ? _favorites.where((p) => p.id != product.id).toList()
        : [product, ..._favorites];
    storage.save('favorites', _favorites);
    notifyListeners();
  }
}
