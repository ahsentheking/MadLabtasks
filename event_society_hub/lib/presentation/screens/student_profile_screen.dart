
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../widgets/app_card.dart';
import '../widgets/section_title.dart';

class StudentProfileScreen extends StatelessWidget {
  const StudentProfileScreen({super.key});

  Future<void> logout(BuildContext context) async {
    try {
      await FirebaseAuth.instance.signOut();

      if (context.mounted) {
        context.go('/login');
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Logout failed: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final currentUser = FirebaseAuth.instance.currentUser;

    if (currentUser == null) {
      return const Scaffold(
        body: Center(child: Text('Please log in to view your profile.')),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Profile'),
        centerTitle: true,
      ),
      body: SafeArea(
        child: StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
          stream: FirebaseFirestore.instance
              .collection('users')
              .doc(currentUser.uid)
              .snapshots(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(
                child: CircularProgressIndicator(),
              );
            }

            if (snapshot.hasError) {
              return Center(
                child: Text('Error loading profile: ${snapshot.error}'),
              );
            }

            if (!snapshot.hasData || !snapshot.data!.exists) {
              return const Center(
                child: Text('User profile not found.'),
              );
            }

            final userData = snapshot.data!.data()!;

            final studentName =
                userData['fullName']?.toString() ?? 'Student';

            final studentEmail =
                userData['email']?.toString() ?? currentUser.email ?? '';

            final rollNumber =
                userData['rollNumber']?.toString() ?? 'Not provided';

            final department =
                userData['department']?.toString() ?? 'Not provided';

            final role =
                userData['role']?.toString() ?? 'user';

            final photoUrl = userData['photoUrl']?.toString();

            return Align(
              alignment: Alignment.topCenter,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 600),
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    const SizedBox(height: 16),

                    // Profile Photo
                    Center(
                      child: CircleAvatar(
                        radius: 55,
                        backgroundColor: const Color(0xFF0B3D91),
                        backgroundImage:
                            photoUrl != null && photoUrl.isNotEmpty
                                ? NetworkImage(photoUrl)
                                : null,
                        child: photoUrl == null || photoUrl.isEmpty
                            ? const Icon(
                                Icons.person,
                                size: 58,
                                color: Colors.white,
                              )
                            : null,
                      ),
                    ),

                    const SizedBox(height: 16),

                    Text(
                      studentName,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 6),

                    Text(
                      role == 'user' ? 'Student' : role.replaceAll('_', ' '),
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),

                    const SizedBox(height: 24),

                    Text(
                      'Personal Information',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 12),

                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          children: [
                            _ProfileInfoRow(
                              icon: Icons.badge_outlined,
                              label: 'Roll Number',
                              value: rollNumber,
                            ),

                            const Divider(height: 28),

                            _ProfileInfoRow(
                              icon: Icons.email_outlined,
                              label: 'Email',
                              value: studentEmail,
                            ),

                            const Divider(height: 28),

                            _ProfileInfoRow(
                              icon: Icons.school_outlined,
                              label: 'Department',
                              value: department,
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 24),

                    const SectionTitle(title: 'Account Settings'),

                    const SizedBox(height: 8),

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
                            content: Text(
                              'Help and Support coming soon!',
                            ),
                          ),
                        );
                      },
                    ),

                    const SizedBox(height: 24),

                    SizedBox(
                      height: 48,
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: () => logout(context),
                        icon: const Icon(Icons.logout),
                        label: const Text('Logout'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.red,
                          side: const BorderSide(color: Colors.red),
                        ),
                      ),
                    ),

                    const SizedBox(height: 20),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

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
    final theme = Theme.of(context);

    return Row(
      children: [
        Icon(
          icon,
          color: theme.colorScheme.primary,
          size: 24,
        ),

        const SizedBox(width: 14),

        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),

              const SizedBox(height: 4),

              Text(
                value,
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
