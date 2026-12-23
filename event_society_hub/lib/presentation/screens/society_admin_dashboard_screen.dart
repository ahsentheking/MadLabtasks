
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../providers/events_provider.dart';

// Load the logged-in Society Admin's society from Firestore.
final currentAdminSocietyProvider =
    FutureProvider<Map<String, dynamic>>((ref) async {
  final user = FirebaseAuth.instance.currentUser;

  if (user == null) {
    throw Exception('Please login first.');
  }

  final userDoc = await FirebaseFirestore.instance
      .collection('users')
      .doc(user.uid)
      .get();

  if (!userDoc.exists) {
    throw Exception('User profile not found.');
  }

  final userData = userDoc.data()!;

  if (userData['role'] != 'society_admin') {
    throw Exception('This account is not a Society Admin.');
  }

  final societyId = userData['societyId'] as String?;

  if (societyId == null || societyId.isEmpty) {
    throw Exception('No society is assigned to this account.');
  }

  final societyDoc = await FirebaseFirestore.instance
      .collection('societies')
      .doc(societyId)
      .get();

  if (!societyDoc.exists) {
    throw Exception('Society not found.');
  }

  return societyDoc.data()!;
});

class SocietyAdminDashboardScreen extends ConsumerWidget {
  const SocietyAdminDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final eventsAsync = ref.watch(firestoreSocietyEventsProvider);
    final societyAsync = ref.watch(currentAdminSocietyProvider);

    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Society Dashboard'),
        centerTitle: true,
        actions: [
          IconButton(
            tooltip: 'Refresh dashboard',
            onPressed: () {
              ref.invalidate(adminSocietyIdProvider);
              ref.invalidate(firestoreSocietyEventsProvider);
              ref.invalidate(currentAdminSocietyProvider);
            },
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),

      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: eventsAsync.when(
              loading: () => const Center(
                child: CircularProgressIndicator(),
              ),
              error: (error, stack) => _errorView(
                context,
                ref,
                error.toString(),
              ),
              data: (events) {
                return ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    Text(
                      'Welcome, Society Admin!',
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 8),

                    Text(
                      'Manage your society and events from here.',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),

                    const SizedBox(height: 24),

                    // Society Information
                    societyAsync.when(
                      loading: () => const Card(
                        child: ListTile(
                          leading: CircularProgressIndicator(),
                          title: Text('Loading society...'),
                        ),
                      ),
                      error: (error, stack) => Card(
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Row(
                                children: [
                                  Icon(
                                    Icons.error_outline,
                                    color: Colors.red,
                                  ),
                                  SizedBox(width: 8),
                                  Text(
                                    'Unable to load society',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Text(error.toString()),
                              TextButton(
                                onPressed: () {
                                  ref.invalidate(
                                    currentAdminSocietyProvider,
                                  );
                                },
                                child: const Text('Retry'),
                              ),
                            ],
                          ),
                        ),
                      ),
                      data: (society) => Card(
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              ListTile(
                                contentPadding: EdgeInsets.zero,
                                leading: CircleAvatar(
                                  backgroundColor: colors.primaryContainer,
                                  child: Icon(
                                    Icons.groups,
                                    color: colors.onPrimaryContainer,
                                  ),
                                ),
                                title: Text(
                                  society['name'] ?? 'My Society',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                subtitle: const Row(
                                  children: [
                                    Icon(
                                      Icons.verified,
                                      color: Colors.green,
                                      size: 16,
                                    ),
                                    SizedBox(width: 6),
                                    Text('Approved Society'),
                                  ],
                                ),
                              ),

                              if (society['category'] != null) ...[
                                const Divider(),
                                Text(
                                  'Category: ${society['category']}',
                                  style: theme.textTheme.bodyMedium,
                                ),
                              ],

                              if (society['description'] != null) ...[
                                const SizedBox(height: 8),
                                Text(
                                  society['description'],
                                  style: theme.textTheme.bodyMedium,
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                    ),

                    







                    const SizedBox(height: 12),

                    _statCard(
                      context,
                      Icons.event,
                      'My Society Total Events',
                      '${events.length}',
                      colors.primary,
                    ),

                    

                    const SizedBox(height: 8),

                    // Create Event
                    _actionButton(
                      context,
                      Icons.add,
                      'Create New Event',
                      () => context.push('/create-event'),
                      filled: true,
                    ),

                    const SizedBox(height: 24),


                    const SizedBox(height: 12),

                    if (events.isEmpty)
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            children: [
                              Icon(
                                Icons.event_busy,
                                size: 45,
                                color: colors.onSurfaceVariant,
                              ),
                              const SizedBox(height: 12),
                              Text(
                                'No events available',
                                style: theme.textTheme.titleMedium,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Create your first society event to get started.',
                                textAlign: TextAlign.center,
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: colors.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                    // Individual Event Cards
                    ...events.map((event) {
                      return Card(
                        key: ValueKey(event.id),
                        margin: const EdgeInsets.only(bottom: 12),
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  CircleAvatar(
                                    backgroundColor: colors.primaryContainer,
                                    child: Icon(
                                      event.icon,
                                      color: colors.onPrimaryContainer,
                                    ),
                                  ),

                                  const SizedBox(width: 12),

                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          event.title,
                                          style: theme.textTheme.titleMedium
                                              ?.copyWith(
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),

                                        const SizedBox(height: 4),

                                        Text(
                                          '${event.date} • ${event.category}',
                                          style: theme.textTheme.bodySmall,
                                        ),

                                        const SizedBox(height: 4),

                                        Text(
                                          '${event.availableSeats} seats available',
                                          style: theme.textTheme.bodySmall
                                              ?.copyWith(
                                            color: colors.onSurfaceVariant,
                                          ),
                                        ),

                                        const SizedBox(height: 4),

                                        Text(
                                          event.location,
                                          style: theme.textTheme.bodySmall,
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),

                              const SizedBox(height: 16),

                              // Edit, Delete and Attendance Buttons
                              Row(
                                children: [
                                  Expanded(
                                    child: OutlinedButton.icon(
                                      onPressed: () {
                                        context.push(
                                          '/create-event',
                                          extra: event,
                                        );
                                      },
                                      icon: const Icon(Icons.edit),
                                      label: const Text('Edit'),
                                      style: OutlinedButton.styleFrom(
                                        minimumSize:
                                            const Size(double.infinity, 48),
                                      ),
                                    ),
                                  ),

                                  const SizedBox(width: 8),

                                  Expanded(
                                    child: OutlinedButton.icon(
                                      onPressed: () {
                                        if (event.id == null) {
                                          ScaffoldMessenger.of(context)
                                              .showSnackBar(
                                            const SnackBar(
                                              content: Text(
                                                'Event ID is missing.',
                                              ),
                                            ),
                                          );
                                          return;
                                        }

                                        _confirmDelete(
                                          context,
                                          ref,
                                          event.id!,
                                          event.title,
                                        );
                                      },
                                      icon: const Icon(
                                        Icons.delete_outline,
                                      ),
                                      label: const Text('Delete'),
                                      style: OutlinedButton.styleFrom(
                                        foregroundColor: colors.error,
                                        minimumSize:
                                            const Size(double.infinity, 48),
                                      ),
                                    ),
                                  ),

                                  const SizedBox(width: 8),

                                  Expanded(
                                    child: OutlinedButton.icon(
                                      onPressed: () {
                                        if (event.id == null) {
                                          ScaffoldMessenger.of(context)
                                              .showSnackBar(
                                            const SnackBar(
                                              content: Text(
                                                'Event ID is missing.',
                                              ),
                                            ),
                                          );
                                          return;
                                        }

                                        context.push(
                                          '/attendance-management',
                                          extra: event.id,
                                        );
                                      },
                                      icon: const Icon(
                                        Icons.fact_check_outlined,
                                      ),
                                      label: const Text('Attendance'),
                                      style: OutlinedButton.styleFrom(
                                        foregroundColor: colors.primary,
                                        minimumSize:
                                            const Size(double.infinity, 48),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    }),

                    const SizedBox(height: 16),
                  ],
                );
              },
            ),
          ),
        ),
      ),

      // Bottom Navigation Bar
      bottomNavigationBar: NavigationBar(
        selectedIndex: 0,
        onDestinationSelected: (index) {
          if (index == 1) {
            context.push('/qr-scanner');
          } else if (index == 2) {
            context.push('/attendance-management');
          } else if (index == 3) {
            context.push('/profile');
          }
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.qr_code_scanner),
            selectedIcon: Icon(Icons.qr_code_scanner),
            label: 'Scan QR',
          ),
          NavigationDestination(
            icon: Icon(Icons.fact_check_outlined),
            selectedIcon: Icon(Icons.fact_check),
            label: 'Attendance',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),
    );
  }

  // Error View
  Widget _errorView(
    BuildContext context,
    WidgetRef ref,
    String error,
  ) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.error_outline,
              size: 40,
              color: Colors.red,
            ),
            const SizedBox(height: 12),
            const Text(
              'Unable to load your society events.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              error,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: () {
                ref.invalidate(adminSocietyIdProvider);
                ref.invalidate(firestoreSocietyEventsProvider);
                ref.invalidate(currentAdminSocietyProvider);
              },
              child: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }

  // Overview Stat Card
  Widget _statCard(
    BuildContext context,
    IconData icon,
    String title,
    String value,
    Color color,
  ) {
    return Card(
      child: ListTile(
        leading: Icon(
          icon,
          color: color,
          size: 28,
        ),
        title: Text(title),
        trailing: Text(
          value,
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
      ),
    );
  }

  // Quick Action Button
  Widget _actionButton(
    BuildContext context,
    IconData icon,
    String label,
    VoidCallback onPressed, {
    bool filled = false,
  }) {
    if (filled) {
      return SizedBox(
        width: double.infinity,
        child: ElevatedButton.icon(
          onPressed: onPressed,
          icon: Icon(icon),
          label: Text(label),
          style: ElevatedButton.styleFrom(
            minimumSize: const Size(double.infinity, 48),
          ),
        ),
      );
    }

    return SizedBox(
      width: double.infinity,
      child: OutlinedButton.icon(
        onPressed: onPressed,
        icon: Icon(icon),
        label: Text(label),
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(double.infinity, 48),
        ),
      ),
    );
  }

  // Delete Event Confirmation
  Future<void> _confirmDelete(
    BuildContext context,
    WidgetRef ref,
    String eventId,
    String title,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Delete Event?'),
          content: Text(
            'Are you sure you want to delete "$title"?',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Theme.of(context).colorScheme.error,
                foregroundColor: Theme.of(context).colorScheme.onError,
              ),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !context.mounted) return;

    try {
      await ref.read(eventsRepositoryProvider).delete(eventId);

      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Event deleted successfully.'),
        ),
      );
    } catch (error) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Could not delete event: $error'),
        ),
      );
    }
  }
}
