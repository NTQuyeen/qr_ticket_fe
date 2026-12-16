import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/theme/app_theme.dart';
// import 'features/auth/presentation/providers/auth_provider.dart';
// import 'features/auth/presentation/screens/home_screen.dart';
// import 'features/auth/presentation/screens/login_screen.dart';

import 'core/router/app_router.dart';

class QrTicketApp extends ConsumerWidget {
  const QrTicketApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(goRouterProvider);

    
    return MaterialApp.router(
      title: 'QR Ticket',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      routerConfig: router,
    );
  }
}

// class _LoadingScreen extends StatelessWidget {
//   const _LoadingScreen();

//   @override
//   Widget build(BuildContext context) {
//     return const Scaffold(body: Center(child: CircularProgressIndicator()));
//   }
// }
