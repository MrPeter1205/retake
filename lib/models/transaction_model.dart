import 'package:cloud_firestore/cloud_firestore.dart';

class TransactionModel {
  final String id;
  final String productId;
  final String productName;
  final String buyerId;
  final String buyerName;
  final String sellerId;
  final String sellerName;
  final double amount;
  final String status; // "pending", "completed", "canceled"
  final DateTime createdAt;
  final String? buyerPhone;

  TransactionModel({
    required this.id,
    required this.productId,
    required this.productName,
    required this.buyerId,
    required this.buyerName,
    required this.sellerId,
    required this.sellerName,
    required this.amount,
    this.status = 'pending',
    required this.createdAt,
    this.buyerPhone,
  });

  Map<String, dynamic> toJson() => {
    'productId': productId,
    'productName': productName,
    'buyerId': buyerId,
    'buyerName': buyerName,
    'sellerId': sellerId,
    'sellerName': sellerName,
    'amount': amount,
    'status': status,
    'createdAt': createdAt,
    'buyerPhone': buyerPhone,
  };

  factory TransactionModel.fromJson(Map<String, dynamic> json, String id) {
  // Konversi Timestamp ke DateTime
  DateTime? createdAt;
  if (json['createdAt'] != null) {
    if (json['createdAt'] is Timestamp) {
      createdAt = (json['createdAt'] as Timestamp).toDate();
    } else if (json['createdAt'] is DateTime) {
      createdAt = json['createdAt'] as DateTime;
    }
  }
  
  return TransactionModel(
    id: id,
    productId: json['productId'] ?? '',
    productName: json['productName'] ?? '',
    buyerId: json['buyerId'] ?? '',
    buyerName: json['buyerName'] ?? '',
    sellerId: json['sellerId'] ?? '',
    sellerName: json['sellerName'] ?? '',
    amount: (json['amount'] ?? 0).toDouble(),
    status: json['status'] ?? 'pending',
    createdAt: createdAt ?? DateTime.now(),
    buyerPhone: json['buyerPhone'],
  );
}
}