
import 'package:flutter/material.dart';

class SocietyDetailsScreen extends StatelessWidget {
  final String societyName;

  const SocietyDetailsScreen({
    super.key,
    required this.societyName,
  });

  @override
  Widget build(BuildContext context) {
    final societies = {
      'Computer Science Society': {
        'category': 'Technology',
        'description':
            'A community for students interested in programming, '
            'software development, artificial intelligence and '
            'technology competitions.',
        'members': '250+',
        'president': 'Ahmed Khan',
        'email': 'css@university.edu',
        'icon': Icons.computer,
        'events': [
          'Coding Competition',
          'Flutter Development Workshop',
          'Tech Seminar',
        ],
      },
      'Sports Society': {
        'category': 'Sports',
        'description':
            'Promoting sports activities, teamwork, fitness and '
            'healthy competition among university students.',
        'members': '180+',
        'president': 'Ali Ahmed',
        'email': 'sports@university.edu',
        'icon': Icons.sports_cricket,
        'events': [
          'Annual Sports Gala',
          'Cricket Tournament',
          'Football Championship',
        ],
      },
      'Literary Society': {
        'category': 'Literature',
        'description':
            'Encouraging reading, creative writing, poetry, '
            'debates and literary activities.',
        'members': '120+',
        'president': 'Sara Khan',
        'email': 'literary@university.edu',
        'icon': Icons.menu_book,
        'events': [
          'Poetry Competition',
          'Debate Competition',
          'Book Reading Session',
        ],
      },
    };

    final society = societies[societyName] ??
        societies['Computer Science Society']!;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Society Details'),
        centerTitle: true,
      ),

      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [

          // Society Header
          Center(
            child: CircleAvatar(
              radius: 45,
              backgroundColor: Colors.blue.shade50,
              child: Icon(
                society['icon'] as IconData,
                size: 45,
                color: Colors.blue,
              ),
            ),
          ),

          const SizedBox(height: 16),

          Center(
            child: Text(
              societyName,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),

          const SizedBox(height: 8),

          Center(
            child: Chip(
              label: Text(society['category'] as String),
            ),
          ),

          const SizedBox(height: 20),

          // Description
          const Text(
            'About Society',
            style: TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 8),

          Text(
            society['description'] as String,
            style: const TextStyle(fontSize: 15),
          ),

          const SizedBox(height: 20),

          // Members
          Card(
            child: ListTile(
              leading: const Icon(
                Icons.groups,
                color: Colors.blue,
              ),
              title: const Text('Total Members'),
              trailing: Text(
                society['members'] as String,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),

          // President
          Card(
            child: ListTile(
              leading: const Icon(
                Icons.person,
                color: Colors.blue,
              ),
              title: const Text('Society President'),
              subtitle: Text(society['president'] as String),
            ),
          ),

          // Contact
          Card(
            child: ListTile(
              leading: const Icon(
                Icons.email_outlined,
                color: Colors.blue,
              ),
              title: const Text('Contact Email'),
              subtitle: Text(society['email'] as String),
            ),
          ),

          const SizedBox(height: 20),

          const Text(
            'Upcoming Events',
            style: TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 10),

          ...(society['events'] as List<String>).map(
            (event) => Card(
              child: ListTile(
                leading: const Icon(
                  Icons.event,
                  color: Colors.blue,
                ),
                title: Text(event),
                trailing: const Icon(
                  Icons.arrow_forward_ios,
                  size: 16,
                ),
              ),
            ),
          ),

          const SizedBox(height: 24),

          // Join Society
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text(
                      'Membership request submitted!',
                    ),
                  ),
                );
              },
              icon: const Icon(Icons.group_add),
              label: const Text('Join Society'),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.all(15),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
