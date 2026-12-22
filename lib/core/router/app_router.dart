import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/presentation/providers/auth_provider.dart';
import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/auth/presentation/screens/register_screen.dart';
import '../../features/events/presentation/screens/event_detail_screen.dart';

import '../../features/bookings/data/models/booking_response.dart';
import '../../features/bookings/presentation/screens/booking_result_screen.dart';
import '../../features/tickets/presentation/screens/ticket_qr_screen.dart';

import '../../features/bookings/presentation/screens/my_bookings_screen.dart';

import '../../features/checkin/presentation/screens/checkin_scanner_screen.dart';

import '../../features/organizer/presentation/screens/organizer_dashboard_screen.dart';
import '../../features/checkin/presentation/screens/checkin_history_screen.dart';

import '../../features/events/presentation/screens/event_form_screen.dart';

import '../../features/organizer/presentation/screens/organizer_event_statistics_screen.dart';
import '../../features/organizer/presentation/screens/organizer_event_attendees_screen.dart';
import '../../features/admin/presentation/screens/admin_category_management_screen.dart';
import '../../features/admin/presentation/screens/admin_organizer_management_screen.dart';
import '../../features/admin/presentation/screens/admin_participant_management_screen.dart';
import '../../features/admin/presentation/screens/admin_dashboard_screen.dart';
import '../../features/admin/presentation/screens/admin_event_management_screen.dart';
import '../../features/favorites/presentation/screens/favorite_events_screen.dart';
import '../../features/profile/presentation/screens/profile_screen.dart';
import '../../features/events/presentation/screens/participant_home_screen.dart';
import '../../features/tickets/presentation/screens/my_tickets_screen.dart';

import '../../features/payments/presentation/screens/payment_screen.dart';

