class ProductModel {
  final String id;
  final String vendorId;
  final String name;
  final String description;
  final double price;
  final String unit;
  final String imageUrl;
  final String category;

  ProductModel({
    required this.id,
    required this.vendorId,
    required this.name,
    required this.description,
    required this.price,
    required this.unit,
    required this.imageUrl,
    required this.category,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'vendorId': vendorId,
        'name': name,
        'description': description,
        'price': price,
        'unit': unit,
        'imageUrl': imageUrl,
        'category': category,
      };

  factory ProductModel.fromJson(Map<String, dynamic> json) => ProductModel(
        id: json['id'],
        vendorId: json['vendorId'],
        name: json['name'],
        description: json['description'],
        price: (json['price'] as num).toDouble(),
        unit: json['unit'],
        imageUrl: json['imageUrl'],
        category: json['category'],
      );
}
