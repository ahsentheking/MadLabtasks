
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class ApprovedSocietiesScreen extends StatelessWidget {
  const ApprovedSocietiesScreen({super.key});

static final FirebaseFirestore _firestore =
    FirebaseFirestore.instance;

  Future<void> _deleteEvent(
    BuildContext context,
    String eventId,
    String eventTitle,
  ) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Delete Event?'),
          content: Text(
            'Are you sure you want to delete "$eventTitle"? '
            'This action cannot be undone.',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );

    if (confirm != true) return;

    try {
      await _firestore.collection('events').doc(eventId).delete();

      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Event deleted successfully.'),
        ),
      );
    } catch (e) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Unable to delete event: $e'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Event & Society Management'),
        centerTitle: true,
      ),

      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 700),
            child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              stream: _firestore
                  .collection('societies')
                  .where('status', isEqualTo: 'approved')
                  .snapshots(),
              builder: (context, societySnapshot) {
                if (societySnapshot.hasError) {
                  return const Center(
                    child: Text('Unable to load societies.'),
                  );
                }

                if (!societySnapshot.hasData) {
                  return const Center(
                    child: CircularProgressIndicator(),
                  );
                }

                final societies = societySnapshot.data!.docs;

                return StreamBuilder<
                    QuerySnapshot<Map<String, dynamic>>>(
                  stream: _firestore.collection('events').snapshots(),
                  builder: (context, eventSnapshot) {
                    if (eventSnapshot.hasError) {
                      return const Center(
                        child: Text('Unable to load events.'),
                      );
                    }

                    if (!eventSnapshot.hasData) {
                      return const Center(
                        child: CircularProgressIndicator(),
                      );
                    }

                    final allEvents = eventSnapshot.data!.docs;

                    final societyIds = societies
                        .map((society) => society.id)
                        .toSet();

                    final societyEvents = allEvents.where((event) {
                      return societyIds.contains(
                        event.data()['societyId'],
                      );
                    }).toList();

                    return ListView(
                      padding: const EdgeInsets.all(16),
                      children: [
                        // SUMMARY CARDS
                        Row(
                          children: [
                            Expanded(
                              child: _summaryCard(
                                context,
                                'Approved Societies',
                                societies.length.toString(),
                                Icons.groups,
                                Colors.blue,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: _summaryCard(
                                context,
                                'Total Events',
                                societyEvents.length.toString(),
                                Icons.event,
                                Colors.orange,
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 24),

                        Text(
                          'Manage University Societies',
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        const SizedBox(height: 8),

                        Text(
                          'Select a society to view and manage its events.',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),

                        const SizedBox(height: 16),

                        if (societies.isEmpty)
                          const Card(
                            child: Padding(
                              padding: EdgeInsets.all(24),
                              child: Center(
                                child: Text(
                                  'No approved societies available.',
                                ),
                              ),
                            ),
                          ),

                        ...societies.map((societyDocument) {
                          final society = societyDocument.data();
                          final societyId = societyDocument.id;

                          final societyName =
                              society['name'] ?? 'Unnamed Society';

                          final category =
                              society['category'] ?? 'General';

                          final description =
                              society['description'] ??
                                  'No description available.';

                          final adminId =
                              society['adminId'] as String?;

                          final events = allEvents.where((event) {
                            return event.data()['societyId'] ==
                                societyId;
                          }).toList();

                          return Card(
                            margin: const EdgeInsets.only(bottom: 14),
                            clipBehavior: Clip.antiAlias,
                            child: ExpansionTile(
                              leading: const CircleAvatar(
                                child: Icon(Icons.groups),
                              ),
                              title: Text(
                                societyName,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              subtitle: Text(
                                '$category • ${events.length} Events',
                              ),
                              childrenPadding:
                                  const EdgeInsets.fromLTRB(16, 0, 16, 16),
                              children: [
                                const Divider(),

                                Align(
                                  alignment: Alignment.centerLeft,
                                  child: Text(
                                    'Society Information',
                                    style: theme.textTheme.titleMedium
                                        ?.copyWith(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),

                                const SizedBox(height: 8),

                                _infoRow(
                                  Icons.category_outlined,
                                  'Category',
                                  category,
                                ),

                                _infoRow(
                                  Icons.description_outlined,
                                  'Description',
                                  description,
                                ),

                                if (adminId != null &&
                                    adminId.isNotEmpty)
                                  FutureBuilder<
                                      DocumentSnapshot<Map<String, dynamic>>>(
                                    future: _firestore
                                        .collection('users')
                                        .doc(adminId)
                                        .get(),
                                    builder: (context, adminSnapshot) {
                                      final adminName =
                                          adminSnapshot.data?.data()?[
                                                  'fullName'] ??
                                              'Loading...';

                                      return _infoRow(
                                        Icons.admin_panel_settings_outlined,
                                        'Society Admin',
                                        adminName,
                                      );
                                    },
                                  ),

                                const SizedBox(height: 16),

                                const Divider(),

                                Row(
                                  children: [
                                    const Icon(
                                      Icons.event,
                                      color: Colors.orange,
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        'Society Events (${events.length})',
                                        style: theme.textTheme.titleMedium
                                            ?.copyWith(
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),

                                const SizedBox(height: 12),

                                if (events.isEmpty)
                                  const Padding(
                                    padding: EdgeInsets.all(16),
                                    child: Text(
                                      'No events created by this society.',
                                    ),
                                  ),

                                ...events.map((eventDocument) {
                                  final event = eventDocument.data();

                                  final eventTitle =
                                      event['title'] ?? 'Untitled Event';

                                  return Container(
                                    margin: const EdgeInsets.only(
                                      bottom: 12,
                                    ),
                                    padding: const EdgeInsets.all(12),
                                    decoration: BoxDecoration(
                                      color: theme.colorScheme
                                          .surfaceContainerHighest
                                          .withValues(alpha: 0.4),
                                      borderRadius:
                                          BorderRadius.circular(12),
                                    ),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            Expanded(
                                              child: Text(
                                                eventTitle,
                                                style: theme
                                                    .textTheme.titleSmall
                                                    ?.copyWith(
                                                  fontWeight:
                                                      FontWeight.bold,
                                                ),
                                              ),
                                            ),
                                            IconButton(
                                              tooltip: 'Delete Event',
                                              onPressed: () {
                                                _deleteEvent(
                                                  context,
                                                  eventDocument.id,
                                                  eventTitle,
                                                );
                                              },
                                              icon: const Icon(
                                                Icons.delete_outline,
                                                color: Colors.red,
                                              ),
                                            ),
                                          ],
                                        ),

                                        _infoRow(
                                          Icons.calendar_today_outlined,
                                          'Date',
                                          event['date']?.toString() ??
                                              'Not specified',
                                        ),

                                        _infoRow(
                                          Icons.access_time,
                                          'Time',
                                          event['time']?.toString() ??
                                              'Not specified',
                                        ),

                                        _infoRow(
                                          Icons.location_on_outlined,
                                          'Location',
                                          event['location']?.toString() ??
                                              'Not specified',
                                        ),

                                        _infoRow(
                                          Icons.event_seat_outlined,
                                          'Available Seats',
                                          event['availableSeats']
                                                  ?.toString() ??
                                              'Not specified',
                                        ),

                                        const SizedBox(height: 6),

                                        const Row(
                                          children: [
                                            Icon(
                                              Icons.check_circle,
                                              color: Colors.green,
                                              size: 16,
                                            ),
                                            SizedBox(width: 6),
                                            Text(
                                              'Event Active',
                                              style: TextStyle(
                                                color: Colors.green,
                                                fontWeight: FontWeight.bold,
                                                fontSize: 12,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  );
                                }),
                              ],
                            ),
                          );
                        }),
                      ],
                    );
                  },
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _summaryCard(
    BuildContext context,
    String title,
    String value,
    IconData icon,
    Color color,
  ) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          children: [
            Icon(icon, color: color, size: 30),
            const SizedBox(height: 8),
            Text(
              value,
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 4),
            Text(
              title,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }

  Widget _infoRow(
    IconData icon,
    String title,
    String value,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: Colors.grey),
          const SizedBox(width: 8),
          Text(
            '$title: ',
            style: const TextStyle(
              fontWeight: FontWeight.w600,
            ),
          ),
          Expanded(
            child: Text(value),
          ),
        ],
      ),
    );
  }
}
