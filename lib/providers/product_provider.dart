import 'package:flutter/material.dart';
import '../services/firestore_service.dart';
import '../models/product_model.dart';
import 'dart:io';

class ProductProvider extends ChangeNotifier {
  final FirestoreService _firestoreService = FirestoreService();
  List<ProductModel> _products = [];
  List<ProductModel> _userProducts = [];
  List<ProductModel> _allProducts = [];
  bool _isLoading = false;
  String _selectedCategory = 'Semua';
  String _searchQuery = '';

  List<ProductModel> get products => _products;
  List<ProductModel> get userProducts => _userProducts;
  List<ProductModel> get allProducts => _allProducts;
  bool get isLoading => _isLoading;
  String get selectedCategory => _selectedCategory;

  final List<String> categories = [
    'Semua',
    'Elektronik',
    'Fashion',
    'Furniture',
    'Kendaraan',
    'Buku',
    'Olahraga',
    'Lainnya',
  ];

  void loadProducts({String? category}) {
    _isLoading = true;
    notifyListeners();

    _firestoreService.getProducts(category: category).listen((products) {
      _products = _applySearch(products);
      _isLoading = false;
      notifyListeners();
    });
  }

  void clearUserProducts() {
    _userProducts = [];
    notifyListeners();
  }

  void loadUserProducts(String sellerId) {
    // Reset dulu sebelum load
    _userProducts = [];
    _isLoading = true;
    notifyListeners();

    _firestoreService.getUserProducts(sellerId).listen((products) {
      _userProducts = products;
      _isLoading = false;
      notifyListeners();
    });
  }

  void loadAllProductsForAdmin() {
    _isLoading = true;
    notifyListeners();

    _firestoreService.getAllProductsForAdmin().listen((products) {
      _allProducts = products;
      _isLoading = false;
      notifyListeners();
    });
  }

  List<ProductModel> _applySearch(List<ProductModel> products) {
    if (_searchQuery.isEmpty) return products;
    return products.where((product) {
      return product.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          product.description.toLowerCase().contains(_searchQuery.toLowerCase());
    }).toList();
  }

  void setCategory(String category) {
    _selectedCategory = category;
    loadProducts(category: category == 'Semua' ? null : category);
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    loadProducts(category: _selectedCategory == 'Semua' ? null : _selectedCategory);
  }

  Future<void> addProduct({
    required String name,
    required double price,
    required String description,
    required String category,
    required List<File> images,
    required String sellerId,
    required String sellerName,
    required String sellerPhone,
    String? location,
  }) async {
    _isLoading = true;
    notifyListeners();

    try {
      // Konversi gambar ke Base64
      final base64Images = await _firestoreService.convertImagesToBase64(images);
      
      final product = ProductModel(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        name: name,
        price: price,
        description: description,
        category: category,
        images: base64Images, // Base64 strings
        sellerId: sellerId,
        sellerName: sellerName,
        sellerPhone: sellerPhone,
        status: 'pending',
        createdAt: DateTime.now(),
        location: location,
      );

      await _firestoreService.addProduct(product);
      loadUserProducts(sellerId);
    } catch (e) {
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> updateProduct(String productId, Map<String, dynamic> data) async {
    _isLoading = true;
    notifyListeners();

    try {
      await _firestoreService.updateProduct(productId, data);
    } catch (e) {
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> deleteProduct(String productId, String sellerId) async {
    _isLoading = true;
    notifyListeners();

    try {
      await _firestoreService.deleteProduct(productId);
      loadUserProducts(sellerId);
    } catch (e) {
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> approveProduct(String productId) async {
  try {
    // Panggil service untuk approve
    await _firestoreService.approveProduct(productId);
    
    // Refresh data admin
    loadAllProductsForAdmin();
    
    // Refresh data user (optional)
    // loadProducts();
    
    print('✅ Product approved: $productId');
  } catch (e) {
    print('❌ Error approving product: $e');
    rethrow;
  }
}
}