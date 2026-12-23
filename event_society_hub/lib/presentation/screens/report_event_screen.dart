
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../data/sample_data.dart';

class ReportEventScreen extends StatefulWidget {
  final EventSample? event;

  const ReportEventScreen({
    super.key,
    this.event,
  });

  @override
  State<ReportEventScreen> createState() => _ReportEventScreenState();
}

class _ReportEventScreenState extends State<ReportEventScreen> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController eventController =
      TextEditingController();

  final TextEditingController detailsController =
      TextEditingController();

  final FirebaseFirestore _firestore =
      FirebaseFirestore.instance;

  static const String fakeEventValue = '__fake_event__';

  String selectedReason = 'Fake event';
  String? selectedEventId;

  Map<String, dynamic>? selectedEventData;

  bool isFakeEvent = false;
  bool isSubmitted = false;
  bool isSubmitting = false;

  final List<String> reasons = [
    'Fake event',
    'Spam',
    'Inappropriate content',
    'Misleading information',
    'Other',
  ];

  @override
  void initState() {
    super.initState();

    // Automatically select the event passed from EventDetailsScreen.
    final event = widget.event;

    if (event != null && event.id != null && event.id!.isNotEmpty) {
      selectedEventId = event.id;

      selectedEventData = {
        'title': event.title,
        'date': event.date,
        'time': event.time,
        'society': event.society,
        'category': event.category,
        'location': event.location,
        'description': event.description,
        'availableSeats': event.availableSeats,
        'societyId': event.societyId,
      };

      eventController.text = event.title;
    }
  }

  void selectEvent(
    String? eventId,
    Map<String, dynamic>? eventData,
  ) {
    setState(() {
      selectedEventId = eventId;
      selectedEventData = eventData;
      isFakeEvent = eventId == null;

      eventController.text =
          eventData?['title']?.toString() ?? '';
    });
  }

  Future<void> submitReport() async {
    if (!_formKey.currentState!.validate()) return;

    final currentUser = FirebaseAuth.instance.currentUser;

    if (currentUser == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please login before submitting a report.'),
        ),
      );
      return;
    }

    setState(() {
      isSubmitting = true;
    });

    try {
      final userDoc = await _firestore
          .collection('users')
          .doc(currentUser.uid)
          .get();

      final userData = userDoc.data() ?? {};

      await _firestore.collection('reported_events').add({
        'eventId': isFakeEvent ? null : selectedEventId,
        'eventName': eventController.text.trim(),

        // Save event information with the report.
        'eventDetails': selectedEventData == null
            ? null
            : Map<String, dynamic>.from(selectedEventData!),

        'reason': selectedReason,
        'details': detailsController.text.trim(),

        'reporterUid': currentUser.uid,
        'reporterName': userData['fullName'] ??
            currentUser.displayName ??
            'Unknown User',
        'reporterEmail': currentUser.email ?? '',

        'status': 'pending',
        'createdAt': FieldValue.serverTimestamp(),
      });

      if (!mounted) return;

      setState(() {
        isSubmitted = true;
        isSubmitting = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Your report has been submitted successfully!'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (error) {
      if (!mounted) return;

      setState(() {
        isSubmitting = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to submit report: $error'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Widget buildEventDropdown() {
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: _firestore
          .collection('events')
          .orderBy('createdAt', descending: true)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Text(
            'Unable to load events: ${snapshot.error}',
            style: const TextStyle(color: Colors.red),
          );
        }

        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }

        final events = snapshot.data?.docs ?? [];

        final hasSelectedEvent = selectedEventId != null &&
            events.any((event) => event.id == selectedEventId);

        final items = <DropdownMenuItem<String>>[
          ...events.map((event) {
            final data = event.data();

            return DropdownMenuItem<String>(
              value: event.id,
              child: Text(
                data['title']?.toString() ?? 'Untitled Event',
                overflow: TextOverflow.ellipsis,
              ),
            );
          }),

          // Keep the passed event selectable if it is not in the query.
          if (selectedEventId != null &&
              !hasSelectedEvent &&
              selectedEventData != null)
            DropdownMenuItem<String>(
              value: selectedEventId!,
              child: Text(
                selectedEventData!['title']?.toString() ??
                    'Selected Event',
                overflow: TextOverflow.ellipsis,
              ),
            ),

          const DropdownMenuItem<String>(
            value: fakeEventValue,
            child: Text('Other / Fake Event'),
          ),
        ];

        return DropdownButtonFormField<String>(
          value: isFakeEvent
              ? fakeEventValue
              : selectedEventId,
          isExpanded: true,
          decoration: const InputDecoration(
            border: OutlineInputBorder(),
            prefixIcon: Icon(Icons.event),
            hintText: 'Select an event',
          ),
          items: items,
          onChanged: isSubmitted || isSubmitting
              ? null
              : (value) {
                  if (value == fakeEventValue) {
                    selectEvent(null, null);
                  } else if (value != null) {
                    final matchingEvents = events
                        .where((event) => event.id == value)
                        .toList();

                    if (matchingEvents.isNotEmpty) {
                      selectEvent(
                        value,
                        matchingEvents.first.data(),
                      );
                    } else if (value == selectedEventId) {
                      setState(() {
                        isFakeEvent = false;
                      });
                    }
                  }
                },
          validator: (value) {
            if (value == null) {
              return 'Please select an event';
            }
            return null;
          },
        );
      },
    );
  }

  Widget buildSelectedEventDetails() {
    if (isFakeEvent) {
      return const Card(
        color: Color(0xFFFFF3E0),
        child: Padding(
          padding: EdgeInsets.all(12),
          child: Row(
            children: [
              Icon(Icons.info_outline, color: Colors.orange),
              SizedBox(width: 10),
              Expanded(
                child: Text(
                  'You selected Other / Fake Event. '
                  'Enter the event name manually.',
                ),
              ),
            ],
          ),
        ),
      );
    }

    if (selectedEventData == null) {
      return const SizedBox.shrink();
    }

    final event = selectedEventData!;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Selected Event Details',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 12),
            _eventDetail('Event', event['title']),
            _eventDetail('Society', event['society']),
            _eventDetail('Category', event['category']),
            _eventDetail('Date', event['date']),
            _eventDetail('Time', event['time']),
            _eventDetail('Location', event['location']),
            _eventDetail('Description', event['description']),
          ],
        ),
      ),
    );
  }

  Widget _eventDetail(String label, dynamic value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 95,
            child: Text(
              '$label:',
              style: const TextStyle(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Expanded(
            child: Text(value?.toString() ?? 'N/A'),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    eventController.dispose();
    detailsController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Report Event'),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              const Icon(
                Icons.report_problem_outlined,
                size: 65,
                color: Colors.orange,
              ),
              const SizedBox(height: 12),

              const Text(
                'Report an Event',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 23,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),

              const Text(
                'Tell us why this event should be reviewed.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey),
              ),
              const SizedBox(height: 25),

              const Text(
                'Select Event',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),

              buildEventDropdown(),

              const SizedBox(height: 15),

              buildSelectedEventDetails(),

              if (isFakeEvent) ...[
                const SizedBox(height: 15),
                const Text(
                  'Event Name',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                TextFormField(
                  controller: eventController,
                  enabled: !isSubmitted && !isSubmitting,
                  decoration: const InputDecoration(
                    hintText: 'Enter the fake event name',
                    prefixIcon: Icon(Icons.event),
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (isFakeEvent &&
                        (value == null || value.trim().isEmpty)) {
                      return 'Please enter the event name';
                    }
                    return null;
                  },
                ),
              ],

              const SizedBox(height: 20),

              const Text(
                'Reason for Reporting',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),

              DropdownButtonFormField<String>(
                value: selectedReason,
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.category),
                ),
                items: reasons.map((reason) {
                  return DropdownMenuItem<String>(
                    value: reason,
                    child: Text(reason),
                  );
                }).toList(),
                onChanged: isSubmitted || isSubmitting
                    ? null
                    : (value) {
                        if (value != null) {
                          setState(() {
                            selectedReason = value;
                          });
                        }
                      },
              ),

              const SizedBox(height: 20),

              const Text(
                'Additional Details',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),

              TextFormField(
                controller: detailsController,
                enabled: !isSubmitted && !isSubmitting,
                maxLines: 5,
                decoration: const InputDecoration(
                  hintText: 'Explain the problem...',
                  border: OutlineInputBorder(),
                  alignLabelWithHint: true,
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please provide some details';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 25),

              ElevatedButton.icon(
                onPressed: isSubmitted || isSubmitting
                    ? null
                    : submitReport,
                icon: isSubmitting
                    ? const SizedBox(
                        height: 18,
                        width: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                        ),
                      )
                    : Icon(
                        isSubmitted ? Icons.check : Icons.send,
                      ),
                label: Text(
                  isSubmitting
                      ? 'Submitting...'
                      : isSubmitted
                          ? 'Report Submitted'
                          : 'Submit Report',
                ),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.all(15),
                ),
              ),

              if (isSubmitted) ...[
                const SizedBox(height: 15),
                const Card(
                  child: Padding(
                    padding: EdgeInsets.all(15),
                    child: Row(
                      children: [
                        Icon(
                          Icons.check_circle,
                          color: Colors.green,
                        ),
                        SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'Your report has been sent to the '
                            'university administrator for review.',
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],

              const SizedBox(height: 12),

              Text(
                'Reports are reviewed by the university administrator.',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
