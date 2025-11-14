// File: lib/features/product/data/models/product_model.dart
class ProductModel {
  final int id;
  final String title;
  final String category;
  final double price;
  final String thumbnail;
  final String stockStatus;

  ProductModel({
    required this.id,
    required this.title,
    required this.category,
    required this.price,
    required this.thumbnail,
    this.stockStatus = "In Stock",
  });

  factory ProductModel.fromJson(Map<String, dynamic> json) => ProductModel(
        id: json['id'],
        title: json['title'],
        category: json['category'],
        price: (json['price'] as num).toDouble(),
        thumbnail: json['thumbnail'] ?? '',
        stockStatus: json['stockStatus'] ?? "In Stock",
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'category': category,
        'price': price,
        'thumbnail': thumbnail,
        'stockStatus': stockStatus,
      };

  ProductModel copyWith({
    int? id,
    String? title,
    String? category,
    double? price,
    String? thumbnail,
    String? stockStatus,
  }) {
    return ProductModel(
      id: id ?? this.id,
      title: title ?? this.title,
      category: category ?? this.category,
      price: price ?? this.price,
      thumbnail: thumbnail ?? this.thumbnail,
      stockStatus: stockStatus ?? this.stockStatus,
    );
  }
}
