
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../providers/events_provider.dart';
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

  final List<String> categories = [
    'All',
    'Technology',
    'Sports',
    'Education',
    'Entertainment',
  ];

  @override
  Widget build(BuildContext context) {
    final eventsAsync = ref.watch(firestoreEventsProvider);
    final theme = Theme.of(context);

    return eventsAsync.when(
      loading: () => Scaffold(
        appBar: AppBar(
          title: const Text('Event & Society Hub'),
          centerTitle: true,
        ),
        body: const Center(
          child: CircularProgressIndicator(),
        ),
      ),

      error: (error, stackTrace) => Scaffold(
        appBar: AppBar(
          title: const Text('Event & Society Hub'),
          centerTitle: true,
        ),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.error_outline,
                  size: 50,
                  color: Colors.red,
                ),
                const SizedBox(height: 16),
                Text(
                  'Could not load events',
                  style: theme.textTheme.titleLarge,
                ),
                const SizedBox(height: 8),
                Text(
                  error.toString(),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 20),
                ElevatedButton.icon(
                  onPressed: () {
                    ref.invalidate(firestoreEventsProvider);
                  },
                  icon: const Icon(Icons.refresh),
                  label: const Text('Retry'),
                ),
              ],
            ),
          ),
        ),
      ),

      data: (events) {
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
            title: const Text('Event & Society Hub'),
            centerTitle: true,
            actions: [
              IconButton(
                tooltip: 'Refresh Events',
                onPressed: () {
                  ref.invalidate(firestoreEventsProvider);
                },
                icon: const Icon(Icons.refresh),
              ),
              IconButton(
                tooltip: 'Notifications',
                onPressed: () {
                  context.push('/notifications');
                },
                icon: const Icon(Icons.notifications_outlined),
              ),
            ],
          ),

          body: SafeArea(
            child: Align(
              alignment: Alignment.topCenter,
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: 600,
                ),
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    const SizedBox(height: 8),

                    // Welcome Section
                    Text(
                      'Hello, Student!',
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 8),

                    Text(
                      'Discover events happening at your university.',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),

                    const SizedBox(height: 24),

                    // Search Events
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

                    const SizedBox(height: 24),

                    // Categories
                    const SectionTitle(
                      title: 'Categories',
                    ),

                    const SizedBox(height: 8),

                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: categories.map((category) {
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

                    const SizedBox(height: 24),

                    // Upcoming Events
                    SectionTitle(
                      title: 'Upcoming Events',
                      trailing: '${filteredEvents.length} Events',
                    ),

                    const SizedBox(height: 8),

                    if (filteredEvents.isEmpty)
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            children: [
                              Icon(
                                Icons.event_busy,
                                size: 45,
                                color: theme.colorScheme
                                    .onSurfaceVariant,
                              ),
                              const SizedBox(height: 12),
                              Text(
                                events.isEmpty
                                    ? 'No events available yet'
                                    : 'No events found',
                                style: theme.textTheme.titleMedium,
                              ),
                              const SizedBox(height: 8),
                              Text(
                                events.isEmpty
                                    ? 'New events will appear here when societies add them.'
                                    : 'Try another search or select a different category.',
                                textAlign: TextAlign.center,
                                style: theme.textTheme.bodyMedium,
                              ),
                            ],
                          ),
                        ),
                      )
                    else
                      ...filteredEvents.map((event) {
                        final index = events.indexOf(event);

                        return AppCard(
                          title: event.title,
                          subtitle: '${event.date} • ${event.society}',
                          icon: event.icon,
                          onTap: () {
  context.push(
    '/event',
    extra: event,
  );
},
                        );
                      }),

                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
          ),

          bottomNavigationBar: NavigationBar(
            selectedIndex: 0,
            onDestinationSelected: (index) {
              if (index == 1) {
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
      },
    );
  }
}
