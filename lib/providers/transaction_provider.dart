import 'package:flutter/material.dart';
import '../services/firestore_service.dart';
import '../models/transaction_model.dart';

class TransactionProvider extends ChangeNotifier {
  final FirestoreService _firestoreService = FirestoreService();
  List<TransactionModel> _userTransactions = [];
  List<TransactionModel> _sellerTransactions = [];
  bool _isLoading = false;

  List<TransactionModel> get userTransactions => _userTransactions;
  List<TransactionModel> get sellerTransactions => _sellerTransactions;
  bool get isLoading => _isLoading;

  void loadUserTransactions(String userId) {
    _isLoading = true;
    notifyListeners();

    _firestoreService.getUserTransactions(userId).listen((transactions) {
      _userTransactions = transactions;
      _isLoading = false;
      notifyListeners();
    });
  }

  void loadSellerTransactions(String sellerId) {
    _isLoading = true;
    notifyListeners();

    _firestoreService.getSellerTransactions(sellerId).listen((transactions) {
      _sellerTransactions = transactions;
      _isLoading = false;
      notifyListeners();
    });
  }

  Future<void> createTransaction({
    required String productId,
    required String productName,
    required String buyerId,
    required String buyerName,
    required String sellerId,
    required String sellerName,
    required double amount,
    String? buyerPhone,
  }) async {
    _isLoading = true;
    notifyListeners();

    try {
      final transaction = TransactionModel(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        productId: productId,
        productName: productName,
        buyerId: buyerId,
        buyerName: buyerName,
        sellerId: sellerId,
        sellerName: sellerName,
        amount: amount,
        status: 'pending',
        createdAt: DateTime.now(),
        buyerPhone: buyerPhone,
      );

      await _firestoreService.createTransaction(transaction);
      loadUserTransactions(buyerId);
    } catch (e) {
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}