import 'package:go_router/go_router.dart';
import 'package:flutter/material.dart';
import '../presentation/screens/student_profile_screen.dart';
import '../presentation/screens/society_admin_dashboard_screen.dart';
import '../presentation/screens/super_admin_dashboard_screen.dart';
import '../presentation/screens/edit_profile_screen.dart';
import '../presentation/screens/login_screen.dart';
import '../presentation/screens/signup_screen.dart';
import '../presentation/screens/student_home_screen.dart';
import '../presentation/screens/event_details_screen.dart';
import '../presentation/screens/create_event_screen.dart';
import '../presentation/screens/societies_screen.dart';
import '../presentation/screens/society_details_screen.dart';
import '../presentation/screens/my_events_screen.dart';
import '../presentation/screens/my_qr_code_screen.dart';
import '../presentation/screens/notifications_screen.dart';
import '../presentation/screens/qr_scanner_screen.dart';
import '../presentation/screens/report_event_screen.dart';
import '../presentation/screens/attendance_management_screen.dart';
import '../presentation/screens/attendance_report_screen.dart';
import '../presentation/screens/reported_events_screen.dart';
import '../presentation/screens/report_details_screen.dart';
import '../presentation/screens/society_admin_management_screen.dart';
import '../presentation/screens/user_management_screen.dart';
import '../presentation/screens/society_applications_screen.dart';
import '../presentation/screens/application_details_screen.dart';
import '../presentation/screens/approved_societies_screen.dart';
import '../data/sample_data.dart';
import '../presentation/screens/request_society_screen.dart';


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

// Create New Event Screen & Edit event
GoRoute(
  path: '/create-event',
  builder: (context, state) {
    final event = state.extra as EventSample?;

    return CreateEventScreen(
      event: event,
    );
  },
),
GoRoute(
  path: '/societies',
  builder: (context, state) => const SocietiesScreen(),
),

   
// Event Details Screen
GoRoute(
  path: '/event',
  builder: (context, state) {
    final event = state.extra as EventSample?;

    if (event == null) {
      return const Scaffold(
        body: Center(
          child: Text('Event not found'),
        ),
      );
    }

    return EventDetailsScreen(
      event: event,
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

    // My Events Screen
    GoRoute(
  path: '/my-events',
  builder: (context, state) =>
      const MyEventsScreen(),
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

//  Society Details Screen
GoRoute(
  path: '/society-details/:name',
  builder: (context, state) {
    final name = state.pathParameters['name']!;

    return SocietyDetailsScreen(
      societyName: name,
    );
  },
),

//  show qr code screen
GoRoute(
  path: '/my-qr-code',
  builder: (context, state) {
    final eventId = state.extra as String?;

    if (eventId == null || eventId.isEmpty) {
      return const Scaffold(
        body: Center(
          child: Text('Event ID is missing.'),
        ),
      );
    }

    return MyQrCodeScreen(eventId: eventId);
  },
),
// qr scan by admin screen

GoRoute(
  path: '/qr-scanner',
  builder: (context, state) =>
      const QrScannerScreen(),
),

// notification screen

GoRoute(
  path: '/notifications',
  builder: (context, state) =>
      const NotificationsScreen(),
),

// report an event sreen
GoRoute(
  path: '/report-event',
  builder: (context, state) {
    final event = state.extra is EventSample
        ? state.extra as EventSample
        : null;

    return ReportEventScreen(event: event);
  },
),

// Reported-events
GoRoute(
  path: '/reported-events',
  builder: (context, state) =>
      const ReportedEventsScreen(),
),

// Report-details
GoRoute(
  path: '/report-details',
  builder: (context, state) =>
      const ReportDetailsScreen(),
),

// atendence mangment
GoRoute(
  path: '/attendance-management',
  builder: (context, state) {
    return AttendanceManagementScreen(
      initialEventId: state.extra as String?,
    );
  },
),

// Attendance-report
GoRoute(
  path: '/attendance-report',
  builder: (context, state) =>
      const AttendanceReportScreen(),
),

//society-admin-management
GoRoute(
  path: '/society-admin-management',
  builder: (context, state) =>
      const SocietyAdminManagementScreen(),
),

// User-management
GoRoute(
  path: '/user-management',
  builder: (context, state) =>
      const UserManagementScreen(),
),


GoRoute(
  path: '/society-applications',
  builder: (context, state) =>
      const SocietyApplicationsScreen(),
),

GoRoute(
  path: '/application-details',
  builder: (context, state) =>
      const ApplicationDetailsScreen(),
),


GoRoute(
  path: '/approved-societies',
  builder: (context, state) =>
      const ApprovedSocietiesScreen(),
),


// Request to create a new society
GoRoute(
  path: '/request-society',
  builder: (context, state) =>
      const RequestSocietyScreen(),
),



  ],
);
