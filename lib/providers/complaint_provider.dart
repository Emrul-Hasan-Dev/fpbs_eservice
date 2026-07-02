import 'dart:io';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import '../models/complaint_model.dart';

class ComplaintProvider extends ChangeNotifier {
  int _pendingCount = 0;
  int _resolvedCount = 0;
  bool _isLoading = false;
  bool _isSubmitting = false;

  List<ComplaintModel> _complaints = [];

  int get pendingCount => _pendingCount;
  int get resolvedCount => _resolvedCount;
  bool get isLoading => _isLoading;
  bool get isSubmitting => _isSubmitting;
  List<ComplaintModel> get complaints => _complaints;

  // ---------- Overview Count (Home screen এর জন্য) ----------
  Future<void> fetchComplaintCounts() async {
    _isLoading = true;
    notifyListeners();

    try {
      final String? uid = FirebaseAuth.instance.currentUser?.uid;
      if (uid == null) return;

      final pendingSnapshot = await FirebaseFirestore.instance
          .collection('complaints')
          .where('userId', isEqualTo: uid)
          .where('status', isEqualTo: 'pending')
          .get();

      final resolvedSnapshot = await FirebaseFirestore.instance
          .collection('complaints')
          .where('userId', isEqualTo: uid)
          .where('status', isEqualTo: 'resolved')
          .get();

      _pendingCount = pendingSnapshot.docs.length;
      _resolvedCount = resolvedSnapshot.docs.length;
    } catch (e) {
      debugPrint('Error fetching complaint counts: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // ---------- My Complaints List ----------
  Future<void> fetchMyComplaints() async {
    _isLoading = true;
    notifyListeners();

    try {
      final String? uid = FirebaseAuth.instance.currentUser?.uid;
      if (uid == null) return;

      final snapshot = await FirebaseFirestore.instance
          .collection('complaints')
          .where('userId', isEqualTo: uid)
          .orderBy('createdAt', descending: true)
          .get();

      _complaints = snapshot.docs
          .map((doc) => ComplaintModel.fromMap(doc.id, doc.data()))
          .toList();
    } catch (e) {
      debugPrint('Error fetching complaints: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // ---------- নতুন Complaint জমা দেওয়া (ছবিসহ) ----------
  Future<bool> submitComplaint({
    required String accountNumber,
    required String complaintType,
    required String description,
    required String address,
    File? imageFile,
  }) async {
    _isSubmitting = true;
    notifyListeners();

    try {
      final String? uid = FirebaseAuth.instance.currentUser?.uid;
      if (uid == null) {
        _isSubmitting = false;
        notifyListeners();
        return false;
      }

      String? imageUrl;

      // ছবি থাকলে আগে Firebase Storage এ আপলোড করা হচ্ছে
      if (imageFile != null) {
        final fileName = '${uid}_${DateTime.now().millisecondsSinceEpoch}.jpg';
        final storageRef =
        FirebaseStorage.instance.ref().child('complaint_images/$fileName');

        final uploadTask = await storageRef.putFile(imageFile);
        imageUrl = await uploadTask.ref.getDownloadURL();
      }

      final newComplaint = ComplaintModel(
        id: '',
        userId: uid,
        accountNumber: accountNumber,
        complaintType: complaintType,
        description: description,
        address: address,
        imageUrl: imageUrl,
        status: 'pending',
        createdAt: DateTime.now(),
      );

      await FirebaseFirestore.instance
          .collection('complaints')
          .add(newComplaint.toMap());

      _isSubmitting = false;
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('Error submitting complaint: $e');
      _isSubmitting = false;
      notifyListeners();
      return false;
    }
  }

  // ---------- Complaint Cancel/Delete করা ----------
  Future<bool> cancelComplaint(String complaintId) async {
    try {
      await FirebaseFirestore.instance
          .collection('complaints')
          .doc(complaintId)
          .update({'status': 'cancelled'});

      // লোকাল লিস্ট থেকেও স্ট্যাটাস আপডেট করা হচ্ছে যাতে UI সাথে সাথে বদলায়
      final index = _complaints.indexWhere((c) => c.id == complaintId);
      if (index != -1) {
        final old = _complaints[index];
        _complaints[index] = ComplaintModel(
          id: old.id,
          userId: old.userId,
          accountNumber: old.accountNumber,
          complaintType: old.complaintType,
          description: old.description,
          address: old.address,
          imageUrl: old.imageUrl,
          status: 'cancelled',
          createdAt: old.createdAt,
        );
        notifyListeners();
      }
      return true;
    } catch (e) {
      debugPrint('Error cancelling complaint: $e');
      return false;
    }
  }
}