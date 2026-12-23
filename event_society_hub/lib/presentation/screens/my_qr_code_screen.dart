
import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';

class MyQrCodeScreen extends StatelessWidget {
  final String eventId;

  const MyQrCodeScreen({
    super.key,
    required this.eventId,
  });

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    final theme = Theme.of(context);

    if (user == null) {
      return const Scaffold(
        body: Center(
          child: Text('Please login to view your QR code.'),
        ),
      );
    }

    final eventRef =
        FirebaseFirestore.instance.collection('events').doc(eventId);

    final registrationRef =
        eventRef.collection('registrations').doc(user.uid);

    return Scaffold(
      appBar: AppBar(
        title: const Text('My QR Code'),
        centerTitle: true,
      ),
      body: SafeArea(
        child: StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
          stream: eventRef.snapshots(),
          builder: (context, eventSnapshot) {
            if (eventSnapshot.hasError) {
              return const Center(
                child: Text('Unable to load event details.'),
              );
            }

            if (eventSnapshot.connectionState ==
                ConnectionState.waiting) {
              return const Center(
                child: CircularProgressIndicator(),
              );
            }

            if (!eventSnapshot.hasData ||
                !eventSnapshot.data!.exists) {
              return const Center(
                child: Text('Event not found.'),
              );
            }

            final event = eventSnapshot.data!.data()!;

            return StreamBuilder<
                DocumentSnapshot<Map<String, dynamic>>>(
              stream: registrationRef.snapshots(),
              builder: (context, registrationSnapshot) {
                if (registrationSnapshot.hasError) {
                  return const Center(
                    child: Text('Unable to load registration.'),
                  );
                }

                if (registrationSnapshot.connectionState ==
                    ConnectionState.waiting) {
                  return const Center(
                    child: CircularProgressIndicator(),
                  );
                }

                if (!registrationSnapshot.hasData ||
                    !registrationSnapshot.data!.exists) {
                  return const Center(
                    child: Text(
                      'You are not registered for this event.',
                    ),
                  );
                }

                final registration =
                    registrationSnapshot.data!.data()!;

                final title =
                    event['title']?.toString() ?? 'Untitled Event';

                final date =
                    event['date']?.toString() ?? 'Not specified';

                final location =
                    event['location']?.toString() ?? 'Not specified';

                final status =
                    registration['status']?.toString() ?? 'registered';

                // Unique QR payload for this student's event registration.
                final qrData = jsonEncode({
                  'eventId': eventId,
                  'studentUid': user.uid,
                  'status': status,
                });

                return Align(
                  alignment: Alignment.topCenter,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 600),
                    child: ListView(
                      padding: const EdgeInsets.all(20),
                      children: [
                        Text(
                          'Event Attendance Pass',
                          textAlign: TextAlign.center,
                          style: theme.textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        const SizedBox(height: 8),

                        Text(
                          'Show this QR code to the event administrator.',
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),

                        const SizedBox(height: 24),

                        Card(
                          elevation: 2,
                          child: Padding(
                            padding: const EdgeInsets.all(20),
                            child: Column(
                              children: [
                                const Icon(
                                  Icons.confirmation_number_outlined,
                                  size: 35,
                                  color: Color(0xFF0B3D91),
                                ),

                                const SizedBox(height: 12),

                                Text(
                                  title,
                                  textAlign: TextAlign.center,
                                  style: theme.textTheme.titleLarge?.copyWith(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),

                                const SizedBox(height: 16),

                                ListTile(
                                  leading: const Icon(Icons.calendar_today),
                                  title: const Text('Date'),
                                  subtitle: Text(date),
                                  contentPadding: EdgeInsets.zero,
                                ),

                                ListTile(
                                  leading: const Icon(
                                    Icons.location_on_outlined,
                                  ),
                                  title: const Text('Location'),
                                  subtitle: Text(location),
                                  contentPadding: EdgeInsets.zero,
                                ),

                                const Divider(height: 30),

                                Container(
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: QrImageView(
                                    data: qrData,
                                    version: QrVersions.auto,
                                    size: 220,
                                    backgroundColor: Colors.white,
                                  ),
                                ),

                                const SizedBox(height: 14),

                                Text(
                                  'Registration ID',
                                  style: theme.textTheme.labelLarge,
                                ),

                                const SizedBox(height: 5),

                                SelectableText(
                                  '${eventId}_${user.uid}',
                                  textAlign: TextAlign.center,
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),

                                const SizedBox(height: 16),

                                Text(
                                  'Show this QR code at the event entrance.',
                                  textAlign: TextAlign.center,
                                  style: theme.textTheme.bodyMedium,
                                ),

                                const SizedBox(height: 14),

                                const Chip(
                                  avatar: Icon(
                                    Icons.verified,
                                    color: Colors.green,
                                  ),
                                  label: Text('Registration Confirmed'),
                                ),
                              ],
                            ),
                          ),
                        ),

                        const SizedBox(height: 20),

                        const Card(
                          child: ListTile(
                            leading: Icon(
                              Icons.info_outline,
                              color: Colors.blue,
                            ),
                            title: Text('Important'),
                            subtitle: Text(
                              'Each event registration has its own QR code. '
                              'Do not share your attendance pass.',
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}
