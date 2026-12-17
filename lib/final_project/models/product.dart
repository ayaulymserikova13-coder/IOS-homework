const categories = {
  'womens-dresses': 'Dresses',
  'tops': 'Tops',
  'womens-shoes': 'Shoes',
  'womens-bags': 'Bags',
  'womens-jewellery': 'Jewellery',
  'womens-watches': 'Watches',
};
String money(double value) => '\$ ${value.toStringAsFixed(2)}';

class Product {
  final int id;
  final String title, description, category, thumbnail;
  final double price;
  final double? rating;
  final List<String> images;
  const Product({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.thumbnail,
    required this.price,
    required this.images,
    this.rating,
  });
  List<String> get sizes {
    if (category == 'womens-shoes') {
      return const ['36', '37', '38', '39', '40', '41'];
    }
    if (category == 'tops' || category == 'womens-dresses') {
      return const ['XS', 'S', 'M', 'L', 'XL'];
    }
    return const [];
  }

  factory Product.fromJson(Map<String, dynamic> json) => Product(
    id: (json['id'] as num).toInt(),
    title: json['title'] as String,
    description: json['description'] ?? '',
    category: json['category'] as String,
    thumbnail: json['thumbnail'] ?? '',
    price: (json['price'] as num).toDouble(),
    rating: (json['rating'] as num?)?.toDouble(),
    images: List<String>.unmodifiable(json['images'] ?? []),
  );
  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'description': description,
    'category': category,
    'thumbnail': thumbnail,
    'price': price,
    'rating': rating,
    'images': images,
  };
}
