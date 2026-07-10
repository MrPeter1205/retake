import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_model.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Stream<User?> get authStateChanges => _auth.authStateChanges();

  User? get currentUser => _auth.currentUser;

  Future<UserModel?> getCurrentUserData() async {
  try {
    final user = _auth.currentUser;
    if (user == null) return null;
    
    final doc = await _firestore.collection('users').doc(user.uid).get();
    if (doc.exists) {
      return UserModel.fromJson(doc.data() as Map<String, dynamic>, user.uid);
    }
    return null;
  } catch (e) {
    print('Error getting user data: $e');
    return null;
  }
}

  Future<UserCredential> registerWithEmail({
    required String email,
    required String password,
    required String name,
    required String phone,
  }) async {
    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      final user = UserModel(
        uid: credential.user!.uid,
        name: name,
        email: email,
        phone: phone,
        role: 'user',
        createdAt: DateTime.now(),
      );

      await _firestore.collection('users').doc(credential.user!.uid).set(
        user.toJson(),
      );

      return credential;
    } catch (e) {
      throw Exception('Gagal register: $e');
    }
  }

Future<UserCredential> loginWithEmail({
  required String email,
  required String password,
}) async {
  try {
    // 1. Login dulu ke Firebase Auth
    final credential = await _auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
    
    // 2. Cek apakah user diblokir
    final userDoc = await _firestore
        .collection('users')
        .doc(credential.user!.uid)
        .get();
    
    if (userDoc.exists) {
      final userData = userDoc.data() as Map<String, dynamic>;
      final isBlocked = userData['isBlocked'] ?? false;
      
      if (isBlocked) {
        // 3. Jika diblokir, logout dan throw error
        await _auth.signOut();
        throw Exception('Akun Anda telah diblokir oleh admin');
      }
    }
    
    return credential;
  } catch (e) {
    throw Exception('Gagal login: $e');
  }
}
Future<void> saveUserToFirestore(UserModel user) async {
  try {
    await _firestore.collection('users').doc(user.uid).set(
      user.toJson(),
    );
    print('User saved to Firestore: ${user.uid}');
  } catch (e) {
    print('Error saving user to Firestore: $e');
    throw Exception('Gagal menyimpan user: $e');
  }
}

  Future<void> logout() async {
    await _auth.signOut();
  }

  Future<bool> isAdmin(String uid) async {
    try {
      final doc = await _firestore.collection('users').doc(uid).get();
      if (doc.exists) {
        return doc.data()?['role'] == 'admin';
      }
      return false;
    } catch (e) {
      return false;
    }
  }
Future<bool> isUserBlocked(String uid) async {
  try {
    final doc = await _firestore.collection('users').doc(uid).get();
    if (doc.exists) {
      final data = doc.data() as Map<String, dynamic>;
      return data['isBlocked'] ?? false;
    }
    return false;
  } catch (e) {
    return false;
  }
}
  Future<void> updateUserProfile({
    required String uid,
    String? name,
    String? phone,
    String? photoURL,
  }) async {
    try {
      Map<String, dynamic> data = {};
      if (name != null) data['name'] = name;
      if (phone != null) data['phone'] = phone;
      if (photoURL != null) data['photoURL'] = photoURL;
      
      await _firestore.collection('users').doc(uid).update(data);
    } catch (e) {
      throw Exception('Gagal update profil: $e');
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
}