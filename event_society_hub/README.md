
# Event & Society Hub

A Flutter-based university event and society management application developed as part of the CS442 Mobile Application Development course.

## Team Members

| Name | Semester |
|---|---|
| Abdul Rehman | 8th |
| Rafay Sultan | 8th |
| Ahsan Rasheed | 8th |

## Project Overview

Event & Society Hub provides a platform for university students and administrators to explore university societies, discover events, manage event registrations, view attendance QR codes, and manage university activities.

The application includes student, society administrator, and super administrator interfaces.

## Technologies Used

- Flutter
- Dart
- Riverpod
- GoRouter
- QR Flutter
- Mobile Scanner

## Main Features

- Student login and signup screens
- Student dashboard
- Browse and explore university societies
- View event details
- Create and edit events
- Manage university events
- Report events
- Manage users and society applications
- QR code generation and scanning
- Attendance management and reports
- Student profile and settings
- Notifications

## Event Map

The following table describes the user actions available on each screen and their expected responses.

| Screen | User Action | Expected Result |
|---|---|---|
| Login | Tap Login | Navigate to Student Home |
| Login | Tap Sign Up | Open Signup Screen |
| Login | Tap Forgot Password | Display recovery message |
| Signup | Tap Create Account | Display demo account message and return to Login |
| Signup | Tap Login | Navigate to Login |
| Student Home | Search events | Filter events by title or society |
| Student Home | Select category | Filter events by category |
| Student Home | Tap event | Open Event Details |
| Event Details | Tap Register | Display registration message |
| Event Details | Tap Report Event | Open Report Event Screen |
| Create Event | Enter event details and save | Validate and add event |
| Edit Event | Update event details | Update selected event |
| Society Admin Dashboard | Tap Edit | Open event editing screen |
| Society Admin Dashboard | Tap Delete | Confirm and delete event |
| Society Admin Dashboard | Tap Quick Action | Navigate to the selected management screen |
| Super Admin Dashboard | Tap Review | Display review message |
| Reported Events | Tap report | Open Report Details |
| Reported Events | Dismiss or Remove | Update the report list |
| Report Details | Change status | Update report status |
| User Management | Search users | Filter user list |
| User Management | Activate or Suspend | Change user status |
| Society Applications | Approve or Reject | Update application status |
| Society Applications | View Details | Open Application Details |
| Society Admin Management | Activate or Suspend | Change admin status |
| Application Details | Approve or Reject | Update application status |
| QR Scanner | Scan QR code | Display scanned information |
| QR Scanner | Scan Again | Restart scanner |
| Attendance Management | Mark Present | Update attendance status |
| Attendance Report | View report | Display attendance summary |
| Student Profile | Tap Edit Profile | Open Edit Profile |
| Student Profile | Tap My Events | Open registered events |
| Student Profile | Tap Settings | Open Settings |
| Student Profile | Tap Help & Support | Open Help & Support |
| Student Profile | Tap Logout | Navigate to Login |
| Edit Profile | Save Changes | Display success message |
| My Events | View QR Code | Open My QR Code |
| My Events | Cancel Registration | Confirm cancellation |
| Settings | Change settings | Update available local settings |
| Help & Support | Use support options | Display available help actions |
| My QR Code | Select event | Display selected event QR code |
| Notifications | Tap notification | Mark notification as read |
| Notifications | Tap Read All | Mark all notifications as read |
| Societies | Tap society | Open Society Details |
| Societies | Tap Join Society | Display join request message |

## Layout and Responsiveness

The application follows a consistent layout approach:

- SafeArea is used to protect content from system UI.
- Main content is centered using Align.
- Content width is limited to 600 pixels on wider screens.
- Consistent spacing is used throughout the application.
- Theme-based typography and colors are used.
- Scrollable layouts are used for longer screens.
- Cards and buttons provide consistent visual styling.

## Shared State Management

Riverpod is used to manage the shared event list.

The EventsNotifier supports:

- Adding events
- Updating events
- Deleting events
- Watching event state across screens

## Running the Project

1. Install Flutter SDK.
2. Clone or download this repository.
3. Open the project in VS Code.
4. Run the following commands:

```bash
flutter pub get
flutter run
```

## Project Note

This is an academic demonstration project. Some features use sample data and local state rather than a live backend or authentication service.
