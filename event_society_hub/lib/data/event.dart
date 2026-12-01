
import 'package:flutter/material.dart';

class Event {
  final int id;
  final String title;
  final String description;
  final String category;
  final String date;
  final String time;
  final String society;
  final String location;
  final int availableSeats;
  final IconData icon;
  final bool isFavorite;

  Event({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.date,
    required this.time,
    required this.society,
    required this.location,
    required this.availableSeats,
    required this.icon,
    this.isFavorite = false,
  });
}
