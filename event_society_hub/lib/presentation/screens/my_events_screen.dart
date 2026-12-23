
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class MyEventsScreen extends StatelessWidget {
  const MyEventsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('My Events'),
          centerTitle: true,
        ),
        body: const Center(
          child: Text('Please login to view your events.'),
        ),
      );
    }

    // Load all events from Firestore.
    final eventsStream = FirebaseFirestore.instance
        .collection('events')
        .orderBy('createdAt', descending: true)
        .snapshots();

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Events'),
        centerTitle: true,
      ),
      body: SafeArea(
        child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
          stream: eventsStream,
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return const Center(
                child: Text('Could not load events.'),
              );
            }

            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(
                child: CircularProgressIndicator(),
              );
            }

            final events = snapshot.data?.docs ?? [];

            if (events.isEmpty) {
              return _emptyState(context);
            }

            return Align(
              alignment: Alignment.topCenter,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 600),
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    const Text(
                      'My Registered Events',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Here you can view all events you have registered for.',
                      style: TextStyle(color: Colors.grey),
                    ),
                    const SizedBox(height: 20),

                    // Check registration separately for every event.
                    ...events.map((eventDocument) {
                      final eventId = eventDocument.id;
                      final event = eventDocument.data();

                      final registrationStream =
                          FirebaseFirestore.instance
                              .collection('events')
                              .doc(eventId)
                              .collection('registrations')
                              .doc(user.uid)
                              .snapshots();

                      return StreamBuilder<
                          DocumentSnapshot<Map<String, dynamic>>>(
                        stream: registrationStream,
                        builder: (context, registrationSnapshot) {
                          if (registrationSnapshot.hasError) {
                            return const SizedBox.shrink();
                          }

                          if (registrationSnapshot.connectionState ==
                              ConnectionState.waiting) {
                            return const SizedBox.shrink();
                          }

                          // Hide events the student has not registered for.
                          if (!registrationSnapshot.hasData ||
                              !registrationSnapshot.data!.exists) {
                            return const SizedBox.shrink();
                          }

                          final registration =
                              registrationSnapshot.data!.data() ?? {};

                          final title =
                              event['title']?.toString() ?? 'Untitled Event';

                          final society =
                              event['society']?.toString() ??
                                  'University Society';

                          final date =
                              event['date']?.toString() ?? 'Not specified';

                          final time =
                              event['time']?.toString() ?? 'Not specified';

                          final location =
                              event['location']?.toString() ??
                                  'Not specified';

                          final status =
                              registration['status']?.toString() ??
                                  'registered';

                          return Card(
                            margin: const EdgeInsets.only(bottom: 16),
                            elevation: 3,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: Column(
                                crossAxisAlignment:
                                    CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    title,
                                    style: const TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),

                                  const SizedBox(height: 8),

                                  Text(
                                    society,
                                    style: TextStyle(
                                      color: Colors.grey.shade600,
                                    ),
                                  ),

                                  const SizedBox(height: 16),

                                  _eventInfo(
                                    Icons.calendar_today,
                                    date,
                                  ),

                                  _eventInfo(
                                    Icons.access_time,
                                    time,
                                  ),

                                  _eventInfo(
                                    Icons.location_on,
                                    location,
                                  ),

                                  const SizedBox(height: 12),

                                  Row(
                                    children: [
                                      const Text(
                                        'Status: ',
                                        style: TextStyle(
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      Text(
                                        status.toUpperCase(),
                                        style: const TextStyle(
                                          color: Colors.green,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ],
                                  ),

                                  const SizedBox(height: 16),

                                  SizedBox(
                                    width: double.infinity,
                                    child: ElevatedButton.icon(
  onPressed: () {
    context.push('/my-qr-code', extra: eventId);
  },
  icon: const Icon(Icons.qr_code),
  label: const Text('View QR Code'),
),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      );
                    }),

                    const SizedBox(height: 20),

                    const Center(
                      child: Text(
                        'Only events you have registered for are displayed.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.grey),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _eventInfo(IconData icon, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Icon(
            icon,
            size: 18,
            color: Colors.blueGrey,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(value),
          ),
        ],
      ),
    );
  }

  Widget _emptyState(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.event_busy,
              size: 65,
              color: Colors.grey,
            ),
            const SizedBox(height: 16),
            const Text(
              'No Events Available',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Explore events and register to see them here.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {
                context.go('/');
              },
              child: const Text('Explore Events'),
            ),
          ],
        ),
      ),
    );
  }
}
