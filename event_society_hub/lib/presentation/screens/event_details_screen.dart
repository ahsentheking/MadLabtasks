
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../../data/sample_data.dart';
import '../../data/repositories/event_registration_repository.dart';

class EventDetailsScreen extends StatefulWidget {
  final EventSample event;

  const EventDetailsScreen({
    super.key,
    required this.event,
  });

  @override
  State<EventDetailsScreen> createState() =>
      _EventDetailsScreenState();
}

class _EventDetailsScreenState extends State<EventDetailsScreen> {
  final EventRegistrationRepository _repository =
      EventRegistrationRepository();

  bool _isLoading = true;
  bool _isRegistering = false;
  bool _isRegistered = false;
  String? _registrationError;

  @override
  void initState() {
    super.initState();
    _checkRegistration();
  }

  Future<void> _checkRegistration() async {
    final eventId = widget.event.id;

    if (eventId == null || eventId.isEmpty) {
      setState(() {
        _isLoading = false;
        _registrationError = 'Invalid event ID.';
      });
      return;
    }

    try {
      final registered =
          await _repository.isRegistered(eventId);

      if (!mounted) return;

      setState(() {
        _isRegistered = registered;
        _isLoading = false;
        _registrationError = null;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _isLoading = false;
        _registrationError = e.toString();
      });
    }
  }

  Future<void> _registerForEvent() async {
    final eventId = widget.event.id;

    if (eventId == null || eventId.isEmpty) {
      _showMessage('Invalid event ID.');
      return;
    }

    setState(() {
      _isRegistering = true;
    });

    try {
      await _repository.registerForEvent(eventId);

      if (!mounted) return;

      setState(() {
        _isRegistered = true;
        _isRegistering = false;
      });

      _showMessage(
        'Successfully registered for this event!',
      );
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _isRegistering = false;
      });

      _showMessage(
        e.toString().replaceFirst('Exception: ', ''),
      );
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final event = widget.event;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Event Details'),
        centerTitle: true,
      ),

      body: StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
        stream: event.id == null
            ? null
            : FirebaseFirestore.instance
                .collection('events')
                .doc(event.id)
                .snapshots(),

        builder: (context, snapshot) {
          int availableSeats = event.availableSeats;

          if (snapshot.hasData && snapshot.data!.exists) {
            final data = snapshot.data!.data();

            availableSeats =
                (data?['availableSeats'] as num?)
                        ?.toInt() ??
                    event.availableSeats;
          }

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
                    // Event poster
                    Container(
                      height: 220,
                      width: double.infinity,
                      clipBehavior: Clip.antiAlias,
                      decoration: BoxDecoration(
                        color: colors.primaryContainer,
                        borderRadius: BorderRadius.circular(16),
                      ),

                      child: event.posterBytes != null
                          ? Image.memory(
                              event.posterBytes!,
                              fit: BoxFit.cover,
                              width: double.infinity,
                              errorBuilder: (
                                context,
                                error,
                                stackTrace,
                              ) {
                                return Icon(
                                  event.icon,
                                  size: 75,
                                  color: colors.onPrimaryContainer,
                                );
                              },
                            )
                          : Icon(
                              event.icon,
                              size: 75,
                              color: colors.onPrimaryContainer,
                            ),
                    ),

                    const SizedBox(height: 16),

                    // Category
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Chip(
                        label: Text(event.category),
                        backgroundColor:
                            colors.secondaryContainer,
                      ),
                    ),

                    const SizedBox(height: 8),

                    // Event title
                    Text(
                      event.title,
                      style: theme.textTheme.headlineSmall
                          ?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 16),

                    // Event information
                    _infoRow(
                      context,
                      Icons.calendar_month,
                      event.date,
                    ),

                    _infoRow(
                      context,
                      Icons.access_time,
                      event.time,
                    ),

                    _infoRow(
                      context,
                      Icons.location_on_outlined,
                      event.location,
                    ),

                    _infoRow(
                      context,
                      Icons.groups_outlined,
                      event.society,
                    ),

                    // REAL-TIME AVAILABLE SEATS
                    _infoRow(
                      context,
                      Icons.event_seat_outlined,
                      '$availableSeats seats available',
                    ),

                    const SizedBox(height: 24),

                    // Description
                    Text(
                      'About This Event',
                      style: theme.textTheme.titleLarge
                          ?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 8),

                    Text(
                      event.description,
                      style: theme.textTheme.bodyLarge?.copyWith(
                        height: 1.6,
                        color: colors.onSurfaceVariant,
                      ),
                    ),

                    const SizedBox(height: 24),

                    // Registration button
                    if (_isLoading)
                      const Center(
                        child: CircularProgressIndicator(),
                      )

                    else if (_isRegistered)
                      SizedBox(
                        height: 50,
                        child: ElevatedButton.icon(
                          onPressed: null,
                          icon: const Icon(Icons.check_circle),
                          label: const Text(
                            'Already Registered',
                          ),
                        ),
                      )

                    else if (availableSeats <= 0)
                      SizedBox(
                        height: 50,
                        child: ElevatedButton(
                          onPressed: null,
                          child: const Text('Fully Booked'),
                        ),
                      )

                    else
                      SizedBox(
                        height: 50,
                        child: ElevatedButton(
                          onPressed: _isRegistering
                              ? null
                              : _registerForEvent,

                          child: _isRegistering
                              ? const SizedBox(
                                  height: 22,
                                  width: 22,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Text(
                                  'Register for Event',
                                ),
                        ),
                      ),

                    // Registration error
                    if (_registrationError != null) ...[
                      const SizedBox(height: 8),

                      Text(
                        _registrationError!,
                        style: TextStyle(
                          color: colors.error,
                        ),
                        textAlign: TextAlign.center,
                      ),

                      TextButton(
                        onPressed: _checkRegistration,
                        child: const Text('Try Again'),
                      ),
                    ],

                    const SizedBox(height: 16),

                    // Report event
                    OutlinedButton.icon(
  onPressed: () {
    context.push(
      '/report-event',
      extra: event,
    );
  },
  icon: const Icon(Icons.report_outlined),
  label: const Text('Report Event'),
  style: OutlinedButton.styleFrom(
    minimumSize: const Size(double.infinity, 48),
  ),
),

                    const SizedBox(height: 16),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _infoRow(
    BuildContext context,
    IconData icon,
    String text,
  ) {
    final colors = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(
            icon,
            color: colors.primary,
            size: 22,
          ),

          const SizedBox(width: 12),

          Expanded(
            child: Text(
              text,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
        ],
      ),
    );
  }
}
