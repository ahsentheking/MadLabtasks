
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class EventRegistrationRepository {
  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;

  EventRegistrationRepository({
    FirebaseFirestore? firestore,
    FirebaseAuth? auth,
  })  : _firestore = firestore ?? FirebaseFirestore.instance,
        _auth = auth ?? FirebaseAuth.instance;

  Future<void> registerForEvent(String eventId) async {
    final user = _auth.currentUser;

    if (user == null) {
      throw Exception('Please login before registering.');
    }

    if (eventId.isEmpty) {
      throw Exception('Invalid event ID.');
    }

    final eventRef = _firestore.collection('events').doc(eventId);
    final registrationRef =
        eventRef.collection('registrations').doc(user.uid);
    final userRef = _firestore.collection('users').doc(user.uid);

    await _firestore.runTransaction((transaction) async {
      // Read all documents before performing writes.
      final eventSnapshot = await transaction.get(eventRef);
      final registrationSnapshot =
          await transaction.get(registrationRef);
      final userSnapshot = await transaction.get(userRef);

      if (!eventSnapshot.exists) {
        throw Exception('Event not found.');
      }

      if (registrationSnapshot.exists) {
        throw Exception('You are already registered for this event.');
      }

      if (!userSnapshot.exists) {
        throw Exception('Student profile not found.');
      }

      final eventData = eventSnapshot.data()!;
      final userData = userSnapshot.data()!;

      final availableSeats =
          (eventData['availableSeats'] as num?)?.toInt() ?? 0;

      if (availableSeats <= 0) {
        throw Exception('Sorry, no seats are available.');
      }

      // Save registration with actual student information.
      transaction.set(registrationRef, {
        'uid': user.uid,
        'eventId': eventId,
        'studentName': userData['fullName'] ?? 'Unknown Student',
        'rollNumber': userData['rollNumber'] ?? 'N/A',
        'department': userData['department'] ?? 'N/A',
        'email': userData['email'] ?? user.email ?? '',
        'status': 'registered',
        'registeredAt': FieldValue.serverTimestamp(),
      });

      // Decrease available seats.
      transaction.update(eventRef, {
        'availableSeats': availableSeats - 1,
      });
    });
  }

  Future<bool> isRegistered(String eventId) async {
    final user = _auth.currentUser;

    if (user == null) return false;

    final registration = await _firestore
        .collection('events')
        .doc(eventId)
        .collection('registrations')
        .doc(user.uid)
        .get();

    return registration.exists;
  }
}
