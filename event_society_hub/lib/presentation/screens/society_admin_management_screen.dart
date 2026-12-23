
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class SocietyAdminManagementScreen extends StatefulWidget {
  const SocietyAdminManagementScreen({super.key});

  @override
  State<SocietyAdminManagementScreen> createState() =>
      _SocietyAdminManagementScreenState();
}

class _SocietyAdminManagementScreenState
    extends State<SocietyAdminManagementScreen> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  String? updatingAdminId;

  Future<void> changeStatus(
    String adminId,
    String adminName,
    bool currentlyActive,
  ) async {
    setState(() {
      updatingAdminId = adminId;
    });

    try {
      await _firestore.collection('users').doc(adminId).update({
        'isActive': !currentlyActive,
      });

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '$adminName is now ${currentlyActive ? 'Suspended' : 'Active'}.',
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Unable to update status: $e'),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          updatingAdminId = null;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Society Admin Management'),
      ),
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              stream: _firestore
                  .collection('users')
                  .where('role', isEqualTo: 'society_admin')
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return const Center(
                    child: Text('Unable to load administrators.'),
                  );
                }

                if (!snapshot.hasData) {
                  return const Center(
                    child: CircularProgressIndicator(),
                  );
                }

                final admins = snapshot.data!.docs;

                final activeCount = admins.where((admin) {
                  return admin.data()['isActive'] == true;
                }).length;

                final suspendedCount = admins.length - activeCount;

                return ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    Row(
  children: [
    Expanded(
      child: Text(
        'Manage Society Admins',
        style: theme.textTheme.headlineSmall?.copyWith(
          fontWeight: FontWeight.bold,
        ),
      ),
    ),
    OutlinedButton.icon(
      onPressed: () {
        context.push('/user-management');
      },
      icon: const Icon(Icons.people_outline),
      label: const Text('Manage Users'),
    ),
  ],
),
                    const SizedBox(height: 8),

                    Text(
                      'View and manage approved society administrators.',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),

                    const SizedBox(height: 24),

                    LayoutBuilder(
                      builder: (context, constraints) {
                        final compact = constraints.maxWidth < 380;

                        return Row(
                          children: [
                            Expanded(
                              child: _summaryCard(
                                'Total Admins',
                                admins.length.toString(),
                                Colors.blue,
                                compact,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: _summaryCard(
                                'Active',
                                activeCount.toString(),
                                Colors.green,
                                compact,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: _summaryCard(
                                'Suspended',
                                suspendedCount.toString(),
                                Colors.red,
                                compact,
                              ),
                            ),
                          ],
                        );
                      },
                    ),

                    const SizedBox(height: 24),

                    Text(
                      'Administrator List (${admins.length})',
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 16),

                    if (admins.isEmpty)
                      const Card(
                        child: Padding(
                          padding: EdgeInsets.all(24),
                          child: Column(
                            children: [
                              Icon(
                                Icons.admin_panel_settings_outlined,
                                size: 48,
                                color: Colors.grey,
                              ),
                              SizedBox(height: 12),
                              Text('No administrators available.'),
                            ],
                          ),
                        ),
                      ),

                    ...admins.map((adminDocument) {
                      final admin = adminDocument.data();
                      final adminId = adminDocument.id;

                      final name =
                          admin['fullName'] ?? 'Unknown Admin';
                      final email = admin['email'] ?? 'No email';
                      final isActive = admin['isActive'] == true;

                      final societyId = admin['societyId'] as String?;

                      return _adminCard(
                        theme: theme,
                        adminId: adminId,
                        name: name,
                        email: email,
                        societyId: societyId,
                        isActive: isActive,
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

  Widget _adminCard({
    required ThemeData theme,
    required String adminId,
    required String name,
    required String email,
    required String? societyId,
    required bool isActive,
  }) {
    final isUpdating = updatingAdminId == adminId;

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: FutureBuilder<DocumentSnapshot<Map<String, dynamic>>>(
          future: societyId == null || societyId.isEmpty
              ? null
              : _firestore.collection('societies').doc(societyId).get(),
          builder: (context, societySnapshot) {
            String societyName = 'No society assigned';

            if (societySnapshot.hasData &&
                societySnapshot.data!.exists) {
              societyName = societySnapshot.data!.data()?['name'] ??
                  'Unknown Society';
            }

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    CircleAvatar(
                      radius: 23,
                      child: Text(
                        name.isNotEmpty ? name[0].toUpperCase() : 'A',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),

                    const SizedBox(width: 12),

                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            name,
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            email,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),

                    Icon(
                      isActive ? Icons.check_circle : Icons.block,
                      color: isActive ? Colors.green : Colors.red,
                    ),
                  ],
                ),

                const Divider(height: 28),

                Text(
                  'Assigned Society',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),

                const SizedBox(height: 6),

                Row(
                  children: [
                    const Icon(Icons.groups_outlined, size: 20),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        societySnapshot.connectionState ==
                                ConnectionState.waiting
                            ? 'Loading society...'
                            : societyName,
                        style: const TextStyle(
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 16),

                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    Text(
                      'Status: ${isActive ? 'Active' : 'Suspended'}',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: isActive ? Colors.green : Colors.red,
                      ),
                    ),

                    OutlinedButton.icon(
                      onPressed: isUpdating
                          ? null
                          : () => changeStatus(
                                adminId,
                                name,
                                isActive,
                              ),
                      icon: isUpdating
                          ? const SizedBox(
                              height: 16,
                              width: 16,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                              ),
                            )
                          : Icon(
                              isActive
                                  ? Icons.block
                                  : Icons.check_circle_outline,
                            ),
                      label: Text(
                        isUpdating
                            ? 'Updating...'
                            : isActive
                                ? 'Suspend'
                                : 'Activate',
                      ),
                    ),
                  ],
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _summaryCard(
    String title,
    String value,
    Color color,
    bool compact,
  ) {
    return Card(
      child: Padding(
        padding: EdgeInsets.symmetric(
          vertical: compact ? 12 : 16,
          horizontal: 4,
        ),
        child: Column(
          children: [
            Text(
              value,
              style: TextStyle(
                fontSize: compact ? 20 : 24,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              title,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: compact ? 10 : 12,
              ),
            ),
          ],
        ),
      ),
    );
  }
}