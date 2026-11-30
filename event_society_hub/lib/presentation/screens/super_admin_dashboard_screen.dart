
import 'package:flutter/material.dart';

class SuperAdminDashboardScreen extends StatelessWidget {
  const SuperAdminDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Super Admin Dashboard'),
        centerTitle: true,
      ),

      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'Welcome, University Admin!',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 8),

          const Text(
            'Manage university societies, users and events.',
          ),

          const SizedBox(height: 20),

          // Overview
          const Text(
            'University Overview',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 10),

          const Card(
            child: ListTile(
              leading: Icon(Icons.groups, color: Colors.blue),
              title: Text('Total Societies'),
              trailing: Text('15'),
            ),
          ),

          const Card(
            child: ListTile(
              leading: Icon(Icons.people, color: Colors.green),
              title: Text('Total Students'),
              trailing: Text('1200'),
            ),
          ),

          const Card(
            child: ListTile(
              leading: Icon(Icons.event, color: Colors.orange),
              title: Text('Total Events'),
              trailing: Text('48'),
            ),
          ),

          const SizedBox(height: 20),

          // Society Applications
          const Text(
            'Society Applications',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 10),

          Card(
            child: ListTile(
              leading: const CircleAvatar(
                child: Icon(Icons.computer),
              ),
              title: const Text('AI Society'),
              subtitle: const Text('Status: Pending Approval'),
              trailing: TextButton(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Application review coming soon!'),
                    ),
                  );
                },
                child: const Text('Review'),
              ),
            ),
          ),

          Card(
            child: ListTile(
              leading: const CircleAvatar(
                child: Icon(Icons.camera_alt),
              ),
              title: const Text('Photography Society'),
              subtitle: const Text('Status: Pending Approval'),
              trailing: TextButton(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Application review coming soon!'),
                    ),
                  );
                },
                child: const Text('Review'),
              ),
            ),
          ),

          const SizedBox(height: 20),

          // Reports
          const Text(
            'Reported Events',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 10),

          Card(
            child: ListTile(
              leading: const Icon(
                Icons.report_problem,
                color: Colors.red,
              ),
              title: const Text('Suspicious Event'),
              subtitle: const Text('Reported by a student'),
              trailing: IconButton(
                icon: const Icon(Icons.visibility),
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Report details coming soon!'),
                    ),
                  );
                },
              ),
            ),
          ),

          const SizedBox(height: 20),

          // Management
          const Text(
            'Administration',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 10),

          Card(
            child: ListTile(
              leading: const Icon(Icons.manage_accounts),
              title: const Text('Manage Users'),
              trailing: const Icon(Icons.arrow_forward_ios),
              onTap: () {},
            ),
          ),

          Card(
            child: ListTile(
              leading: const Icon(Icons.apartment),
              title: const Text('Manage Societies'),
              trailing: const Icon(Icons.arrow_forward_ios),
              onTap: () {},
            ),
          ),
        ],
      ),
    );
  }
}
