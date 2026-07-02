import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/notice_model.dart';
  // 👈 path ঠিক করা হলো (../models/ যোগ করা হয়েছে)

class NoticeProvider extends ChangeNotifier {
  List<NoticeModel> _notices = [];
  bool _isLoading = false;

  List<NoticeModel> get notices => _notices;
  bool get isLoading => _isLoading;

  // শুধু latest notice দেখানোর জন্য
  NoticeModel? get latestNotice => _notices.isNotEmpty ? _notices.first : null;

  Future<void> fetchNotices() async {
    _isLoading = true;
    notifyListeners();

    try {
      final snapshot = await FirebaseFirestore.instance
          .collection('notices')
          .orderBy('date', descending: true)
          .limit(5)
          .get();

      _notices = snapshot.docs
          .map((doc) => NoticeModel.fromMap(doc.id, doc.data()))
          .toList();
    } catch (e) {
      debugPrint('Error fetching notices: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}