
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/events_provider.dart';
import '../../data/event.dart';
import '../widgets/primary_button.dart';

class EventDetailsScreen extends ConsumerWidget {
  final int eventId;

  const EventDetailsScreen({
    super.key,
    required this.eventId,
  });

  // Delete confirmation
  Future<void> _confirmDelete(
    BuildContext context,
    WidgetRef ref,
    Event event,
  ) async {

    final confirmed = await showDialog<bool>(
      context: context,

      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Delete this event?'),

          content: Text(
            'Are you sure you want to delete ${event.title}?',
          ),

          actions: [

            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('Cancel'),
            ),

            FilledButton(
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              child: const Text('Delete'),
            ),

          ],
        );
      },
    );

    // Remove event only if user confirms
    if (confirmed == true && context.mounted) {

      // First leave the detail screen
      Navigator.of(context).pop();

      // Then remove event from shared list
      ref.read(eventsProvider.notifier).removeEvent(event.id);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Event deleted successfully'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {

    // Read updated shared event list
    final events = ref.watch(eventsProvider);

    // Find event using its unique ID
    final matchingEvents = events.where(
      (event) => event.id == eventId,
    );

    // Handle event not found
    if (matchingEvents.isEmpty) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Event Details'),
        ),
        body: const Center(
          child: Text('Event not found'),
        ),
      );
    }

    final event = matchingEvents.first;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Event Details'),

        actions: [

          // Delete button
          IconButton(
            onPressed: () {
              _confirmDelete(context, ref, event);
            },
            icon: const Icon(Icons.delete_outline),
            tooltip: 'Delete Event',
          ),

        ],
      ),

      body: ListView(
        padding: const EdgeInsets.all(16),

        children: [

          // Event poster
          Container(
            height: 190,
            decoration: BoxDecoration(
              color: Colors.blue.shade100,
              borderRadius: BorderRadius.circular(16),
            ),

            child: Icon(
              event.icon,
              size: 75,
              color: Colors.blue.shade800,
            ),
          ),

          const SizedBox(height: 20),

          // Category
          Align(
            alignment: Alignment.centerLeft,
            child: Chip(
              label: Text(event.category),
              backgroundColor: Colors.blue.shade50,
            ),
          ),

          // Event title
          Text(
            event.title,
            style: const TextStyle(
              fontSize: 25,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 10),

          // Event information
          _infoRow(
            Icons.calendar_month,
            event.date,
          ),

          _infoRow(
            Icons.access_time,
            event.time,
          ),

          _infoRow(
            Icons.location_on,
            event.location,
          ),

          _infoRow(
            Icons.groups,
            event.society,
          ),

          _infoRow(
            Icons.event_seat,
            '${event.availableSeats} seats available',
          ),

          const SizedBox(height: 20),

          // Description
          const Text(
            'About This Event',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 10),

          Text(
            event.description,
            style: const TextStyle(
              fontSize: 15,
              height: 1.6,
            ),
          ),

          const SizedBox(height: 30),

          // Register button
          PrimaryButton(
            label: 'Register for Event',

            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text(
                    'Registration feature coming soon!',
                  ),
                ),
              );
            },
          ),

          const SizedBox(height: 16),

          // Delete button
          OutlinedButton.icon(
            onPressed: () {
              _confirmDelete(context, ref, event);
            },
            icon: const Icon(Icons.delete),
            label: const Text('Delete Event'),
            style: OutlinedButton.styleFrom(
              foregroundColor: Colors.red,
            ),
          ),

        ],
      ),
    );
  }

  // Reusable information row
  Widget _infoRow(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),

      child: Row(
        children: [

          Icon(
            icon,
            color: Colors.blue,
            size: 22,
          ),

          const SizedBox(width: 12),

          Expanded(
            child: Text(
              text,
              style: const TextStyle(fontSize: 14),
            ),
          ),

        ],
      ),
    );
  }
}
