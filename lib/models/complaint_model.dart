import 'package:cloud_firestore/cloud_firestore.dart';

class ComplaintModel {
  final String id;
  final String userId;
  final String accountNumber;
  final String complaintType;
  final String description;
  final String address;
  final String? imageUrl;
  final String status; // pending | resolved | cancelled
  final DateTime createdAt;

  ComplaintModel({
    required this.id,
    required this.userId,
    required this.accountNumber,
    required this.complaintType,
    required this.description,
    required this.address,
    this.imageUrl,
    required this.status,
    required this.createdAt,
  });

  // Firestore document কে ComplaintModel এ convert করা হচ্ছে
  factory ComplaintModel.fromMap(String id, Map<String, dynamic> map) {
    return ComplaintModel(
      id: id,
      userId: map['userId'] ?? '',
      accountNumber: map['accountNumber'] ?? '',
      complaintType: map['complaintType'] ?? '',
      description: map['description'] ?? '',
      address: map['address'] ?? '',
      imageUrl: map['imageUrl'],
      status: map['status'] ?? 'pending',
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  // নতুন complaint Firestore এ পাঠানোর জন্য Map এ convert করা হচ্ছে
  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'accountNumber': accountNumber,
      'complaintType': complaintType,
      'description': description,
      'address': address,
      'imageUrl': imageUrl,
      'status': status,
      'createdAt': FieldValue.serverTimestamp(),
    };
  }
}