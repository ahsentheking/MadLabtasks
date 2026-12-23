
import 'package:flutter/material.dart';
import 'dart:typed_data';

class EventSample {
  final String? id;
  final String? societyId;
  final String title;
  final String date;
  final String time;
  final String society;
  final String category;
  final String location;
  final String description;
  final int availableSeats;
  final IconData icon;
  final Uint8List? posterBytes;

  const EventSample({
    this.id,
    this.societyId,
    required this.title,
    required this.date,
    required this.time,
    required this.society,
    required this.category,
    required this.location,
    required this.description,
    required this.availableSeats,
    required this.icon,
    this.posterBytes,
  });
}

const List<EventSample> sampleEvents = [
  EventSample(
    title: 'Coding Competition',
    date: '25 December 2026',
    time: '10:00 AM',
    society: 'Computer Science Society',
    category: 'Technology',
    location: 'University Auditorium',
    description:
        'Join our exciting coding competition and test your programming skills. '
        'Compete with talented students, solve challenging problems and win exciting prizes.',
    availableSeats: 45,
    icon: Icons.computer,
  ),
  EventSample(
    title: 'Annual Sports Gala',
    date: '28 December 2026',
    time: '09:00 AM',
    society: 'Sports Society',
    category: 'Sports',
    location: 'University Sports Ground',
    description:
        'Participate in our annual sports gala featuring cricket, football, badminton '
        'and many other exciting competitions.',
    availableSeats: 60,
    icon: Icons.sports_cricket,
  ),
  EventSample(
    title: 'Photography Workshop',
    date: '30 December 2026',
    time: '11:00 AM',
    society: 'Media Society',
    category: 'Education',
    location: 'Media Department',
    description:
        'Learn photography techniques, camera settings and creative photo editing '
        'from experienced photographers.',
    availableSeats: 25,
    icon: Icons.camera_alt,
  ),
  EventSample(
    title: 'Musical Night',
    date: '02 January 2027',
    time: '06:00 PM',
    society: 'Music Society',
    category: 'Entertainment',
    location: 'University Main Hall',
    description:
        'Enjoy a memorable musical evening featuring live performances and '
        'entertainment from talented university students.',
    availableSeats: 80,
    icon: Icons.music_note,
  ),
];
