
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/sample_data.dart';
import '../data/repositories/events_repository.dart';
import '../data/repositories/firestore_events_repository.dart';

// Firestore repository
final eventsRepositoryProvider = Provider<EventsRepository>((ref) {
  return FirestoreEventsRepository();
});

// All events (for student screens).
final firestoreEventsProvider = StreamProvider<List<EventSample>>((ref) {
  return ref.watch(eventsRepositoryProvider).watchAll();
});

// Get the logged-in Society Admin's society ID.
final adminSocietyIdProvider = FutureProvider<String>((ref) async {
  final user = FirebaseAuth.instance.currentUser;

  if (user == null) {
    throw Exception('User is not logged in.');
  }

  final userDoc = await FirebaseFirestore.instance
      .collection('users')
      .doc(user.uid)
      .get();

  if (!userDoc.exists) {
    throw Exception('User profile not found.');
  }

  final data = userDoc.data()!;

  if (data['role'] != 'society_admin') {
    throw Exception('This account is not a Society Admin.');
  }

  final societyId = data['societyId'] as String?;

  if (societyId == null || societyId.isEmpty) {
    throw Exception('No society is assigned to this account.');
  }

  return societyId;
});

// Only events belonging to the logged-in Society Admin.
final firestoreSocietyEventsProvider =
    StreamProvider<List<EventSample>>((ref) {
  final societyIdAsync = ref.watch(adminSocietyIdProvider);

  return societyIdAsync.when(
    data: (societyId) {
      return ref
          .watch(eventsRepositoryProvider)
          .watchBySociety(societyId);
    },
    loading: () => const Stream.empty(),
    error: (error, stackTrace) => Stream.error(error, stackTrace),
  );
});

// Old in-memory provider (temporarily retained).
final eventsProvider = NotifierProvider<EventsNotifier, List<EventSample>>(
  EventsNotifier.new,
);

class EventsNotifier extends Notifier<List<EventSample>> {
  @override
  List<EventSample> build() {
    return sampleEvents;
  }

  void addEvent(EventSample event) {
    state = [...state, event];
  }

  void updateEvent(int index, EventSample updatedEvent) {
    if (index < 0 || index >= state.length) return;

    state = [
      for (int i = 0; i < state.length; i++)
        if (i == index) updatedEvent else state[i],
    ];
  }

  void deleteEvent(int index) {
    if (index < 0 || index >= state.length) return;

    state = [
      for (int i = 0; i < state.length; i++)
        if (i != index) state[i],
    ];
  }
}
