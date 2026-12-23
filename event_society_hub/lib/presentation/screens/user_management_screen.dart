
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class UserManagementScreen extends StatefulWidget {
  const UserManagementScreen({super.key});

  @override
  State<UserManagementScreen> createState() =>
      _UserManagementScreenState();
}

class _UserManagementScreenState extends State<UserManagementScreen> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  String searchText = '';
  String? updatingUserId;

  Future<void> changeStatus(
    String userId,
    String name,
    bool currentlyActive,
  ) async {
    setState(() {
      updatingUserId = userId;
    });

    try {
      await _firestore.collection('users').doc(userId).update({
        'isActive': !currentlyActive,
      });

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '$name is now ${currentlyActive ? 'Suspended' : 'Active'}.',
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Unable to update status: $e')),
      );
    } finally {
      if (mounted) {
        setState(() {
          updatingUserId = null;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('User Management'),
      ),
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              stream: _firestore
                  .collection('users')
                  .where('role', isEqualTo: 'user')
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return const Center(
                    child: Text('Unable to load users.'),
                  );
                }

                if (!snapshot.hasData) {
                  return const Center(
                    child: CircularProgressIndicator(),
                  );
                }

                final users = snapshot.data!.docs;

                final activeCount = users.where((user) {
                  return user.data()['isActive'] == true;
                }).length;

                final suspendedCount = users.length - activeCount;

                final query = searchText.toLowerCase().trim();

                final filteredUsers = users.where((document) {
                  final user = document.data();

                  final name =
                      (user['fullName'] ?? '').toString().toLowerCase();
                  final email =
                      (user['email'] ?? '').toString().toLowerCase();
                  final roll =
                      (user['rollNumber'] ?? '').toString().toLowerCase();

                  return name.contains(query) ||
                      email.contains(query) ||
                      roll.contains(query);
                }).toList();

                return ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                   Row(
  children: [
    Expanded(
      child: Text(
        'Manage Users',
        style: theme.textTheme.headlineSmall?.copyWith(
          fontWeight: FontWeight.bold,
        ),
      ),
    ),
    OutlinedButton.icon(
      onPressed: () {
        context.push('/society-admin-management');
      },
      icon: const Icon(Icons.admin_panel_settings_outlined),
      label: const Text('Manage Admins'),
    ),
  ],
),

                    const SizedBox(height: 8),

                    Text(
                      'View and manage registered student accounts.',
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
                                'Total Users',
                                users.length.toString(),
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

                    TextField(
                      decoration: InputDecoration(
                        hintText: 'Search users...',
                        helperText: 'Search by name, email or roll number',
                        prefixIcon: const Icon(Icons.search),
                        suffixIcon: searchText.isNotEmpty
                            ? IconButton(
                                onPressed: () {
                                  setState(() {
                                    searchText = '';
                                  });
                                },
                                icon: const Icon(Icons.clear),
                              )
                            : null,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onChanged: (value) {
                        setState(() {
                          searchText = value;
                        });
                      },
                    ),

                    const SizedBox(height: 24),

                    Text(
                      'Registered Users (${filteredUsers.length})',
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 16),

                    if (filteredUsers.isEmpty)
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            children: [
                              Icon(
                                Icons.person_search,
                                size: 45,
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                              const SizedBox(height: 12),
                              Text(
                                'No users found.',
                                style: theme.textTheme.titleMedium,
                              ),
                              const SizedBox(height: 4),
                              const Text(
                                'Try searching with another name or roll number.',
                                textAlign: TextAlign.center,
                              ),
                            ],
                          ),
                        ),
                      ),

                    ...filteredUsers.map((document) {
                      final user = document.data();
                      final userId = document.id;

                      final name = user['fullName'] ?? 'Unknown User';
                      final email = user['email'] ?? 'No email';
                      final roll = user['rollNumber'] ?? 'N/A';
                      final department = user['department'] ?? 'N/A';
                      final isActive = user['isActive'] == true;

                      final isUpdating = updatingUserId == userId;

                      return Card(
                        margin: const EdgeInsets.only(bottom: 16),
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  CircleAvatar(
                                    radius: 23,
                                    child: Text(
                                      name.toString().isNotEmpty
                                          ? name.toString()[0].toUpperCase()
                                          : 'U',
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                      ),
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
                                          style: theme.textTheme.titleMedium
                                              ?.copyWith(
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          email,
                                          style: theme.textTheme.bodySmall
                                              ?.copyWith(
                                            color: theme.colorScheme
                                                .onSurfaceVariant,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),

                                  Icon(
                                    isActive
                                        ? Icons.check_circle
                                        : Icons.block,
                                    color: isActive
                                        ? Colors.green
                                        : Colors.red,
                                  ),
                                ],
                              ),

                              const Divider(height: 28),

                              _infoRow('Roll Number', roll.toString()),
                              _infoRow('Department', department.toString()),

                              const SizedBox(height: 12),

                              Wrap(
                                alignment: WrapAlignment.spaceBetween,
                                crossAxisAlignment:
                                    WrapCrossAlignment.center,
                                spacing: 8,
                                runSpacing: 8,
                                children: [
                                  Text(
                                    'Status: ${isActive ? 'Active' : 'Suspended'}',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: isActive
                                          ? Colors.green
                                          : Colors.red,
                                    ),
                                  ),

                                  OutlinedButton.icon(
                                    onPressed: isUpdating
                                        ? null
                                        : () => changeStatus(
                                              userId,
                                              name.toString(),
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

  Widget _infoRow(String title, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 105,
            child: Text(
              '$title:',
              style: const TextStyle(color: Colors.grey),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),
          ),
        ],
      ),
    );
  }
}
