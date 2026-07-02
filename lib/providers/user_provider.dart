import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class UserProvider extends ChangeNotifier {
  String _userName = '';
  String _userEmail = '';
  String _profileImageUrl = '';
  bool _isLoading = false;

  String get userName => _userName;
  String get userEmail => _userEmail;
  String get profileImageUrl => _profileImageUrl;
  bool get isLoading => _isLoading;

  Future<void> fetchUserData() async {
    _isLoading = true;
    notifyListeners();

    try {
      final User? currentUser = FirebaseAuth.instance.currentUser;

      if (currentUser != null) {
        _userEmail = currentUser.email ?? '';

        final docSnapshot = await FirebaseFirestore.instance
            .collection('users')
            .doc(currentUser.uid)
            .get();

        if (docSnapshot.exists) {
          final data = docSnapshot.data();
          _userName = data?['name'] ?? currentUser.displayName ?? 'User';
          _profileImageUrl = data?['profileImage'] ?? '';
        } else {
          _userName = currentUser.displayName ?? 'User';
        }
      }
    } catch (e) {
      debugPrint('Error fetching user data: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void clearUserData() {
    _userName = '';
    _userEmail = '';
    _profileImageUrl = '';
    notifyListeners();
  }
}