import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../storage/token_storage.dart';
import 'dio_client.dart';

final tokenStorageProvider = Provider<TokenStorage>((ref) => TokenStorage());

final sessionExpiredNotifierProvider = Provider<ValueNotifier<int>>((ref) {
  final notifier = ValueNotifier<int>(0);
  ref.onDispose(notifier.dispose);
  return notifier;
});

final dioClientProvider = Provider<DioClient>((ref) {
  final sessionExpiredNotifier = ref.watch(sessionExpiredNotifierProvider);
  return DioClient(
    ref.watch(tokenStorageProvider),
    onUnauthorized: () {
      sessionExpiredNotifier.value++;
    },
  );
});

final dioProvider = Provider((ref) {
  return ref.watch(dioClientProvider).dio;
});
