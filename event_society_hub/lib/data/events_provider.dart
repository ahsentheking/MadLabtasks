
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'event.dart';
import 'events_notifier.dart';

final eventsProvider =
    NotifierProvider<EventsNotifier, List<Event>>(
  EventsNotifier.new,
);
