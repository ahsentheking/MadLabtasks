
import 'package:flutter/material.dart';

class ApplicationDetailsScreen extends StatefulWidget {
  const ApplicationDetailsScreen({super.key});

  @override
  State<ApplicationDetailsScreen> createState() =>
      _ApplicationDetailsScreenState();
}

class _ApplicationDetailsScreenState
    extends State<ApplicationDetailsScreen> {
  String status = 'Pending';

  void updateStatus(String newStatus) {
    setState(() {
      status = newStatus;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Application $newStatus'),
      ),
    );
  }

  Widget detailRow(String title, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 115,
            child: Text(
              title,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                color: Colors.grey,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(
        title,
        style: Theme.of(context).textTheme.titleLarge?.copyWith(
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget informationCard(List<Widget> children) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: children,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final statusColor = status == 'Approved'
        ? Colors.green
        : status == 'Rejected'
            ? Colors.red
            : Colors.orange;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Application Details'),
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
                const SizedBox(height: 8),

                Center(
                  child: CircleAvatar(
                    radius: 38,
                    backgroundColor: Colors.blue.shade50,
                    child: const Icon(
                      Icons.groups,
                      size: 40,
                      color: Colors.blue,
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                Text(
                  'Photography Society',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 10),

                Center(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: statusColor.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      status,
                      style: TextStyle(
                        color: statusColor,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 28),

                sectionTitle('Applicant Information'),

                informationCard([
                  detailRow('Applicant', 'Ahmed Khan'),
                  const Divider(height: 1),
                  detailRow('Email', 'ahmed@example.com'),
                  const Divider(height: 1),
                  detailRow('Student ID', 'BSCS-2026-015'),
                ]),

                const SizedBox(height: 24),

                sectionTitle('Society Information'),

                informationCard([
                  detailRow(
                    'Society Name',
                    'Photography Society',
                  ),
                  const Divider(height: 1),
                  detailRow('Category', 'Arts and Media'),
                  const Divider(height: 1),
                  detailRow(
                    'Description',
                    'A student society dedicated to photography, '
                        'creative media, workshops and photography '
                        'competitions.',
                  ),
                  const Divider(height: 1),
                  detailRow('Submitted On', '18 December 2026'),
                ]),

                const SizedBox(height: 24),

                sectionTitle('Review Application'),

                if (status == 'Pending') ...[
                  SizedBox(
                    height: 48,
                    child: ElevatedButton.icon(
                      onPressed: () => updateStatus('Approved'),
                      icon: const Icon(Icons.check_circle_outline),
                      label: const Text('Approve Application'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        foregroundColor: Colors.white,
                      ),
                    ),
                  ),

                  const SizedBox(height: 12),

                  SizedBox(
                    height: 48,
                    child: ElevatedButton.icon(
                      onPressed: () => updateStatus('Rejected'),
                      icon: const Icon(Icons.cancel_outlined),
                      label: const Text('Reject Application'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                        foregroundColor: Colors.white,
                      ),
                    ),
                  ),
                ] else
                  Card(
                    child: const Padding(
                      padding: EdgeInsets.all(16),
                      child: Row(
                        children: [
                          Icon(
                            Icons.check_circle,
                            color: Colors.green,
                          ),
                          SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              'This application has already been reviewed.',
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
