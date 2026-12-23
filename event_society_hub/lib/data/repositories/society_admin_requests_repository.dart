
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/society_admin_request.dart';

class SocietyAdminRequestsRepository {
  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;

  SocietyAdminRequestsRepository({
    FirebaseFirestore? firestore,
    FirebaseAuth? auth,
  })  : _firestore = firestore ?? FirebaseFirestore.instance,
        _auth = auth ?? FirebaseAuth.instance;

  CollectionReference<Map<String, dynamic>> get _requests =>
      _firestore.collection('society_requests');

  CollectionReference<Map<String, dynamic>> get _societies =>
      _firestore.collection('societies');

  CollectionReference<Map<String, dynamic>> get _users =>
      _firestore.collection('users');

  // SUBMIT SOCIETY REQUEST
  Future<void> submitRequest({
    required String fullName,
    required String email,
    required String societyName,
    required String description,
    required String category,
    required String reason,
  }) async {
    final user = _auth.currentUser;

    if (user == null) {
      throw Exception('Please login first.');
    }

    final existing = await _requests
        .where('uid', isEqualTo: user.uid)
        .where('status', isEqualTo: 'pending')
        .limit(1)
        .get();

    if (existing.docs.isNotEmpty) {
      throw Exception('You already have a pending society request.');
    }

    final request = SocietyAdminRequest(
      uid: user.uid,
      fullName: fullName,
      email: email,
      societyName: societyName,
      description: description,
      category: category,
      reason: reason,
    );

    await _requests.add(request.toMap());
  }

  // WATCH ALL SOCIETY REQUESTS
  Stream<List<SocietyAdminRequest>> watchAllRequests() {
    return _requests
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map(
                (doc) => SocietyAdminRequest.fromMap(
                  doc.id,
                  doc.data(),
                ),
              )
              .toList(),
        );
  }

  // WATCH CURRENT USER REQUESTS
  Stream<List<SocietyAdminRequest>> watchMyRequests() {
    final user = _auth.currentUser;

    if (user == null) {
      return Stream.value([]);
    }

    return _requests
        .where('uid', isEqualTo: user.uid)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map(
                (doc) => SocietyAdminRequest.fromMap(
                  doc.id,
                  doc.data(),
                ),
              )
              .toList(),
        );
  }

  // APPROVE SOCIETY REQUEST
  Future<void> approveRequest(String requestId) async {
    final admin = _auth.currentUser;

    if (admin == null) {
      throw Exception('Please login first.');
    }

    // Generate a new society document ID.
    final societyRef = _societies.doc();

    final requestRef = _requests.doc(requestId);

    await _firestore.runTransaction((transaction) async {
      // Read Super Admin profile.
      final adminRef = _users.doc(admin.uid);
      final adminSnapshot = await transaction.get(adminRef);

      if (!adminSnapshot.exists ||
          adminSnapshot.data()?['role'] != 'super_admin') {
        throw Exception('Only Super Admin can approve requests.');
      }

      // Read request.
      final requestSnapshot = await transaction.get(requestRef);

      if (!requestSnapshot.exists) {
        throw Exception('Society request not found.');
      }

      final requestData = requestSnapshot.data()!;

      if (requestData['status'] != 'pending') {
        throw Exception('This request has already been reviewed.');
      }

      final applicantUid = requestData['uid'] as String;

      // Read applicant profile.
      final applicantRef = _users.doc(applicantUid);
      final applicantSnapshot = await transaction.get(applicantRef);

      if (!applicantSnapshot.exists) {
        throw Exception('Applicant user profile not found.');
      }

      if (applicantSnapshot.data()?['role'] != 'user') {
        throw Exception('This user is not eligible for approval.');
      }

      // Create the approved society.
      transaction.set(societyRef, {
        'name': requestData['societyName'],
        'description': requestData['description'],
        'category': requestData['category'],
        'adminId': applicantUid,
        'status': 'approved',
        'createdAt': FieldValue.serverTimestamp(),
      });

      // Promote applicant to Society Admin.
      transaction.update(applicantRef, {
        'role': 'society_admin',
        'societyId': societyRef.id,
      });

      // Update request status.
      transaction.update(requestRef, {
        'status': 'approved',
        'reviewedBy': admin.uid,
        'reviewedAt': FieldValue.serverTimestamp(),
        'societyId': societyRef.id,
      });
    });
  }

  // REJECT SOCIETY REQUEST
  Future<void> rejectRequest(String requestId) async {
    final admin = _auth.currentUser;

    if (admin == null) {
      throw Exception('Please login first.');
    }

    final requestRef = _requests.doc(requestId);
    final adminRef = _users.doc(admin.uid);

    await _firestore.runTransaction((transaction) async {
      final adminSnapshot = await transaction.get(adminRef);

      if (!adminSnapshot.exists ||
          adminSnapshot.data()?['role'] != 'super_admin') {
        throw Exception('Only Super Admin can reject requests.');
      }

      final requestSnapshot = await transaction.get(requestRef);

      if (!requestSnapshot.exists) {
        throw Exception('Society request not found.');
      }

      if (requestSnapshot.data()?['status'] != 'pending') {
        throw Exception('This request has already been reviewed.');
      }

      transaction.update(requestRef, {
        'status': 'rejected',
        'reviewedBy': admin.uid,
        'reviewedAt': FieldValue.serverTimestamp(),
      });
    });
  }
}
