q# Event & Society Hub

**Team Members:**
- Abdul Rehman
- Rafay Sultan
- Ahsan Rasheed

**Semester:** 8th

## 1. Project Introduction

Event & Society Hub is a Flutter-based application designed to help students explore university events and manage event-related activities.

Students can view events, search and filter events, save favourite events, and explore event details. Society administrators can create and manage events.

## 2. Technologies Used

- Flutter
- Dart
- Riverpod (State Management)
- GoRouter (Navigation)

## 3. Main Features

### Student Features
- View available university events.
- Search events by name.
- Filter events by category.
- View detailed event information.
- Add and remove favourite events.
- View favourite events in My Events.
- Responsive student home screen.

### Society Admin Features
- Create new events.
- Enter event title and description.
- Select event category.
- Choose event date.
- Enter event location.
- Set maximum participants.
- Delete events with confirmation.

### Form Validation
- Required fields cannot be empty.
- Event date must be selected.
- Participant limit must be a valid positive number.
- Error messages are displayed for invalid input.

### Responsive Design
The application layout has been tested at the following screen widths:

| Device | Screen Width |
|---|---:|
| Mobile | 360 px |
| Tablet | 600 px |
| Desktop | 1000 px |

## 4. Screens Included

- Login Screen
- Signup Screen
- Student Home Screen
- Event Details Screen
- Create Event Screen
- My Favourite Events Screen

## 5. Screenshots

Add screenshots of your application in this section.

Suggested screenshots:
- Login Screen
- Student Home Screen
- Event Details Screen
- Create Event Screen
- Favourite Events Screen
- Mobile Responsive Layout
- Desktop Responsive Layout

You can create a folder named `screenshots` in the project directory and place your screenshots there.

## 6. How to Run the Project

Make sure Flutter is installed on your computer.

Open the project folder in the terminal and run:

```bash
flutter pub get
```

Run the application in Chrome:

```bash
flutter run -d chrome
```

Check the project for errors:

```bash
flutter analyze
```

## 7. Project Structure

```text
lib/
├── data/
├── presentation/
│   ├── screens/
│   └── widgets/
└── main.dart
```

## 8. State Management

Riverpod is used to manage event data and update the application interface when events are added, deleted, or marked as favourites.

## 9. Conclusion

Event & Society Hub provides a simple and responsive platform for university students to explore and manage events. The application focuses on easy navigation, event management, form validation, and responsive user interface design.