final goRouterProvider = Provider<GoRouter>((ref) {
  final refresh = ValueNotifier<int>(0);
  ref.listen(authProvider, (previous, next) {
    refresh.value++;
  });
  final router = GoRouter(
    initialLocation: '/login',
    refreshListenable: refresh,
    redirect: (context, state) {
      final auth = ref.read(authProvider);
      final location = state.matchedLocation;

      if (auth.isLoading && !auth.hasValue) {
        return null;
      }
      final loggedIn = auth.value != null;
      final role = auth.value?.role.toUpperCase();
      final isParticipant = role == 'PARTICIPANT';
      final isOrganizer = role == 'ORGANIZER';
      final authRoute = location == '/login' || location == '/register';

      final publicEventRoute =
          location == '/events' || location.startsWith('/events');
      if (!loggedIn && !authRoute && !publicEventRoute) {
        return '/login';
      }
      // Chỉ người tham gia mới được truy cập chức năng đặt vé.
      if (loggedIn &&
          (location == '/my-bookings' ||
              location == '/my-tickets' ||
              location == '/booking-result' ||
              location == '/payment' ||
              location == '/ticket-qr' ||
              location == '/favorites') &&
          !isParticipant) {
        return '/events';
      }
      if (loggedIn && authRoute) {
        if (role == 'ADMIN') {
          return '/admin/dashboard';
        }
        return role == 'ORGANIZER' ? '/organizer' : '/events';
      }
      if (loggedIn && location == '/check-in' && role != 'ORGANIZER') {
        return '/events';
      }
      // Chỉ Organizer được vào khu vực quản lý.
      if (loggedIn &&
          (location == '/organizer' ||
              location.startsWith('/organizer/events/')) &&
          !isOrganizer) {
        return '/events';
      }

      // Organizer không sử dụng khu vực đặt vé của Participant.
      if (loggedIn &&
          isOrganizer &&
          (location == '/my-bookings' ||
              location == '/booking-result' ||
              location == '/payment' ||
              location == '/ticket-qr' ||
              location == '/favorites')) {
        return '/organizer';
      }
      // Chỉ Admin được truy cập khu vực quản trị.
      if (loggedIn && location.startsWith('/admin') && role != 'ADMIN') {
        return '/events';
      }
      return null;
    },
    routes: [
      GoRoute(path: '/login', builder: (context, state) => const LoginScreen()),
      GoRoute(path: '/register', builder: (context, state) => RegisterScreen()),
      GoRoute(
        path: '/events',
        builder: (context, state) => const ParticipantHomeScreen(),
      ),
      GoRoute(
        path: '/my-tickets',
        builder: (context, state) => const MyTicketsScreen(),
      ),
      GoRoute(
        path: '/events/:id',
        builder: (context, state) {
          final eventId = int.tryParse(state.pathParameters['id'] ?? '');

          if (eventId == null || eventId <= 0) {
            return const _InvalidEventRouteScreen();
          }

          return EventDetailScreen(eventId: eventId);
        },
      ),
      GoRoute(
        path: '/booking-result',
        builder: (context, state) {
          final booking = state.extra;
          if (booking is! BookingResponse) {
            return const _InvalidEventRouteScreen();
          }
          return BookingResultScreen(booking: booking);
        },
      ),
      GoRoute(
        path: '/payment',
        builder: (context, state) {
          final booking = state.extra;
          if (booking is! BookingResponse) {
            return const _InvalidEventRouteScreen();
          }
          return PaymentScreen(booking: booking);
        },
      ),
      GoRoute(
        path: '/ticket-qr',
        builder: (context, state) {
          final ticket = state.extra;
          if (ticket is! TicketResponse) {
            return const _InvalidEventRouteScreen();
          }
          return TicketQrScreen(ticket: ticket);
        },
      ),
      GoRoute(
        path: '/my-bookings',
        builder: (context, state) => const MyBookingsScreen(),
      ),
      GoRoute(
        path: '/favorites',
        builder: (context, state) => const FavoriteEventsScreen(),
      ),
      GoRoute(
        path: '/profile',
        builder: (context, state) => const ProfileScreen(),
      ),

      GoRoute(
        path: '/check-in',
        builder: (context, state) => const CheckInScannerScreen(),
      ),

      GoRoute(
        path: '/organizer',
        builder: (context, state) => const OrganizerDashboardScreen(),
      ),

      GoRoute(
        path: '/organizer/events/:id/check-ins',
        builder: (context, state) {
          final eventId = int.tryParse(state.pathParameters['id'] ?? '');

          if (eventId == null || eventId <= 0) {
            return const _InvalidEventRouteScreen();
          }

          return CheckInHistoryScreen(eventId: eventId);
        },
      ),
      GoRoute(
        path: '/organizer/events/:id/statistics',
        builder: (context, state) {
          final eventId = int.tryParse(state.pathParameters['id'] ?? '');
          if (eventId == null || eventId <= 0) {
            return const _InvalidEventRouteScreen();
          }
          return OrganizerEventStatisticsScreen(eventId: eventId);
        },
      ),

      GoRoute(
        path: '/organizer/events/:id/attendees',
        builder: (context, state) {
          final eventId = int.tryParse(state.pathParameters['id'] ?? '');
          if (eventId == null || eventId <= 0) {
            return const _InvalidEventRouteScreen();
          }
          return OrganizerEventAttendeesScreen(eventId: eventId);
        },
      ),
      GoRoute(
        path: '/organizer/events/new',
        builder: (context, state) => const EventFormScreen(),
      ),

      GoRoute(
        path: '/organizer/events/:id/edit',
        builder: (context, state) {
          final eventId = int.tryParse(state.pathParameters['id'] ?? '');
          if (eventId == null || eventId <= 0) {
            return const _InvalidEventRouteScreen();
          }

          return EventFormScreen(eventId: eventId);
        },
      ),
      //admin route
      GoRoute(
        path: '/admin/categories',
        builder: (context, state) => const AdminCategoryManagementScreen(),
      ),
      GoRoute(
        path: '/admin/organizers',
        builder: (context, state) => const AdminOrganizerManagementScreen(),
      ),
      GoRoute(
        path: '/admin/participants',
        builder: (context, state) => const AdminParticipantManagementScreen(),
      ),
      GoRoute(
        path: '/admin/dashboard',
        builder: (context, state) => const AdminDashboardScreen(),
      ),
      GoRoute(
        path: '/admin/events',
        builder: (context, state) => const AdminEventManagementScreen(),
      ),
    ],
  );
  ref.onDispose(() {
    router.dispose();
    refresh.dispose();
  });
  return router;
});

class _InvalidEventRouteScreen extends StatelessWidget {
  const _InvalidEventRouteScreen();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Sự kiện không hợp lệ')),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('sự kiện không hợp lệ.'),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: () => context.go('/events'),
              child: const Text('Về danh sách sự kiện'),
            ),
          ],
        ),
      ),
    );
  }
}
