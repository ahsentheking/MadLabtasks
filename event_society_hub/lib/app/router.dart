
// import 'package:go_router/go_router.dart';
// import '../presentation/screens/student_profile_screen.dart';
// import '../presentation/screens/society_admin_dashboard_screen.dart';
// import '../presentation/screens/super_admin_dashboard_screen.dart';
// import '../presentation/screens/edit_profile_screen.dart';
// import '../data/sample_data.dart';
// import 'package:flutter/material.dart';
// import '../presentation/screens/login_screen.dart';
// import '../presentation/screens/signup_screen.dart';
// import '../presentation/screens/student_home_screen.dart';
// import '../presentation/screens/event_details_screen.dart';
// import '../presentation/screens/create_event_screen.dart';
// import '../presentation/screens/societies_screen.dart';


import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';


import '../presentation/screens/student_home_screen.dart';
import '../presentation/screens/event_details_screen.dart';
import '../presentation/screens/login_screen.dart';
import '../presentation/screens/signup_screen.dart';
import '../presentation/screens/create_event_screen.dart';
import '../presentation/screens/societies_screen.dart';
import '../presentation/screens/student_profile_screen.dart';
import '../presentation/screens/edit_profile_screen.dart';
import '../presentation/screens/society_admin_dashboard_screen.dart';
import '../presentation/screens/super_admin_dashboard_screen.dart';

final appRouter = GoRouter(
  initialLocation: '/login',

  routes: [

    // Login Screen
    GoRoute(
      path: '/login',
      builder: (context, state) =>
          const LoginScreen(),
    ),

    // Signup Screen
    GoRoute(
      path: '/signup',
      builder: (context, state) =>
          const SignupScreen(),
    ),

    // Student Home Screen
    GoRoute(
      path: '/',
      builder: (context, state) =>
          const StudentHomeScreen(),
    ),

// Society Admin Dashboard
GoRoute(
  path: '/society-admin',
  builder: (context, state) =>
      const SocietyAdminDashboardScreen(),
),

// Super Admin Dashboard
GoRoute(
  path: '/super-admin',
  builder: (context, state) =>
      const SuperAdminDashboardScreen(),
),

// Create New Event Screen
GoRoute(
  path: '/create-event',
  builder: (context, state) =>
      const CreateEventScreen(),
),

GoRoute(
  path: '/societies',
  builder: (context, state) => const SocietiesScreen(),
),

    // Event Details Screen
   GoRoute(
  path: '/event/:id',
  builder: (context, state) {

    final id = int.parse(
      state.pathParameters['id']!,
    );

    return EventDetailsScreen(
      eventId: id,
    );
  },
),




    // Student Profile Screen
    GoRoute(
      path: '/profile',
      builder: (context, state) =>
          const StudentProfileScreen(),
    ),

    // Edit Profile Screen
    GoRoute(
      path: '/edit-profile',
      builder: (context, state) =>
          const EditProfileScreen(),
    ),

    // My Events placeholder
    GoRoute(
      path: '/my-events',
      builder: (context, state) => Scaffold(
        appBar: AppBar(title: const Text('My Events')),
        body: const Center(
          child: Text('My Registered Events'),
        ),
      ),
    ),

    // Settings placeholder
    GoRoute(
      path: '/settings',
      builder: (context, state) => Scaffold(
        appBar: AppBar(title: const Text('Settings')),
        body: const Center(
          child: Text('Application Settings'),
        ),
      ),
    ),



    
  ],
);
