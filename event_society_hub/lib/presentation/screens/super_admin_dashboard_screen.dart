
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class SuperAdminDashboardScreen extends StatelessWidget {
  const SuperAdminDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Super Admin Dashboard'),
        centerTitle: true,
      ),

      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Text(
                  'Welcome, University Admin!',
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 8),

                Text(
                  'Manage university societies, users and events.',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),

                const SizedBox(height: 24),

                Text(
                  'University Overview',
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 12),

                // LIVE FIRESTORE COUNTS
                _overviewStats(context),

            
                const SizedBox(height: 24),

                Text(
                  'Reported Events',
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 12),

                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () {
                      context.push('/reported-events');
                    },
                    icon: const Icon(Icons.report_problem_outlined),
                    label: const Text('View Reported Events'),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(double.infinity, 48),
                    ),
                  ),
                ),

                const SizedBox(height: 24),

                Text(
                  'Administration',
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),

 const SizedBox(height: 8),

                _managementCard(
                  context,
                  Icons.apartment,
                  'Manage Societies And Events',
                  'View and manage approved societies',
                  '/approved-societies',
                ),
                
                const SizedBox(height: 12),

                _managementCard(
                  context,
                  Icons.manage_accounts,
                  'Manage Users',
                  'View and manage university users',
                  '/user-management',
                ),

               

                const SizedBox(height: 8),

                _managementCard(
                  context,
                  Icons.admin_panel_settings,
                  'Manage Society Admins',
                  'Manage society administrator accounts',
                  '/society-admin-management',
                ),

                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),

      // BOTTOM NAVIGATION BAR
      bottomNavigationBar: NavigationBar(
        selectedIndex: 0,
        onDestinationSelected: (index) {
          if (index == 1) {
            context.push('/user-management');
          } else if (index == 2) {
            // Open Manage Societies screen
            context.push('/approved-societies');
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
            icon: Icon(Icons.people_outline),
            selectedIcon: Icon(Icons.people),
            label: 'Users',
          ),
          NavigationDestination(
            icon: Icon(Icons.apartment_outlined),
            selectedIcon: Icon(Icons.apartment),
            label: 'Societies',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),
    );
  }

  // LIVE FIRESTORE STATISTICS
  Widget _overviewStats(BuildContext context) {
    final firestore = FirebaseFirestore.instance;

    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: firestore.collection('societies').snapshots(),
      builder: (context, societySnapshot) {
        return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
          stream: firestore.collection('users').snapshots(),
          builder: (context, userSnapshot) {
            return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              stream: firestore.collection('events').snapshots(),
              builder: (context, eventSnapshot) {
                final isLoading = !societySnapshot.hasData ||
                    !userSnapshot.hasData ||
                    !eventSnapshot.hasData;

                if (societySnapshot.hasError ||
                    userSnapshot.hasError ||
                    eventSnapshot.hasError) {
                  return const Card(
                    child: Padding(
                      padding: EdgeInsets.all(16),
                      child: Text(
                        'Unable to load dashboard statistics. Check Firestore permissions.',
                      ),
                    ),
                  );
                }

                final societyCount =
                    societySnapshot.data?.docs.length ?? 0;

                final users = userSnapshot.data?.docs ?? [];

                // Count normal users AND society admins.
                final studentCount = users.where((doc) {
                  final role = doc.data()['role'];
                  return role == 'user' ||
                      role == 'society_admin';
                }).length;

                final eventCount =
                    eventSnapshot.data?.docs.length ?? 0;

                return Column(
                  children: [
                    _statCard(
                      context,
                      Icons.groups,
                      'Total Societies',
                      isLoading ? '...' : societyCount.toString(),
                      Colors.blue,
                    ),

                    const SizedBox(height: 8),

                    _statCard(
                      context,
                      Icons.people,
                      'Total Students',
                      isLoading ? '...' : studentCount.toString(),
                      Colors.green,
                    ),

                    const SizedBox(height: 8),

                    _statCard(
                      context,
                      Icons.event,
                      'Total Events',
                      isLoading ? '...' : eventCount.toString(),
                      Colors.orange,
                    ),
                  ],
                );
              },
            );
          },
        );
      },
    );
  }

  Widget _statCard(
    BuildContext context,
    IconData icon,
    String title,
    String value,
    Color color,
  ) {
    return Card(
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 6,
        ),
        leading: Icon(icon, color: color, size: 30),
        title: Text(title),
        trailing: Text(
          value,
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
      ),
    );
  }

  Widget _applicationCard(
    BuildContext context,
    IconData icon,
    String societyName,
  ) {
    final colors = Theme.of(context).colorScheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            CircleAvatar(
              backgroundColor: colors.primaryContainer,
              child: Icon(
                icon,
                color: colors.onPrimaryContainer,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    societyName,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Pending Approval',
                    style: TextStyle(
                      color: colors.error,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            TextButton(
              onPressed: () {
                context.push('/society-applications');
              },
              child: const Text('Review'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _managementCard(
    BuildContext context,
    IconData icon,
    String title,
    String subtitle,
    String route,
  ) {
    return Card(
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 6,
        ),
        leading: Icon(icon),
        title: Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
        onTap: () {
          context.push(route);
        },
      ),
    );
  }
}
