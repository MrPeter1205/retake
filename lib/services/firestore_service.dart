import 'package:cloud_firestore/cloud_firestore.dart';
import 'dart:io';
import 'dart:typed_data';
import 'dart:convert';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import '../models/product_model.dart';
import '../models/transaction_model.dart';
import '../models/user_model.dart';

class FirestoreService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // ============ PRODUCTS ============
  
  Stream<List<ProductModel>> getProducts({String? category}) {
    Query query = _firestore.collection('products')
        .where('status', isEqualTo: 'approved')
        .orderBy('createdAt', descending: true);

    if (category != null && category != 'Semua') {
      query = query.where('category', isEqualTo: category);
    }

    return query.snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        return ProductModel.fromJson(doc.data() as Map<String, dynamic>, doc.id);
      }).toList();
    });
  }

  Stream<List<ProductModel>> getUserProducts(String sellerId) {
  print('🔍 getUserProducts called for sellerId: $sellerId');
  return _firestore.collection('products')
      .where('sellerId', isEqualTo: sellerId)
      .orderBy('createdAt', descending: true)
      .snapshots()
      .map((snapshot) {
        print('🔍 Found ${snapshot.docs.length} products for sellerId: $sellerId');
        return snapshot.docs.map((doc) {
          return ProductModel.fromJson(doc.data() as Map<String, dynamic>, doc.id);
        }).toList();
      });
}

  Stream<List<ProductModel>> getAllProductsForAdmin() {
    return _firestore.collection('products')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs.map((doc) {
            return ProductModel.fromJson(doc.data() as Map<String, dynamic>, doc.id);
          }).toList();
        });
  }

  // Konversi gambar ke Base64
  Future<String> _imageToBase64(File imageFile) async {
    try {
      // Baca file
      Uint8List bytes = await imageFile.readAsBytes();
      
      // Kompres jika ukuran > 500KB
      if (bytes.length > 500 * 1024) {
        final compressed = await FlutterImageCompress.compressWithList(
          bytes,
          quality: 50,
          minWidth: 800,
          minHeight: 800,
        );
        if (compressed != null) {
          bytes = compressed;
        }
      }
      
      // Konversi ke Base64
      return base64Encode(bytes);
    } catch (e) {
      print('Error konversi gambar: $e');
      rethrow;
    }
  }

  Future<List<String>> convertImagesToBase64(List<File> images) async {
    List<String> base64Images = [];
    for (var image in images) {
      try {
        final base64 = await _imageToBase64(image);
        base64Images.add(base64);
      } catch (e) {
        print('Error convert image: $e');
      }
    }
    return base64Images;
  }

  Future<void> addProduct(ProductModel product) async {
    try {
      await _firestore.collection('products').doc(product.id).set(
        product.toJson(),
      );
    } catch (e) {
      throw Exception('Gagal tambah produk: $e');
    }
  }

  Future<void> updateProduct(String productId, Map<String, dynamic> data) async {
    try {
      await _firestore.collection('products').doc(productId).update(data);
    } catch (e) {
      throw Exception('Gagal update produk: $e');
    }
  }

  Future<void> deleteProduct(String productId) async {
    try {
      await _firestore.collection('products').doc(productId).delete();
    } catch (e) {
      throw Exception('Gagal hapus produk: $e');
    }
  }

  Future<void> approveProduct(String productId) async {
  try {
    await _firestore.collection('products').doc(productId).update({
      'status': 'approved',
    });
    print('✅ Product status updated to approved');
  } catch (e) {
    print('❌ Error updating product status: $e');
    throw Exception('Gagal approve produk: $e');
  }
}

  // ============ TRANSACTIONS ============
  
  Future<void> createTransaction(TransactionModel transaction) async {
    try {
      await _firestore.collection('transactions').doc(transaction.id).set(
        transaction.toJson(),
      );
      
      await _firestore.collection('products').doc(transaction.productId).update({
        'status': 'sold',
      });
    } catch (e) {
      throw Exception('Gagal buat transaksi: $e');
    }
  }

  Stream<List<TransactionModel>> getUserTransactions(String userId) {
    return _firestore.collection('transactions')
        .where('buyerId', isEqualTo: userId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs.map((doc) {
            return TransactionModel.fromJson(doc.data() as Map<String, dynamic>, doc.id);
          }).toList();
        });
  }

  Stream<List<TransactionModel>> getSellerTransactions(String sellerId) {
    return _firestore.collection('transactions')
        .where('sellerId', isEqualTo: sellerId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs.map((doc) {
            return TransactionModel.fromJson(doc.data() as Map<String, dynamic>, doc.id);
          }).toList();
        });
  }

  // ============ USERS ============
  
  Future<List<UserModel>> getAllUsers() async {
    try {
      final snapshot = await _firestore.collection('users').get();
      return snapshot.docs.map((doc) {
        return UserModel.fromJson(doc.data() as Map<String, dynamic>, doc.id);
      }).toList();
    } catch (e) {
      throw Exception('Gagal ambil data user: $e');
    }
  }

  Future<void> blockUser(String uid) async {
    await _firestore.collection('users').doc(uid).update({
      'isBlocked': true,
    });
  }

  Future<void> unblockUser(String uid) async {
    await _firestore.collection('users').doc(uid).update({
      'isBlocked': false,
    });
  }

  // ============ STATISTICS ============
  
  Future<Map<String, dynamic>> getStatistics() async {
    try {
      final usersSnapshot = await _firestore.collection('users').get();
      final productsSnapshot = await _firestore.collection('products').get();
      final transactionsSnapshot = await _firestore.collection('transactions').get();

      double totalRevenue = 0;
      for (var doc in transactionsSnapshot.docs) {
        final data = doc.data() as Map<String, dynamic>;
        totalRevenue += (data['amount'] ?? 0).toDouble();
      }

      return {
        'totalUsers': usersSnapshot.docs.length,
        'totalProducts': productsSnapshot.docs.length,
        'totalTransactions': transactionsSnapshot.docs.length,
        'totalRevenue': totalRevenue,
      };
    } catch (e) {
      throw Exception('Gagal ambil statistik: $e');
    }
  }
}