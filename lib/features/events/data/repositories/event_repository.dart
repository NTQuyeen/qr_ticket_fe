import '../datasources/event_remote_data_source.dart';
import '../models/event.dart';
import '../models/event_category.dart';
import '../models/event_request.dart';
import 'dart:typed_data';

class EventRepository {
  final EventRemoteDataSource _remoteDataSource;

  EventRepository(this._remoteDataSource);

  // Public events
  Future<List<Event>> getEvents({
    String? keyword,
    int? categoryId,
    String? timeFilter,
    String? priceType,
    String? sortBy,
  }) {
    return _remoteDataSource.getEvents(
      keyword: keyword,
      categoryId: categoryId,
      timeFilter: timeFilter,
      priceType: priceType,
      sortBy: sortBy,
    );
  }

  Future<Event> getEventById(int id) {
    return _remoteDataSource.getEventById(id);
  }

  Future<List<Event>> getEventsByCategory(int categoryId) {
    return _remoteDataSource.getEventsByCategory(categoryId);
  }

  // Categories
  Future<List<EventCategory>> getCategories() {
    return _remoteDataSource.getCategories();
  }

  // Organizer events
  Future<List<Event>> getMyEvents() {
    return _remoteDataSource.getMyEvents();
  }

  Future<Event> getMyEventById(int eventId) {
    return _remoteDataSource.getMyEventById(eventId);
  }

  Future<Event> createEvent(EventRequest request) {
    return _remoteDataSource.createEvent(request);
  }

  Future<Event> updateEvent(int eventId, EventRequest request) {
    return _remoteDataSource.updateEvent(eventId, request);
  }

  Future<void> deleteEvent(int eventId) {
    return _remoteDataSource.deleteEvent(eventId);
  }

  Future<Event> publishEvent(int eventId) {
    return _remoteDataSource.publishEvent(eventId);
  }

  Future<Event> cancelEvent(int eventId) {
    return _remoteDataSource.cancelEvent(eventId);
  }

  Future<String> uploadEventImage({
    required Uint8List bytes,
    required String fileName,
  }) {
    return _remoteDataSource.uploadEventImage(bytes: bytes, fileName: fileName);
  }
}
