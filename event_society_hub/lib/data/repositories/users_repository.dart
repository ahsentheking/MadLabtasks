
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/app_user.dart';

class UsersRepository {
  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;

  UsersRepository({
    FirebaseFirestore? firestore,
    FirebaseAuth? auth,
  })  : _firestore = firestore ?? FirebaseFirestore.instance,
        _auth = auth ?? FirebaseAuth.instance;

  CollectionReference<Map<String, dynamic>> get _users =>
      _firestore.collection('users');

  // Create a new user profile
  Future<void> createUser(AppUser user) async {
    final currentUser = _auth.currentUser;

    if (currentUser == null || currentUser.uid != user.uid) {
      throw Exception('You are not authorized to create this profile.');
    }

    await _users.doc(user.uid).set({
      ...user.toMap(),
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  // Get one user's profile
  Future<AppUser?> getUser(String uid) async {
    final document = await _users.doc(uid).get();

    if (!document.exists || document.data() == null) {
      return null;
    }

    return AppUser.fromMap(document.data()!);
  }

  // Listen to profile changes
  Stream<AppUser?> watchUser(String uid) {
    return _users.doc(uid).snapshots().map((document) {
      if (!document.exists || document.data() == null) {
        return null;
      }

      return AppUser.fromMap(document.data()!);
    });
  }
}
