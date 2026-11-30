
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'event.dart';
import 'sample_data.dart';

class EventsNotifier extends Notifier<List<Event>> {

  int _nextId = sampleEvents.length + 1;

  @override
  List<Event> build() {
    return [
      for (int i = 0; i < sampleEvents.length; i++)
        Event(
          id: i + 1,
          title: sampleEvents[i].title,
          description: sampleEvents[i].description,
          category: sampleEvents[i].category,
          date: sampleEvents[i].date,
          time: sampleEvents[i].time,
          society: sampleEvents[i].society,
          location: sampleEvents[i].location,
          availableSeats: sampleEvents[i].availableSeats,
          icon: sampleEvents[i].icon,
        ),
    ];
  }

  void addEvent({
    required String title,
    required String description,
    required String category,
    required String date,
    required String location,
    required int availableSeats,
  }) {
    final newEvent = Event(
      id: _nextId++,
      title: title,
      description: description,
      category: category,
      date: date,
      time: 'To be announced',
      society: 'Student Society',
      location: location,
      availableSeats: availableSeats,
      icon: Icons.event,
    );

    state = [...state, newEvent];
  }

  void removeEvent(int id) {
    state = state.where((event) => event.id != id).toList();
  }
}
