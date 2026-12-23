
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class ReportedEventsScreen extends StatelessWidget {
  const ReportedEventsScreen({super.key});

  static final FirebaseFirestore _firestore =
      FirebaseFirestore.instance;

  Future<DocumentSnapshot<Map<String, dynamic>>?> _loadEvent(
    String? eventId,
  ) async {
    if (eventId == null || eventId.isEmpty) {
      return null;
    }

    return _firestore.collection('events').doc(eventId).get();
  }

  Future<void> _updateReport(
    BuildContext context,
    String reportId,
    String status,
  ) async {
    try {
      final uid = FirebaseAuth.instance.currentUser?.uid;

      await _firestore.collection('reported_events').doc(reportId).update({
        'status': status,
        'reviewedBy': uid,
        'reviewedAt': FieldValue.serverTimestamp(),
      });

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Report ${status.toLowerCase()} successfully.'),
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error updating report: $e')),
        );
      }
    }
  }

  Future<void> _removeEvent(
    BuildContext context,
    String reportId,
    String? eventId,
  ) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Remove Event?'),
        content: const Text(
          'Are you sure you want to remove this event? '
          'This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Remove'),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    try {
      final uid = FirebaseAuth.instance.currentUser?.uid;

      final batch = _firestore.batch();

      // Delete the original event if it exists.
      if (eventId != null && eventId.isNotEmpty) {
        final eventRef = _firestore.collection('events').doc(eventId);
        batch.delete(eventRef);
      }

      // Update the report status.
      final reportRef =
          _firestore.collection('reported_events').doc(reportId);

      batch.update(reportRef, {
        'status': 'removed',
        'reviewedBy': uid,
        'reviewedAt': FieldValue.serverTimestamp(),
      });

      await batch.commit();

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Event removed and report updated successfully.'),
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error removing event: $e')),
        );
      }
    }
  }

  void _showReportDetails(
    BuildContext context,
    Map<String, dynamic> report,
  ) {
    final eventId = report['eventId']?.toString();

    showDialog(
      context: context,
      builder: (dialogContext) {
        return Dialog(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 500),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: FutureBuilder<
                  DocumentSnapshot<Map<String, dynamic>>?>(
                future: _loadEvent(eventId),
                builder: (context, snapshot) {
                  final event = snapshot.data?.data();

                  return SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          children: [
                            const Expanded(
                              child: Text(
                                'Reported Event Details',
                                style: TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            IconButton(
                              onPressed: () =>
                                  Navigator.pop(dialogContext),
                              icon: const Icon(Icons.close),
                            ),
                          ],
                        ),
                        const Divider(),

                        const Text(
                          'EVENT INFORMATION',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Colors.blue,
                          ),
                        ),
                        const SizedBox(height: 12),

                        if (snapshot.connectionState ==
                            ConnectionState.waiting)
                          const Center(
                            child: CircularProgressIndicator(),
                          )
                        else if (event != null) ...[
                          _detailRow(
                            'Event Name',
                            event['title']?.toString() ??
                                report['eventName']?.toString() ??
                                'Unknown',
                          ),
                          _detailRow(
                            'Society',
                            event['society']?.toString() ?? 'N/A',
                          ),
                          _detailRow(
                            'Category',
                            event['category']?.toString() ?? 'N/A',
                          ),
                          _detailRow(
                            'Date',
                            event['date']?.toString() ?? 'N/A',
                          ),
                          _detailRow(
                            'Time',
                            event['time']?.toString() ?? 'N/A',
                          ),
                          _detailRow(
                            'Location',
                            event['location']?.toString() ?? 'N/A',
                          ),
                          _detailRow(
                            'Available Seats',
                            event['availableSeats']?.toString() ?? 'N/A',
                          ),
                          const SizedBox(height: 10),
                          const Text(
                            'Event Description',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 5),
                          Text(
                            event['description']?.toString() ??
                                'No description available.',
                          ),
                        ] else ...[
                          _detailRow(
                            'Event Name',
                            report['eventName']?.toString() ?? 'Unknown',
                          ),
                          const Text(
                            'The original event could not be found. '
                            'It may have been deleted or was not present '
                            'when the report was submitted.',
                            style: TextStyle(color: Colors.orange),
                          ),
                        ],

                        const Divider(height: 30),

                        const Text(
                          'REPORT INFORMATION',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Colors.red,
                          ),
                        ),
                        const SizedBox(height: 12),
                        _detailRow(
                          'Reason',
                          report['reason']?.toString() ?? 'N/A',
                        ),
                        _detailRow(
                          'Additional Details',
                          report['details']?.toString() ?? 'N/A',
                        ),

                        const Divider(height: 30),

                        const Text(
                          'REPORTER INFORMATION',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Colors.blue,
                          ),
                        ),
                        const SizedBox(height: 12),
                        _detailRow(
                          'Name',
                          report['reporterName']?.toString() ?? 'N/A',
                        ),
                        _detailRow(
                          'Email',
                          report['reporterEmail']?.toString() ?? 'N/A',
                        ),
                        _detailRow(
                          'User ID',
                          report['reporterUid']?.toString() ?? 'N/A',
                        ),

                        const SizedBox(height: 15),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: () =>
                                Navigator.pop(dialogContext),
                            child: const Text('Close'),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ),
        );
      },
    );
  }

  static Widget _detailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 9),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 115,
            child: Text(
              '$label:',
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }

  Widget _statCard(String title, int count, Color color) {
    return Expanded(
      child: Card(
        child: Padding(
          padding: const EdgeInsets.symmetric(
            vertical: 18,
            horizontal: 8,
          ),
          child: Column(
            children: [
              Text(
                count.toString(),
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                title,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 12),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Color _statusColor(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return Colors.orange;
      case 'dismissed':
        return Colors.green;
      case 'removed':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Reported Events'),
        centerTitle: true,
      ),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: _firestore
            .collection('reported_events')
            .orderBy('createdAt', descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: Text('Error loading reports: ${snapshot.error}'),
            );
          }

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final reports = snapshot.data?.docs ?? [];

          final total = reports.length;
          final pending = reports.where(
            (r) => r.data()['status'] == 'pending',
          ).length;
          final dismissed = reports.where(
            (r) => r.data()['status'] == 'dismissed',
          ).length;
          final removed = reports.where(
            (r) => r.data()['status'] == 'removed',
          ).length;

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: [
                    _statCard('Total', total, Colors.blue),
                    _statCard('Pending', pending, Colors.orange),
                    _statCard('Dismissed', dismissed, Colors.green),
                    _statCard('Removed', removed, Colors.red),
                  ],
                ),
              ),
              const Divider(),

              Expanded(
                child: reports.isEmpty
                    ? const Center(
                        child: Text(
                          'No reported events found.',
                          style: TextStyle(fontSize: 16),
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.all(12),
                        itemCount: reports.length,
                        itemBuilder: (context, index) {
                          final doc = reports[index];
                          final report = doc.data();

                          final status =
                              report['status']?.toString() ?? 'pending';

                          return Card(
                            margin: const EdgeInsets.only(bottom: 14),
                            child: Padding(
                              padding: const EdgeInsets.all(15),
                              child: Column(
                                crossAxisAlignment:
                                    CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      const Icon(
                                        Icons.report_problem,
                                        color: Colors.red,
                                        size: 28,
                                      ),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: Text(
                                          report['eventName']?.toString() ??
                                              'Unknown Event',
                                          style: const TextStyle(
                                            fontSize: 17,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                      Chip(
                                        label: Text(
                                          status.toUpperCase(),
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 10,
                                          ),
                                        ),
                                        backgroundColor:
                                            _statusColor(status),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 12),

                                  Text(
                                    'Reported by: ${report['reporterName'] ?? 'Unknown'}',
                                  ),
                                  Text(
                                    'Email: ${report['reporterEmail'] ?? 'N/A'}',
                                  ),
                                  Text(
                                    'Reason: ${report['reason'] ?? 'N/A'}',
                                  ),
                                  const SizedBox(height: 8),

                                  Text(
                                    report['details']?.toString() ?? '',
                                    maxLines: 3,
                                    overflow: TextOverflow.ellipsis,
                                  ),

                                  const SizedBox(height: 14),

                                  SizedBox(
                                    width: double.infinity,
                                    child: OutlinedButton.icon(
                                      onPressed: () =>
                                          _showReportDetails(
                                        context,
                                        report,
                                      ),
                                      icon: const Icon(Icons.visibility),
                                      label: const Text(
                                        'View Full Event & Report Details',
                                      ),
                                    ),
                                  ),

                                  if (status == 'pending') ...[
                                    const SizedBox(height: 8),
                                    Row(
                                      children: [
                                        Expanded(
                                          child: OutlinedButton(
                                            onPressed: () =>
                                                _updateReport(
                                              context,
                                              doc.id,
                                              'dismissed',
                                            ),
                                            child: const Text('Dismiss'),
                                          ),
                                        ),
                                        const SizedBox(width: 10),
                                        Expanded(
                                          child: ElevatedButton.icon(
                                            style:
                                                ElevatedButton.styleFrom(
                                              backgroundColor: Colors.red,
                                              foregroundColor:
                                                  Colors.white,
                                            ),
                                            onPressed: () =>
                                                _removeEvent(
                                              context,
                                              doc.id,
                                              report['eventId']?.toString(),
                                            ),
                                            icon: const Icon(
                                              Icons.delete,
                                            ),
                                            label: const Text(
                                              'Remove Event',
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}
