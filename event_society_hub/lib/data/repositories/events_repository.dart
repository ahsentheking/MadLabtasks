
import '../sample_data.dart';

abstract class EventsRepository {
  Stream<List<EventSample>> watchAll();

  Stream<List<EventSample>> watchBySociety(String societyId);

  Future<void> add(EventSample event);

  Future<void> update(String eventId, EventSample event);

  Future<void> delete(String eventId);
}
