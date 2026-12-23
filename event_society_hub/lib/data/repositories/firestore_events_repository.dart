
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../sample_data.dart';
import 'events_repository.dart';

class FirestoreEventsRepository implements EventsRepository {
  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;

  FirestoreEventsRepository({
    FirebaseFirestore? firestore,
    FirebaseAuth? auth,
  })  : _firestore = firestore ?? FirebaseFirestore.instance,
        _auth = auth ?? FirebaseAuth.instance;

  CollectionReference<Map<String, dynamic>> get _events =>
      _firestore.collection('events');

  CollectionReference<Map<String, dynamic>> get _users =>
      _firestore.collection('users');

  // Get the society assigned to the currently logged-in admin.
  Future<String> _getAdminSocietyId() async {
    final user = _auth.currentUser;

    if (user == null) {
      throw Exception('User is not authenticated.');
    }

    final userDoc = await _users.doc(user.uid).get();

    if (!userDoc.exists) {
      throw Exception('User profile not found.');
    }

    final userData = userDoc.data()!;

    if (userData['role'] != 'society_admin') {
      throw Exception('Only Society Admins can manage events.');
    }

    final societyId = userData['societyId'] as String?;

    if (societyId == null || societyId.isEmpty) {
      throw Exception('No society is assigned to this admin.');
    }

    return societyId;
  }

  // Get all events.
  @override
  Stream<List<EventSample>> watchAll() {
    return _events
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        return _eventFromDocument(doc);
      }).toList();
    });
  }

  // Get events belonging to one society.
  Stream<List<EventSample>> watchBySociety(String societyId) {
    return _events
        .where('societyId', isEqualTo: societyId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        return _eventFromDocument(doc);
      }).toList();
    });
  }

  // Convert Firestore document into EventSample.
  EventSample _eventFromDocument(
    QueryDocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data();
    final category = data['category'] ?? '';

    return EventSample(
      id: doc.id,
      societyId: data['societyId'],
      title: data['title'] ?? '',
      date: data['date'] ?? '',
      time: data['time'] ?? '',
      society: data['society'] ?? '',
      category: category,
      location: data['location'] ?? '',
      description: data['description'] ?? '',
      availableSeats: (data['availableSeats'] as num?)?.toInt() ?? 0,
      icon: _getIcon(category),
    );
  }

  // Add a new event and automatically assign the admin's society.
  @override
  Future<void> add(EventSample event) async {
    final user = _auth.currentUser;

    if (user == null) {
      throw Exception('User is not authenticated.');
    }

    final societyId = await _getAdminSocietyId();

    await _events.add({
      ..._eventData(event),
      'societyId': societyId,
      'createdBy': user.uid,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  // Update an existing event without changing its society.
  @override
  Future<void> update(String eventId, EventSample event) async {
    final user = _auth.currentUser;

    if (user == null) {
      throw Exception('User is not authenticated.');
    }

    await _getAdminSocietyId();

    final eventRef = _events.doc(eventId);
    final existingEvent = await eventRef.get();

    if (!existingEvent.exists) {
      throw Exception('Event not found.');
    }

    await eventRef.update({
      ..._eventData(event),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  // Delete an event.
  @override
  Future<void> delete(String eventId) async {
    if (_auth.currentUser == null) {
      throw Exception('User is not authenticated.');
    }

    await _getAdminSocietyId();

    await _events.doc(eventId).delete();
  }

  // Common event fields.
  Map<String, dynamic> _eventData(EventSample event) {
    return {
      'title': event.title,
      'date': event.date,
      'time': event.time,
      'society': event.society,
      'category': event.category,
      'location': event.location,
      'description': event.description,
      'availableSeats': event.availableSeats,
    };
  }

  IconData _getIcon(String category) {
    switch (category) {
      case 'Technology':
        return Icons.computer;
      case 'Sports':
        return Icons.sports;
      case 'Education':
        return Icons.school;
      case 'Entertainment':
        return Icons.music_note;
      case 'Arts':
        return Icons.palette;
      default:
        return Icons.event;
    }
  }
}
