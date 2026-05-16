import 'package:aether_project/app.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('world event screen renders core systems', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const AetherApp());

    expect(find.text('World Boss'), findsOneWidget);
    expect(find.text('Geo-Raid'), findsOneWidget);
    expect(find.text('Engagement Chat'), findsOneWidget);
    expect(find.text('Join Raid'), findsOneWidget);
  });
}
