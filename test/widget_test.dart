import 'package:flutter_test/flutter_test.dart';
import 'package:sentinel_demo/ui/app.dart';

void main() {
  testWidgets('Sentinel app smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const SentinelApp());
    expect(find.text('Sentinel'), findsOneWidget);
  });
}
