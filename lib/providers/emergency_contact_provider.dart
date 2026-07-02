import 'package:flutter/material.dart';
import '../models/emergency_contact_model.dart';

class EmergencyContactProvider extends ChangeNotifier {
  List<EmergencyContact> _contacts = [];  // ✅ Model → EmergencyContact
  bool _isLoading = false;

  List<EmergencyContact> get contacts => _contacts;  // ✅
  bool get isLoading => _isLoading;

  Future<void> fetchContacts() async {
    _isLoading = true;
    notifyListeners();

    try {
      // আপাতত local data ব্যবহার করো
      // Firebase যোগ করার সময় এখানে Firestore call আসবে
      await Future.delayed(const Duration(milliseconds: 300));
      _contacts = allContacts; // model file এর data

    } catch (e) {
      debugPrint('Error fetching emergency contacts: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}