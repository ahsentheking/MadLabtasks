import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class SocietyAdminDashboardScreen extends StatelessWidget {
  const SocietyAdminDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Society Dashboard'), centerTitle: true),

      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'Welcome, Society Admin!',
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),

          const SizedBox(height: 8),

          const Text('Manage your society and events from here.'),

          const SizedBox(height: 20),

          // Society Information
          Card(
            child: ListTile(
              leading: const CircleAvatar(child: Icon(Icons.groups)),
              title: const Text('Computer Science Society'),
              subtitle: const Text('Approved Society'),
            ),
          ),

          const SizedBox(height: 20),

          // Statistics Heading
          const Text(
            'Overview',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),

          const SizedBox(height: 10),

          // Statistics
          const Card(
            child: ListTile(
              leading: Icon(Icons.event, color: Colors.blue),
              title: Text('Total Events'),
              trailing: Text('12'),
            ),
          ),

          const Card(
            child: ListTile(
              leading: Icon(Icons.people, color: Colors.green),
              title: Text('Registrations'),
              trailing: Text('250'),
            ),
          ),

          const Card(
            child: ListTile(
              leading: Icon(Icons.check_circle, color: Colors.orange),
              title: Text('Attendance'),
              trailing: Text('180'),
            ),
          ),

          const SizedBox(height: 20),

          // Create Event Button
          ElevatedButton.icon(
            onPressed: () {
              context.push('/create-event');
            },
            icon: const Icon(Icons.add),
            label: const Text('Create New Event'),
          ),
          const SizedBox(height: 20),

          // Manage Events
          const Text(
            'Manage Events',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),

          const SizedBox(height: 10),

          Card(
            child: ListTile(
              leading: const Icon(Icons.computer),
              title: const Text('Coding Competition'),
              subtitle: const Text('25 December 2026'),
              trailing: const Icon(Icons.arrow_forward_ios),
              onTap: () {},
            ),
          ),

          Card(
            child: ListTile(
              leading: const Icon(Icons.code),
              title: const Text('Programming Workshop'),
              subtitle: const Text('28 December 2026'),
              trailing: const Icon(Icons.arrow_forward_ios),
              onTap: () {},
            ),
          ),
        ],
      ),
    );
  }
}
