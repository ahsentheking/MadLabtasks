
import 'package:cloud_firestore/cloud_firestore.dart';

class AppUser {
  final String uid;
  final String fullName;
  final String email;
  final String rollNumber;
  final String department;
  final String role;
  final bool isActive;
  final DateTime createdAt;

  const AppUser({
    required this.uid,
    required this.fullName,
    required this.email,
    required this.rollNumber,
    required this.department,
    required this.role,
    required this.isActive,
    required this.createdAt,
  });

  // User roles
  static const String userRole = 'user';
  static const String societyAdminRole = 'society_admin';
  static const String superAdminRole = 'super_admin';

  // Convert Firestore document into AppUser
  factory AppUser.fromMap(Map<String, dynamic> map) {
    return AppUser(
      uid: map['uid'] ?? '',
      fullName: map['fullName'] ?? '',
      email: map['email'] ?? '',
      rollNumber: map['rollNumber'] ?? '',
      department: map['department'] ?? '',
      role: map['role'] ?? userRole,
      isActive: map['isActive'] ?? true,
      createdAt: map['createdAt'] is Timestamp
          ? (map['createdAt'] as Timestamp).toDate()
          : DateTime.now(),
    );
  }

  // Convert AppUser into Firestore data
  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'fullName': fullName,
      'email': email,
      'rollNumber': rollNumber,
      'department': department,
      'role': role,
      'isActive': isActive,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }
}
