class Drink {
  const Drink({
    required this.id,
    required this.name,
    required this.category,
    required this.price,
    required this.description,
    required this.assetPath,
    this.badge,
    this.isFeatured = false,
  });

  final String id;
  final String name;
  final String category;
  final double price;
  final String description;
  final String assetPath;
  final String? badge;
  final bool isFeatured;

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'category': category,
    'price': price,
    'description': description,
    'assetPath': assetPath,
    'badge': badge,
    'isFeatured': isFeatured,
  };

  factory Drink.fromJson(Map<String, dynamic> json) => Drink(
    id: json['id'] as String,
    name: json['name'] as String,
    category: json['category'] as String,
    price: (json['price'] as num).toDouble(),
    description: json['description'] as String,
    assetPath: json['assetPath'] as String? ?? '',
    badge: json['badge'] as String?,
    isFeatured: json['isFeatured'] as bool? ?? false,
  );
}
