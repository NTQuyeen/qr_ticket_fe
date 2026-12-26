import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/core/network/auth_interceptor.dart';
import 'package:frontend/core/storage/token_storage.dart';
import 'package:frontend/features/tickets/data/models/ticket_type.dart';
import 'package:frontend/features/tickets/presentation/widgets/ticket_selection_section.dart';

class _InMemoryTokenStorage extends TokenStorage {
  _InMemoryTokenStorage({String? initialToken}) : _token = initialToken;

  String? _token;
  int clearCount = 0;

  @override
  Future<String?> getToken() async => _token;

  @override
  Future<void> saveSession({
    required String token,
    required int userId,
    required String name,
    required String email,
    required String role,
  }) async {
    _token = token;
  }

  @override
  Future<void> clearSession() async {
    clearCount++;
    await Future<void>.delayed(const Duration(milliseconds: 20));
    _token = null;
  }
}

void main() {
  group('AuthInterceptor P0 fixes', () {
    test('concurrent 401 responses for same token clear session only once',
        () async {
      final storage = _InMemoryTokenStorage(initialToken: 'expired-token');
      var unauthorizedCalls = 0;
      final interceptor = AuthInterceptor(
        storage,
        onUnauthorized: () => unauthorizedCalls++,
      );

      Future<void> fire401(String path) {
        final completer = Completer<void>();
        final req = RequestOptions(
          path: path,
          headers: {'Authorization': 'Bearer expired-token'},
        );
        final err = DioException(
          requestOptions: req,
          response: Response(requestOptions: req, statusCode: 401),
          type: DioExceptionType.badResponse,
        );
        final handler = _TestErrorHandler(onDone: completer.complete);
        interceptor.onError(err, handler);
        return completer.future;
      }

      await Future.wait([
        fire401('/api/tickets'),
        fire401('/api/favorites'),
        fire401('/api/profile'),
      ]);

      expect(storage.clearCount, 1);
      expect(unauthorizedCalls, 1);
      expect(await storage.getToken(), isNull);
    });

    test('stale 401 from old token does NOT wipe a freshly logged-in session',
        () async {
      final storage = _InMemoryTokenStorage(initialToken: 'fresh-new-token');
      var unauthorizedCalls = 0;
      final interceptor = AuthInterceptor(
        storage,
        onUnauthorized: () => unauthorizedCalls++,
      );

      final completer = Completer<void>();
      final req = RequestOptions(
        path: '/api/tickets',
        headers: {'Authorization': 'Bearer old-expired-token'},
      );
      final err = DioException(
        requestOptions: req,
        response: Response(requestOptions: req, statusCode: 401),
        type: DioExceptionType.badResponse,
      );

      interceptor.onError(err, _TestErrorHandler(onDone: completer.complete));
      await completer.future;

      expect(storage.clearCount, 0);
      expect(unauthorizedCalls, 0);
      expect(await storage.getToken(), 'fresh-new-token');
    });

    test('skips Authorization header on /api/auth/ endpoints', () async {
      final storage = _InMemoryTokenStorage(initialToken: 'valid-token');
      final interceptor = AuthInterceptor(storage);

      final completer = Completer<RequestOptions>();
      final req = RequestOptions(path: '/api/auth/login');
      interceptor.onRequest(
        req,
        _TestRequestHandler(onNext: completer.complete),
      );

      final result = await completer.future;
      expect(result.headers['Authorization'], isNull);
    });
  });

  group('TicketSelectionSection P0 state synchronization', () {
    testWidgets('resets displayed selection when parent clears quantities',
        (tester) async {
      final ticketTypes = [
        TicketType(
          id: 1,
          eventId: 10,
          name: 'Standard',
          price: 100000,
          quantity: 10,
          soldQuantity: 0,
          availableQuantity: 10,
        ),
      ];

      Map<int, int> parentQuantities = {};
      late StateSetter hostSetState;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: StatefulBuilder(
              builder: (context, setState) {
                hostSetState = setState;
                return SingleChildScrollView(
                  child: TicketSelectionSection(
                    ticketTypes: ticketTypes,
                    selectedQuantities: parentQuantities,
                    onSelectionChanged: (q) => parentQuantities = q,
                  ),
                );
              },
            ),
          ),
        ),
      );

      // Tap "+" twice -> 2 tickets selected
      await tester.tap(find.byIcon(Icons.add_circle_outline));
      await tester.pump();
      await tester.tap(find.byIcon(Icons.add_circle_outline));
      await tester.pump();

      expect(find.text('2 vé'), findsOneWidget);
      expect(parentQuantities[1], 2);

      // Parent resets quantities after booking succeeds
      hostSetState(() {
        parentQuantities = {};
      });
      await tester.pump();

      expect(find.text('0 vé'), findsOneWidget);
    });
  });
}

class _TestErrorHandler extends ErrorInterceptorHandler {
  _TestErrorHandler({required this.onDone});

  final VoidCallback onDone;

  @override
  void next(DioException err) {
    onDone();
  }
}

class _TestRequestHandler extends RequestInterceptorHandler {
  _TestRequestHandler({required this.onNext});

  final void Function(RequestOptions options) onNext;

  @override
  void next(RequestOptions requestOptions) {
    onNext(requestOptions);
  }
}
