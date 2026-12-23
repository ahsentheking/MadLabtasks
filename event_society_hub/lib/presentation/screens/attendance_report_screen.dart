
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class AttendanceReportScreen extends StatefulWidget {
  const AttendanceReportScreen({super.key});

  @override
  State<AttendanceReportScreen> createState() =>
      _AttendanceReportScreenState();
}

class _AttendanceReportScreenState
    extends State<AttendanceReportScreen> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  String? selectedEventId;

  String formatTime(dynamic value) {
    if (value is Timestamp) {
      final date = value.toDate().toLocal();
      final hour = date.hour % 12 == 0 ? 12 : date.hour % 12;
      final minute = date.minute.toString().padLeft(2, '0');
      final period = date.hour >= 12 ? 'PM' : 'AM';

      return '$hour:$minute $period';
    }

    return '-';
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    final theme = Theme.of(context);

    if (user == null) {
      return const Scaffold(
        body: Center(child: Text('Please login first.')),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Attendance Report'),
        centerTitle: true,
      ),
      body: StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
        stream: _firestore.collection('users').doc(user.uid).snapshots(),
        builder: (context, adminSnapshot) {
          if (!adminSnapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final adminData = adminSnapshot.data!.data();

          if (adminData == null ||
              adminData['role'] != 'society_admin') {
            return const Center(
              child: Text('Only Society Admin can view this report.'),
            );
          }

          final societyId = adminData['societyId'] as String?;

          if (societyId == null || societyId.isEmpty) {
            return const Center(
              child: Text('No society assigned to this account.'),
            );
          }

          return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
            stream: _firestore
                .collection('events')
                .where('societyId', isEqualTo: societyId)
                .snapshots(),
            builder: (context, eventSnapshot) {
              if (eventSnapshot.hasError) {
                return const Center(
                  child: Text('Unable to load events.'),
                );
              }

              if (!eventSnapshot.hasData) {
                return const Center(
                  child: CircularProgressIndicator(),
                );
              }

              final events = eventSnapshot.data!.docs;

              if (events.isEmpty) {
                return const Center(
                  child: Text('No events found.'),
                );
              }

              final selectedIsValid = events.any(
                (event) => event.id == selectedEventId,
              );

              final currentEventId = selectedIsValid
                  ? selectedEventId!
                  : events.first.id;

              final selectedEvent = events.firstWhere(
                (event) => event.id == currentEventId,
              );

              return SafeArea(
                child: Align(
                  alignment: Alignment.topCenter,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 600),
                    child: ListView(
                      padding: const EdgeInsets.all(16),
                      children: [
                        DropdownButtonFormField<String>(
                          value: currentEventId,
                          isExpanded: true,
                          decoration: const InputDecoration(
                            labelText: 'Select Event',
                            border: OutlineInputBorder(),
                          ),
                          items: events.map((event) {
                            return DropdownMenuItem<String>(
                              value: event.id,
                              child: Text(
                                event.data()['title'] ?? 'Untitled Event',
                                overflow: TextOverflow.ellipsis,
                              ),
                            );
                          }).toList(),
                          onChanged: (value) {
                            if (value != null) {
                              setState(() {
                                selectedEventId = value;
                              });
                            }
                          },
                        ),

                        const SizedBox(height: 20),

                        Text(
                          selectedEvent.data()['title'] ?? 'Event',
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        const SizedBox(height: 8),

                        Row(
                          children: [
                            Icon(
                              Icons.calendar_today,
                              size: 16,
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                '${selectedEvent.data()['date'] ?? 'N/A'} • '
                                '${selectedEvent.data()['location'] ?? 'N/A'}',
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 24),

                        _buildReport(currentEventId, theme),
                      ],
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildReport(String eventId, ThemeData theme) {
    final eventRef = _firestore.collection('events').doc(eventId);

    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: eventRef.collection('registrations').snapshots(),
      builder: (context, registrationSnapshot) {
        if (registrationSnapshot.hasError) {
          return const Center(
            child: Text('Unable to load registrations. Check Firestore rules.'),
          );
        }

        if (!registrationSnapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
          stream: eventRef.collection('attendance').snapshots(),
          builder: (context, attendanceSnapshot) {
            if (attendanceSnapshot.hasError) {
              return const Center(
                child: Text('Unable to load attendance records.'),
              );
            }

            if (!attendanceSnapshot.hasData) {
              return const Center(
                child: CircularProgressIndicator(),
              );
            }

            final registrations = registrationSnapshot.data!.docs;
            final attendanceDocs = attendanceSnapshot.data!.docs;

            final presentIds = attendanceDocs.map((doc) => doc.id).toSet();

            final registeredStudents = registrations.where((doc) {
              return doc.data()['status'] == 'registered';
            }).toList();

            final total = registeredStudents.length;

            final present = registeredStudents.where((doc) {
              return presentIds.contains(doc.id);
            }).length;

            final absent = total - present;

            final percentage =
                total == 0 ? 0.0 : present / total;

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      children: [
                        Text(
                          'Attendance Percentage',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        const SizedBox(height: 20),

                        SizedBox(
                          height: 140,
                          width: 140,
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              SizedBox(
                                height: 130,
                                width: 130,
                                child: CircularProgressIndicator(
                                  value: percentage,
                                  strokeWidth: 12,
                                  backgroundColor: theme
                                      .colorScheme
                                      .surfaceContainerHighest,
                                  color: Colors.green,
                                ),
                              ),
                              Text(
                                '${(percentage * 100).toStringAsFixed(0)}%',
                                style: theme.textTheme.headlineMedium
                                    ?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 12),

                        Text('$present out of $total students present'),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                Row(
                  children: [
                    Expanded(
                      child: _summaryCard(
                        'Total',
                        total.toString(),
                        Colors.blue,
                        Icons.people,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _summaryCard(
                        'Present',
                        present.toString(),
                        Colors.green,
                        Icons.check_circle,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _summaryCard(
                        'Absent',
                        absent.toString(),
                        Colors.red,
                        Icons.cancel,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 24),

                Text(
                  'Student-wise Report',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 12),

                if (registeredStudents.isEmpty)
                  const Center(
                    child: Padding(
                      padding: EdgeInsets.all(24),
                      child: Text('No students registered for this event.'),
                    ),
                  ),

                ...registeredStudents.map((registration) {
                  final data = registration.data();
                  final studentId = registration.id;
                  final isPresent = presentIds.contains(studentId);

                  final name =
                      data['studentName'] ?? 'Student ${studentId.substring(0, studentId.length > 6 ? 6 : studentId.length)}';

                  final roll = data['rollNumber'] ?? studentId;
                  final department = data['department'] ?? '';

                  // Find the matching attendance record safely.
                  final matchingAttendance = attendanceDocs
                      .where((doc) => doc.id == studentId)
                      .toList();

                  String time = '-';

                  if (matchingAttendance.isNotEmpty) {
                    time = formatTime(
                      matchingAttendance.first.data()['markedAt'],
                    );
                  }

                  return Card(
                    margin: const EdgeInsets.only(bottom: 10),
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      leading: CircleAvatar(
                        backgroundColor: theme.colorScheme.primaryContainer,
                        child: Text(
                          name.isNotEmpty ? name[0].toUpperCase() : 'S',
                          style: TextStyle(
                            color: theme.colorScheme.onPrimaryContainer,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      title: Text(
                        name,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      subtitle: Text(
                        '$roll • $time${department.toString().isNotEmpty ? '\n$department' : ''}',
                      ),
                      isThreeLine: department.toString().isNotEmpty,
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            isPresent
                                ? Icons.check_circle
                                : Icons.cancel,
                            color: isPresent ? Colors.green : Colors.red,
                            size: 18,
                          ),
                          const SizedBox(width: 5),
                          Text(
                            isPresent ? 'Present' : 'Absent',
                            style: TextStyle(
                              color: isPresent ? Colors.green : Colors.red,
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }),
              ],
            );
          },
        );
      },
    );
  }

  Widget _summaryCard(
    String title,
    String value,
    Color color,
    IconData icon,
  ) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(
          vertical: 16,
          horizontal: 4,
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 22),
            const SizedBox(height: 8),
            Text(
              value,
              style: TextStyle(
                color: color,
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              title,
              style: const TextStyle(fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }
}
