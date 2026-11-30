
import 'package:flutter/material.dart';

class SocietiesScreen extends StatelessWidget {
  const SocietiesScreen({super.key});

  final List<Map<String, dynamic>> societies = const [
    {
      'name': 'Computer Science Society',
      'category': 'Technology',
      'description': 'Explore programming, coding competitions and technology.',
      'icon': Icons.computer,
      'color': Colors.blue,
    },
    {
      'name': 'Sports Society',
      'category': 'Sports',
      'description': 'Participate in sports competitions and activities.',
      'icon': Icons.sports_cricket,
      'color': Colors.green,
    },
    {
      'name': 'Arts and Photography Society',
      'category': 'Arts',
      'description': 'Discover creativity through art and photography.',
      'icon': Icons.camera_alt,
      'color': Colors.purple,
    },
    {
      'name': 'Literary Society',
      'category': 'Literature',
      'description': 'Join writing competitions, debates and poetry events.',
      'icon': Icons.menu_book,
      'color': Colors.orange,
    },
    {
      'name': 'Media Society',
      'category': 'Media',
      'description': 'Learn video editing, filmmaking and media production.',
      'icon': Icons.movie,
      'color': Colors.red,
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('University Societies'),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'Explore Societies',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 8),

          const Text(
            'Discover your interests and connect with students.',
            style: TextStyle(color: Colors.grey),
          ),

          const SizedBox(height: 20),

          ...societies.map((society) {
            return Card(
              margin: const EdgeInsets.only(bottom: 14),
              elevation: 2,
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        CircleAvatar(
                          radius: 27,
                          backgroundColor:
                             (society['color'] as Color).withValues(alpha: 0.12),
                          child: Icon(
                            society['icon'] as IconData,
                            color: society['color'] as Color,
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
                                society['name'] as String,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                society['category'] as String,
                                style: const TextStyle(
                                  color: Colors.grey,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 12),

                    Text(society['description'] as String),

                    const SizedBox(height: 12),

                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton(
                        onPressed: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                'Join request for ${society['name']} submitted!',
                              ),
                            ),
                          );
                        },
                        child: const Text('Join Society'),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}
