
import 'package:cloud_firestore/cloud_firestore.dart';

class SocietyAdminRequest {
  final String? id;
  final String uid;
  final String fullName;
  final String email;
  final String societyName;
  final String description;
  final String category;
  final String reason;
  final String status;
  final DateTime? createdAt;

  const SocietyAdminRequest({
    this.id,
    required this.uid,
    required this.fullName,
    required this.email,
    required this.societyName,
    required this.description,
    required this.category,
    required this.reason,
    this.status = 'pending',
    this.createdAt,
  });

  factory SocietyAdminRequest.fromMap(
    String id,
    Map<String, dynamic> map,
  ) {
    return SocietyAdminRequest(
      id: id,
      uid: map['uid'] ?? '',
      fullName: map['fullName'] ?? '',
      email: map['email'] ?? '',
      societyName: map['societyName'] ?? '',
      description: map['description'] ?? '',
      category: map['category'] ?? '',
      reason: map['reason'] ?? '',
      status: map['status'] ?? 'pending',
      createdAt: (map['createdAt'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'fullName': fullName,
      'email': email,
      'societyName': societyName,
      'description': description,
      'category': category,
      'reason': reason,
      'status': status,
      'createdAt': FieldValue.serverTimestamp(),
    };
  }
}
