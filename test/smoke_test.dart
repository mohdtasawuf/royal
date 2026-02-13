import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_app/main.dart';

void main() {
  testWidgets('Menu screen smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const GameApp());
    await tester.pumpAndSettle(const Duration(seconds: 6));

    expect(find.text('ROYAL CONQUEST'), findsOneWidget);
    expect(find.text('2 Player Local'), findsOneWidget);
    expect(find.text('Play vs AI'), findsOneWidget);
  });
}
