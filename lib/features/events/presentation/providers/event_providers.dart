import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_exception.dart';
import '../../../../core/network/network_providers.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../data/datasources/event_remote_data_source.dart';
import '../../data/models/event.dart';
import '../../data/models/event_category.dart';
import '../../data/repositories/event_repository.dart';

import '../../../../features/organizer/data/models/organizer_event_statistics.dart';
import '../../../../features/organizer/data/repositories/organizer_event_statistics_repository.dart';

import '../../../../features/organizer/data/models/organizer_event_attendee.dart';
import '../../../../features/organizer/data/repositories/organizer_event_attendee_repository.dart';

final eventRemoteDataSourceProvider = Provider<EventRemoteDataSource>((ref) {
  final dio = ref.watch(dioProvider);
  return EventRemoteDataSource(dio);
});

final eventRepositoryProvider = Provider<EventRepository>((ref) {
  final dataSource = ref.watch(eventRemoteDataSourceProvider);
  return EventRepository(dataSource);
});

// Public events
final eventsProvider = FutureProvider<List<Event>>((ref) {
  final repository = ref.watch(eventRepositoryProvider);
  return repository.getEvents();
});

class EventFilter {
  const EventFilter({
    this.keyword = '',
    this.categoryId,
    this.timeFilter = 'ALL',
    this.priceType = 'ALL',
    this.sortBy = 'START_TIME_ASC',
  });

  final String keyword;
  final int? categoryId;
  final String timeFilter;
  final String priceType;
  final String sortBy;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is EventFilter &&
        other.keyword == keyword &&
        other.categoryId == categoryId &&
        other.timeFilter == timeFilter &&
        other.priceType == priceType &&
        other.sortBy == sortBy;
  }

  @override
  int get hashCode =>
      Object.hash(keyword, categoryId, timeFilter, priceType, sortBy);
}

final filteredEventsProvider = FutureProvider.autoDispose
    .family<List<Event>, EventFilter>((ref, filter) {
      final repository = ref.watch(eventRepositoryProvider);
      return repository.getEvents(
        keyword: filter.keyword,
        categoryId: filter.categoryId,
        timeFilter: filter.timeFilter,
        priceType: filter.priceType,
        sortBy: filter.sortBy,
      );
    });
final eventDetailProvider = FutureProvider.autoDispose.family<Event, int>((
  ref,
  eventId,
) {
  final repository = ref.watch(eventRepositoryProvider);
  return repository.getEventById(eventId);
});

final eventsByCategoryProvider = FutureProvider.autoDispose
    .family<List<Event>, int>((ref, categoryId) {
      final repository = ref.watch(eventRepositoryProvider);
      return repository.getEventsByCategory(categoryId);
    });

// Categories
final eventCategoriesProvider = FutureProvider<List<EventCategory>>((ref) {
  return ref.watch(eventRepositoryProvider).getCategories();
});

// Organizer events (scoped to active userId to prevent cross-account cache leak)
final myOrganizerEventsProvider = FutureProvider.autoDispose<List<Event>>((
  ref,
) async {
  final userId = ref.watch(authProvider.select((auth) => auth.value?.userId));
  if (userId == null) {
    return const [];
  }
  return ref.watch(eventRepositoryProvider).getMyEvents();
});

final organizerEventDetailProvider = FutureProvider.autoDispose
    .family<Event, int>((ref, eventId) async {
      final userId = ref.watch(
        authProvider.select((auth) => auth.value?.userId),
      );
      if (userId == null) {
        throw const ApiException('Bạn chưa đăng nhập.');
      }
      return ref.watch(eventRepositoryProvider).getMyEventById(eventId);
    });

// Event Statistics
final organizerEventStatisticsRepositoryProvider =
    Provider<OrganizerEventStatisticsRepository>((ref) {
      final dio = ref.watch(dioProvider);

      return OrganizerEventStatisticsRepository(dio);
    });

final organizerEventStatisticsProvider = FutureProvider.autoDispose
    .family<OrganizerEventStatistics, int>((ref, eventId) async {
      final userId = ref.watch(
        authProvider.select((auth) => auth.value?.userId),
      );
      if (userId == null) {
        throw const ApiException('Bạn chưa đăng nhập.');
      }
      final repository = ref.watch(organizerEventStatisticsRepositoryProvider);

      return repository.getStatistics(eventId);
    });

// Organizer - Event attendees
final organizerEventAttendeeRepositoryProvider =
    Provider<OrganizerEventAttendeeRepository>((ref) {
      final dio = ref.watch(dioProvider);

      return OrganizerEventAttendeeRepository(dio);
    });

final organizerEventAttendeesProvider = FutureProvider.autoDispose
    .family<List<OrganizerEventAttendee>, int>((ref, eventId) async {
      final userId = ref.watch(
        authProvider.select((auth) => auth.value?.userId),
      );
      if (userId == null) {
        return const [];
      }
      final repository = ref.watch(organizerEventAttendeeRepositoryProvider);

      return repository.getAttendees(eventId);
    });
