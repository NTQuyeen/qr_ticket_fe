import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:frontend/app.dart';

void main() {
  testWidgets('QR Ticket app renders without crashing', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const ProviderScope(child: QrTicketApp()));

    // Kiểm tra ứng dụng có thể khởi tạo.
    expect(tester.takeException(), isNull);
  });
}
