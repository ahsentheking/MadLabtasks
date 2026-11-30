
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../widgets/app_card.dart';
import '../widgets/section_title.dart';

class StudentProfileScreen extends StatelessWidget {
  const StudentProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Profile'),
        centerTitle: true,
      ),

      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [

          // Profile information
          const SizedBox(height: 15),

          const Center(
            child: CircleAvatar(
              radius: 50,
              backgroundColor: Color(0xFF0B3D91),
              child: Icon(
                Icons.person,
                size: 55,
                color: Colors.white,
              ),
            ),
          ),

          const SizedBox(height: 15),

          const Text(
            'Abdul Rehman',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 23,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 5),

          const Text(
            'Student',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.grey,
            ),
          ),

          const SizedBox(height: 20),

          // Student details
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: const [

                  _ProfileInfoRow(
                    icon: Icons.badge_outlined,
                    label: 'Roll Number',
                    value: '04072312041',
                  ),

                  Divider(height: 25),

                  _ProfileInfoRow(
                    icon: Icons.email_outlined,
                    label: 'Email',
                    value: 'student@university.edu',
                  ),

                  Divider(height: 25),

                  _ProfileInfoRow(
                    icon: Icons.school_outlined,
                    label: 'Department',
                    value: 'Computer Science',
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 20),

          // Account settings
          const SectionTitle(title: 'Account Settings'),

          AppCard(
            title: 'Edit Profile',
            subtitle: 'Update your personal information',
            icon: Icons.edit_outlined,
            onTap: () {
              context.push('/edit-profile');
            },
          ),

          AppCard(
            title: 'My Events',
            subtitle: 'View your registered events',
            icon: Icons.event_note,
            onTap: () {
              context.push('/my-events');
            },
          ),

          AppCard(
            title: 'Settings',
            subtitle: 'Manage application preferences',
            icon: Icons.settings_outlined,
            onTap: () {
              context.push('/settings');
            },
          ),

          AppCard(
            title: 'Help & Support',
            subtitle: 'Get help with the application',
            icon: Icons.help_outline,
            onTap: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Help and Support coming soon!'),
                ),
              );
            },
          ),

          const SizedBox(height: 20),

          // Logout button
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () {
                context.go('/login');
              },
              icon: const Icon(Icons.logout),
              label: const Text('Logout'),
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.red,
                padding: const EdgeInsets.symmetric(
                  vertical: 14,
                ),
              ),
            ),
          ),

          const SizedBox(height: 20),
        ],
      ),
    );
  }
}

// Reusable student information row
class _ProfileInfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _ProfileInfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(
          icon,
          color: const Color(0xFF0B3D91),
        ),

        const SizedBox(width: 12),

        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  color: Colors.grey,
                  fontSize: 12,
                ),
              ),

              const SizedBox(height: 3),

              Text(
                value,
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
