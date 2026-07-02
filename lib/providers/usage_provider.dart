import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/usage_model.dart';

class UsageProvider extends ChangeNotifier {
  UsageModel? _usageResult;
  bool _isLoading = false;
  String? _errorMessage;

  UsageModel? get usageResult => _usageResult;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  // Account Number + Month + Year দিয়ে Firestore থেকে usage খোঁজা হচ্ছে
  // Document ID format ধরা হয়েছে: "accountNumber_month_year" (যেমন: 12345_May_2026)
  Future<void> fetchUsage({
    required String accountNumber,
    required String month,
    required String year,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    _usageResult = null;
    notifyListeners();

    try {
      final docId = '${accountNumber}_${month}_$year';

      final docSnapshot = await FirebaseFirestore.instance
          .collection('usage_history')
          .doc(docId)
          .get();

      if (docSnapshot.exists) {
        _usageResult = UsageModel.fromMap(docSnapshot.data()!);
      } else {
        // ডকুমেন্ট ID না মিললে, query করে accountNumber+month+year দিয়ে খোঁজা হচ্ছে
        final querySnapshot = await FirebaseFirestore.instance
            .collection('usage_history')
            .where('accountNumber', isEqualTo: accountNumber)
            .where('month', isEqualTo: month)
            .where('year', isEqualTo: year)
            .limit(1)
            .get();

        if (querySnapshot.docs.isNotEmpty) {
          _usageResult = UsageModel.fromMap(querySnapshot.docs.first.data());
        } else {
          _errorMessage = 'এই তথ্য পাওয়া যায়নি। সঠিক একাউন্ট নাম্বার, মাস ও বছর দিন।';
        }
      }
    } catch (e) {
      _errorMessage = 'তথ্য আনতে সমস্যা হয়েছে। আবার চেষ্টা করুন।';
      debugPrint('Error fetching usage: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void clearResult() {
    _usageResult = null;
    _errorMessage = null;
    notifyListeners();
  }
}