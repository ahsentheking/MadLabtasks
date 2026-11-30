
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../data/events_provider.dart';
import '../widgets/app_card.dart';
import '../widgets/section_title.dart';

class StudentHomeScreen extends ConsumerStatefulWidget {
  const StudentHomeScreen({super.key});

  @override
  ConsumerState<StudentHomeScreen> createState() =>
      _StudentHomeScreenState();
}

class _StudentHomeScreenState
    extends ConsumerState<StudentHomeScreen> {

  String searchQuery = '';
  String selectedCategory = 'All';

  @override
  Widget build(BuildContext context) {

    // Read shared events list
    final events = ref.watch(eventsProvider);

    // Search and category filtering
    final filteredEvents = events.where((event) {
      final matchesSearch =
          event.title.toLowerCase().contains(
                searchQuery.toLowerCase(),
              ) ||
          event.society.toLowerCase().contains(
                searchQuery.toLowerCase(),
              );

      final matchesCategory =
          selectedCategory == 'All' ||
          event.category == selectedCategory;

      return matchesSearch && matchesCategory;
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Event & Society Hub',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('No new notifications'),
                ),
              );
            },
            icon: const Icon(Icons.notifications_outlined),
          ),
        ],
      ),

      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [

          const SizedBox(height: 12),

          // Temporary Society Admin access
          ElevatedButton.icon(
            onPressed: () {
              context.push('/society-admin');
            },
            icon: const Icon(Icons.admin_panel_settings),
            label: const Text('Open Society Admin Dashboard'),
          ),

          const SizedBox(height: 10),

          // Temporary Super Admin access
          ElevatedButton.icon(
            onPressed: () {
              context.push('/super-admin');
            },
            icon: const Icon(Icons.admin_panel_settings),
            label: const Text('Open Super Admin Dashboard'),
          ),

          const SizedBox(height: 20),

          // Welcome section
          const Text(
            'Hello, Student!',
            style: TextStyle(
              fontSize: 25,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 5),

          const Text(
            'Discover events happening at your university.',
            style: TextStyle(color: Colors.grey),
          ),

          const SizedBox(height: 20),

          // Search field
          TextField(
            onChanged: (value) {
              setState(() {
                searchQuery = value;
              });
            },
            decoration: InputDecoration(
              hintText: 'Search events...',
              prefixIcon: const Icon(Icons.search),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),

          const SizedBox(height: 20),

          // Categories
          const SectionTitle(title: 'Categories'),

          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              'All',
              'Technology',
              'Sports',
              'Education',
              'Entertainment',
              'Arts',
            ].map((category) {

              return ChoiceChip(
                label: Text(category),
                selected: selectedCategory == category,
                onSelected: (selected) {
                  setState(() {
                    selectedCategory = category;
                  });
                },
              );

            }).toList(),
          ),

          const SizedBox(height: 20),

          // Upcoming events
          const SectionTitle(
            title: 'Upcoming Events',
          ),

          // Empty state
          if (filteredEvents.isEmpty)
            const Padding(
              padding: EdgeInsets.all(24),
              child: Center(
                child: Text(
                  'No events found. Try another search.',
                  textAlign: TextAlign.center,
                ),
              ),
            )

          // Event cards
          else
            ...filteredEvents.map((event) {

              return AppCard(
                title: event.title,
                subtitle:
                    '${event.date} • ${event.society}',
                icon: event.icon,

                onTap: () {
                  context.push('/event/${event.id}');
                },
              );

            }).toList(),

        ],
      ),

      // Bottom navigation
      bottomNavigationBar: NavigationBar(
        selectedIndex: 0,

        onDestinationSelected: (index) {

          if (index == 0) {
            // Already on Home
          } else if (index == 1) {
            context.push('/my-events');
          } else if (index == 2) {
            context.push('/societies');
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
            icon: Icon(Icons.event_note),
            label: 'My Events',
          ),

          NavigationDestination(
            icon: Icon(Icons.groups_outlined),
            label: 'Societies',
          ),

          NavigationDestination(
            icon: Icon(Icons.person_outline),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}
