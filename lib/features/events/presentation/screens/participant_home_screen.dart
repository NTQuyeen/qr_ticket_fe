import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../favorites/presentation/screens/favorite_events_screen.dart';
import '../../../profile/presentation/screens/profile_screen.dart';
import '../../../tickets/presentation/screens/my_tickets_screen.dart';
import 'event_list_screen.dart';

class ParticipantHomeScreen extends ConsumerStatefulWidget {
  const ParticipantHomeScreen({super.key});

  @override
  ConsumerState<ParticipantHomeScreen> createState() =>
      _ParticipantHomeScreenState();
}

class _ParticipantHomeScreenState extends ConsumerState<ParticipantHomeScreen> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    final role = ref.watch(authProvider).value?.role.toUpperCase();
    final isParticipant = role == 'PARTICIPANT';

    // Khách chưa đăng nhập hoặc vai trò khác chỉ xem danh sách sự kiện.
    if (!isParticipant) {
      return const EventListScreen();
    }

    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: [
          const EventListScreen(),
          FavoriteEventsScreen(
            onExplorePressed: () {
              setState(() => _currentIndex = 0);
            },
          ),
          const MyTicketsScreen(),
          const ProfileScreen(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (index) {
          setState(() => _currentIndex = index);
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.explore_outlined),
            selectedIcon: Icon(Icons.explore),
            label: 'Khám phá',
          ),
          NavigationDestination(
            icon: Icon(Icons.favorite_outline),
            selectedIcon: Icon(Icons.favorite),
            label: 'Yêu thích',
          ),
          NavigationDestination(
            icon: Icon(Icons.confirmation_number_outlined),
            selectedIcon: Icon(Icons.confirmation_number),
            label: 'Vé của tôi',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Hồ sơ',
          ),
        ],
      ),
    );
  }
}
