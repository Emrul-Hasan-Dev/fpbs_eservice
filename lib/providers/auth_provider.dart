import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_model.dart';

class AuthProvider extends ChangeNotifier {
  bool _isLoading = false;
  String? _errorCode;
  UserModel? _currentUser;

  bool get isLoading => _isLoading;
  String? get errorCode => _errorCode;
  UserModel? get currentUser => _currentUser;

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // ===== Phone → Email format =====
  String _phoneToEmail(String phone) {
    return '${phone.trim()}@fpbs.app';
  }

  // ===== App চালু হলে current user load =====
  Future<void> loadCurrentUser() async {
    final firebaseUser = _auth.currentUser;
    if (firebaseUser != null) {
      try {
        final doc = await _firestore
            .collection('users')
            .doc(firebaseUser.uid)
            .get();
        if (doc.exists) {
          _currentUser = UserModel.fromMap(doc.data()!);
          notifyListeners();
        }
      } catch (e) {
        debugPrint('loadCurrentUser error: $e');
      }
    }
  }

  // ===== Login =====
  Future<bool> login({
    required String phone,
    required String password,
  }) async {
    _isLoading = true;
    _errorCode = null;
    notifyListeners();

    try {
      final email = _phoneToEmail(phone);

      final UserCredential userCredential =
      await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      final User? user = userCredential.user;
      if (user == null) {
        _errorCode = 'user-not-found';
        _isLoading = false;
        notifyListeners();
        return false;
      }

      // Firestore থেকে user data আনুন
      final doc = await _firestore
          .collection('users')
          .doc(user.uid)
          .get();

      if (doc.exists) {
        _currentUser = UserModel.fromMap(doc.data()!);
      }

      _isLoading = false;
      notifyListeners();
      return true;

    } on FirebaseAuthException catch (e) {
      _errorCode = e.code;
      _isLoading = false;
      notifyListeners();
      return false;
    } catch (e) {
      _errorCode = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // ===== Password Reset =====
  Future<bool> sendPasswordResetEmail(String phone) async {
    _isLoading = true;
    _errorCode = null;
    notifyListeners();

    try {
      final email = _phoneToEmail(phone);
      await _auth.sendPasswordResetEmail(email: email);

      _isLoading = false;
      notifyListeners();
      return true;

    } on FirebaseAuthException catch (e) {
      _errorCode = e.code;
      _isLoading = false;
      notifyListeners();
      return false;
    } catch (e) {
      _errorCode = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // ===== Logout =====
  Future<void> logout() async {
    await _auth.signOut();
    _currentUser = null;
    notifyListeners();
  }

  // ===== Profile Update =====
  Future<bool> updateProfile({
    required String name,
    required String phone,
  }) async {
    try {
      final uid = _auth.currentUser?.uid;
      if (uid == null) return false;

      await _firestore.collection('users').doc(uid).update({
        'name': name,
        'phone': phone,
        'updatedAt': FieldValue.serverTimestamp(),
      });

      if (_currentUser != null) {
        _currentUser = UserModel(
          uid: _currentUser!.uid,
          name: name,
          email: _currentUser!.email,
          phone: phone,
          photoUrl: _currentUser!.photoUrl,
          createdAt: _currentUser!.createdAt,
        );
        notifyListeners();
      }
      return true;
    } catch (e) {
      debugPrint('updateProfile error: $e');
      return false;
    }
  }

  // ===== Check Login Status =====
  bool get isLoggedIn => _auth.currentUser != null;

  void clearError() {
    _errorCode = null;
    notifyListeners();
  }
}