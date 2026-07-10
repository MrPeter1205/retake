import 'package:cloud_firestore/cloud_firestore.dart';

class ProductModel {
  final String id;
  final String name;
  final double price;
  final String description;
  final String category;
  final List<String> images; // Base64 strings
  final String sellerId;
  final String sellerName;
  final String sellerPhone;
  final String status;
  final DateTime createdAt;
  final String? location;

  ProductModel({
    required this.id,
    required this.name,
    required this.price,
    required this.description,
    required this.category,
    required this.images,
    required this.sellerId,
    required this.sellerName,
    required this.sellerPhone,
    this.status = 'pending',
    required this.createdAt,
    this.location,
  });

  Map<String, dynamic> toJson() => {
    'name': name,
    'price': price,
    'description': description,
    'category': category,
    'images': images, // Base64 strings
    'sellerId': sellerId,
    'sellerName': sellerName,
    'sellerPhone': sellerPhone,
    'status': status,
    'createdAt': createdAt,
    'location': location,
  };

  factory ProductModel.fromJson(Map<String, dynamic> json, String id) {
    DateTime createdAt;
    if (json['createdAt'] is Timestamp) {
      createdAt = (json['createdAt'] as Timestamp).toDate();
    } else if (json['createdAt'] is DateTime) {
      createdAt = json['createdAt'] as DateTime;
    } else {
      createdAt = DateTime.now();
    }

    return ProductModel(
      id: id,
      name: json['name'] ?? '',
      price: (json['price'] ?? 0).toDouble(),
      description: json['description'] ?? '',
      category: json['category'] ?? 'Lainnya',
      images: List<String>.from(json['images'] ?? []),
      sellerId: json['sellerId'] ?? '',
      sellerName: json['sellerName'] ?? '',
      sellerPhone: json['sellerPhone'] ?? '',
      status: json['status'] ?? 'pending',
      createdAt: createdAt,
      location: json['location'],
    );
  }

  ProductModel copyWith({
    String? name,
    double? price,
    String? description,
    String? category,
    List<String>? images,
    String? status,
    String? location,
  }) {
    return ProductModel(
      id: id,
      name: name ?? this.name,
      price: price ?? this.price,
      description: description ?? this.description,
      category: category ?? this.category,
      images: images ?? this.images,
      sellerId: sellerId,
      sellerName: sellerName,
      sellerPhone: sellerPhone,
      status: status ?? this.status,
      createdAt: createdAt,
      location: location ?? this.location,
    );
  }
}