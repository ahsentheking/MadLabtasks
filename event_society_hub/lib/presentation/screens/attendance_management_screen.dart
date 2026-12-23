
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class AttendanceManagementScreen extends StatefulWidget {
  final String? initialEventId;

  const AttendanceManagementScreen({
    super.key,
    this.initialEventId,
  });

  @override
  State<AttendanceManagementScreen> createState() =>
      _AttendanceManagementScreenState();
}

class _AttendanceManagementScreenState
    extends State<AttendanceManagementScreen> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  String? selectedEventId;
  String? markingStudentId;

  @override
  void initState() {
    super.initState();
    selectedEventId = widget.initialEventId;
  }

  Future<void> markPresent(String eventId, String studentId) async {
    final admin = FirebaseAuth.instance.currentUser;

    if (admin == null) {
      _showMessage('Please login first.');
      return;
    }

    setState(() => markingStudentId = studentId);

    try {
      final eventRef = _firestore.collection('events').doc(eventId);
      final registrationRef =
          eventRef.collection('registrations').doc(studentId);
      final attendanceRef =
          eventRef.collection('attendance').doc(studentId);
      final adminRef = _firestore.collection('users').doc(admin.uid);

      await _firestore.runTransaction((transaction) async {
        final eventSnapshot = await transaction.get(eventRef);
        final registrationSnapshot =
            await transaction.get(registrationRef);
        final attendanceSnapshot =
            await transaction.get(attendanceRef);
        final adminSnapshot = await transaction.get(adminRef);

        if (!eventSnapshot.exists) {
          throw Exception('Event not found.');
        }

        if (!adminSnapshot.exists ||
            adminSnapshot.data()?['role'] != 'society_admin') {
          throw Exception('Only Society Admin can mark attendance.');
        }

        final adminSocietyId = adminSnapshot.data()?['societyId'];
        final eventSocietyId = eventSnapshot.data()?['societyId'];

        if (adminSocietyId != eventSocietyId) {
          throw Exception('You cannot manage this event.');
        }

        if (!registrationSnapshot.exists) {
          throw Exception('Student is not registered for this event.');
        }

        if (registrationSnapshot.data()?['status'] != 'registered') {
          throw Exception('Student registration is not active.');
        }

        if (attendanceSnapshot.exists) {
          throw Exception('Attendance is already marked.');
        }

        transaction.set(attendanceRef, {
          'eventId': eventId,
          'studentUid': studentId,
          'status': 'present',
          'markedBy': admin.uid,
          'markedAt': FieldValue.serverTimestamp(),
        });
      });

      _showMessage('Attendance marked successfully!');
    } catch (e) {
      _showMessage(
        e.toString().replaceFirst('Exception: ', ''),
      );
    } finally {
      if (mounted) {
        setState(() => markingStudentId = null);
      }
    }
  }

  void _showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Widget _message(String message) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Text(
          message,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 15),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final admin = FirebaseAuth.instance.currentUser;
    final theme = Theme.of(context);

    if (admin == null) {
      return const Scaffold(
        body: Center(
          child: Text('Please login first.'),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Attendance Management'),
        centerTitle: true,
      ),
      body: StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
        stream: _firestore
            .collection('users')
            .doc(admin.uid)
            .snapshots(),
        builder: (context, adminSnapshot) {
          if (adminSnapshot.hasError) {
            return _message('Unable to load admin information.');
          }

          if (!adminSnapshot.hasData) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          final adminData = adminSnapshot.data!.data();

          if (adminData == null ||
              adminData['role'] != 'society_admin') {
            return _message(
              'Only Society Admin can access attendance.',
            );
          }

          final societyId = adminData['societyId'] as String?;

          if (societyId == null || societyId.isEmpty) {
            return _message(
              'No society is assigned to this account.',
            );
          }

          return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
            stream: _firestore
                .collection('events')
                .where('societyId', isEqualTo: societyId)
                .snapshots(),
            builder: (context, eventSnapshot) {
              if (eventSnapshot.hasError) {
                return _message('Unable to load events.');
              }

              if (!eventSnapshot.hasData) {
                return const Center(
                  child: CircularProgressIndicator(),
                );
              }

              final events = eventSnapshot.data!.docs;

              if (events.isEmpty) {
                return _message(
                  'No events found for your society.',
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
                    constraints: const BoxConstraints(
                      maxWidth: 600,
                    ),
                    child: ListView(
                      padding: const EdgeInsets.all(16),
                      children: [
                        Text(
                          'Manage Attendance',
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        const SizedBox(height: 6),

                        Text(
                          'Select an event and mark registered students present.',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),

                        const SizedBox(height: 20),

                        // Event Dropdown
                        DropdownButtonFormField<String>(
                          value: currentEventId,
                          isExpanded: true,
                          decoration: const InputDecoration(
                            labelText: 'Select Event',
                            prefixIcon: Icon(Icons.event_outlined),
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

                        const SizedBox(height: 12),

                        // Scan Student QR Code
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            onPressed: () {
                              context.push('/qr-scanner');
                            },
                            icon: const Icon(Icons.qr_code_scanner),
                            label: const Text('Scan Student QR Code'),
                            style: ElevatedButton.styleFrom(
                              minimumSize: const Size(
                                double.infinity,
                                48,
                              ),
                            ),
                          ),
                        ),

                        const SizedBox(height: 20),

                        // Selected Event Attendance
                        _buildEventAttendance(
                          currentEventId,
                          selectedEvent.data(),
                          theme,
                        ),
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

  Widget _buildEventAttendance(
    String eventId,
    Map<String, dynamic> eventData,
    ThemeData theme,
  ) {
    final eventRef = _firestore.collection('events').doc(eventId);

    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: eventRef.collection('registrations').snapshots(),
      builder: (context, registrationSnapshot) {
        if (registrationSnapshot.hasError) {
          return _message(
            'Unable to load registrations. Check Firestore rules.',
          );
        }

        if (!registrationSnapshot.hasData) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }

        return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
          stream: eventRef.collection('attendance').snapshots(),
          builder: (context, attendanceSnapshot) {
            if (attendanceSnapshot.hasError) {
              return _message(
                'Unable to load attendance records.',
              );
            }

            if (!attendanceSnapshot.hasData) {
              return const Center(
                child: CircularProgressIndicator(),
              );
            }

            final registrations = registrationSnapshot.data!.docs;
            final attendanceDocs = attendanceSnapshot.data!.docs;

            final presentIds =
                attendanceDocs.map((doc) => doc.id).toSet();

            final registeredStudents = registrations.where((doc) {
              return doc.data()['status'] == 'registered';
            }).toList();

            final total = registeredStudents.length;

            final present = registeredStudents.where((doc) {
              return presentIds.contains(doc.id);
            }).length;

            final absent = total - present;
            final percentage = total == 0 ? 0.0 : present / total;

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Event Information
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          eventData['title'] ?? 'Event',
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 12),
                        _eventDetail(
                          Icons.calendar_today,
                          eventData['date'] ?? 'N/A',
                          theme,
                        ),
                        _eventDetail(
                          Icons.access_time,
                          eventData['time'] ?? 'N/A',
                          theme,
                        ),
                        _eventDetail(
                          Icons.location_on_outlined,
                          eventData['location'] ?? 'N/A',
                          theme,
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                // Attendance Percentage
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
                          height: 130,
                          width: 130,
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              SizedBox(
                                height: 120,
                                width: 120,
                                child: CircularProgressIndicator(
                                  value: percentage,
                                  strokeWidth: 11,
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

                // Summary Cards
                Row(
                  children: [
                    Expanded(
                      child: _summaryCard(
                        'Total',
                        total,
                        Colors.blue,
                        Icons.people_outline,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _summaryCard(
                        'Present',
                        present,
                        Colors.green,
                        Icons.check_circle_outline,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _summaryCard(
                        'Absent',
                        absent,
                        Colors.red,
                        Icons.cancel_outlined,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 24),

                // Registered Students
                Row(
                  children: [
                    Icon(
                      Icons.people_alt_outlined,
                      color: theme.colorScheme.primary,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Registered Students',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    Text(
                      '$total students',
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                ),

                const SizedBox(height: 12),

                if (registeredStudents.isEmpty)
                  const Card(
                    child: Padding(
                      padding: EdgeInsets.all(24),
                      child: Center(
                        child: Text(
                          'No students registered yet.',
                        ),
                      ),
                    ),
                  ),

                // Student List
                ...registeredStudents.map((registration) {
                  final data = registration.data();
                  final studentId = registration.id;

                  final studentName = data['studentName'] ??
                      'Student ${studentId.substring(
                        0,
                        studentId.length > 6 ? 6 : studentId.length,
                      )}';

                  final rollNumber = data['rollNumber'] ?? studentId;
                  final department = data['department'] ?? '';

                  final isPresent = presentIds.contains(studentId);
                  final isMarking = markingStudentId == studentId;

                  final matchingAttendance = attendanceDocs
                      .where((doc) => doc.id == studentId)
                      .toList();

                  String attendanceTime = '';

                  if (matchingAttendance.isNotEmpty) {
                    final markedAt =
                        matchingAttendance.first.data()['markedAt'];

                    if (markedAt is Timestamp) {
                      final date = markedAt.toDate().toLocal();

                      final hour =
                          date.hour % 12 == 0 ? 12 : date.hour % 12;
                      final minute =
                          date.minute.toString().padLeft(2, '0');
                      final period = date.hour >= 12 ? 'PM' : 'AM';

                      attendanceTime =
                          'Marked at $hour:$minute $period';
                    }
                  }

                  return Card(
                    margin: const EdgeInsets.only(bottom: 10),
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: LayoutBuilder(
                        builder: (context, constraints) {
                          final compact = constraints.maxWidth < 390;

                          final studentInfo = Row(
                            children: [
                              CircleAvatar(
                                backgroundColor:
                                    theme.colorScheme.primaryContainer,
                                child: Text(
                                  studentName.toString().isNotEmpty
                                      ? studentName
                                          .toString()[0]
                                          .toUpperCase()
                                      : 'S',
                                  style: TextStyle(
                                    color: theme
                                        .colorScheme
                                        .onPrimaryContainer,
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
                                      studentName.toString(),
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      'Roll No: $rollNumber',
                                      style: theme.textTheme.bodySmall,
                                    ),
                                    if (department.toString().isNotEmpty)
                                      Text(
                                        department.toString(),
                                        style: theme.textTheme.bodySmall
                                            ?.copyWith(
                                          color: theme
                                              .colorScheme
                                              .onSurfaceVariant,
                                        ),
                                      ),
                                    if (attendanceTime.isNotEmpty)
                                      Text(
                                        attendanceTime,
                                        style: theme.textTheme.bodySmall,
                                      ),
                                  ],
                                ),
                              ),
                            ],
                          );

                          final statusAction = isPresent
                              ? const Chip(
                                  avatar: Icon(
                                    Icons.check_circle,
                                    color: Colors.green,
                                    size: 18,
                                  ),
                                  label: Text('Present'),
                                )
                              : ElevatedButton.icon(
                                  onPressed: isMarking
                                      ? null
                                      : () => markPresent(
                                            eventId,
                                            studentId,
                                          ),
                                  icon: isMarking
                                      ? const SizedBox(
                                          height: 16,
                                          width: 16,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                          ),
                                        )
                                      : const Icon(
                                          Icons.check,
                                          size: 18,
                                        ),
                                  label: const Text('Mark Present'),
                                );

                          if (compact) {
                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                studentInfo,
                                const SizedBox(height: 12),
                                Align(
                                  alignment: Alignment.centerRight,
                                  child: statusAction,
                                ),
                              ],
                            );
                          }

                          return Row(
                            children: [
                              Expanded(child: studentInfo),
                              const SizedBox(width: 8),
                              statusAction,
                            ],
                          );
                        },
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

  Widget _eventDetail(
    IconData icon,
    String value,
    ThemeData theme,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            icon,
            size: 18,
            color: theme.colorScheme.onSurfaceVariant,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              value,
              style: theme.textTheme.bodyMedium,
            ),
          ),
        ],
      ),
    );
  }

  Widget _summaryCard(
    String title,
    int count,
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
              count.toString(),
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
