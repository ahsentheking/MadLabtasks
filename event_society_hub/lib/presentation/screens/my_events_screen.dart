
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../data/events_provider.dart';
import '../widgets/app_card.dart';

class MyEventsScreen extends ConsumerWidget {
  const MyEventsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final events = ref.watch(eventsProvider);

    final favoriteEvents = events
        .where((event) => event.isFavorite)
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Favourite Events'),
      ),

      body: favoriteEvents.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.favorite_border,
                    size: 70,
                    color: Colors.grey.shade400,
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'No Favourite Events Yet',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Tap the heart icon on an event to save it here.',
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            )

          : ListView(
              padding: const EdgeInsets.all(16),
              children: favoriteEvents.map((event) {
                return AppCard(
                  title: event.title,
                  subtitle: '${event.date} • ${event.society}',
                  icon: event.icon,
                  isFavorite: event.isFavorite,

                  onFavoriteTap: () {
                    ref
                        .read(eventsProvider.notifier)
                        .toggleFavourite(event.id);
                  },

                  onTap: () {
                    context.push('/event/${event.id}');
                  },
                );
              }).toList(),
            ),
    );
  }
}
