import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../services/auth_service.dart';
import '../models/user_model.dart';

class AuthProvider extends ChangeNotifier {
  final AuthService _authService = AuthService();
  UserModel? _currentUser;
  bool _isLoading = false;
  bool _isAdmin = false;
  bool _isInitialized = false;

  UserModel? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  bool get isAdmin => _isAdmin;
  bool get isInitialized => _isInitialized;

  AuthProvider() {
    _initAuthListener();
  }

  void _initAuthListener() {
    _authService.authStateChanges.listen((user) async {
      print('🔥 Auth state changed: ${user?.uid ?? 'null'}');
      
      if (user != null) {
        _isLoading = true;
        notifyListeners();
        
        try {
          await loadUserData();
        } catch (e) {
          print('Error loading user data: $e');
          // Jika error karena user diblokir, pastikan logout
          if (e.toString().contains('diblokir')) {
            await _authService.logout();
            _currentUser = null;
            _isAdmin = false;
          }
        } finally {
          _isLoading = false;
          _isInitialized = true;
          notifyListeners();
        }
      } else {
        _currentUser = null;
        _isAdmin = false;
        _isInitialized = true;
        notifyListeners();
      }
    });
  }

  Future<void> loadUserData() async {
    try {
      print('🔍 loadUserData: START');
      
      final userData = await _authService.getCurrentUserData();
      print('🔍 loadUserData: userData = ${userData?.uid ?? "NULL"}');
      
      if (userData != null) {
        _currentUser = userData;
        _isAdmin = userData.role == 'admin';
        print('✅ User loaded: ${userData.name}, role: ${userData.role}');
        
        // CEK APAKAH USER DIBLOKIR
        if (userData.isBlocked) {
          print('⚠️ User is BLOCKED!');
          await _authService.logout();
          _currentUser = null;
          _isAdmin = false;
          throw Exception('Akun Anda telah diblokir oleh admin');
        }
      } else {
        print('⚠️ userData null, mengecek Firestore langsung...');
        
        final firebaseUser = _authService.currentUser;
        print('🔍 firebaseUser = ${firebaseUser?.uid ?? "NULL"}');
        
        if (firebaseUser != null) {
          final doc = await FirebaseFirestore.instance
              .collection('users')
              .doc(firebaseUser.uid)
              .get();
          
          if (doc.exists) {
            final existingData = doc.data() as Map<String, dynamic>;
            _currentUser = UserModel.fromJson(existingData, firebaseUser.uid);
            _isAdmin = _currentUser?.role == 'admin';
            print('✅ User loaded from existing doc: ${_currentUser?.name}, role: ${_currentUser?.role}');
            
            // CEK APAKAH USER DIBLOKIR
            if (_currentUser?.isBlocked == true) {
              print('⚠️ User is BLOCKED!');
              await _authService.logout();
              _currentUser = null;
              _isAdmin = false;
              throw Exception('Akun Anda telah diblokir oleh admin');
            }
          } else {
            print('⚠️ Dokumen tidak ditemukan, membuat user baru...');
            
            final newUser = UserModel(
              uid: firebaseUser.uid,
              name: firebaseUser.displayName ?? 'User',
              email: firebaseUser.email ?? '',
              role: 'user',
              createdAt: DateTime.now(),
            );
            _currentUser = newUser;
            _isAdmin = false;
            
            await _authService.saveUserToFirestore(newUser);
            print('✅ New user created with role: user');
          }
        }
      }
    } catch (e) {
      print('❌ Error loadUserData: $e');
      rethrow;
    }
  }

  Future<void> register({
    required String email,
    required String password,
    required String name,
    required String phone,
  }) async {
    _isLoading = true;
    notifyListeners();

    try {
      final credential = await _authService.registerWithEmail(
        email: email,
        password: password,
        name: name,
        phone: phone,
      );
      
      print('✅ Register success: ${credential.user?.uid}');
      await loadUserData();
      
    } catch (e) {
      print('❌ Register error: $e');
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> login({
    required String email,
    required String password,
  }) async {
    _isLoading = true;
    notifyListeners();

    try {
      final credential = await _authService.loginWithEmail(
        email: email,
        password: password,
      );
      
      print('✅ Login success: ${credential.user?.uid}');
      
      await Future.delayed(const Duration(milliseconds: 500));
      await loadUserData();
      
      // Cek lagi apakah user diblokir
      if (_currentUser?.isBlocked == true) {
        await _authService.logout();
        _currentUser = null;
        _isAdmin = false;
        throw Exception('Akun Anda telah diblokir oleh admin');
      }
      
    } catch (e) {
      print('❌ Login error: $e');
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> logout() async {
    _isLoading = true;
    notifyListeners();

    try {
      await _authService.logout();
      _currentUser = null;
      _isAdmin = false;
      print('✅ Logout success');
    } catch (e) {
      print('❌ Logout error: $e');
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> updateProfile({
    String? name,
    String? phone,
    String? photoURL,
  }) async {
    _isLoading = true;
    notifyListeners();

    try {
      if (_currentUser != null) {
        await _authService.updateUserProfile(
          uid: _currentUser!.uid,
          name: name,
          phone: phone,
          photoURL: photoURL,
        );
        await loadUserData();
      }
    } catch (e) {
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}