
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
    final events = ref.watch(eventsProvider);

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

      body: LayoutBuilder(
        builder: (context, constraints) {
          final screenWidth = constraints.maxWidth;

          final horizontalPadding =
              screenWidth < 600 ? 16.0 : 24.0;

          final contentWidth =
              screenWidth >= 1000 ? 1100.0 : screenWidth;

          final isDesktop = screenWidth >= 1000;

          return Center(
            child: SizedBox(
              width: contentWidth,
              child: ListView(
                padding: EdgeInsets.symmetric(
                  horizontal: horizontalPadding,
                  vertical: 16,
                ),
                children: [

                  const SizedBox(height: 12),

                  // Admin access buttons
                  Wrap(
                    spacing: 12,
                    runSpacing: 10,
                    children: [
                      ElevatedButton.icon(
                        onPressed: () {
                          context.push('/society-admin');
                        },
                        icon: const Icon(
                          Icons.admin_panel_settings,
                        ),
                        label: const Text(
                          'Open Society Admin Dashboard',
                        ),
                      ),
                      ElevatedButton.icon(
                        onPressed: () {
                          context.push('/super-admin');
                        },
                        icon: const Icon(
                          Icons.admin_panel_settings,
                        ),
                        label: const Text(
                          'Open Super Admin Dashboard',
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 24),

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
                        selected:
                            selectedCategory == category,
                        onSelected: (selected) {
                          setState(() {
                            selectedCategory = category;
                          });
                        },
                      );
                    }).toList(),
                  ),

                  const SizedBox(height: 24),

                  // Upcoming events
                  const SectionTitle(
                    title: 'Upcoming Events',
                  ),

                  const SizedBox(height: 12),

                  // Empty state
                  if (filteredEvents.isEmpty)
                    Padding(
                      padding: const EdgeInsets.all(32),
                      child: Center(
                        child: Column(
                          children: [
                            Icon(
                              Icons.event_busy,
                              size: 65,
                              color: Colors.grey.shade400,
                            ),
                            const SizedBox(height: 16),
                            const Text(
                              'No Events Found',
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 8),
                            const Text(
                              'There are no events matching your search or category.',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: Colors.grey,
                              ),
                            ),
                            const SizedBox(height: 16),
                            OutlinedButton(
                              onPressed: () {
                                setState(() {
                                  searchQuery = '';
                                  selectedCategory = 'All';
                                });
                              },
                              child: const Text('Clear Filters'),
                            ),
                          ],
                        ),
                      ),
                    )

                  // Desktop event cards
                  else if (isDesktop)
                    GridView.builder(
                      shrinkWrap: true,
                      physics:
                          const NeverScrollableScrollPhysics(),
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        crossAxisSpacing: 16,
                        mainAxisSpacing: 12,
                        mainAxisExtent: 120,
                      ),
                      itemCount: filteredEvents.length,
                      itemBuilder: (context, index) {
                        final event = filteredEvents[index];

                        return AppCard(
                          title: event.title,
                          subtitle:
                              '${event.date} • ${event.society}',
                          icon: event.icon,

                          isFavorite: event.isFavorite,
                          onFavoriteTap: () {
                            ref.read(eventsProvider.notifier)
                                .toggleFavourite(event.id);
                          },

                          onTap: () {
                            context.push('/event/${event.id}');
                          },
                        );
                      },
                    )

                  // Mobile and tablet event cards
                  else
                    ...filteredEvents.map((event) {
                      return AppCard(
                        title: event.title,
                        subtitle:
                            '${event.date} • ${event.society}',
                        icon: event.icon,

                        isFavorite: event.isFavorite,
                        onFavoriteTap: () {
                          ref.read(eventsProvider.notifier)
                              .toggleFavourite(event.id);
                        },

                        onTap: () {
                          context.push('/event/${event.id}');
                        },
                      );
                    }),
                ],
              ),
            ),
          );
        },
      ),

      // Bottom navigation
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
  }
}
