
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() =>
      _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  bool _isMarkingAll = false;

  String get _uid => FirebaseAuth.instance.currentUser!.uid;

  CollectionReference<Map<String, dynamic>> get _notificationsRef =>
      _firestore.collection('notifications');

  Stream<QuerySnapshot<Map<String, dynamic>>> get _notificationStream =>
      _notificationsRef
          .where('recipientUid', isEqualTo: _uid)
          .snapshots();

  Future<void> markAsRead(String notificationId) async {
    try {
      await _notificationsRef.doc(notificationId).update({
        'read': true,
      });
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Unable to mark notification as read: $e')),
      );
    }
  }

  Future<void> markAllAsRead(
    List<QueryDocumentSnapshot<Map<String, dynamic>>> documents,
  ) async {
    if (_isMarkingAll) return;

    setState(() => _isMarkingAll = true);

    try {
      final unreadDocs = documents
          .where((doc) => doc.data()['read'] != true)
          .toList();

      // Firestore batches support up to 500 writes.
      for (var i = 0; i < unreadDocs.length; i += 500) {
        final batch = _firestore.batch();
        final end = (i + 500 < unreadDocs.length)
            ? i + 500
            : unreadDocs.length;

        for (final doc in unreadDocs.sublist(i, end)) {
          batch.update(doc.reference, {'read': true});
        }

        await batch.commit();
      }
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Unable to update notifications: $e')),
      );
    } finally {
      if (mounted) {
        setState(() => _isMarkingAll = false);
      }
    }
  }

  IconData getNotificationIcon(String type) {
    switch (type) {
      case 'event':
        return Icons.event;

      case 'registration':
        return Icons.check_circle;

      case 'society':
        return Icons.campaign;

      case 'approval':
        return Icons.verified;

      case 'attendance':
        return Icons.fact_check;

      case 'warning':
        return Icons.warning_amber;

      default:
        return Icons.notifications;
    }
  }

  String formatTime(dynamic timestamp) {
    if (timestamp is! Timestamp) {
      return 'Recently';
    }

    final date = timestamp.toDate();
    final difference = DateTime.now().difference(date);

    if (difference.inSeconds < 60) {
      return 'Just now';
    }

    if (difference.inMinutes < 60) {
      return '${difference.inMinutes} minutes ago';
    }

    if (difference.inHours < 24) {
      return '${difference.inHours} hours ago';
    }

    if (difference.inDays == 1) {
      return 'Yesterday';
    }

    if (difference.inDays < 7) {
      return '${difference.inDays} days ago';
    }

    return '${date.day}/${date.month}/${date.year}';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    if (FirebaseAuth.instance.currentUser == null) {
      return const Scaffold(
        body: Center(
          child: Text('Please login to view notifications.'),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
        centerTitle: true,
      ),

      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),

            child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              stream: _notificationStream,

              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text(
                        'Unable to load notifications.\n${snapshot.error}',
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

                final documents = snapshot.data?.docs ?? [];

                // Sort newest first without requiring a composite index.
                documents.sort((a, b) {
                  final aTime = a.data()['createdAt'];
                  final bTime = b.data()['createdAt'];

                  final aDate = aTime is Timestamp
                      ? aTime.toDate()
                      : DateTime.fromMillisecondsSinceEpoch(0);

                  final bDate = bTime is Timestamp
                      ? bTime.toDate()
                      : DateTime.fromMillisecondsSinceEpoch(0);

                  return bDate.compareTo(aDate);
                });

                final unreadCount = documents
                    .where((doc) => doc.data()['read'] != true)
                    .length;

                if (documents.isEmpty) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.notifications_none,
                            size: 70,
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                          const SizedBox(height: 15),
                          Text(
                            'No notifications yet',
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: 6),
                          const Text(
                            'You will see event updates and announcements here.',
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                  );
                }

                return ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    // Notification Summary
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          children: [
                            CircleAvatar(
                              backgroundColor:
                                  theme.colorScheme.primaryContainer,
                              child: Icon(
                                Icons.notifications_active,
                                color: theme.colorScheme.primary,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment:
                                    CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '$unreadCount Unread Notifications',
                                    style: theme.textTheme.titleMedium
                                        ?.copyWith(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'Stay updated with university activities.',
                                    style: theme.textTheme.bodySmall,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 18),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Recent Notifications',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        if (unreadCount > 0)
                          TextButton(
                            onPressed: _isMarkingAll
                                ? null
                                : () => markAllAsRead(documents),
                            child: _isMarkingAll
                                ? const SizedBox(
                                    width: 18,
                                    height: 18,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  )
                                : const Text('Read all'),
                          ),
                      ],
                    ),

                    const SizedBox(height: 12),

                    ...documents.map((doc) {
                      final notification = doc.data();

                      final isRead = notification['read'] == true;

                      final title =
                          notification['title']?.toString() ??
                              'Notification';

                      final message =
                          notification['message']?.toString() ?? '';

                      final type =
                          notification['type']?.toString() ?? 'general';

                      final time = formatTime(
                        notification['createdAt'],
                      );

                      return Card(
                        color: isRead
                            ? null
                            : theme.colorScheme.primaryContainer,
                        margin: const EdgeInsets.only(bottom: 12),
                        clipBehavior: Clip.antiAlias,

                        child: InkWell(
                          onTap: isRead
                              ? null
                              : () => markAsRead(doc.id),

                          child: Padding(
                            padding: const EdgeInsets.all(14),
                            child: Row(
                              crossAxisAlignment:
                                  CrossAxisAlignment.start,
                              children: [
                                CircleAvatar(
                                  backgroundColor: isRead
                                      ? theme.colorScheme
                                          .surfaceContainerHighest
                                      : theme.colorScheme.primary,

                                  child: Icon(
                                    getNotificationIcon(type),
                                    color: isRead
                                        ? theme.colorScheme
                                            .onSurfaceVariant
                                        : Colors.white,
                                  ),
                                ),

                                const SizedBox(width: 12),

                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        title,
                                        style: theme.textTheme.titleSmall
                                            ?.copyWith(
                                          fontWeight: isRead
                                              ? FontWeight.normal
                                              : FontWeight.bold,
                                        ),
                                      ),

                                      const SizedBox(height: 6),

                                      Text(
                                        message,
                                        style: theme.textTheme.bodyMedium,
                                      ),

                                      const SizedBox(height: 8),

                                      Text(
                                        time,
                                        style: theme.textTheme.bodySmall
                                            ?.copyWith(
                                          color: theme.colorScheme
                                              .onSurfaceVariant,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),

                                const SizedBox(width: 8),

                                Icon(
                                  isRead
                                      ? Icons.check_circle_outline
                                      : Icons.circle,
                                  size: isRead ? 20 : 11,
                                  color: isRead
                                      ? theme.colorScheme.onSurfaceVariant
                                      : theme.colorScheme.primary,
                                ),
                              ],
                            ),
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
