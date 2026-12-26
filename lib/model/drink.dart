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
  }) : assert(price >= 0, 'Drink price cannot be negative');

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

  factory Drink.fromJson(Map<String, dynamic> json) {
    final id = json['id'];
    final name = json['name'];
    final category = json['category'];
    final rawPrice = json['price'];
    final description = json['description'];
    final assetPath = json['assetPath'];
    final badge = json['badge'];
    final isFeatured = json['isFeatured'];

    if (id is! String || id.trim().isEmpty) {
      throw const FormatException('Invalid or missing drink id.');
    }
    if (name is! String || name.trim().isEmpty) {
      throw const FormatException('Invalid or missing drink name.');
    }
    if (category is! String || category.trim().isEmpty) {
      throw const FormatException('Invalid or missing drink category.');
    }
    if (rawPrice is! num || rawPrice < 0 || !rawPrice.isFinite) {
      throw const FormatException('Invalid drink price.');
    }
    if (description is! String) {
      throw const FormatException('Invalid drink description.');
    }
    if (assetPath != null && assetPath is! String) {
      throw const FormatException('Invalid drink assetPath.');
    }
    if (badge != null && badge is! String) {
      throw const FormatException('Invalid drink badge.');
    }
    if (isFeatured != null && isFeatured is! bool) {
      throw const FormatException('Invalid drink isFeatured flag.');
    }

    return Drink(
      id: id,
      name: name,
      category: category,
      price: rawPrice.toDouble(),
      description: description,
      assetPath: assetPath as String? ?? '',
      badge: badge as String?,
      isFeatured: isFeatured as bool? ?? false,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Drink &&
          id == other.id &&
          name == other.name &&
          category == other.category &&
          price == other.price &&
          description == other.description &&
          assetPath == other.assetPath &&
          badge == other.badge &&
          isFeatured == other.isFeatured;

  @override
  int get hashCode => Object.hash(
    id,
    name,
    category,
    price,
    description,
    assetPath,
    badge,
    isFeatured,
  );
}
