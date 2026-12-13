import 'package:flutter_test/flutter_test.dart';
import 'package:project_cumacariikan/main.dart';

void main() {
  testWidgets('App smoke test', (WidgetTester tester) async {
    // Build app and advance animation/timers past splash screen
    await tester.pumpWidget(const CumaCariIkanApp());
    expect(find.byType(CumaCariIkanApp), findsOneWidget);

    // Selesaikan timer splash
    await tester.pump(const Duration(seconds: 4));
  });
}
