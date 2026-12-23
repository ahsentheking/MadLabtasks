
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../data/sample_data.dart';

class SocietiesScreen extends StatefulWidget {
  const SocietiesScreen({super.key});

  @override
  State<SocietiesScreen> createState() => _SocietiesScreenState();
}

class _SocietiesScreenState extends State<SocietiesScreen> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  final TextEditingController _searchController =
      TextEditingController();

  String searchQuery = '';
  String? expandedSocietyId;

  IconData getSocietyIcon(String category) {
    switch (category.toLowerCase()) {
      case 'technology':
        return Icons.computer;
      case 'sports':
        return Icons.sports_cricket;
      case 'arts':
        return Icons.camera_alt;
      case 'literature':
        return Icons.menu_book;
      case 'media':
        return Icons.movie;
      case 'science':
        return Icons.science;
      case 'social':
        return Icons.groups;
      default:
        return Icons.groups;
    }
  }

  Color getSocietyColor(String category) {
    switch (category.toLowerCase()) {
      case 'technology':
        return Colors.blue;
      case 'sports':
        return Colors.green;
      case 'arts':
        return Colors.purple;
      case 'literature':
        return Colors.orange;
      case 'media':
        return Colors.red;
      case 'science':
        return Colors.teal;
      default:
        return Colors.deepPurple;
    }
  }

  IconData getEventIcon(String category) {
    switch (category.toLowerCase()) {
      case 'technology':
        return Icons.computer;
      case 'sports':
        return Icons.sports;
      case 'education':
        return Icons.school;
      case 'entertainment':
        return Icons.music_note;
      case 'arts':
        return Icons.palette;
      default:
        return Icons.event;
    }
  }

  EventSample eventFromDocument(
    String eventId,
    Map<String, dynamic> data,
  ) {
    final category = data['category']?.toString() ?? '';

    return EventSample(
      id: eventId,
      societyId: data['societyId']?.toString(),
      title: data['title']?.toString() ?? '',
      date: data['date']?.toString() ?? '',
      time: data['time']?.toString() ?? '',
      society: data['society']?.toString() ?? '',
      category: category,
      location: data['location']?.toString() ?? '',
      description: data['description']?.toString() ?? '',
      availableSeats:
          (data['availableSeats'] as num?)?.toInt() ?? 0,
      icon: getEventIcon(category),
    );
  }

  void openEvent(EventSample event) {
    context.push(
      '/event',
      extra: event,
    );
  }

  Widget buildSearchBar() {
    return TextField(
      controller: _searchController,
      onChanged: (value) {
        setState(() {
          searchQuery = value.trim().toLowerCase();
        });
      },
      decoration: InputDecoration(
        hintText: 'Search societies...',
        prefixIcon: const Icon(Icons.search),
        suffixIcon: searchQuery.isNotEmpty
            ? IconButton(
                icon: const Icon(Icons.clear),
                onPressed: () {
                  _searchController.clear();
                  setState(() {
                    searchQuery = '';
                  });
                },
              )
            : null,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
        ),
        filled: true,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
      ),
    );
  }

  Widget buildSocietyEvents(String societyId) {
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: _firestore
          .collection('events')
          .where('societyId', isEqualTo: societyId)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Padding(
            padding: const EdgeInsets.all(12),
            child: Text(
              'Unable to load events: ${snapshot.error}',
              style: const TextStyle(color: Colors.red),
            ),
          );
        }

        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Padding(
            padding: EdgeInsets.all(20),
            child: Center(
              child: CircularProgressIndicator(),
            ),
          );
        }

        final eventDocs = snapshot.data?.docs ?? [];

        eventDocs.sort((a, b) {
          final titleA =
              a.data()['title']?.toString().toLowerCase() ?? '';
          final titleB =
              b.data()['title']?.toString().toLowerCase() ?? '';

          return titleA.compareTo(titleB);
        });

        if (eventDocs.isEmpty) {
          return const Padding(
            padding: EdgeInsets.symmetric(vertical: 20),
            child: Center(
              child: Column(
                children: [
                  Icon(
                    Icons.event_busy,
                    size: 40,
                    color: Colors.grey,
                  ),
                  SizedBox(height: 8),
                  Text(
                    'No events available for this society.',
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          );
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Padding(
              padding: EdgeInsets.only(
                top: 16,
                bottom: 10,
              ),
              child: Text(
                'Society Events',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),

            ...eventDocs.map((eventDoc) {
              final data = eventDoc.data();

              final event = eventFromDocument(
                eventDoc.id,
                data,
              );

              return Card(
                margin: const EdgeInsets.only(bottom: 10),
                elevation: 1,
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor:
                        Colors.deepPurple.withValues(alpha: 0.10),
                    child: Icon(
                      getEventIcon(event.category),
                      color: Colors.deepPurple,
                    ),
                  ),
                  title: Text(
                    event.title,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  subtitle: Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Date: ${event.date}'),
                        Text('Time: ${event.time}'),
                        Text('Location: ${event.location}'),
                        Text(
                          '${event.availableSeats} seats available',
                        ),
                      ],
                    ),
                  ),
                  trailing: const Icon(
                    Icons.arrow_forward_ios,
                    size: 16,
                  ),
                  isThreeLine: true,
                  onTap: () {
                    openEvent(event);
                  },
                ),
              );
            }),
          ],
        );
      },
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('University Societies'),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: StreamBuilder<
                QuerySnapshot<Map<String, dynamic>>>(
              stream: _firestore
                  .collection('societies')
                  .where('status', isEqualTo: 'approved')
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text(
                        'Unable to load societies.\n${snapshot.error}',
                        textAlign: TextAlign.center,
                      ),
                    ),
                  );
                }

                if (snapshot.connectionState ==
                    ConnectionState.waiting) {
                  return const Center(
                    child: CircularProgressIndicator(),
                  );
                }

                final allSocieties = snapshot.data?.docs ?? [];

                final societies = allSocieties.where((doc) {
                  final society = doc.data();

                  final name =
                      society['name']?.toString().toLowerCase() ?? '';

                  final category =
                      society['category']?.toString().toLowerCase() ?? '';

                  final description =
                      society['description']?.toString().toLowerCase() ??
                          '';

                  return name.contains(searchQuery) ||
                      category.contains(searchQuery) ||
                      description.contains(searchQuery);
                }).toList();

                societies.sort((a, b) {
                  final nameA =
                      a.data()['name']?.toString().toLowerCase() ?? '';
                  final nameB =
                      b.data()['name']?.toString().toLowerCase() ?? '';

                  return nameA.compareTo(nameB);
                });

                return ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    Text(
                      'Explore Societies',
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 14),

                    ElevatedButton.icon(
                      onPressed: () {
                        context.push('/request-society');
                      },
                      icon: const Icon(Icons.add_business),
                      label: const Text('Request New Society'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.deepPurple,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 14,
                        ),
                      ),
                    ),

                    const SizedBox(height: 18),

                    // Search societies
                    buildSearchBar(),

                    const SizedBox(height: 14),

                    Text(
                      'Discover your interests and connect with students.',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),

                    const SizedBox(height: 20),

                    if (societies.isEmpty)
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          vertical: 60,
                        ),
                        child: Column(
                          children: [
                            Icon(
                              Icons.search_off,
                              size: 65,
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                            const SizedBox(height: 15),
                            Text(
                              searchQuery.isNotEmpty
                                  ? 'No matching societies found'
                                  : 'No approved societies yet',
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              searchQuery.isNotEmpty
                                  ? 'Try searching with another name or category.'
                                  : 'Approved societies will appear here.',
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      ),

                    ...societies.map((societyDoc) {
                      final society = societyDoc.data();

                      final societyId = societyDoc.id;

                      final name =
                          society['name']?.toString() ?? 'Unnamed Society';

                      final category =
                          society['category']?.toString() ?? 'General';

                      final description =
                          society['description']?.toString() ??
                              'No description available.';

                      final color = getSocietyColor(category);

                      final isExpanded =
                          expandedSocietyId == societyId;

                      return Card(
                        margin: const EdgeInsets.only(bottom: 14),
                        elevation: 2,
                        clipBehavior: Clip.antiAlias,
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment:
                                CrossAxisAlignment.start,
                            children: [
                              InkWell(
                                onTap: () {
                                  context.push(
                                    '/society-details/${Uri.encodeComponent(name)}',
                                  );
                                },
                                child: Row(
                                  children: [
                                    CircleAvatar(
                                      radius: 27,
                                      backgroundColor:
                                          color.withValues(alpha: 0.12),
                                      child: Icon(
                                        getSocietyIcon(category),
                                        color: color,
                                        size: 28,
                                      ),
                                    ),

                                    const SizedBox(width: 12),

                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            name,
                                            style: theme
                                                .textTheme.titleMedium
                                                ?.copyWith(
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            category,
                                            style: theme
                                                .textTheme.bodySmall
                                                ?.copyWith(
                                              color: theme.colorScheme
                                                  .onSurfaceVariant,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),

                                    const Icon(
                                      Icons.arrow_forward_ios,
                                      size: 16,
                                    ),
                                  ],
                                ),
                              ),

                              const SizedBox(height: 14),

                              Text(
                                description,
                                style: theme.textTheme.bodyMedium,
                              ),

                              const SizedBox(height: 14),

                              // View Events button
                              SizedBox(
                                width: double.infinity,
                                child: ElevatedButton.icon(
                                  onPressed: () {
                                    setState(() {
                                      expandedSocietyId = isExpanded
                                          ? null
                                          : societyId;
                                    });
                                  },
                                  icon: Icon(
                                    isExpanded
                                        ? Icons.keyboard_arrow_up
                                        : Icons.event,
                                  ),
                                  label: Text(
                                    isExpanded
                                        ? 'Hide Events'
                                        : 'View Events',
                                  ),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.deepPurple,
                                    foregroundColor: Colors.white,
                                  ),
                                ),
                              ),

                              // Display events for this society
                              if (isExpanded)
                                buildSocietyEvents(societyId),
                            ],
                          ),
                        ),
                      );
                    }),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
